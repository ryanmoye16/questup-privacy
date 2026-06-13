import '../../models/models.dart';
import '../../models/boss.dart';
import '../../utils/boss_damage_calculator.dart';

/// Pure logic for boss fight progress, damage application, and the
/// once-per-day counter-attack tick.
///
/// Stateless: every method takes a `UserProfile` and returns a new one
/// (or a result tuple). The orchestrating `UserProvider` is responsible
/// for persistence and `notifyListeners()`.
class BossService {
  const BossService();

  /// Deal damage to the active boss on habit completion. Returns the
  /// updated profile plus a metadata tuple:
  /// - `damageDealt` is the raw damage applied; if the boss was defeated
  ///   it is returned as a negative value (legacy convention used by the
  ///   home screen to detect "victory" events).
  BossHitOutcome applyDamage({
    required UserProfile user,
    required int equipmentStrength,
  }) {
    final activeBossId = user.bossProgress.activeBossId;
    if (activeBossId == null) {
      return BossHitOutcome.noActiveBoss();
    }
    final boss = BossQuestLibrary.getBossById(activeBossId);
    if (boss == null) {
      return BossHitOutcome.noActiveBoss();
    }

    final damage = BossDamageCalculator.damage(
      userLevel: user.level,
      equipmentStrength: equipmentStrength,
    );

    final newHealth = (user.bossProgress.bossCurrentHealth - damage)
        .clamp(0, boss.maxHealth);
    final bossDefeated = newHealth <= 0;

    final updatedProgress = user.bossProgress.copyWith(
      bossCurrentHealth: newHealth,
      lastDamagedAt: DateTime.now(),
      defeatedBossIds: bossDefeated
          ? [...user.bossProgress.defeatedBossIds, activeBossId]
          : user.bossProgress.defeatedBossIds,
      activeBossId: bossDefeated ? null : activeBossId,
    );

    var updated = user.copyWith(bossProgress: updatedProgress);
    if (bossDefeated) {
      updated = updated.copyWith(gold: updated.gold + boss.goldReward);
    }

    return BossHitOutcome(
      profile: updated,
      damageDealt: bossDefeated ? -damage : damage,
      bossDefeated: bossDefeated,
      defeatedBossId: bossDefeated ? activeBossId : null,
    );
  }

  /// Merge an external `UserBossProgress` into the current profile. Used
  /// by the manual "Attack!" flow on the boss quest screen so a manual
  /// attack can defeat a boss even when no habit completion is involved.
  UserProfile mergeBossProgress({
    required UserProfile user,
    required UserBossProgress newProgress,
  }) {
    return user.copyWith(
      bossProgress: user.bossProgress.copyWith(
        activeBossId: newProgress.activeBossId,
        bossCurrentHealth: newProgress.bossCurrentHealth,
        lastDamagedAt: newProgress.lastDamagedAt,
        defeatedBossIds: newProgress.defeatedBossIds.isNotEmpty
            ? newProgress.defeatedBossIds
            : user.bossProgress.defeatedBossIds,
      ),
    );
  }

  /// Apply the boss's daily counter-attack tick. Returns null if there is
  /// no active boss, the tick is on cooldown, or `damagePerTick` is 0.
  /// Otherwise returns the new profile and the damage dealt.
  ///
  /// `today` is injected to make the once-per-day cooldown testable.
  BossTickOutcome? applyCounterAttackTick({
    required UserProfile user,
    required DateTime today,
  }) {
    final activeBossId = user.bossProgress.activeBossId;
    if (activeBossId == null) return null;

    final boss = BossQuestLibrary.getBossById(activeBossId);
    if (boss == null) return null;
    if (boss.damagePerTick <= 0) return null;

    final lastTick = user.bossProgress.lastBossDamageTickDate;
    if (lastTick != null) {
      final lastTickDay =
          DateTime(lastTick.year, lastTick.month, lastTick.day);
      final todayDay = DateTime(today.year, today.month, today.day);
      if (lastTickDay.isAtSameMomentAs(todayDay)) return null;
    }

    final updated = user.copyWith(
      bossProgress: user.bossProgress.copyWith(
        lastBossDamageTickDate: today,
      ),
    );
    return BossTickOutcome(
      profile: updated,
      healthLost: boss.damagePerTick,
      bossName: boss.name,
    );
  }

  /// Start a new fight. Sets the active boss and resets its HP.
  UserProfile startFight({required UserProfile user, required BossQuest boss}) {
    final newProgress = UserBossProgress(
      activeBossId: boss.id,
      bossCurrentHealth: boss.maxHealth,
      lastDamagedAt: DateTime.now(),
      defeatedBossIds: user.bossProgress.defeatedBossIds,
    );
    return user.copyWith(bossProgress: newProgress);
  }

  /// Active boss (resolved), or null if none.
  BossQuest? activeBossOf(UserProfile user) {
    final id = user.bossProgress.activeBossId;
    if (id == null) return null;
    return BossQuestLibrary.getBossById(id);
  }
}

class BossHitOutcome {
  final UserProfile? profile;
  final int damageDealt;
  final bool bossDefeated;
  final String? defeatedBossId;

  const BossHitOutcome({
    this.profile,
    required this.damageDealt,
    required this.bossDefeated,
    required this.defeatedBossId,
  });

  factory BossHitOutcome.noActiveBoss() => const BossHitOutcome(
        damageDealt: 0,
        bossDefeated: false,
        defeatedBossId: null,
      );

  bool get hasActiveBoss => damageDealt != 0 || bossDefeated;
}

class BossTickOutcome {
  final UserProfile profile;
  final int healthLost;
  final String bossName;
  const BossTickOutcome({
    required this.profile,
    required this.healthLost,
    required this.bossName,
  });
}
