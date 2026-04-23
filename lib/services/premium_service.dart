import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local premium tier management
/// Currently uses local storage only - easily upgradeable to RevenueCat when ready
class PremiumService extends ChangeNotifier {
  static final PremiumService _instance = PremiumService._();
  factory PremiumService() => _instance;
  PremiumService._();

  static const String _premiumKey = 'premium_tier';
  static const String _premiumSinceKey = 'premium_since';
  static const String _premiumExtrasKey = 'premium_extras';

  PremiumTier _tier = PremiumTier.free;
  DateTime? _premiumSince;
  int _extraBuddySlots = 0;
  int _extraHabitSlots = 0;
  bool _aiInsightsUnlocked = false;
  bool _advancedStatsUnlocked = false;
  bool _exclusiveThemesUnlocked = false;
  bool _exportUnlimited = false;
  bool _initialized = false;

  PremiumTier get tier => _tier;
  DateTime? get premiumSince => _premiumSince;
  bool get isPremium => _tier == PremiumTier.premium;
  bool get isPremiumPlus => _tier == PremiumTier.premiumPlus;
  bool get aiInsightsUnlocked => _aiInsightsUnlocked;
  bool get advancedStatsUnlocked => _advancedStatsUnlocked;
  bool get exclusiveThemesUnlocked => _exclusiveThemesUnlocked;
  int get extraBuddySlots => _extraBuddySlots;
  int get extraHabitSlots => _extraHabitSlots;

  Future<void> init() async {
    if (_initialized) return;
    await _loadFromStorage();
    _initialized = true;
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tierIndex = prefs.getInt(_premiumKey) ?? 0;
      _tier = PremiumTier.values[tierIndex];
      _premiumSince = prefs.getString(_premiumSinceKey) != null
          ? DateTime.parse(prefs.getString(_premiumSinceKey)!)
          : null;
      _aiInsightsUnlocked = prefs.getBool('${_premiumExtrasKey}_ai') ?? false;
      _advancedStatsUnlocked = prefs.getBool('${_premiumExtrasKey}_stats') ?? false;
      _exclusiveThemesUnlocked = prefs.getBool('${_premiumExtrasKey}_themes') ?? false;
      _extraBuddySlots = prefs.getInt('${_premiumExtrasKey}_buddies') ?? 0;
      _extraHabitSlots = prefs.getInt('${_premiumExtrasKey}_habits') ?? 0;
      _exportUnlimited = prefs.getBool('${_premiumExtrasKey}_export') ?? false;
      notifyListeners();
    } catch (e) {
      // Use defaults on error
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_premiumKey, _tier.index);
      if (_premiumSince != null) {
        await prefs.setString(_premiumSinceKey, _premiumSince!.toIso8601String());
      }
      await prefs.setBool('${_premiumExtrasKey}_ai', _aiInsightsUnlocked);
      await prefs.setBool('${_premiumExtrasKey}_stats', _advancedStatsUnlocked);
      await prefs.setBool('${_premiumExtrasKey}_themes', _exclusiveThemesUnlocked);
      await prefs.setInt('${_premiumExtrasKey}_buddies', _extraBuddySlots);
      await prefs.setInt('${_premiumExtrasKey}_habits', _extraHabitSlots);
      await prefs.setBool('${_premiumExtrasKey}_export', _exportUnlimited);
    } catch (e) {
      // Ignore save errors
    }
  }

  /// Grant premium access (call this after successful purchase)
  Future<void> activatePremium({
    DateTime? since,
    List<String>? features,
  }) async {
    _tier = PremiumTier.premium;
    _premiumSince = since ?? DateTime.now();
    _aiInsightsUnlocked = true;
    _advancedStatsUnlocked = true;
    _exclusiveThemesUnlocked = true;
    _extraBuddySlots = 5;
    _extraHabitSlots = 10;
    _exportUnlimited = true;
    await _saveToStorage();
    notifyListeners();
  }

  /// Grant premium+ access
  Future<void> activatePremiumPlus() async {
    _tier = PremiumTier.premiumPlus;
    _premiumSince = DateTime.now();
    _aiInsightsUnlocked = true;
    _advancedStatsUnlocked = true;
    _exclusiveThemesUnlocked = true;
    _extraBuddySlots = 999;
    _extraHabitSlots = 999;
    _exportUnlimited = true;
    await _saveToStorage();
    notifyListeners();
  }

  /// Restore purchases (hooks into RevenueCat when ready)
  Future<bool> restorePurchases() async {
    // TODO: Integrate with RevenueCat
    // For now, just return false as no purchases to restore
    return false;
  }

  /// Check if a feature is accessible
  bool hasFeature(String feature) {
    switch (feature) {
      case 'unlimited_buddies':
        return isPremium;
      case 'ai_insights':
        return isPremium; // Free tier gets basic insights
      case 'advanced_stats':
        return isPremium;
      case 'exclusive_themes':
        return isPremium;
      case 'unlimited_export':
        return isPremium;
      case 'custom_quest_chains':
        return true; // Already free
      case 'pomodoro':
        return true; // Already free
      default:
        return false;
    }
  }

  /// Get list of features for current tier
  List<PremiumFeature> getAvailableFeatures() {
    return [
      PremiumFeature(
        key: 'unlimited_buddies',
        name: 'Unlimited Accountability Buddies',
        description: 'Add as many buddies as you want',
        icon: Icons.people,
        isPremiumOnly: true,
      ),
      PremiumFeature(
        key: 'ai_insights',
        name: 'Deep AI Insights',
        description: 'Advanced pattern analysis and predictions',
        icon: Icons.psychology,
        isPremiumOnly: true,
      ),
      PremiumFeature(
        key: 'advanced_stats',
        name: 'Advanced Statistics',
        description: 'Detailed charts, trends, and export',
        icon: Icons.bar_chart,
        isPremiumOnly: true,
      ),
      PremiumFeature(
        key: 'exclusive_themes',
        name: 'Exclusive Themes',
        description: 'Premium-only color themes',
        icon: Icons.palette,
        isPremiumOnly: true,
      ),
      PremiumFeature(
        key: 'unlimited_export',
        name: 'Unlimited Data Export',
        description: 'Export all your data without limits',
        icon: Icons.download,
        isPremiumOnly: true,
      ),
    ];
  }

  /// Get feature unlock status
  bool isFeatureUnlocked(String key) {
    if (!isPremium) return false;
    // All premium features unlocked for premium tier
    return true;
  }
}

enum PremiumTier { free, premium, premiumPlus }

class PremiumFeature {
  final String key;
  final String name;
  final String description;
  final IconData icon;
  final bool isPremiumOnly;

  PremiumFeature({
    required this.key,
    required this.name,
    required this.description,
    required this.icon,
    required this.isPremiumOnly,
  });
}
