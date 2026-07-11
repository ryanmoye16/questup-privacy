import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../models/achievements.dart';
import '../models/inventory.dart';
import '../models/pets.dart';
import '../models/boss.dart';
import '../models/rewards.dart';
import '../services/achievement_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/inventory_service.dart';
import '../services/pet_service.dart';
import '../services/profile/xp_service.dart';
import '../services/profile/health_service.dart';
import '../services/profile/boss_service.dart' show BossService, BossHitOutcome;
import '../services/profile/streak_service.dart';
import '../services/profile/pet_bonus_service.dart';
import '../services/profile/daily_reward_service.dart';
import '../utils/input_validation.dart';
import '../constants/storage_keys.dart';
import '../constants/game_balance.dart';

class UserProvider extends ChangeNotifier {
  UserProfile _user = UserProfile();
  final AchievementService _achievements = const AchievementService();
  final InventoryService _inventory = const InventoryService();
  final PetService _pets = const PetService();
  final XpService _xp = const XpService();
  final HealthService _health = HealthService();
  final BossService _boss = const BossService();
  final StreakService _streak = const StreakService();
  final PetBonusService _petBonus = const PetBonusService();
  final DailyRewardService _dailyReward = const DailyRewardService();
  SharedPreferences? _prefs;
  Completer<void>? _loadCompleter;
  static const String _userKey = StorageKeys.userProfile;

  UserProfile get user => _user;

  UserProvider() {
    _loadUser();
  }

  /// Waits for the user profile to finish loading.
  Future<void> waitForLoad() async {
    if (_loadCompleter != null) return _loadCompleter!.future;
    _loadCompleter = Completer<void>();
    if (_prefs != null) {
      _loadCompleter!.complete();
    }
    return _loadCompleter!.future;
  }

  Future<void> _loadUser() async {
    _prefs = await SharedPreferences.getInstance();
    final userJson = _prefs?.getString(_userKey);
    if (userJson != null) {
      final loaded = UserProfile.fromJson(jsonDecode(userJson));
      // Normalize the loaded `updatedAt` to UTC. Pre-Phase-7 writes
      // stored local time; this line is a one-time migration for
      // users upgrading from an older version.
      _user = loaded.copyWith(updatedAt: loaded.updatedAt.toUtc());
      notifyListeners();
    }
    _loadCompleter?.complete();
    _loadCompleter = null;
  }

  Future<void> _saveUser() async {
    // Use UTC for `updatedAt` so local time and Firestore server
    // timestamps (also UTC) can be compared correctly in
    // `loadFromCloud`. A skewed device clock previously caused silent
    // data loss: local writes had local-time `updatedAt` while cloud
    // had UTC, and `isAfter` would always favour the cloud copy.
    _user = _user.copyWith(updatedAt: DateTime.now().toUtc());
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
    final previousLongestStreak = _user.longestStreak;
    final result = _xp.addXp(
      user: _user,
      amount: amount,
      previousLongestStreak: previousLongestStreak,
    );
    _user = result.profile;
    await _saveUser();
    notifyListeners();
    return result.newAchievements;
  }

  Future<DeathResult?> damage(int amount) async {
    final result = _health.applyDamage(user: _user, amount: amount);
    _user = result.profile;
    await _saveUser();
    notifyListeners();
    return result.deathResult;
  }

  Future<void> heal(int amount) async {
    _user = _health.heal(user: _user, amount: amount);
    await _saveUser();
    notifyListeners();
  }

  Future<void> useMana(int amount) async {
    _user = _health.useMana(user: _user, amount: amount);
    await _saveUser();
    notifyListeners();
  }

  Future<void> restoreMana() async {
    _user = _health.restoreMana(_user);
    await _saveUser();
    notifyListeners();
  }

  Future<void> fullRestore() async {
    _user = _health.fullRestore(_user);
    await _saveUser();
    notifyListeners();
  }

  /// Handle death when health reaches 0.
  /// Catastrophic penalty: 25% XP, streak reset, 50% gold, -2 levels, boss progress wiped.
  Future<DeathResult> handleDeath() async {
    final result = _health.applyDeathPenalty(_user);
    _user = result.profile;
    await _saveUser();
    notifyListeners();
    return result.deathResult;
  }

