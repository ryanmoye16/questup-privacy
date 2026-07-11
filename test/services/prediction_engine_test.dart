import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/prediction_engine.dart';

void main() {
  final engine = PredictionEngine();

  group('PredictionEngine.predictTodayCompletion', () {
    test('returns 0.7 for new everyday habit with no history', () {
      final habit = Habit(
        id: 'h1',
        name: 'Test',
        type: HabitType.daily,
        schedule: const HabitSchedule(type: HabitScheduleType.everyday),
      );
      expect(engine.predictTodayCompletion(habit), 0.7);
    });

    test('returns 0.5 for new non-everyday habit with no history', () {
      final habit = Habit(
        id: 'h1',
        name: 'Test',
        type: HabitType.daily,
        schedule: const HabitSchedule(type: HabitScheduleType.specificDays, specificWeekdays: [1, 3, 5]),
      );
      expect(engine.predictTodayCompletion(habit), 0.5);
    });

    test('returns clamped value between 0 and 1 for habit with history', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));

      final habit = Habit(
        id: 'h1',
        name: 'Test',
        type: HabitType.daily,
        completionHistory: [today, yesterday],
      );
      final prob = engine.predictTodayCompletion(habit);
      expect(prob, greaterThanOrEqualTo(0.0));
      expect(prob, lessThanOrEqualTo(1.0));
    });

    test('supports forDate parameter', () {
      final habit = Habit(
        id: 'h1',
        name: 'Test',
        type: HabitType.daily,
        completionHistory: [DateTime.now()],
      );
      final futureDate = DateTime.now().add(const Duration(days: 7));
      final prob = engine.predictTodayCompletion(habit, forDate: futureDate);
      expect(prob, greaterThanOrEqualTo(0.0));
      expect(prob, lessThanOrEqualTo(1.0));
    });
  });

  group('PredictionEngine.predictStreakRisk', () {
    test('returns empty list when streak is 0', () {
      final habit = Habit(id: 'h1', name: 'Test', type: HabitType.daily, streak: 0);
      final predictions = engine.predictStreakRisk(habit);
      expect(predictions, isEmpty);
    });

    test('returns predictions for future days when there is a streak', () {
      final habit = Habit(
        id: 'h1',
        name: 'Test',
        type: HabitType.daily,
        streak: 10,
        completionHistory: List.generate(10, (i) => DateTime.now()),
      );
      final predictions = engine.predictStreakRisk(habit);
      expect(predictions.length, 7);
      expect(predictions.first.streakAtRisk, 10);
      expect(predictions.first.breakProbability, greaterThanOrEqualTo(0.0));
      expect(predictions.first.breakProbability, lessThanOrEqualTo(1.0));
    });

    test('supports custom daysAhead parameter', () {
      final habit = Habit(
        id: 'h1',
        name: 'Test',
        type: HabitType.daily,
        streak: 5,
        completionHistory: List.generate(5, (i) => DateTime.now()),
      );
      final predictions = engine.predictStreakRisk(habit, daysAhead: 3);
      expect(predictions.length, 3);
    });

    test('predictions have proper day names and weekend flag', () {
      final habit = Habit(
        id: 'h1',
        name: 'Test',
        type: HabitType.daily,
        streak: 10,
        completionHistory: List.generate(10, (i) => DateTime.now()),
      );
      final predictions = engine.predictStreakRisk(habit, daysAhead: 14);
      for (final p in predictions) {
        expect(p.dayName, isNotEmpty);
        expect(p.isWeekend, isA<bool>());
        expect(p.date.isAfter(DateTime.now().subtract(const Duration(hours: 1))), true);
      }
    });
  });

  group('PredictionEngine.predictWeeklyXp', () {
    test('returns 0 for empty habits', () {
      expect(engine.predictWeeklyXp([]), 0);
    });

    test('returns 0 for archived habits only', () {
      final habits = [
        Habit(id: 'h1', name: 'Test', type: HabitType.daily, isArchived: true, xpReward: 10),
      ];
      expect(engine.predictWeeklyXp(habits), 0);
    });

    test('returns positive XP for active daily habits', () {
      final now = DateTime.now();
      final habits = [
        Habit(
          id: 'h1',
          name: 'Test',
          type: HabitType.daily,
          xpReward: 10,
          schedule: const HabitSchedule(type: HabitScheduleType.everyday),
          completionHistory: [now],
        ),
      ];
      final totalXp = engine.predictWeeklyXp(habits);
      expect(totalXp, greaterThan(0));
    });

    test('accounts for specific weekday schedules', () {
      final habits = [
        Habit(
          id: 'h1',
          name: 'Weekend Only',
          type: HabitType.daily,
          xpReward: 20,
          schedule: const HabitSchedule(
            type: HabitScheduleType.specificDays,
            specificWeekdays: [6, 7], // Sat, Sun
          ),
          completionHistory: [DateTime.now()],
        ),
      ];
      final totalXp = engine.predictWeeklyXp(habits, daysAhead: 7);
      // Should only predict XP for weekends (at most 2 days out of 7)
      expect(totalXp, greaterThanOrEqualTo(0));
      expect(totalXp, lessThanOrEqualTo(40)); // 20 * 2 days max
    });
  });

  group('PredictionEngine.clusterHabits', () {
    test('returns empty list for empty habits', () {
      expect(engine.clusterHabits([]), isEmpty);
    });

    test('clusters habits by completion time', () {
      final habits = [
        Habit(
          id: 'h1',
          name: 'Morning Run',
          type: HabitType.daily,
          completionHistory: List.generate(7, (i) => DateTime(2025, 6, i + 1, 8, 0)),
        ),
        Habit(
          id: 'h2',
          name: 'Night Reading',
          type: HabitType.daily,
          completionHistory: List.generate(7, (i) => DateTime(2025, 6, i + 1, 22, 0)),
        ),
      ];
      final clusters = engine.clusterHabits(habits);
      expect(clusters, isNotEmpty);

      final morningClusters = clusters.where((c) => c.name.contains('Early')).toList();
      final nightClusters = clusters.where((c) => c.name.contains('Night')).toList();
      expect(morningClusters, isNotEmpty);
      expect(nightClusters, isNotEmpty);
    });

    test('handles habits with no completion history', () {
      final habits = [
        Habit(id: 'h1', name: 'New Habit', type: HabitType.daily),
      ];
      // Archived or empty history habits are skipped
      final clusters = engine.clusterHabits(habits);
      // With only 1 habit that has no completions, it's skipped → empty
      expect(clusters, isEmpty);
    });
  });

  group('PredictionEngine.findHabitGroups', () {
    test('returns empty for empty habits', () {
      expect(engine.findHabitGroups([]), isEmpty);
    });

    test('finds groups when habits are completed on same days', () {
      final now = DateTime.now();
      final sharedDate = DateTime(now.year, now.month, now.day);
      final habits = [
        Habit(
          id: 'h1',
          name: 'Exercise',
          type: HabitType.daily,
          completionHistory: [
            sharedDate,
            sharedDate.subtract(const Duration(days: 1)),
          ],
        ),
        Habit(
          id: 'h2',
          name: 'Meditation',
          type: HabitType.daily,
          completionHistory: [
            sharedDate,
            sharedDate.subtract(const Duration(days: 1)),
          ],
        ),
      ];
      final groups = engine.findHabitGroups(habits);
      expect(groups, isNotEmpty);
      expect(groups.first.habits.length, greaterThanOrEqualTo(2));
    });

    test('does not group unrelated habits', () {
      final habits = [
        Habit(
          id: 'h1',
          name: 'Exercise',
          type: HabitType.daily,
          completionHistory: [DateTime(2025, 1, 1)],
        ),
        Habit(
          id: 'h2',
          name: 'Read',
          type: HabitType.daily,
          completionHistory: [DateTime(2025, 6, 15)],
        ),
      ];
      final groups = engine.findHabitGroups(habits);
      expect(groups, isEmpty);
    });

    test('skips archived habits', () {
      final habits = [
        Habit(id: 'h1', name: 'Test', type: HabitType.daily, isArchived: true),
      ];
      expect(engine.findHabitGroups(habits), isEmpty);
    });
  });

  group('PredictionEngine.getHabitBalanceSuggestion', () {
    test('returns empty status when no daily habits', () {
      final habits = [
        Habit(id: 'h1', name: 'Weekly', type: HabitType.weekly),
      ];
      final suggestion = engine.getHabitBalanceSuggestion(habits);
      expect(suggestion.status, BalanceStatus.empty);
      expect(suggestion.message, contains('Add some daily habits'));
    });

    test('returns good status for balanced habits', () {
      final habits = [
        Habit(id: 'h1', name: 'Easy 1', type: HabitType.daily, xpReward: 10),
        Habit(id: 'h2', name: 'Medium 1', type: HabitType.daily, xpReward: 25),
        Habit(id: 'h3', name: 'Hard 1', type: HabitType.daily, xpReward: 50),
      ];
      final suggestion = engine.getHabitBalanceSuggestion(habits);
      expect(suggestion.status, BalanceStatus.good);
    });

    test('returns tooEasy when majority are easy', () {
      final habits = List.generate(5, (i) => Habit(
        id: 'h$i',
        name: 'Easy $i',
        type: HabitType.daily,
        xpReward: 10,
      ));
      final suggestion = engine.getHabitBalanceSuggestion(habits);
      expect(suggestion.status, BalanceStatus.tooEasy);
    });

    test('returns tooHard when majority are hard', () {
      final habits = List.generate(5, (i) => Habit(
        id: 'h$i',
        name: 'Hard $i',
        type: HabitType.daily,
        xpReward: 50,
      ));
      final suggestion = engine.getHabitBalanceSuggestion(habits);
      expect(suggestion.status, BalanceStatus.tooHard);
    });

    test('returns tooMany when more than 7 daily habits', () {
      final habits = List.generate(10, (i) => Habit(
        id: 'h$i',
        name: 'Habit $i',
        type: HabitType.daily,
        xpReward: 20,
      ));
      final suggestion = engine.getHabitBalanceSuggestion(habits);
      expect(suggestion.status, BalanceStatus.tooMany);
    });
  });

  group('StreakPrediction', () {
    test('riskLabel returns correct values', () {
      final base = StreakPrediction(
        date: DateTime.now(),
        streakAtRisk: 10,
        breakProbability: 0.1,
        dayName: 'Mon',
        isWeekend: false,
      );
      expect(base.riskLabel, 'Low');

      final medium = StreakPrediction(
        date: DateTime.now(),
        streakAtRisk: 10,
        breakProbability: 0.3,
        dayName: 'Tue',
        isWeekend: false,
      );
      expect(medium.riskLabel, 'Medium');

      final high = StreakPrediction(
        date: DateTime.now(),
        streakAtRisk: 10,
        breakProbability: 0.6,
        dayName: 'Wed',
        isWeekend: false,
      );
      expect(high.riskLabel, 'High');

      final critical = StreakPrediction(
        date: DateTime.now(),
        streakAtRisk: 10,
        breakProbability: 0.8,
        dayName: 'Thu',
        isWeekend: false,
      );
      expect(critical.riskLabel, 'Critical');
    });
  });
}
