import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/habits/missed_habits_counter.dart';

void main() {
  const counter = MissedHabitsCounter();

  Habit habit({
    DateTime? createdAt,
    DateTime? lastCompleted,
    List<DateTime>? completionHistory,
    HabitType type = HabitType.daily,
    bool isArchived = false,
    HabitSchedule schedule = const HabitSchedule(),
  }) =>
      Habit(
        name: 'h',
        type: type,
        isArchived: isArchived,
        schedule: schedule,
        createdAt: createdAt ?? DateTime(2026, 1, 1),
        lastCompleted: lastCompleted,
        completionHistory: completionHistory ?? const [],
      );

  test('counts 0 when no habits exist', () {
    expect(counter.count(habits: const [], now: DateTime(2026, 6, 1)), 0);
  });

  test('counts 0 when all daily habits are completed yesterday', () {
    final yesterday = DateTime(2026, 5, 31);
    final habits = [
      habit(
        lastCompleted: yesterday,
        completionHistory: [yesterday],
      ),
    ];
    expect(counter.count(habits: habits, now: DateTime(2026, 6, 1, 10)), 0);
  });

  test('counts never-completed daily habit as missed', () {
    final habits = [habit()];
    expect(counter.count(habits: habits, now: DateTime(2026, 6, 1, 10)), 1);
  });

  test('counts habit with last completion before yesterday as missed', () {
    final habits = [
      habit(lastCompleted: DateTime(2026, 5, 25)),
    ];
    expect(counter.count(habits: habits, now: DateTime(2026, 6, 1, 10)), 1);
  });

  test('skips habits created today (not yet eligible to be missed)', () {
    final habits = [
      habit(createdAt: DateTime(2026, 6, 1, 9)),
    ];
    expect(counter.count(habits: habits, now: DateTime(2026, 6, 1, 10)), 0);
  });

  test('skips archived habits', () {
    final habits = [habit(isArchived: true)];
    expect(counter.count(habits: habits, now: DateTime(2026, 6, 1, 10)), 0);
  });

  test('skips non-daily habits', () {
    final habits = [habit(type: HabitType.weekly)];
    expect(counter.count(habits: habits, now: DateTime(2026, 6, 1, 10)), 0);
  });

  test('skips habits not scheduled for today (specificDays)', () {
    // SpecificDays = Saturday only. Today is Monday.
    const schedule = HabitSchedule(
      type: HabitScheduleType.specificDays,
      specificWeekdays: [6], // Saturday
    );
    final habits = [habit(schedule: schedule)];
    expect(counter.count(habits: habits, now: DateTime(2026, 6, 1, 10)), 0);
  });

  test('counts mixed correctly', () {
    final yesterday = DateTime(2026, 5, 31);
    final habits = [
      // Missed: never completed
      habit(),
      // Not missed: completed yesterday
      habit(lastCompleted: yesterday, completionHistory: [yesterday]),
      // Not missed: created today
      habit(createdAt: DateTime(2026, 6, 1, 8)),
      // Not missed: archived
      habit(isArchived: true),
      // Missed: completed the day before yesterday
      habit(lastCompleted: DateTime(2026, 5, 30)),
    ];
    expect(counter.count(habits: habits, now: DateTime(2026, 6, 1, 10)), 2);
  });
}
