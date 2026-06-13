import '../constants/game_balance.dart';
import '../models/rewards.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';

/// Result of a daily check for missed habits and the boss's counter-attack tick.
class MissedHabitsResult {
  final int damageApplied;
  final DeathResult? deathResult;
  final BossDamageResult? bossCounterAttack;

  const MissedHabitsResult({
    required this.damageApplied,
    this.deathResult,
    this.bossCounterAttack,
  });

  bool get didDamage => damageApplied > 0;
  bool get died => deathResult != null;
  bool get bossHitBack =>
      bossCounterAttack != null && bossCounterAttack!.healthLost > 0;
}

/// Encapsulates the once-per-day missed-habit damage calculation and the
/// boss's counter-attack tick. Both happen on app resume.
class MissedHabitsUseCase {
  final HabitProvider habitProvider;
  final UserProvider userProvider;

  const MissedHabitsUseCase({
    required this.habitProvider,
    required this.userProvider,
  });

  Future<MissedHabitsResult> run({DateTime? now}) async {
    now ??= DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int damageApplied = 0;
    DeathResult? deathResult;

    final missedCount = habitProvider.getMissedDailyHabitsCount();
    if (missedCount > 0) {
      final lastDamageDate = userProvider.user.lastMissedHabitDamageDate;
      final alreadyDamagedToday = lastDamageDate != null &&
          DateTime(lastDamageDate.year, lastDamageDate.month, lastDamageDate.day)
              .isAtSameMomentAs(today);

      if (!alreadyDamagedToday) {
        final raw = missedCount * GameBalance.missedHabitDamagePerHabit;
        damageApplied = raw.clamp(0, GameBalance.maxMissedHabitDamagePerDay).toInt();
        deathResult = await userProvider.damage(damageApplied);
        await userProvider.setLastMissedHabitDamageDate(now);
      }
    }

    final bossCounterAttack = await userProvider.applyBossDamagePerTick();

    return MissedHabitsResult(
      damageApplied: damageApplied,
      deathResult: deathResult,
      bossCounterAttack: bossCounterAttack,
    );
  }
}
