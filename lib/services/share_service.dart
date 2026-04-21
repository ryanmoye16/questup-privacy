import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';

class ShareService {
  /// Share a single habit completion
  static Future<void> shareHabitCompletion(Habit habit) async {
    final message = '''[QUEST] Quest Completed!

${habit.name}
+${habit.xpReward} XP [STREAK]

QuestUp #habits #productivity'''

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

    final message = '''📊 My QuestUp Daily Progress

Completed: $completedToday/$totalHabits ($percentComplete%)
[STREAK] Current Streak: $streak days
* Level: ${user.level}

Keep pushing! 💪

QuestUp Productivity'''

    await Share.share(message);
  }

  /// Share achievement unlock
  static Future<void> shareAchievement({
    required String achievementName,
    required String achievementIcon,
    required int xpEarned,
  }) async {
    final message = '''🏆 Achievement Unlocked!

$achievementIcon $achievementName
+$xpEarned XP

QuestUp Achievement'''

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

    final message = '''[STREAK] ${streakDays} STREAK MILESTONE!

${streakDays} days of consistent quests!
$totalCompleted total completions
Level ${userProvider.user.level}

Don't break the chain! [CHAIN]

QuestUp Streak'''

    await Share.share(message);
  }

  /// Share quest chain completion
  static Future<void> shareQuestChainCompletion({
    required String chainName,
    required int totalXp,
    required int stepCount,
  }) async {
    final message = '''[CHAIN] Quest Chain Complete!

$chainName
$stepCount steps | +$totalXp XP total

Another adventure conquered! [QUEST]

QuestUp QuestChain'''

    await Share.share(message);
  }

  /// Generate a simple accountability message for a friend
  static String generateAccountabilityMessage({
    required int completedToday,
    required int totalHabits,
    required int streak,
    required int level,
  }) {
    final percentComplete = totalHabits > 0 
        ? ((completedToday / totalHabits) * 100).toInt() 
        : 0;

    return '''Hey! Here's my daily accountability update:

✅ Completed: $completedToday/$totalHabits ($percentComplete%)
[STREAK] Streak: $streak days
* Level: $level

Keeping myself accountable! ''';
  }
}
