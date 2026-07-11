import '../constants/game_balance.dart';
import '../models/achievements.dart';
import '../models/models.dart';
import '../models/season.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';

/// Result of completing a habit. The UI layer renders this result
/// (snackbars, celebrations, sound) — the use case only handles state
/// transitions across providers.
class HabitCompletionResult {
  final int baseXp;
  final int petBonus;
  final int totalXp;
  final int goldReward;
  final int bossDamageDealt;
  final bool bossDefeated;
  final bool leveledUp;
  final int newLevel;
  final int previousLevel;
  final int newLongestStreak;
  final int previousLongestStreak;
  final bool newStreakMilestone;
  final StreakTier? newStreakTier;
  final List<Achievement> newSeasonAchievements;
  final List<Achievement> newPerfectDayAchievements;

  const HabitCompletionResult({
    required this.baseXp,
    required this.petBonus,
    required this.totalXp,
    required this.goldReward,
    required this.bossDamageDealt,
    required this.bossDefeated,
    required this.leveledUp,
    required this.newLevel,
    required this.previousLevel,
    required this.newLongestStreak,
    required this.previousLongestStreak,
    required this.newStreakMilestone,
    required this.newStreakTier,
    required this.newSeasonAchievements,
    required this.newPerfectDayAchievements,
  });

  bool get earnedXp => totalXp > 0;
  bool get hasBossUpdate => bossDamageDealt != 0 || bossDefeated;
}

/// Encapsulates the side effects of completing a habit: XP, gold, boss damage,
/// streak updates, achievement checks, season checks, perfect-day checks.
///
/// Callers (e.g. `HomeScreen`) call `complete()` and then render the returned
/// `HabitCompletionResult` via snackbars / celebration dialogs.
class HabitCompletionUseCase {
  final HabitProvider habitProvider;
  final UserProvider userProvider;

  const HabitCompletionUseCase({
    required this.habitProvider,
    required this.userProvider,
  });

  Future<HabitCompletionResult> complete(Habit habit) async {
    final previousLongest = habitProvider.getLongestStreak();
    final previousLevel = userProvider.user.level;

    final baseXp = await habitProvider.completeHabit(habit.id);
    final petBonus = userProvider.getPetXpBonus(baseXp);
    final totalXp = baseXp + petBonus;

    final goldReward = switch (habit.priority) {
      HabitPriority.high => 3,
      HabitPriority.medium => 2,
      HabitPriority.low => 1,
    };
    await userProvider.addGold(goldReward);

    final bossOutcome = await userProvider.damageActiveBoss();
    final bossDefeated = bossOutcome.bossDefeated;
    final bossDamageDealt = bossOutcome.damageDealt;

    await userProvider.checkAndAwardTimeAchievements();
    await userProvider.addXp(totalXp);
    final newLevel = userProvider.user.level;

    final newLongest = habitProvider.getLongestStreak();
    if (newLongest > previousLongest) {
      await userProvider.updateLongestStreak(newLongest);
    }

    final newStreakTierName = newLongest > previousLongest
        ? await userProvider.awardStreakTierIfEligible(newLongest)
        : null;
    final newStreakTier = newStreakTierName == null
        ? null
        : StreakTier.values.firstWhere(
            (t) => t.name == newStreakTierName,
            orElse: () => StreakTier.keeper,
          );

    await userProvider.incrementQuestsCompleted();

    final season = SeasonDefinitions.currentSeason();
    final seasonCompletions = habitProvider.getSeasonCompletionCount(
      season.startDate,
      season.endDate,
    );
    final newSeasonAchIds = await userProvider.checkSeasonAchievements(
      seasonCompletions,
      season.id,
    );
    final newSeasonAchievements = newSeasonAchIds
        .map(AchievementDefinitions.getById)
        .whereType<Achievement>()
        .toList();

    final allHabits = habitProvider.habits
        .where((h) => !h.isArchived && h.shouldShowToday())
        .toList();
    final completedToday =
        allHabits.where((h) => habitProvider.isCompletedToday(h.id)).length;
    final newPerfectAchIds = await userProvider.checkPerfectDayAchievements(
      habitProvider.habits,
      completedToday,
    );
    final newPerfectDayAchievements = newPerfectAchIds
        .map(AchievementDefinitions.getById)
        .whereType<Achievement>()
        .toList();

    final newStreakMilestone =
        newLongest > previousLongest && GameBalance.streakMilestoneDays.contains(newLongest);

    return HabitCompletionResult(
      baseXp: baseXp,
      petBonus: petBonus,
      totalXp: totalXp,
      goldReward: goldReward,
      bossDamageDealt: bossDamageDealt,
      bossDefeated: bossDefeated,
      leveledUp: newLevel > previousLevel,
      newLevel: newLevel,
      previousLevel: previousLevel,
      newLongestStreak: newLongest,
      previousLongestStreak: previousLongest,
      newStreakMilestone: newStreakMilestone,
      newStreakTier: newStreakTier,
      newSeasonAchievements: newSeasonAchievements,
      newPerfectDayAchievements: newPerfectDayAchievements,
    );
  }
}
