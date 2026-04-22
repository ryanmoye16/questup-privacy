import 'package:flutter/foundation.dart';

enum PremiumTier { free, premium }

class SubscriptionService extends ChangeNotifier {
  PremiumTier _tier = PremiumTier.free;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Subscription configuration
  static const String premiumMonthlyId = 'questup_premium_monthly';
  static const String premiumYearlyId = 'questup_premium_yearly';
  
  PremiumTier get tier => _tier;
  bool get isPremium => _tier == PremiumTier.premium;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Feature flags based on tier
  bool get canUsePomodoro => true; // Free gets basic Pomodoro
  bool get canUseAdvancedSchedules => isPremium;
  bool get canUseHealthIntegration => isPremium;
  bool get canUseAccountabilityBuddies => isPremium;
  bool get canUseAIInsights => isPremium;
  bool get canUseCloudSync => isPremium;
  bool get canUseUnlimitedHabits => isPremium;
  bool get canUseWidgets => isPremium;
  int get maxFreeHabits => 5;
  
  /// Initialize RevenueCat - in production, configure with your API keys
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // In production:
      // await Purchases.setAttributes({
      //   "app_user_id": userId,
      // });
      // 
      // await Purchases.getPurchaserInfo();
      // _updateTierFromPurchaserInfo(info);
      
      // For now, check shared preferences for premium status
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to initialize subscriptions: $e';
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void _updateTierFromPurchaserInfo(Map<String, dynamic> info) {
    // In production, check entitlement status
    // final entitlements = info['entitlements'] as Map?;
    // if (entitlements?['premium']?['isActive'] == true) {
    //   _tier = PremiumTier.premium;
    // }
  }
  
  /// Purchase monthly subscription
  Future<bool> purchaseMonthly() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      // In production:
      // await Purchases.purchasePackage(premiumMonthlyId);
      // _tier = PremiumTier.premium;
      
      await Future.delayed(const Duration(seconds: 1));
      _tier = PremiumTier.premium;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Purchase failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Purchase yearly subscription
  Future<bool> purchaseYearly() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      // In production:
      // await Purchases.purchasePackage(premiumYearlyId);
      
      await Future.delayed(const Duration(seconds: 1));
      _tier = PremiumTier.premium;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Purchase failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Restore purchases
  Future<bool> restorePurchases() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // In production:
      // await Purchases.restoreTransactions();
      
      await Future.delayed(const Duration(seconds: 1));
      _isLoading = false;
      notifyListeners();
      return isPremium;
    } catch (e) {
      _errorMessage = 'Restore failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  /// Manually set tier (for testing)
  void setTierForTesting(PremiumTier tier) {
    _tier = tier;
    notifyListeners();
  }
}
