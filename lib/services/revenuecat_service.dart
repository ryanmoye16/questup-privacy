import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'cloud_sync_service.dart';

/// RevenueCat wrapper — handles all IAP operations for QuestUp Pro.
/// Products are fetched from the offering configured in the RevenueCat dashboard.
/// The entitlement identifier 'QuestUp Pro' must be created in RevenueCat first.
class RevenueCatService {
  static final RevenueCatService _instance = RevenueCatService._();
  factory RevenueCatService() => _instance;
  RevenueCatService._();

  static String get _apiKey {
    final envKey = dotenv.env['REVENUECAT_API_KEY'];
    if (envKey != null && envKey.isNotEmpty) {
      return envKey;
    }
    throw Exception('REVENUECAT_API_KEY not set in .env');
  }
  static const String _entitlementId = 'QuestUp Pro';

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Initialize RevenueCat SDK — call once in main.dart after Firebase init
  static Future<void> initialize() async {
    if (_instance._isInitialized) return;

    await Purchases.setLogLevel(LogLevel.debug);

    final configuration = PurchasesConfiguration(_apiKey);
    await Purchases.configure(configuration);

    _instance._isInitialized = true;
    debugPrint('RevenueCatService initialized');
  }

  /// Fetch current offerings from RevenueCat dashboard
  static Future<Offerings?> getOfferings() async {
    if (!_instance._isInitialized) return null;
    try {
      return await Purchases.getOfferings();
    } catch (e) {
      debugPrint('Failed to get offerings: $e');
      return null;
    }
  }

  /// Check if the current user has the 'QuestUp Pro' entitlement active
  static Future<bool> hasProEntitlement() async {
    if (!_instance._isInitialized) return false;
    try {
      final info = await Purchases.getCustomerInfo();
      return info.entitlements.all[_entitlementId]?.isActive == true;
    } catch (e) {
      debugPrint('Failed to check entitlement: $e');
      return false;
    }
  }

  /// Get current customer info
  static Future<CustomerInfo?> getCustomerInfo() async {
    if (!_instance._isInitialized) return null;
    try {
      return await Purchases.getCustomerInfo();
    } catch (e) {
      debugPrint('Failed to get customer info: $e');
      return null;
    }
  }