  Future<void> incrementQuestsCompleted() async {
    _user = _user.copyWith(
      totalQuestsCompleted: _user.totalQuestsCompleted + 1,
    );
    await _saveUser();
    notifyListeners();
  }

  Future<void> updateLongestStreak(int streak) async {
    final result = _streak.updateLongestStreak(user: _user, streak: streak);
    if (!result.changed) return;
    _user = result.profile;
    await _saveUser();
    notifyListeners();
  }

  /// Check if a new streak tier was reached and award it.
  /// Returns the newly earned tier id, or null.
  Future<String?> awardStreakTierIfEligible(int newStreak) async {
    final award =
        _streak.awardStreakTierIfEligible(user: _user, newStreak: newStreak);
    if (award.awardedTierName == null) return null;
    _user = award.profile;
    await _saveUser();
    notifyListeners();
    return award.awardedTierName;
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
        await heal(GameBalance.healthPotionRestore);
        break;
      case 'potion_mana':
        await restoreMana();
        break;
      case 'potion_xp':
        await addXp(GameBalance.xpPotionBonus);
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
    notifyListeners();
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
  Pet? get activePet => _petBonus.activePetOf(_user);

  /// Get XP bonus multiplier from active pet (based on happiness)
  /// Happy pet (80+) = +10%, Content (50+) = +5%, Neutral (20+) = +2%, Sad = 0%
  double getPetXpBonusMultiplier() => _petBonus.multiplier(_user);

  /// Get bonus XP from pet (the actual bonus amount, not multiplier)
  int getPetXpBonus(int baseXp) =>
      _petBonus.bonusFor(user: _user, baseXp: baseXp);

  /// Deal damage to active boss when a habit is completed.
  /// Returns the `BossHitOutcome` containing the damage dealt and whether
  /// the boss was defeated. Callers should use `outcome.bossDefeated` to
  /// detect victory events — do not inspect the sign of `damageDealt`.
  Future<BossHitOutcome> damageActiveBoss() async {
    final outcome = _boss.applyDamage(
      user: _user,
      equipmentStrength: totalEquipmentStats.strength,
    );
    if (!outcome.hasActiveBoss) {
      return BossHitOutcome.noActiveBoss();
    }
    _user = outcome.profile!;
    if (outcome.bossDefeated) {
      final boss =
          BossQuestLibrary.getBossById(outcome.defeatedBossId!);
      if (boss != null) {
        await addXp(boss.xpReward);
      }
    }
    await _saveUser();
    notifyListeners();
    return outcome;
  }

  /// Apply boss counter-damage (damagePerTick) to player when they return to the app.
  /// Boss damage is applied at most once per day (checked via lastBossDamageTickDate).
  /// Returns BossDamageResult with health lost, boss name, and death result if any.
  Future<BossDamageResult?> applyBossDamagePerTick() async {
    final now = DateTime.now();
    final tick = _boss.applyCounterAttackTick(user: _user, today: now);
    if (tick == null) return null;
    _user = tick.profile;
    final deathResult = await damage(tick.healthLost);
    return BossDamageResult(
      healthLost: tick.healthLost,
      bossName: tick.bossName,
      deathResult: deathResult,
    );
  }

  /// Record the date when missed-habit damage was last applied (once-per-day cooldown).
  Future<void> setLastMissedHabitDamageDate(DateTime date) async {
    _user = _streak.recordMissedHabitDamageDate(user: _user, date: date);
    await _saveUser();
    notifyListeners();
  }

  /// Get current active boss
  BossQuest? get activeBoss => _boss.activeBossOf(_user);

  /// Add gold to user
  Future<void> addGold(int amount) async {
    _user = _user.copyWith(gold: _user.gold + amount);
    await _saveUser();
    notifyListeners();
  }

  /// Claim daily reward
  Future<bool> claimDailyReward() async {
    final claim = _dailyReward.claimToday(user: _user);
    if (!claim.claimed) return false;
    _user = claim.profile;
    await addXp(claim.reward!.xpAmount);
    await _saveUser();
    notifyListeners();
    return true;
  }

  /// Update boss quest progress (merges with existing progress)
  Future<void> updateBossProgress(UserBossProgress newProgress) async {
    _user = _boss.mergeBossProgress(user: _user, newProgress: newProgress);
    await _saveUser();
    notifyListeners();
  }
}
