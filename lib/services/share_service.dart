import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';

class ShareService {
  /// Share a single habit completion
  static Future<void> shareHabitCompletion(Habit habit) async {
    final message = 'Quest Completed!\n\n' +
        habit.name + '\n' +
        '+' + habit.xpReward.toString() + ' XP\n\n' +
        'QuestUp #habits #productivity';

    await Share.share(message);
  }

  /// Share daily progress summary
  static Future<void> shareDailyProgress({
    required HabitProvider habitProvider,
    required UserProvider userProvider,
  }) async {
    final habits = habitProvider.habits;
    final completedToday = habits.where((h) => h.isCompletedToday()).length;
    final totalHabits = habits.where((h) => !h.isArchived).length;
    final user = userProvider.user;
    final streak = habitProvider.getLongestStreak();

    final percentComplete = totalHabits > 0
        ? ((completedToday / totalHabits) * 100).toInt()
        : 0;

    final message = 'My QuestUp Daily Progress\n\n' +
        'Completed: ' + completedToday.toString() + '/' + totalHabits.toString() + ' (' + percentComplete.toString() + '%)\n' +
        'Streak: ' + streak.toString() + ' days\n' +
        'Level: ' + user.level.toString() + '\n\n' +
        'Keep pushing! QuestUp #habits #productivity';

    await Share.share(message);
  }

  /// Share achievement unlock
  static Future<void> shareAchievement({
    required String achievementName,
    required String achievementIcon,
    required int xpEarned,
  }) async {
    final message = 'Achievement Unlocked!\n\n' +
        achievementIcon + ' ' + achievementName + '\n' +
        '+' + xpEarned.toString() + ' XP\n\n' +
        'QuestUp Achievement';

    await Share.share(message);
  }

  /// Share streak milestone
  static Future<void> shareStreakMilestone({
    required int streakDays,
    required HabitProvider habitProvider,
    required UserProvider userProvider,
  }) async {
    final habits = habitProvider.habits;
    final totalCompleted = habits.fold(0, (sum, h) => sum + h.totalCompletions);

    final message = streakDays.toString() + ' Day Streak Milestone!\n\n' +
        streakDays.toString() + ' days of consistent quests!\n' +
        totalCompleted.toString() + ' total completions\n' +
        'Level ' + userProvider.user.level.toString() + '\n\n' +
        'Don\'t break the chain! QuestUp #streak #habits';

    await Share.share(message);
  }

  /// Share quest chain completion
  static Future<void> shareQuestChainCompletion({
    required String chainName,
    required int totalXp,
    required int stepCount,
  }) async {
    final message = 'Quest Chain Complete!\n\n' +
        chainName + '\n' +
        stepCount.toString() + ' steps | +' + totalXp.toString() + ' XP total\n\n' +
        'Another adventure conquered! QuestUp #questchain';

    await Share.share(message);
  }

  /// Generate accountability message
  static String generateAccountabilityMessage({
    required int completedToday,
    required int totalHabits,
    required int streak,
    required int level,
  }) {
    final percentComplete = totalHabits > 0
        ? ((completedToday / totalHabits) * 100).toInt()
        : 0;

    return 'My daily accountability update:\n\n' +
        'Completed: ' + completedToday.toString() + '/' + totalHabits.toString() + ' (' + percentComplete.toString() + '%)\n' +
        'Streak: ' + streak.toString() + ' days\n' +
        'Level: ' + level.toString();
  }
}
