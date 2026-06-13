import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../models/achievements.dart';
import '../models/progression.dart';
import '../models/inventory.dart';
import '../models/pets.dart';
import '../models/boss.dart';
import '../models/rewards.dart';
import '../services/achievement_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/inventory_service.dart';
import '../services/pet_service.dart';
import '../utils/boss_damage_calculator.dart';
import '../utils/input_validation.dart';
import '../constants/storage_keys.dart';

class UserProvider extends ChangeNotifier {
  UserProfile _user = UserProfile();
  final AchievementService _achievements = const AchievementService();
  final InventoryService _inventory = const InventoryService();
  final PetService _pets = const PetService();
  SharedPreferences? _prefs;
  static const String _userKey = StorageKeys.userProfile;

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
    // Update the updatedAt timestamp on every save
    _user = _user.copyWith(updatedAt: DateTime.now());
    final userJson = jsonEncode(_user.toJson());
    await _prefs?.setString(_userKey, userJson);
    // Also sync to cloud
    await CloudSyncService.saveUserProfile(_user);
  }

  /// Load user profile from cloud and persist to local storage.
  /// Uses timestamp-based conflict resolution: the newer profile wins.
  Future<void> loadFromCloud() async {
    final cloudUser = await CloudSyncService.loadUserProfile();
    if (cloudUser != null) {
      // Compare updatedAt timestamps for conflict resolution
      if (cloudUser.updatedAt.isAfter(_user.updatedAt)) {
        _user = cloudUser;
        await _saveUser();
        notifyListeners();
      }
    }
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

    final previousLongestStreak = _user.longestStreak;
    _user = _user.copyWith(
      currentXp: newXp,
      totalXpEarned: newTotalXp,
      level: newLevel,
      xpToNextLevel: xpToNext,
    );

    // Check for new achievements
    final newAchievements = AchievementDefinitions.checkNewAchievements(
      user: _user,
      habits: [],
      previousLongestStreak: previousLongestStreak,
    );

    // Award new achievements
    if (newAchievements.isNotEmpty) {
      final updatedAchievements = [..._user.achievements];
      for (final achievementId in newAchievements) {
        if (!updatedAchievements.contains(achievementId)) {
          updatedAchievements.add(achievementId);
        }
      }
      _user = _user.copyWith(achievements: updatedAchievements);
    }

    await _saveUser();
    notifyListeners();

    return newAchievements;
  }

  int _calculateXpForLevel(int level) {
    return XpProgression.xpForLevel(level);
  }

  Future<DeathResult?> damage(int amount) async {
    final newHealth = (_user.health - amount).clamp(0, _user.maxHealth);
    _user = _user.copyWith(health: newHealth);

    DeathResult? deathResult;
    if (newHealth == 0) {
      deathResult = await handleDeath();
    }

    await _saveUser();
    notifyListeners();
    return deathResult;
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

  /// Handle death when health reaches 0
  /// Catastrophic penalty: 25% XP, streak reset, 50% gold, -2 levels, boss progress wiped
  Future<DeathResult> handleDeath() async {
    final xpLost = (_user.totalXpEarned * 0.25).round();
    final goldLost = (_user.gold * 0.5).round();
    final oldLevel = _user.level;
    final oldStreak = _user.longestStreak;
    final oldBossId = _user.bossProgress.activeBossId;

    // Strip 25% XP and 50% gold
    _user = _user.copyWith(
      health: _user.maxHealth,
      currentXp: (_user.currentXp - xpLost).clamp(0, _user.totalXpEarned),
      totalXpEarned: (_user.totalXpEarned - xpLost).clamp(0, _user.totalXpEarned),
      gold: (_user.gold - goldLost).clamp(0, _user.gold),
    );

    // Force demotion of at least 2 levels
    int newLevel = (_user.level - 2).clamp(1, _user.level);
    if (_user.totalXpEarned < XpProgression.xpForLevel(newLevel - 1)) {
      // Find actual level based on remaining XP
      newLevel = 1;
      int cumulativeXp = 0;
      while (cumulativeXp + XpProgression.xpForLevel(newLevel) <= _user.totalXpEarned) {
        cumulativeXp += XpProgression.xpForLevel(newLevel);
        newLevel++;
      }
    }
    final newCurrentXp = _user.totalXpEarned - XpProgression.xpForLevel(newLevel - 1);
    _user = _user.copyWith(
      level: newLevel,
      currentXp: newCurrentXp.clamp(0, XpProgression.xpForLevel(newLevel) - 1),
      xpToNextLevel: XpProgression.xpForLevel(newLevel),
      longestStreak: 0, // Streak completely reset
    );

    // Wipe boss progress
    final wipedBossProgress = _user.bossProgress.copyWith(
      activeBossId: null,
      bossCurrentHealth: 0,
      lastDamagedAt: null,
    );
    _user = _user.copyWith(bossProgress: wipedBossProgress);

    await _saveUser();
    notifyListeners();

    return DeathResult(
      xpLost: xpLost,
      goldLost: goldLost,
      newLevel: _user.level,
      leveledDown: _user.level < oldLevel,
      streakLost: oldStreak,
      bossWiped: oldBossId != null,
    );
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
    final ids = _achievements.checkTimeBased(_user);
    return _awardAchievements(ids);
  }

  /// Check and award season achievements based on current completion count.
  Future<List<String>> checkSeasonAchievements(int seasonCompletions, String seasonId) async {
    final ids = _achievements.checkSeason(_user, seasonCompletions, seasonId);
    return _awardAchievements(ids);
  }

  Future<List<String>> checkPerfectDayAchievements(
      List<Habit> allHabits, int completedToday) async {
    final result = _achievements.checkPerfectDay(_user, allHabits, completedToday);
    if (result.newPerfectDayCount != (_user.stats['perfectDays'] ?? 0)) {
      _user = _user.copyWith(
        stats: {..._user.stats, 'perfectDays': result.newPerfectDayCount},
      );
      await _saveUser();
    }
    return _awardAchievements(result.newAchievements);
  }

  /// Internal: write the given achievement IDs to the user, award their XP,
  /// save, and notify. Returns the list that was actually awarded.
  Future<List<String>> _awardAchievements(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final awarded = <String>[];
    for (final id in ids) {
      if (_user.achievements.contains(id)) continue;
      _user = _user.copyWith(
        achievements: [..._user.achievements, id],
      );
      final ach = _achievements.lookup(id);
      if (ach != null) {
        await addXp(ach.xpReward);
      }
      awarded.add(id);
    }
    await _saveUser();
    notifyListeners();
    return awarded;
  }

  Future<void> updateDisplayName(String name) async {
    final cleaned = InputValidation.sanitizeDisplayName(name);
    if (cleaned.isEmpty) return;
    _user = _user.copyWith(displayName: cleaned);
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

  /// Buy an item from the shop
  Future<bool> buyItem(Item item) async {
    final result = _inventory.buy(_user, item);
    if (!result.success || result.profile == null) return false;
    _user = result.profile!;
    await _saveUser();
    notifyListeners();
    return true;
  }

  /// Use a consumable item (removes from inventory)
  Future<String?> useItem(String itemId) async {
    final result = _inventory.use(_user, itemId);
    if (result.error != null) return result.error;
    if (result.profile == null) return 'Unknown error';
    _user = result.profile!;

    switch (itemId) {
      case 'potion_health':
        await heal(25);
        break;
      case 'potion_mana':
        await restoreMana();
        break;
      case 'potion_xp':
        await addXp(25);
        break;
      // pet_food is handled by pet feeding system
    }

    await _saveUser();
    notifyListeners();
    return null; // success
  }

  /// Toggle equip/unequip an owned item
  Future<void> toggleEquipItem(String itemId) async {
    final updated = _inventory.toggleEquip(_user, itemId);
    if (updated == null) return;
    _user = updated;
    await _saveUser();
    await recalculateMaxHealth();
  }

  /// Get max health based on base + equipment constitution bonus
  int get maxHealthFromEquipment => _inventory.maxHealthFromEquipment(_user);

  /// Recalculate and update maxHealth based on equipment constitution
  Future<void> recalculateMaxHealth() async {
    final updated = _inventory.recalculateMaxHealth(_user);
    if (updated == null) return;
    _user = updated;
    await _saveUser();
    notifyListeners();
  }

  /// Get total stats from equipped items
  ItemStats get totalEquipmentStats => _user.inventory.totalEquipmentStats;

  /// Buy a pet egg
  Future<bool> buyPetEgg(PetEgg egg) async {
    final updated = _pets.buyEgg(_user, egg);
    if (updated == null) return false;
    _user = updated;
    await _saveUser();
    notifyListeners();
    return true;
  }

  /// Feed a pet (costs gold based on rarity). Returns true if fed successfully.
  Future<bool> feedPet(String petId) async {
    final updated = _pets.feed(_user, petId);
    if (updated == null) return false;
    _user = updated;
    await _saveUser();
    notifyListeners();
    return true;
  }

  /// Play with a pet (increases happiness)
  Future<void> playWithPet(String petId) async {
    final updated = _pets.play(_user, petId);
    if (updated == null) return;
    _user = updated;
    await _saveUser();
    notifyListeners();
  }

  /// Hatch an incubating pet
  Future<void> hatchPet(String petId) async {
    final updated = _pets.hatch(_user, petId);
    if (updated == null) return;
    _user = updated;
    await _saveUser();
    notifyListeners();
  }

  /// Get the active pet (first hatched, non-hunger-critical pet)
  Pet? get activePet {
    final hatchedPets = _user.pets.pets.where((p) => p.isHatched && p.hunger > 20);
    return hatchedPets.isNotEmpty ? hatchedPets.first : null;
  }

  /// Get XP bonus multiplier from active pet (based on happiness)
  /// Happy pet (80+) = +10%, Content (50+) = +5%, Neutral (20+) = +2%, Sad = 0%
  double getPetXpBonusMultiplier() {
    final pet = activePet;
    if (pet == null) return 1.0;
    if (pet.happiness >= 80) return 1.10; // +10%
    if (pet.happiness >= 50) return 1.05; // +5%
    if (pet.happiness >= 20) return 1.02; // +2%
    return 1.0;
  }

  /// Get bonus XP from pet (the actual bonus amount, not multiplier)
  int getPetXpBonus(int baseXp) {
    final pet = activePet;
    if (pet == null) return 0;
    final bonus = (baseXp * getPetXpBonusMultiplier()).round() - baseXp;
    return bonus;
  }

  /// Deal damage to active boss when a habit is completed
  /// Returns damage dealt, or 0 if no active boss
  Future<int> damageActiveBoss() async {
    final activeBossId = _user.bossProgress.activeBossId;
    if (activeBossId == null) return 0;

    final boss = BossQuestLibrary.getBossById(activeBossId);
    if (boss == null) return 0;

    final damage = BossDamageCalculator.damage(
      userLevel: _user.level,
      equipmentStrength: totalEquipmentStats.strength,
    );

    final newHealth = (_user.bossProgress.bossCurrentHealth - damage).clamp(0, boss.maxHealth);
    final bossDefeated = newHealth <= 0;

    final updatedProgress = _user.bossProgress.copyWith(
      bossCurrentHealth: newHealth,
      lastDamagedAt: DateTime.now(),
      defeatedBossIds: bossDefeated
          ? [..._user.bossProgress.defeatedBossIds, activeBossId]
          : _user.bossProgress.defeatedBossIds,
      activeBossId: bossDefeated ? null : activeBossId,
    );

    _user = _user.copyWith(bossProgress: updatedProgress);

    // Award boss defeat rewards if defeated
    if (bossDefeated) {
      _user = _user.copyWith(
        gold: _user.gold + boss.goldReward,
      );
      await addXp(boss.xpReward);
    }

    await _saveUser();
    notifyListeners();
    return bossDefeated ? -damage : damage; // negative if defeated
  }

  /// Apply boss counter-damage (damagePerTick) to player when they return to the app.
  /// Boss damage is applied at most once per day (checked via lastBossDamageTickDate).
  /// Returns BossDamageResult with health lost, boss name, and death result if any.
  Future<BossDamageResult?> applyBossDamagePerTick() async {
    final activeBossId = _user.bossProgress.activeBossId;
    if (activeBossId == null) return null;

    final boss = BossQuestLibrary.getBossById(activeBossId);
    if (boss == null) return null;

    // Cooldown: only apply boss tick damage once per day
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (_user.bossProgress.lastBossDamageTickDate != null) {
      final lastTick = DateTime(
        _user.bossProgress.lastBossDamageTickDate!.year,
        _user.bossProgress.lastBossDamageTickDate!.month,
        _user.bossProgress.lastBossDamageTickDate!.day,
      );
      if (lastTick.isAtSameMomentAs(today)) return null;
    }

    final healthLost = boss.damagePerTick;
    if (healthLost <= 0) return null;

    // Record the tick date BEFORE damage() since damage updates _user internally
    _user = _user.copyWith(
      bossProgress: _user.bossProgress.copyWith(
        lastBossDamageTickDate: now,
      ),
    );

    final deathResult = await damage(healthLost);
    return BossDamageResult(
      healthLost: healthLost,
      bossName: boss.name,
      deathResult: deathResult,
    );
  }

  /// Record the date when missed-habit damage was last applied (once-per-day cooldown).
  Future<void> setLastMissedHabitDamageDate(DateTime date) async {
    _user = _user.copyWith(lastMissedHabitDamageDate: date);
    await _saveUser();
    notifyListeners();
  }

  /// Get current active boss
  BossQuest? get activeBoss {
    final id = _user.bossProgress.activeBossId;
    if (id == null) return null;
    return BossQuestLibrary.getBossById(id);
  }

  /// Add gold to user
  Future<void> addGold(int amount) async {
    _user = _user.copyWith(gold: _user.gold + amount);
    await _saveUser();
    notifyListeners();
  }

  /// Claim daily reward
  Future<bool> claimDailyReward() async {
    final progress = _user.dailyRewardProgress;
    if (!progress.canClaimToday) return false;

    // Check if streak is broken (missed a day) - reset to day 1
    final effectiveStreak = progress.isStreakBroken ? 0 : progress.currentStreak;
    final reward = DailyRewardSystem.getRewardForDay(effectiveStreak + 1);
    if (reward == null) return false;

    _user = _user.copyWith(
      gold: _user.gold + reward.goldAmount,
      dailyRewardProgress: progress.copyWith(
        currentStreak: effectiveStreak + 1,
        lastClaimedDate: DateTime.now(),
        totalLifetimeClaims: progress.totalLifetimeClaims + 1,
      ),
    );

    await addXp(reward.xpAmount);
    await _saveUser();
    notifyListeners();
    return true;
  }

  /// Update boss quest progress (merges with existing progress)
  Future<void> updateBossProgress(UserBossProgress newProgress) async {
    _user = _user.copyWith(
      bossProgress: _user.bossProgress.copyWith(
        activeBossId: newProgress.activeBossId,
        bossCurrentHealth: newProgress.bossCurrentHealth,
        lastDamagedAt: newProgress.lastDamagedAt,
        defeatedBossIds: newProgress.defeatedBossIds.isNotEmpty
            ? newProgress.defeatedBossIds
            : _user.bossProgress.defeatedBossIds,
      ),
    );
    await _saveUser();
    notifyListeners();
  }
}
