import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/achievement_service.dart';

class UserProvider extends ChangeNotifier {
  UserProfile _user = UserProfile();
  SharedPreferences? _prefs;
  static const String _userKey = 'user_profile';

  UserProfile get user => _user;
  final AchievementService _achievementService = AchievementService();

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

  Future<List<String>> addXp(int amount) async {
    int newXp = _user.currentXp + amount;
    int newTotalXp = _user.totalXpEarned + amount;
    int newLevel = _user.level;
    int xpToNext = _user.xpToNextLevel;
    bool leveledUp = false;

    while (newXp >= xpToNext) {
      newXp -= xpToNext;
      newLevel++;
      xpToNext = _calculateXpForLevel(newLevel);
      leveledUp = true;
    }

    final previousLevel = _user.level;
    _user = _user.copyWith(
      currentXp: newXp,
      totalXpEarned: newTotalXp,
      level: newLevel,
      xpToNextLevel: xpToNext,
    );
    
    await _saveUser();
    notifyListeners();
    
    // Return any new achievements gained
    return _achievementService.checkNewAchievements(
      user: _user,
      habits: [],
      previousLongestStreak: previousLevel,
    );
  }

  int _calculateXpForLevel(int level) {
    return 100 + (level - 1) * 25;
  }

  Future<void> damage(int amount) async {
    final newHealth = (_user.health - amount).clamp(0, _user.maxHealth);
    final wasFullHealth = _user.health == _user.maxHealth;
    _user = _user.copyWith(health: newHealth);
    
    if (newHealth == 0 && !wasFullHealth) {
      // User "died" - could trigger game over state
      await _handleDeath();
    }
    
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

  Future<void> fullRestore() async {
    _user = _user.copyWith(
      health: _user.maxHealth,
      mana: _user.maxMana,
    );
    await _saveUser();
    notifyListeners();
  }

  Future<void> _handleDeath() async {
    // Death penalty: lose some XP and reset health
    final xpLost = (_user.totalXpEarned * 0.05).round(); // 5% XP loss
    _user = _user.copyWith(
      health: _user.maxHealth,
      currentXp: (_user.currentXp - xpLost).clamp(0, _user.totalXpEarned),
      totalXpEarned: (_user.totalXpEarned - xpLost).clamp(0, _user.totalXpEarned),
    );
    await _saveUser();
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

  Future<List<String>> addAchievement(String achievementId) async {
    if (!_user.achievements.contains(achievementId)) {
      final achievement = _achievementService.getAchievementById(achievementId);
      _user = _user.copyWith(
        achievements: [..._user.achievements, achievementId],
      );
      
      if (achievement != null) {
        await addXp(achievement.xpReward);
      }
      
      await _saveUser();
      notifyListeners();
      return [achievementId];
    }
    return [];
  }

  Future<List<String>> checkAndAwardTimeAchievements() async {
    final newAchievements = <String>[];
    final timeBased = _achievementService.checkTimeBasedAchievements();
    
    for (final id in timeBased) {
      if (!_user.achievements.contains(id)) {
        final achievement = _achievementService.getAchievementById(id);
        _user = _user.copyWith(
          achievements: [..._user.achievements, id],
        );
        if (achievement != null) {
          await addXp(achievement.xpReward);
        }
        newAchievements.add(id);
      }
    }
    
    if (newAchievements.isNotEmpty) {
      await _saveUser();
      notifyListeners();
    }
    
    return newAchievements;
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

  List<Achievement> getUnlockedAchievements() {
    return _achievementService.allAchievements
        .where((a) => _user.achievements.contains(a.id))
        .toList();
  }

  List<Achievement> getLockedAchievements() {
    return _achievementService.allAchievements
        .where((a) => !_user.achievements.contains(a.id))
        .toList();
  }
}
