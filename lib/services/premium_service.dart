import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local premium tier management
/// Supports both subscription and lifetime (one-time) purchases
/// Hooks ready for RevenueCat when you're ready to monetize
class PremiumService extends ChangeNotifier {
  static final PremiumService _instance = PremiumService._();
  factory PremiumService() => _instance;
  PremiumService._();

  static const String _tierKey = 'premium_tier';
  static const String _purchaseTypeKey = 'purchase_type';
  static const String _premiumSinceKey = 'premium_since';

  // Tier: free = 0, premium = 1
  int _tier = 0;
  // Purchase type: 'subscription' or 'lifetime'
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

  Future<void> init() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _tier = prefs.getInt(_tierKey) ?? 0;
      _purchaseType = prefs.getString(_purchaseTypeKey) ?? '';
      final sinceStr = prefs.getString(_premiumSinceKey);
      if (sinceStr != null) {
        _premiumSince = DateTime.parse(sinceStr);
      }
    } catch (e) {
      // Use defaults
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> _save() async {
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
      // Ignore
    }
  }

  /// Activate premium (subscription or lifetime)
  Future<void> activatePremium({
    required bool isLifetime,
    DateTime? since,
  }) async {
    _tier = 1;
    _purchaseType = isLifetime ? 'lifetime' : 'subscription';
    _premiumSince = since ?? DateTime.now();
    await _save();
    notifyListeners();
  }

  /// Activate lifetime (one-time purchase)
  Future<void> activateLifetime() async {
    await activatePremium(isLifetime: true);
  }

  /// Activate subscription
  Future<void> activateSubscription() async {
    await activatePremium(isLifetime: false);
  }

  /// Restore purchases from app store
  Future<bool> restorePurchases() async {
    // TODO: RevenueCat integration
    // Would check with the store and call activatePremium if found
    return false;
  }

  /// Check if user has access to a specific feature
  bool hasFeature(String feature) {
    return isPremium || !premiumFeatures.contains(feature);
  }

  /// Check if a specific feature is premium-only and locked
  bool isFeatureLocked(String feature) {
    return !hasFeature(feature);
  }

  /// List all premium features with their lock status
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
  final bool freeAccess; // true = available in free tier

  PremiumFeatureInfo({
    required this.key,
    required this.name,
    required this.description,
    required this.icon,
    required this.freeAccess,
  });
}
