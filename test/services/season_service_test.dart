import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/season.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/season_service.dart';

void main() {
  group('SeasonService (local logic)', () {
    test('init sets current season and isLoading to false', () async {
      final service = SeasonService();
      expect(service.isLoading, false);
      expect(service.currentSeason, isNull);

      await service.init();

      expect(service.isLoading, false);
      expect(service.currentSeason, isNotNull);
      expect(service.currentSeason!.id, startsWith('season_'));
    });

    test('hasActiveSeason is false when no season loaded', () {
      final service = SeasonService();
      expect(service.hasActiveSeason, false);
    });

    test('currentSeasonDefinition returns a Season with the correct structure', () {
      final season = SeasonService().currentSeasonDefinition;
      expect(season, isA<Season>());
      expect(season.id, startsWith('season_'));
      expect(season.name, isNotEmpty);
      expect(season.startDate.isBefore(season.endDate), true);
      expect(season.seasonAchievements, hasLength(2));
    });

    test('hasActiveSeason is true after init (current season is active)', () async {
      final service = SeasonService();
      await service.init();
      expect(service.hasActiveSeason, true);
    });
  });

  group('SeasonService.getSeasonCompletions', () {
    test('returns 0 for empty habits list', () async {
      final service = SeasonService();
      final season = SeasonDefinitions.currentSeason();
      final count = await service.getSeasonCompletions([], season);
      expect(count, 0);
    });

    test('counts completions within the season window', () async {
      final service = SeasonService();
      final season = SeasonDefinitions.currentSeason();

      final habits = [
        Habit(
          id: 'h1',
          name: 'Test Habit',
          type: HabitType.daily,
          completionHistory: [
            season.startDate.add(const Duration(days: 1)), // inside
            season.startDate.add(const Duration(days: 5)), // inside
          ],
        ),
      ];

      final count = await service.getSeasonCompletions(habits, season);
      expect(count, 2);
    });

    test('ignores completions before season start', () async {
      final service = SeasonService();
      final season = SeasonDefinitions.currentSeason();

      final habits = [
        Habit(
          id: 'h1',
          name: 'Test Habit',
          type: HabitType.daily,
          completionHistory: [
            season.startDate.subtract(const Duration(days: 1)), // before
          ],
        ),
      ];

      final count = await service.getSeasonCompletions(habits, season);
      expect(count, 0);
    });

    test('ignores completions after season end', () async {
      final service = SeasonService();
      final season = SeasonDefinitions.currentSeason();

      final habits = [
        Habit(
          id: 'h1',
          name: 'Test Habit',
          type: HabitType.daily,
          completionHistory: [
            season.endDate.add(const Duration(days: 1)), // after
          ],
        ),
      ];

      final count = await service.getSeasonCompletions(habits, season);
      expect(count, 0);
    });
  });

  group('SeasonService.getSeasonAchievementProgress', () {
    test('returns progress for all season achievements', () async {
      final service = SeasonService();
      final season = SeasonDefinitions.currentSeason();

      final habits = [
        Habit(
          id: 'h1',
          name: 'Test',
          type: HabitType.daily,
          completionHistory: [
            season.startDate.add(const Duration(days: 1)),
          ],
        ),
      ];

      final progress = await service.getSeasonAchievementProgress(habits, season);
      // Each season has 2 achievements
      expect(progress.length, 2);
      for (final achId in season.seasonAchievements) {
        expect(progress[achId], 1);
      }
    });

    test('returns empty map when no habits', () async {
      final service = SeasonService();
      final season = SeasonDefinitions.currentSeason();

      final progress = await service.getSeasonAchievementProgress([], season);
      expect(progress.length, 2);
      for (final achId in season.seasonAchievements) {
        expect(progress[achId], 0);
      }
    });
  });

  group('SeasonDefinitions', () {
    test('currentSeason has correct quarterly structure', () {
      final season = SeasonDefinitions.currentSeason();
      expect(season.totalDays, greaterThan(80));
      expect(season.totalDays, lessThan(95)); // ~90 days per quarter

      // Validate name
      final validNames = [
        'New Year Resolve',
        'Spring Awakening',
        'Summer Grind',
        'Fall Conquest',
      ];
      expect(validNames, contains(season.name));
    });

    test('season progress is 0 before start date', () {
      final futureStart = DateTime.now().add(const Duration(days: 100));
      final futureEnd = futureStart.add(const Duration(days: 90));
      final season = Season(
        name: 'Test Season',
        startDate: futureStart,
        endDate: futureEnd,
      );
      expect(season.progressPercent, 0);
    });

    test('season is expired when after end date', () {
      final pastStart = DateTime.now().subtract(const Duration(days: 200));
      final pastEnd = DateTime.now().subtract(const Duration(days: 100));
      final season = Season(
        name: 'Past Season',
        startDate: pastStart,
        endDate: pastEnd,
      );
      expect(season.isExpired, true);
      expect(season.isActive, false);
    });

    test('daysRemaining is 0 when expired', () {
      final pastStart = DateTime.now().subtract(const Duration(days: 200));
      final pastEnd = DateTime.now().subtract(const Duration(days: 100));
      final season = Season(
        name: 'Past Season',
        startDate: pastStart,
        endDate: pastEnd,
      );
      expect(season.daysRemaining, 0);
    });
  });
}
