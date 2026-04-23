import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cloud_sync_service.dart';

/// Premium tier management — backed by Firestore for cloud sync
/// Falls back to local SharedPreferences if cloud is unavailable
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
  static const List<String> premiumFeatures = [
    'ai_insights',
    'unlimited_buddies',
    'advanced_stats',
    'exclusive_themes',
    'unlimited_export',
  ];

  /// Initialize from local cache first, then sync from cloud
  Future<void> init() async {
    if (_initialized) return;
    // Load local cache first (instant, no waiting)
    await _loadFromCache();
    // Then refresh from cloud
    await _syncFromCloud();
    _initialized = true;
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

  /// Save tier locally (called after cloud save succeeds)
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
      final isPremium = await CloudSyncService.loadPremiumStatus();
      if (isPremium && _tier == 0) {
        // Cloud says premium but local doesn't — activate
        _tier = 1;
        await _saveToCache();
      }
    } catch (e) {
      // Cloud unavailable — use local cache
    }
  }

  /// Activate premium (both local and cloud)
  Future<void> activatePremium({
    required bool isLifetime,
    DateTime? since,
  }) async {
    _tier = 1;
    _purchaseType = isLifetime ? 'lifetime' : 'subscription';
    _premiumSince = since ?? DateTime.now();

    // Save to cloud FIRST (source of truth for purchases)
    await CloudSyncService.savePremiumStatus(
      isPremium: true,
      purchaseType: _purchaseType,
      since: _premiumSince,
    );

    // Then cache locally
    await _saveToCache();
    notifyListeners();
  }

  Future<void> activateLifetime() async {
    await activatePremium(isLifetime: true);
  }

  Future<void> activateSubscription() async {
    await activatePremium(isLifetime: false);
  }

  /// Restore purchases — checks cloud, then falls back to RevenueCat
  Future<bool> restorePurchases() async {
    // First check cloud status
    final cloudHasPremium = await CloudSyncService.loadPremiumStatus();
    if (cloudHasPremium) {
      _tier = 1;
      await _loadFromCache();
      notifyListeners();
      return true;
    }

    // TODO: RevenueCat restore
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
        description: 'Streak forecasts, pattern analysis, and smart habit tips powered by on-device AI',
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
        key: 'advanced_stats',
        name: 'Advanced Statistics',
        description: 'Detailed charts, weekly trends, and personal records',
        icon: Icons.bar_chart,
        freeAccess: false,
      ),
      PremiumFeatureInfo(
        key: 'exclusive_themes',
        name: 'Exclusive Themes',
        description: 'Unlock premium-only color themes and visual styles',
        icon: Icons.palette,
        freeAccess: false,
      ),
      PremiumFeatureInfo(
        key: 'unlimited_export',
        name: 'Unlimited Data Export',
        description: 'Export all your habit data without limits',
        icon: Icons.download,
        freeAccess: false,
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

  PremiumFeatureInfo({
    required this.key,
    required this.name,
    required this.description,
    required this.icon,
    required this.freeAccess,
  });
}
