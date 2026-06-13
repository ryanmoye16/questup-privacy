import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/habits/streak_calculator.dart';

void main() {
  const calc = StreakCalculator();

  Habit habit({
    int streak = 0,
    DateTime? lastCompleted,
    HabitSchedule schedule = const HabitSchedule(),
    HabitType type = HabitType.daily,
  }) =>
      Habit(
        name: 'test',
        type: type,
        schedule: schedule,
        streak: streak,
        lastCompleted: lastCompleted,
        createdAt: DateTime(2026, 1, 1),
      );

  group('StreakCalculator.calculateStreak — everyday schedule', () {
    test('returns 1 when never completed', () {
      final h = habit();
      expect(calc.calculateStreak(habit: h, now: DateTime(2026, 6, 1)), 1);
    });

    test('returns streak+1 when last completed yesterday', () {
      final yesterday = DateTime(2026, 6, 1).subtract(const Duration(days: 1));
      final h = habit(streak: 5, lastCompleted: yesterday);
      expect(calc.calculateStreak(habit: h, now: DateTime(2026, 6, 1)), 6);
    });

    test('returns same streak when completed earlier today', () {
      final today = DateTime(2026, 6, 1, 8, 0);
      final h = habit(streak: 5, lastCompleted: today);
      // Completing again at noon — same day, no change.
      expect(
        calc.calculateStreak(habit: h, now: DateTime(2026, 6, 1, 12, 0)),
        5,
      );
    });

    test('returns 1 (reset) when more than 1 day has passed', () {
      final threeDaysAgo = DateTime(2026, 6, 1).subtract(const Duration(days: 3));
      final h = habit(streak: 10, lastCompleted: threeDaysAgo);
      expect(calc.calculateStreak(habit: h, now: DateTime(2026, 6, 1)), 1);
    });
  });

  group('StreakCalculator.calculateStreak — severalDaysPerWeek', () {
    const schedule = HabitSchedule(
      type: HabitScheduleType.severalDaysPerWeek,
      targetDaysPerWeek: 3,
    );

    test('does not increment until target is hit this week', () {
      // Last completed Monday. Now is Wednesday.
      // 2 completions this week — not yet 3.
      final h = Habit(
        name: 'test',
        type: HabitType.daily,
        schedule: schedule,
        streak: 4,
        lastCompleted: DateTime(2026, 6, 1), // Monday
        completionHistory: [
          DateTime(2026, 6, 1), // Mon
          DateTime(2026, 5, 31), // Sun
        ],
        createdAt: DateTime(2026, 1, 1),
      );
      final now = DateTime(2026, 6, 3); // Wednesday
      expect(calc.calculateStreak(habit: h, now: now), 4);
    });

    test('increments once the target is hit this week', () {
      // 3 completions this week (target hit) → streak+1.
      final h = Habit(
        name: 'test',
        type: HabitType.daily,
        schedule: schedule,
        streak: 4,
        lastCompleted: DateTime(2026, 6, 3),
        completionHistory: [
          DateTime(2026, 6, 3),
          DateTime(2026, 6, 2),
          DateTime(2026, 6, 1),
        ],
        createdAt: DateTime(2026, 1, 1),
      );
      final now = DateTime(2026, 6, 3);
      expect(calc.calculateStreak(habit: h, now: now), 5);
    });
  });

  group('StreakCalculator.calculateStreak — specificDays', () {
    const schedule = HabitSchedule(
      type: HabitScheduleType.specificDays,
      specificWeekdays: [1, 3, 5], // Mon, Wed, Fri
    );

    test('increments when every past-due scheduled weekday is complete', () {
      // Now is Wednesday (weekday 3). Past-due scheduled days this week:
      // Monday (1) and Wednesday (3).
      final h = Habit(
        name: 'test',
        type: HabitType.daily,
        schedule: schedule,
        streak: 2,
        lastCompleted: DateTime(2026, 6, 3),
        completionHistory: [
          DateTime(2026, 6, 3), // Wed
          DateTime(2026, 6, 1), // Mon
        ],
        createdAt: DateTime(2026, 1, 1),
      );
      // Wednesday, 10am
      expect(
        calc.calculateStreak(habit: h, now: DateTime(2026, 6, 3, 10, 0)),
        3,
      );
    });

    test('does not increment when Monday is missed', () {
      // Now is Wednesday. Monday was missed → streak stays.
      final h = Habit(
        name: 'test',
        type: HabitType.daily,
        schedule: schedule,
        streak: 2,
        lastCompleted: DateTime(2026, 6, 3),
        completionHistory: [DateTime(2026, 6, 3)],
        createdAt: DateTime(2026, 1, 1),
      );
      expect(
        calc.calculateStreak(habit: h, now: DateTime(2026, 6, 3, 10, 0)),
        2,
      );
    });
  });

  group('StreakCalculator.shouldResetForBrokenStreak', () {
    test('returns true for a daily habit that has not been completed in > 1 day', () {
      final threeDaysAgo = DateTime(2026, 6, 1).subtract(const Duration(days: 3));
      final h = habit(lastCompleted: threeDaysAgo);
      expect(
        calc.shouldResetForBrokenStreak(habit: h, now: DateTime(2026, 6, 1)),
        true,
      );
    });

    test('returns false when completed yesterday', () {
      final yesterday = DateTime(2026, 6, 1).subtract(const Duration(days: 1));
      final h = habit(lastCompleted: yesterday);
      expect(
        calc.shouldResetForBrokenStreak(habit: h, now: DateTime(2026, 6, 1)),
        false,
      );
    });

    test('returns false for weekly / todo habits (only daily streaks break)', () {
      final h = habit(
        type: HabitType.weekly,
        lastCompleted: DateTime(2020),
      );
      expect(
        calc.shouldResetForBrokenStreak(habit: h, now: DateTime(2026, 6, 1)),
        false,
      );
    });

    test('returns false when never completed', () {
      final h = habit();
      expect(
        calc.shouldResetForBrokenStreak(habit: h, now: DateTime(2026, 6, 1)),
        false,
      );
    });
  });
}