  /// Purchase a specific package from the current offering
  static Future<PurchaseResult> purchasePackage(Package package) async {
    if (!_instance._isInitialized) {
      return PurchaseResult(
        success: false,
        message: 'RevenueCat not initialized',
        customerInfo: null,
      );
    }
    try {
      final result = await Purchases.purchase(
        PurchaseParams.package(package),
      );
      return PurchaseResult(
        success: true,
        message: 'Purchase successful',
        customerInfo: result.customerInfo,
      );
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('cancelled') || msg.contains('cancel')) {
        return PurchaseResult(
          success: false,
          message: 'Purchase cancelled',
          customerInfo: null,
        );
      }
      // Preserve actual error for debugging
      debugPrint('Purchase error: $e');
      return PurchaseResult(
        success: false,
        message: 'Purchase failed: $e',
        customerInfo: null,
      );
    }
  }

  /// Purchase the monthly subscription package from the default offering
  static Future<PurchaseResult> purchaseMonthly() async {
    final offerings = await getOfferings();
    if (offerings == null) {
      return PurchaseResult(
        success: false,
        message: 'Could not load offerings',
        customerInfo: null,
      );
    }

    final offering = offerings.current;
    if (offering == null) {
      return PurchaseResult(
        success: false,
        message: 'No current offering available',
        customerInfo: null,
      );
    }

    final monthlyPackage = offering.availablePackages
        .where((p) => p.packageType == PackageType.monthly)
        .firstOrNull;
    if (monthlyPackage == null) {
      return PurchaseResult(
        success: false,
        message: 'Monthly package not configured in RevenueCat dashboard',
        customerInfo: null,
      );
    }

    return purchasePackage(monthlyPackage);
  }

  /// Purchase the lifetime Pro package from the default offering
  static Future<PurchaseResult> purchaseLifetime() async {
    final offerings = await getOfferings();
    if (offerings == null) {
      return PurchaseResult(
        success: false,
        message: 'Could not load offerings',
        customerInfo: null,
      );
    }

    final offering = offerings.current;
    if (offering == null) {
      return PurchaseResult(
        success: false,
        message: 'No current offering available',
        customerInfo: null,
      );
    }

    final lifetimePackage = offering.availablePackages
        .where((p) => p.packageType == PackageType.lifetime)
        .firstOrNull;
    if (lifetimePackage == null) {
      return PurchaseResult(
        success: false,
        message: 'Lifetime package not configured in RevenueCat dashboard',
        customerInfo: null,
      );
    }

    return purchasePackage(lifetimePackage);
  }

  /// Restore purchases from App Store / Play Store
  static Future<PurchaseResult> restorePurchases() async {
    if (!_instance._isInitialized) {
      return PurchaseResult(
        success: false,
        message: 'RevenueCat not initialized',
        customerInfo: null,
      );
    }
    try {
      final info = await Purchases.restorePurchases();
      final hasPro = info.entitlements.all[_entitlementId]?.isActive == true;
      return PurchaseResult(
        success: hasPro,
        message: hasPro ? 'Purchases restored!' : 'No prior purchases found',
        customerInfo: info,
      );
    } catch (e) {
      return PurchaseResult(
        success: false,
        message: 'Restore failed: $e',
        customerInfo: null,
      );
    }
  }

  /// Present the RevenueCat paywall (modern V2 paywall)
  /// Returns true if user completed a purchase or restored, false if cancelled/error
  static Future<bool> presentPaywall({
    bool displayCloseButton = false,
  }) async {
    if (!_instance._isInitialized) return false;
    try {
      final result = await RevenueCatUI.presentPaywall(
        displayCloseButton: displayCloseButton,
      );
      // purchased or restored = success
      return result == PaywallResult.purchased ||
          result == PaywallResult.restored;
    } catch (e) {
      debugPrint('Failed to present paywall: $e');
      return false;
    }
  }

  /// Present paywall only if there's an eligible paywall to show
  static Future<bool> presentPaywallIfNeeded() async {
    if (!_instance._isInitialized) return false;
    try {
      final result = await RevenueCatUI.presentPaywallIfNeeded(
        'QuestUp Pro',
        displayCloseButton: false,
      );
      return result == PaywallResult.purchased ||
          result == PaywallResult.restored;
    } catch (e) {
      debugPrint('Failed to present paywall: $e');
      return false;
    }
  }

  /// Present RevenueCat Customer Center
  /// Users can manage/cancel subscriptions, request refunds
  static Future<void> presentCustomerCenter() async {
    if (!_instance._isInitialized) return;
    try {
      await RevenueCatUI.presentCustomerCenter();
    } catch (e) {
      debugPrint('Failed to present customer center: $e');
    }
  }

  /// Sync premium status to Firestore after a successful purchase
  static Future<void> syncPurchaseToCloud({
    required bool isLifetime,
    CustomerInfo? customerInfo,
  }) async {
    await CloudSyncService.savePremiumStatus(
      isPremium: true,
      purchaseType: isLifetime ? 'lifetime' : 'subscription',
      since: DateTime.now(),
    );
  }

  /// Check if RevenueCat user is anonymous
  static Future<bool> isAnonymous() async {
    if (!_instance._isInitialized) return true;
    try {
      return await Purchases.isAnonymous;
    } catch (e) {
      return true;
    }
  }

  static Future<void> logOut() async {
    if (!_instance._isInitialized) return;
    try {
      await Purchases.logOut();
    } catch (e) {
      debugPrint('RevenueCat logout failed: $e');
    }
  }
}

/// Result of a RevenueCat purchase or restore operation
class PurchaseResult {
  final bool success;
  final String message;
  final CustomerInfo? customerInfo;

  PurchaseResult({
    required this.success,
    required this.message,
    this.customerInfo,
  });
}
