import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'cloud_sync_service.dart';
import 'revenuecat_service.dart';

/// Premium tier management for QuestUp Pro
///
/// Data flows:
/// - On purchase: RevenueCat → PremiumService → Firestore (cloud sync)
/// - On restore: RevenueCat → PremiumService → Firestore → local cache
/// - On fresh start: local cache → Firestore → RevenueCat
///
/// PremiumService is the single source of truth for the premium tier in the app.
class PremiumService extends ChangeNotifier {
  static final PremiumService _instance = PremiumService._();
  factory PremiumService() => _instance;
  PremiumService._();

  static const String _tierKey = 'premium_tier';
  static const String _purchaseTypeKey = 'purchase_type';
  static const String _premiumSinceKey = 'premium_since';

  // Tier: free = 0, premium = 1
  int _tier = 0;
  String _purchaseType = '';
  DateTime? _premiumSince;
  bool _initialized = false;

  int get tier => _tier;
  bool get isPremium => _tier > 0;
  bool get isLifetimePurchase => _purchaseType == 'lifetime';
  bool get isSubscription => _purchaseType == 'subscription';
  DateTime? get premiumSince => _premiumSince;

  /// All features that require premium
  /// Note: 'advanced_stats' and 'unlimited_export' are NOT here because
  /// they are already accessible to free users (no gating implemented)
  static const List<String> premiumFeatures = [
    'ai_insights',
    'unlimited_buddies',
    'exclusive_themes',
  ];

