import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class UserProvider extends ChangeNotifier {
  UserProfile _user = UserProfile();
  SharedPreferences? _prefs;
  static const String _userKey = 'user_profile';

  UserProfile get user => _user;

  UserProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    _prefs = await SharedPreferences.getInstance();
    final userJson = _prefs?.getString(_userKey);
    if (userJson != null) {
      _user = UserProfile.fromJson(jsonDecode(userJson));
      notifyListeners();
    }
  }

  Future<void> _saveUser() async {
    final userJson = jsonEncode(_user.toJson());
    await _prefs?.setString(_userKey, userJson);
  }

  Future<void> addXp(int amount) async {
    int newXp = _user.currentXp + amount;
    int newTotalXp = _user.totalXpEarned + amount;
    int newLevel = _user.level;
    int xpToNext = _user.xpToNextLevel;

    while (newXp >= xpToNext) {
      newXp -= xpToNext;
      newLevel++;
      xpToNext = _calculateXpForLevel(newLevel);
    }

    _user = _user.copyWith(
      currentXp: newXp,
      totalXpEarned: newTotalXp,
      level: newLevel,
      xpToNextLevel: xpToNext,
    );
    
    await _saveUser();
    notifyListeners();
  }

  int _calculateXpForLevel(int level) {
    return 100 + (level - 1) * 25;
  }

  Future<void> damage(int amount) async {
    final newHealth = (_user.health - amount).clamp(0, _user.maxHealth);
    _user = _user.copyWith(health: newHealth);
    await _saveUser();
    notifyListeners();
  }

  Future<void> heal(int amount) async {
    final newHealth = (_user.health + amount).clamp(0, _user.maxHealth);
    _user = _user.copyWith(health: newHealth);
    await _saveUser();
    notifyListeners();
  }

  Future<void> useMana(int amount) async {
    final newMana = (_user.mana - amount).clamp(0, _user.maxMana);
    _user = _user.copyWith(mana: newMana);
    await _saveUser();
    notifyListeners();
  }

  Future<void> restoreMana() async {
    _user = _user.copyWith(mana: _user.maxMana);
    await _saveUser();
    notifyListeners();
  }

  Future<void> incrementQuestsCompleted() async {
    _user = _user.copyWith(
      totalQuestsCompleted: _user.totalQuestsCompleted + 1,
    );
    await _saveUser();
    notifyListeners();
  }

  Future<void> updateLongestStreak(int streak) async {
    if (streak > _user.longestStreak) {
      _user = _user.copyWith(longestStreak: streak);
      await _saveUser();
      notifyListeners();
    }
  }

  Future<void> addAchievement(String achievement) async {
    if (!_user.achievements.contains(achievement)) {
      _user = _user.copyWith(
        achievements: [..._user.achievements, achievement],
      );
      await _saveUser();
      notifyListeners();
    }
  }

  Future<void> updateDisplayName(String name) async {
    _user = _user.copyWith(displayName: name);
    await _saveUser();
    notifyListeners();
  }

  Future<void> resetUser() async {
    _user = UserProfile();
    await _saveUser();
    notifyListeners();
  }
}
