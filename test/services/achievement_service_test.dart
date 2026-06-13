import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/achievements.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/achievement_service.dart';

void main() {
  const service = AchievementService();

  group('AchievementDefinitions', () {
    test('all is non-empty and has unique IDs', () {
      final ids = AchievementDefinitions.all.map((a) => a.id).toList();
      expect(ids, isNotEmpty);
      expect(ids.toSet().length, ids.length, reason: 'duplicate achievement ids');
    });

    test('getById returns a real achievement or null', () {
      final first = AchievementDefinitions.all.first;
      expect(AchievementDefinitions.getById(first.id)?.id, first.id);
      expect(AchievementDefinitions.getById('does_not_exist'), isNull);
    });

    test('getByType filters by achievement type', () {
      final streak = AchievementDefinitions.getByType(AchievementType.streak);
      for (final a in streak) {
        expect(a.type, AchievementType.streak);
      }
    });
  });

  group('AchievementService.checkTimeBased', () {
    test('returns empty for a fresh user with no level/streak progress', () {
      final user = UserProfile();
      expect(service.checkTimeBased(user), isEmpty);
    });

    test('awards streak achievement when streak >= requirement', () {
      final streakAch = AchievementDefinitions.all.firstWhere(
        (a) => a.type == AchievementType.streak && a.requirement <= 100,
      );
      final user = UserProfile().copyWith(longestStreak: streakAch.requirement);
      expect(service.checkTimeBased(user), contains(streakAch.id));
    });

    test('awards level achievement when level >= requirement', () {
      final levelAch = AchievementDefinitions.all.firstWhere(
        (a) => a.type == AchievementType.level && a.requirement <= 100,
      );
      final user = UserProfile().copyWith(level: levelAch.requirement);
      expect(service.checkTimeBased(user), contains(levelAch.id));
    });

    test('skips already-earned achievements', () {
      final user = UserProfile(
        level: 999,
        longestStreak: 9999,
        achievements: AchievementDefinitions.all.map((a) => a.id).toList(),
      );
      expect(service.checkTimeBased(user), isEmpty);
    });
  });

  group('AchievementService.checkPerfectDay', () {
    test('returns no awards when not all habits are done', () {
      final user = UserProfile();
      final result = service.checkPerfectDay(user, const [], 0);
      expect(result.newAchievements, isEmpty);
    });

    test('awards perfect_day achievement when all daily habits done', () {
      final habits = [
        Habit(
          id: 'h1',
          name: 'Test',
          type: HabitType.daily,
          schedule: const HabitSchedule(),
        ),
      ];
      final user = UserProfile();
      final result = service.checkPerfectDay(user, habits, 1);
      expect(result.newAchievements, contains('perfect_day'));
      expect(result.newPerfectDayCount, 1);
    });

    test('increments perfectDays stat but does not re-award perfect_day', () {
      final habits = [
        Habit(
          id: 'h1',
          name: 'Test',
          type: HabitType.daily,
          schedule: const HabitSchedule(),
        ),
      ];
      final user = UserProfile(
        achievements: const ['perfect_day'],
        stats: const {'perfectDays': 5},
      );
      final result = service.checkPerfectDay(user, habits, 1);
      expect(result.newAchievements, isEmpty);
      expect(result.newPerfectDayCount, 6);
    });
  });

  group('Achievement Rarity extension', () {
    test('getRarityColor returns a non-null color for every rarity', () {
      for (final r in AchievementRarity.values) {
        expect(AchievementDefinitions.getRarityColor(r), isNotNull);
      }
    });
  });
}
