import '../../models/models.dart';

/// Pure logic for counting missed daily habits. Used by the
/// `MissedHabitsUseCase` to apply health damage on app resume.
///
/// A habit is "missed" if:
/// - it is a daily habit
/// - it is not archived
/// - it was scheduled for today (per its schedule)
/// - it was created BEFORE today (so a brand-new habit created today
///   can't be "missed" for yesterday)
/// - it was not completed yesterday (no completion in `completionHistory`
///   AND `lastCompleted` is either null or before yesterday)
class MissedHabitsCounter {
  const MissedHabitsCounter();

  int count({required List<Habit> habits, required DateTime now}) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    int missed = 0;

    for (final habit in habits) {
      if (habit.type != HabitType.daily) continue;
      if (habit.isArchived) continue;
      if (!habit.schedule.shouldDoToday(now)) continue;

      // Skip habits created today — they haven't had a full day to be
      // "missed" yet.
      final createdDate =
          DateTime(habit.createdAt.year, habit.createdAt.month, habit.createdAt.day);
      if (!createdDate.isBefore(today)) continue;

      final completedYesterday = habit.completionHistory.any(
        (c) =>
            c.year == yesterday.year &&
            c.month == yesterday.month &&
            c.day == yesterday.day,
      );
      if (completedYesterday) continue;

      if (habit.lastCompleted == null) {
        // Never completed — counts as missed.
        missed++;
      } else {
        final lastDate = DateTime(
          habit.lastCompleted!.year,
          habit.lastCompleted!.month,
          habit.lastCompleted!.day,
        );
        if (lastDate.isBefore(yesterday)) {
          missed++;
        }
      }
    }
    return missed;
  }
}
