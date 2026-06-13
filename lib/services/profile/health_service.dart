import '../../models/models.dart';
import '../../models/rewards.dart';
import '../../constants/game_balance.dart';
import 'xp_service.dart';

/// Pure logic for health/mana/XP damage and the death penalty.
///
/// Stateless: every method takes a `UserProfile` and returns a new one
/// (or a result tuple). The orchestrating `UserProvider` is responsible
/// for persistence and `notifyListeners()`.
class HealthService {
  HealthService({XpService? xpService}) : _xp = xpService ?? const XpService();
  final XpService _xp;

  /// Apply damage. If health reaches 0, returns the death result; otherwise
  /// returns null. The caller should persist and notify.
  DamageResult applyDamage({
    required UserProfile user,
    required int amount,
  }) {
    if (amount <= 0) {
      return DamageResult(profile: user, deathResult: null);
    }
    final newHealth = (user.health - amount).clamp(0, user.maxHealth);
    var updated = user.copyWith(health: newHealth);
    DeathResult? death;
    if (newHealth == 0) {
      final dr = applyDeathPenalty(updated);
      updated = dr.profile;
      death = dr.deathResult;
    }
    return DamageResult(profile: updated, deathResult: death);
  }

  /// Heal the user, clamped to maxHealth.
  UserProfile heal({required UserProfile user, required int amount}) {
    final newHealth = (user.health + amount).clamp(0, user.maxHealth);
    return user.copyWith(health: newHealth);
  }

  /// Spend mana, clamped to 0.
  UserProfile useMana({required UserProfile user, required int amount}) {
    final newMana = (user.mana - amount).clamp(0, user.maxMana);
    return user.copyWith(mana: newMana);
  }

  /// Restore mana to full.
  UserProfile restoreMana(UserProfile user) {
    return user.copyWith(mana: user.maxMana);
  }

  /// Restore both health and mana to full.
  UserProfile fullRestore(UserProfile user) {
    return user.copyWith(health: user.maxHealth, mana: user.maxMana);
  }

  /// Apply the catastrophic death penalty:
  /// - Lose 25% of total XP
  /// - Lose 50% of gold
  /// - Demote at least `deathLevelDemotion` levels
  /// - Reset longest streak to 0
  /// - Wipe boss progress
  ///
  /// Returns the new profile plus a `DeathResult` describing the loss.
  DeathPenaltyResult applyDeathPenalty(UserProfile user) {
    final oldLevel = user.level;
    final oldStreak = user.longestStreak;
    final oldBossId = user.bossProgress.activeBossId;

    final xpLost = (user.totalXpEarned * GameBalance.deathXpLossPercent).round();
    final goldLost = (user.gold * GameBalance.deathGoldLossPercent).round();
    final newTotalXp =
        (user.totalXpEarned - xpLost).clamp(0, user.totalXpEarned);
    final newGold = (user.gold - goldLost).clamp(0, user.gold);

    var updated = user.copyWith(
      health: user.maxHealth,
      totalXpEarned: newTotalXp,
      gold: newGold,
    );

    // Force demotion of at least deathLevelDemotion levels, then recompute
    // exact level from the remaining total XP.
    final floorLevel =
        (user.level - GameBalance.deathLevelDemotion).clamp(1, user.level);
    final recompute = _xp.recomputeFromTotalXp(updated);
    updated = recompute.profile.copyWith(
      level: recompute.profile.level < floorLevel
          ? floorLevel
          : recompute.profile.level,
      longestStreak: 0, // Streak completely reset
    );

    // Wipe boss progress
    final wipedBossProgress = updated.bossProgress.copyWith(
      activeBossId: null,
      bossCurrentHealth: 0,
      lastDamagedAt: null,
    );
    updated = updated.copyWith(bossProgress: wipedBossProgress);

    return DeathPenaltyResult(
      profile: updated,
      deathResult: DeathResult(
        xpLost: xpLost,
        goldLost: goldLost,
        newLevel: updated.level,
        leveledDown: updated.level < oldLevel,
        streakLost: oldStreak,
        bossWiped: oldBossId != null,
      ),
    );
  }
}

class DamageResult {
  final UserProfile profile;
  final DeathResult? deathResult;
  const DamageResult({required this.profile, required this.deathResult});
}

class DeathPenaltyResult {
  final UserProfile profile;
  final DeathResult deathResult;
  const DeathPenaltyResult({required this.profile, required this.deathResult});
}
