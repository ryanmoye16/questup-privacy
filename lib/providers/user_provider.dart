import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../models/achievements.dart';
import '../services/cloud_sync_service.dart';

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

  /// Load user profile from cloud and persist to local storage.
  /// Call this right after sign-in/sign-up so the new account's data
  /// (especially displayName) overwrites any stale anonymous data.
  Future<void> loadFromCloud() async {
    final cloudUser = await CloudSyncService.loadUserProfile();
    if (cloudUser != null) {
      _user = cloudUser;
      await _saveUser();
      notifyListeners();
    }
  }

  /// Overwrite the current user profile with cloud data. Use after
  /// account creation so the real displayName replaces 'Adventurer'.
  Future<void> overwriteWithCloudProfile() async {
    final cloudUser = await CloudSyncService.loadUserProfile();
    if (cloudUser != null) {
      _user = cloudUser;
      notifyListeners();
    }
  }

  Future<void> _saveUser() async {
    final userJson = jsonEncode(_user.toJson());
    await _prefs?.setString(_userKey, userJson);
    // Also sync to cloud
    await CloudSyncService.saveUserProfile(_user);
  }

  Future<List<String>> addXp(int amount) async {
    int newXp = _user.currentXp + amount;
    int newTotalXp = _user.totalXpEarned + amount;
    int newLevel = _user.level;
    int xpToNext = _user.xpToNextLevel;

    while (newXp >= xpToNext) {
      newXp -= xpToNext;
      newLevel++;
      xpToNext = _calculateXpForLevel(newLevel);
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
    return AchievementDefinitions.checkNewAchievements(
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

  /// Check if a new streak tier was reached and award it.
  /// Returns the newly earned tier id, or null.
  Future<String?> awardStreakTierIfEligible(int newStreak) async {
    for (final tier in StreakTier.values.reversed) {
      if (newStreak >= tier.requiredDays &&
          !_user.streakTiers.contains(tier.name)) {
        _user = _user.copyWith(
          streakTiers: [..._user.streakTiers, tier.name],
        );
        await _saveUser();
        notifyListeners();
        return tier.name;
      }
    }
    return null;
  }

  Future<void> completeOnboarding() async {
    if (!_user.onboardingCompleted) {
      _user = _user.copyWith(onboardingCompleted: true);
      await _saveUser();
      notifyListeners();
    }
  }

  bool get hasCompletedOnboarding => _user.onboardingCompleted;

  List<String> get streakTiers => _user.streakTiers;
  List<String> get achievements => _user.achievements;
  UserTitle get title => _user.title;
  String get titleDisplay => _user.titleDisplay;
  String get titleEmoji => _user.titleEmoji;
  int get longestStreak => _user.longestStreak;

  Future<List<String>> addAchievement(String achievementId) async {
    if (!_user.achievements.contains(achievementId)) {
      final achievement = AchievementDefinitions.getAchievementById(achievementId);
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
    final allAchievements = AchievementDefinitions.all;
    
    for (final achievement in allAchievements) {
      if (!_user.achievements.contains(achievement.id)) {
        // Check if this achievement should be awarded
        bool shouldAward = false;
        
        // Check streak-based achievements
        if (achievement.type == AchievementType.streak) {
          final streak = _user.longestStreak;
          if (streak >= achievement.requirement) {
            shouldAward = true;
          }
        }
        
        // Check level-based achievements
        if (achievement.type == AchievementType.level) {
          if (_user.level >= achievement.requirement) {
            shouldAward = true;
          }
        }
        
        if (shouldAward) {
          _user = _user.copyWith(
            achievements: [..._user.achievements, achievement.id],
          );
          await addXp(achievement.xpReward);
          newAchievements.add(achievement.id);
        }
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
    return AchievementDefinitions.all
        .where((a) => _user.achievements.contains(a.id))
        .toList();
  }

  List<Achievement> getLockedAchievements() {
    return AchievementDefinitions.all
        .where((a) => !_user.achievements.contains(a.id))
        .toList();
  }
}
