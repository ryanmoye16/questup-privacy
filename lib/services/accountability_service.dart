import 'package:flutter/foundation.dart';

enum class PremiumTier { free, premium }

class AccountabilityService extends ChangeNotifier {
  // Mock buddies list - in production this would connect to Firebase
  final List<AccountabilityBuddy> _buddies = [];
  bool _isPremium = false;

  List<AccountabilityBuddy> get buddies => _buddies;
  PremiumTier get tier => _isPremium ? PremiumTier.premium : PremiumTier.free;
  bool get hasBuddy => _buddies.isNotEmpty;

  // In production, this would be set based on RevenueCat entitlement
  void setPremium(bool isPremium) {
    _isPremium = isPremium;
    notifyListeners();
  }

  Future<void> addBuddy(String name, String userId) async {
    if (!_isPremium && _buddies.length >= 1) {
      throw Exception('Add more buddies with Premium!');
    }
    _buddies.add(AccountabilityBuddy(
      id: userId,
      name: name,
      addedAt: DateTime.now(),
    ));
    notifyListeners();
  }

  Future<void> removeBuddy(String userId) async {
    _buddies.removeWhere((b) => b.id == userId);
    notifyListeners();
  }

  // Check if buddy completed their habits today (mock data)
  Future<Map<String, bool>> getBuddyStatuses() async {
    // In production, fetch from Firebase
    return {for (var b in _buddies) b.id: true};
  }
}

class AccountabilityBuddy {
  final String id;
  final String name;
  final DateTime addedAt;
  final String? avatarUrl;
  final int streakDays;

  AccountabilityBuddy({
    required this.id,
    required this.name,
    required this.addedAt,
    this.avatarUrl,
    this.streakDays = 0,
  });
}
