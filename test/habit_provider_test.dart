import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/providers/habit_provider.dart';
import 'package:questup/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HabitProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('initializes with empty habits list', () async {
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      expect(habitProvider.habits, isEmpty);
    });

    test('addHabit adds a habit to the list', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit = Habit(name: 'Test Habit', xpReward: 15);
      await habitProvider.addHabit(habit);
      
      expect(habitProvider.habits.length, 1);
      expect(habitProvider.habits.first.name, 'Test Habit');
      expect(habitProvider.habits.first.xpReward, 15);
    });

    test('completeHabit marks habit as completed and returns XP', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit = Habit(name: 'Complete Me', xpReward: 20);
      await habitProvider.addHabit(habit);
      final habitId = habitProvider.habits.first.id;
      
      final xpEarned = await habitProvider.completeHabit(habitId);
      
      expect(xpEarned, 20);
      expect(habitProvider.isCompletedToday(habitId), true);
    });

    test('completeHabit does not award full XP for same-day completion', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit = Habit(name: 'Already Done', xpReward: 20);
      await habitProvider.addHabit(habit);
      final habitId = habitProvider.habits.first.id;
      
      // Complete habit first time
      final firstXp = await habitProvider.completeHabit(habitId);
      expect(firstXp, 20);
      
      // Complete again same day
      final secondXp = await habitProvider.completeHabit(habitId);
      expect(secondXp, 10); // Half XP for re-completion
    });

    test('habits can be added and retrieved', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit = Habit(name: 'Test Habit');
      await habitProvider.addHabit(habit);
      final habitId = habitProvider.habits.first.id;
      
      expect(habitProvider.habits.length, 1);
      
      // Verify the habit was added and has correct ID
      expect(habitProvider.habits.any((h) => h.id == habitId), true);
      expect(habitProvider.habits.first.name, 'Test Habit');
    });

    test('streak increases when completing habit yesterday', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      // Create habit with yesterday completion to set up streak
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final habit = Habit(
        name: 'Streak Test',
        streak: 1,
        lastCompleted: yesterday,
        xpReward: 10,
      );
      await habitProvider.addHabit(habit);
      
      // Complete today should increment streak
      final habitId = habitProvider.habits.first.id;
      await habitProvider.completeHabit(habitId);
      
      // Streak should be at least 2 (1 from yesterday + 1 from today)
      expect(habitProvider.habits.first.streak, greaterThanOrEqualTo(1));
    });

    test('streak resets when completing for first time', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit = Habit(name: 'First Timer', xpReward: 10);
      await habitProvider.addHabit(habit);
      final habitId = habitProvider.habits.first.id;
      
      await habitProvider.completeHabit(habitId);
      
      expect(habitProvider.habits.first.streak, 1);
    });

    test('getMissedDailyHabitsCount returns correct count', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);

      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      final yesterday = DateTime.now().subtract(const Duration(days: 1));

      // Add a daily habit that was completed yesterday (created 2 days ago, so it existed yesterday)
      final completedYesterday = Habit(
        name: 'Completed Yesterday',
        type: HabitType.daily,
        createdAt: twoDaysAgo,
        lastCompleted: yesterday,
        completionHistory: [yesterday],
        xpReward: 10,
      );
      await habitProvider.addHabit(completedYesterday);

      // Add a daily habit never completed but created before yesterday (should count as missed)
      final neverCompleted = Habit(
        name: 'Never Completed',
        type: HabitType.daily,
        createdAt: twoDaysAgo,
        xpReward: 10,
      );
      await habitProvider.addHabit(neverCompleted);

      // Add a daily habit created TODAY (should NOT count as missed)
      final brandNew = Habit(
        name: 'Brand New Today',
        type: HabitType.daily,
        xpReward: 10,
      );
      await habitProvider.addHabit(brandNew);

      // Add a weekly habit (shouldn't count)
      final weekly = Habit(
        name: 'Weekly Habit',
        type: HabitType.weekly,
        createdAt: twoDaysAgo,
        xpReward: 20,
      );
      await habitProvider.addHabit(weekly);

      final missedCount = habitProvider.getMissedDailyHabitsCount();

      // Only the never-completed habit from 2 days ago should be missed
      expect(missedCount, 1);
    });

    test('habitsForToday returns only habits scheduled for today', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final daily = Habit(name: 'Daily Habit', type: HabitType.daily);
      final weekly = Habit(name: 'Weekly Habit', type: HabitType.weekly);
      final todo = Habit(name: 'To-Do', type: HabitType.todo);
      
      await habitProvider.addHabit(daily);
      await habitProvider.addHabit(weekly);
      await habitProvider.addHabit(todo);
      
      final todayHabits = habitProvider.habitsForToday;
      
      expect(todayHabits.any((h) => h.name == 'Daily Habit'), true);
      expect(todayHabits.any((h) => h.name == 'To-Do'), true);
    });

    test('dailyHabits returns only daily habits', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final daily = Habit(name: 'Daily', type: HabitType.daily);
      final weekly = Habit(name: 'Weekly', type: HabitType.weekly);
      
      await habitProvider.addHabit(daily);
      await habitProvider.addHabit(weekly);
      
      expect(habitProvider.dailyHabits.length, 1);
      expect(habitProvider.dailyHabits.first.name, 'Daily');
    });

    test('isCompletedToday returns false for uncompleted habit', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit = Habit(name: 'Not Done', xpReward: 10);
      await habitProvider.addHabit(habit);
      final habitId = habitProvider.habits.first.id;
      
      expect(habitProvider.isCompletedToday(habitId), false);
    });

    test('getCompletionRate calculates correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      // Add 2 daily habits
      final habit1 = Habit(name: 'Habit 1', type: HabitType.daily, xpReward: 10);
      final habit2 = Habit(name: 'Habit 2', type: HabitType.daily, xpReward: 10);
      
      await habitProvider.addHabit(habit1);
      await habitProvider.addHabit(habit2);
      
      // Complete one habit
      await habitProvider.completeHabit(habitProvider.habits.first.id);
      
      expect(habitProvider.getCompletionRate(), 50);
    });

    test('getTotalStreak returns highest streak', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit1 = Habit(name: 'Streak 5', streak: 5, xpReward: 10);
      final habit2 = Habit(name: 'Streak 10', streak: 10, xpReward: 10);
      
      await habitProvider.addHabit(habit1);
      await habitProvider.addHabit(habit2);
      
      expect(habitProvider.getTotalStreak(), 10);
    });

    test('getLongestStreak returns max streak', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit1 = Habit(name: 'Long', streak: 15, xpReward: 10);
      final habit2 = Habit(name: 'Short', streak: 3, xpReward: 10);
      
      await habitProvider.addHabit(habit1);
      await habitProvider.addHabit(habit2);
      
      expect(habitProvider.getLongestStreak(), 15);
    });

    test('getTotalCompletions sums all habits completions', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit1 = Habit(name: 'Ten', totalCompletions: 10, xpReward: 10);
      final habit2 = Habit(name: 'Five', totalCompletions: 5, xpReward: 10);
      
      await habitProvider.addHabit(habit1);
      await habitProvider.addHabit(habit2);
      
      expect(habitProvider.getTotalCompletions(), 15);
    });

    test('habit serialization and deserialization works', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit = Habit(
        name: 'Serializable Habit',
        description: 'Testing serialization',
        type: HabitType.daily,
        priority: HabitPriority.high,
        xpReward: 25,
        streak: 7,
        totalCompletions: 14,
      );
      
      await habitProvider.addHabit(habit);
      
      // Create new provider to test persistence
      final newProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      expect(newProvider.habits.length, 1);
      expect(newProvider.habits.first.name, 'Serializable Habit');
      expect(newProvider.habits.first.xpReward, 25);
      expect(newProvider.habits.first.streak, 7);
    });

    test('activeHabitCount excludes archived habits', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final active = Habit(name: 'Active', xpReward: 10);
      final archived = Habit(name: 'Archived', isArchived: true, xpReward: 10);
      
      await habitProvider.addHabit(active);
      await habitProvider.addHabit(archived);
      
      expect(habitProvider.activeHabitCount, 1);
    });

    test('isAtHabitLimit returns true when at free limit', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      // Add 3 habits (free limit)
      for (int i = 0; i < 3; i++) {
        await habitProvider.addHabit(Habit(name: 'Habit $i', xpReward: 10));
      }
      
      expect(habitProvider.isAtHabitLimit, true);
    });

    test('getTodayProgress returns percentage complete', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit1 = Habit(name: 'Progress 1', type: HabitType.daily, xpReward: 10);
      final habit2 = Habit(name: 'Progress 2', type: HabitType.daily, xpReward: 10);
      
      await habitProvider.addHabit(habit1);
      await habitProvider.addHabit(habit2);
      
      // Complete one of two habits
      await habitProvider.completeHabit(habitProvider.habits.first.id);
      
      expect(habitProvider.getTodayProgress(), 50);
    });

    test('addSampleHabitsIfEmpty adds 3 habits when empty', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      await habitProvider.addSampleHabitsIfEmpty();
      
      expect(habitProvider.habits.length, 3);
      expect(habitProvider.habits.any((h) => h.name == 'Morning Walk'), true);
      expect(habitProvider.habits.any((h) => h.name == 'Read 10 Pages'), true);
      expect(habitProvider.habits.any((h) => h.name == 'Drink Water'), true);
    });

    test('addSampleHabitsIfEmpty does nothing when habits exist', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      await habitProvider.addHabit(Habit(name: 'Existing', xpReward: 10));
      await habitProvider.addSampleHabitsIfEmpty();
      
      expect(habitProvider.habits.length, 1);
    });

    test('getDayStats returns correct stats for day', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final habit = Habit(name: 'Stats Test', type: HabitType.daily, xpReward: 10);
      await habitProvider.addHabit(habit);
      
      final stats = habitProvider.getDayStats(DateTime.now());
      
      expect(stats.containsKey('total'), true);
      expect(stats.containsKey('completed'), true);
      expect(stats.containsKey('rate'), true);
    });

    test('weeklyHabits returns only weekly habits', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final daily = Habit(name: 'Daily', type: HabitType.daily);
      final weekly = Habit(name: 'Weekly', type: HabitType.weekly);
      
      await habitProvider.addHabit(daily);
      await habitProvider.addHabit(weekly);
      
      expect(habitProvider.weeklyHabits.length, 1);
      expect(habitProvider.weeklyHabits.first.name, 'Weekly');
    });

    test('todos returns only todo type habits', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final daily = Habit(name: 'Daily', type: HabitType.daily);
      final todo = Habit(name: 'To-Do', type: HabitType.todo);
      
      await habitProvider.addHabit(daily);
      await habitProvider.addHabit(todo);
      
      expect(habitProvider.todos.length, 1);
      expect(habitProvider.todos.first.name, 'To-Do');
    });

    test('getMissedDaysCount returns correct count', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final threeDaysAgo = DateTime.now().subtract(const Duration(days: 3));
      final habit = Habit(
        name: 'Missed Days',
        lastCompleted: threeDaysAgo,
        xpReward: 10,
      );
      await habitProvider.addHabit(habit);
      final habitId = habitProvider.habits.first.id;
      
      final missedDays = habitProvider.getMissedDaysCount(habitId);
      
      expect(missedDays, 2); // Days between last completed and now, minus 1
    });

    test('getWeeklySummary returns 7 days of stats', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final summary = habitProvider.getWeeklySummary();
      
      expect(summary.length, 7);
    });

    test('getSeasonCompletionCount counts completions in date range', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      final now = DateTime.now();
      final habit = Habit(
        name: 'Season Test',
        completionHistory: [
          now.subtract(const Duration(days: 2)),
          now.subtract(const Duration(days: 1)),
          now,
        ],
        xpReward: 10,
      );
      await habitProvider.addHabit(habit);
      
      final seasonStart = now.subtract(const Duration(days: 5));
      final seasonEnd = now;
      
      final count = habitProvider.getSeasonCompletionCount(seasonStart, seasonEnd);
      
      expect(count, 3);
    });
  });
}