  /// Initialize: load local cache → sync from cloud → verify with RevenueCat
  Future<void> init() async {
    if (_initialized) return;
    await _loadFromCache();
    await _syncFromCloud();
    await _syncFromRevenueCat();
    _initialized = true;
    _startListeningForCustomerUpdates();
    notifyListeners();
  }

  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _tier = prefs.getInt(_tierKey) ?? 0;
      _purchaseType = prefs.getString(_purchaseTypeKey) ?? '';
      final sinceStr = prefs.getString(_premiumSinceKey);
      if (sinceStr != null) _premiumSince = DateTime.parse(sinceStr);
    } catch (e) {
      // Use defaults
    }
  }

  Future<void> _saveToCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_tierKey, _tier);
      if (_purchaseType.isNotEmpty) {
        await prefs.setString(_purchaseTypeKey, _purchaseType);
      }
      if (_premiumSince != null) {
        await prefs.setString(_premiumSinceKey, _premiumSince!.toIso8601String());
      }
    } catch (e) {
      // Ignore cache errors
    }
  }

  /// Sync premium status from Firestore (source of truth for purchases)
  Future<void> _syncFromCloud() async {
    try {
      final cloudHasPremium = await CloudSyncService.loadPremiumStatus();
      if (cloudHasPremium && _tier == 0) {
        _tier = 1;
        await _saveToCache();
      }
    } catch (e) {
      debugPrint('PremiumService: cloud sync failed, using local cache');
    }
  }

  /// Sync from RevenueCat — real-time check of actual purchase status
  Future<void> _syncFromRevenueCat() async {
    if (!RevenueCatService().isInitialized) return;
    try {
      final hasPro = await RevenueCatService.hasProEntitlement();
      if (hasPro && _tier == 0) {
        _tier = 1;
        _purchaseType = 'subscription'; // assume sub unless we know otherwise
        await _saveToCache();
        // Sync back to cloud so other devices see it
        await CloudSyncService.savePremiumStatus(
          isPremium: true,
          purchaseType: _purchaseType,
          since: _premiumSince,
        );
      }
    } catch (e) {
      debugPrint('PremiumService: RevenueCat sync failed: $e');
    }
  }

  /// Start listening for RevenueCat customer info updates
  void _startListeningForCustomerUpdates() {
    Purchases.addCustomerInfoUpdateListener((CustomerInfo info) async {
      await _handleCustomerInfoUpdate(info);
    });
  }

  Future<void> _handleCustomerInfoUpdate(CustomerInfo info) async {
    const entitlementId = 'QuestUp Pro';
    final entitlement = info.entitlements.all[entitlementId];
    final wasPremium = _tier > 0;
    final isNowPremium = entitlement?.isActive == true;

    if (isNowPremium && !wasPremium) {
      // Premium just activated
      _tier = 1;
      _purchaseType = entitlement?.productIdentifier.contains('lifetime') == true
          ? 'lifetime'
          : 'subscription';
      _premiumSince = DateTime.now();
      await _saveToCache();
      await CloudSyncService.savePremiumStatus(
        isPremium: true,
        purchaseType: _purchaseType,
        since: _premiumSince,
      );
      notifyListeners();
    } else if (!isNowPremium && wasPremium) {
      // Premium expired or was revoked
      _tier = 0;
      _purchaseType = '';
      _premiumSince = null;
      await _saveToCache();
      notifyListeners();
    }
  }

  /// Activate premium locally and sync to cloud
  /// Called by RevenueCatService after a successful purchase
  Future<void> activatePremium({
    required bool isLifetime,
    DateTime? since,
    CustomerInfo? customerInfo,
  }) async {
    _tier = 1;
    _purchaseType = isLifetime ? 'lifetime' : 'subscription';
    _premiumSince = since ?? DateTime.now();

    await CloudSyncService.savePremiumStatus(
      isPremium: true,
      purchaseType: _purchaseType,
      since: _premiumSince,
    );

    await _saveToCache();
    notifyListeners();
  }

  Future<void> activateLifetime() async {
    await activatePremium(isLifetime: true);
  }

  Future<void> activateSubscription() async {
    await activatePremium(isLifetime: false);
  }

  /// Restore purchases — tries RevenueCat first, falls back to cloud
  Future<bool> restorePurchases() async {
    // Try RevenueCat restore first
    final result = await RevenueCatService.restorePurchases();
    if (result.success) {
      await activatePremium(
        isLifetime: result.customerInfo?.entitlements.all['QuestUp Pro']
                ?.productIdentifier
                .contains('lifetime') ==
            true,
        since: DateTime.now(),
        customerInfo: result.customerInfo,
      );
      return true;
    }

    // Fall back to cloud status
    final cloudHasPremium = await CloudSyncService.loadPremiumStatus();
    if (cloudHasPremium) {
      _tier = 1;
      await _loadFromCache();
      notifyListeners();
      return true;
    }

    return false;
  }

  bool hasFeature(String feature) {
    return isPremium || !premiumFeatures.contains(feature);
  }

  bool isFeatureLocked(String feature) {
    return !hasFeature(feature);
  }

  List<PremiumFeatureInfo> getAllFeatures() {
    return [
      PremiumFeatureInfo(
        key: 'ai_insights',
        name: 'Deep AI Insights',
        description:
            'Streak forecasts, pattern analysis, and smart habit tips powered by on-device AI',
        icon: Icons.psychology,
        freeAccess: false,
      ),
      PremiumFeatureInfo(
        key: 'unlimited_buddies',
        name: 'Unlimited Accountability Buddies',
        description: 'Connect with more friends to stay motivated together',
        icon: Icons.people,
        freeAccess: false,
      ),
      PremiumFeatureInfo(
        key: 'stats',
        name: 'Advanced Statistics',
        description: 'Detailed charts, weekly trends, and personal records',
        icon: Icons.bar_chart,
        freeAccess: true, // Already free for all users
        comingSoon: false,
      ),
      PremiumFeatureInfo(
        key: 'exclusive_themes',
        name: 'Exclusive Themes',
        description: 'Unlock premium-only color themes and visual styles',
        icon: Icons.palette,
        freeAccess: false,
        comingSoon: true,
      ),
    ];
  }
}

class PremiumFeatureInfo {
  final String key;
  final String name;
  final String description;
  final IconData icon;
  final bool freeAccess;
  final bool comingSoon; // true if feature is listed but not yet implemented

  PremiumFeatureInfo({
    required this.key,
    required this.name,
    required this.description,
    required this.icon,
    required this.freeAccess,
    this.comingSoon = false,
  });
}
