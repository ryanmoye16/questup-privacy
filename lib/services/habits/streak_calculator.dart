import '../../models/models.dart';

/// Pure logic for computing the new streak of a habit when it is completed.
///
/// Three branches by schedule type:
/// - `everyday`: yesterday → streak+1, today → unchanged, else → 1 (reset)
/// - `severalDaysPerWeek`: streak increments only when this-week
///   completions hit `targetDaysPerWeek`; otherwise unchanged (not reset)
/// - `specificDays`: streak increments only when every past-due scheduled
///   weekday this week is completed; otherwise unchanged
///
/// The "never completed" case always returns 1.
class StreakCalculator {
  const StreakCalculator();

  int calculateStreak({required Habit habit, required DateTime now}) {
    if (habit.lastCompleted == null) {
      return 1;
    }

    switch (habit.schedule.type) {
      case HabitScheduleType.everyday:
        if (_isYesterday(habit.lastCompleted!, now)) {
          return habit.streak + 1;
        } else if (_isSameDay(habit.lastCompleted!, now)) {
          return habit.streak;
        } else {
          return 1; // Streak broken
        }

      case HabitScheduleType.severalDaysPerWeek:
        final thisWeek = habit.getCompletionsThisWeek(now: now);
        final target = habit.schedule.targetDaysPerWeek ?? 3;
        if (thisWeek.length >= target) {
          return habit.streak + 1;
        }
        return habit.streak; // Still building

      case HabitScheduleType.specificDays:
        final thisWeek = habit.getCompletionsThisWeek(now: now);
        int scheduledDaysUpToToday = 0;
        int completedDaysUpToToday = 0;
        for (final weekday in habit.schedule.specificWeekdays ?? const []) {
          if (weekday > now.weekday) continue;
          scheduledDaysUpToToday++;
          if (thisWeek.any((d) => d.weekday == weekday)) {
            completedDaysUpToToday++;
          }
        }
        if (scheduledDaysUpToToday > 0 &&
            scheduledDaysUpToToday == completedDaysUpToToday) {
          return habit.streak + 1;
        }
        return habit.streak;
    }
  }

  /// Whether a streak was broken and needs to be reset to 0.
  /// Used on app launch to walk the list of habits and break any that
  /// haven't been completed in over a day.
  bool shouldResetForBrokenStreak({required Habit habit, required DateTime now}) {
    if (habit.type != HabitType.daily || habit.lastCompleted == null) {
      return false;
    }
    final daysSince = now.difference(habit.lastCompleted!).inDays;
    return daysSince > 1;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isYesterday(DateTime a, DateTime b) {
    final yesterday = b.subtract(const Duration(days: 1));
    return _isSameDay(a, yesterday);
  }
}
