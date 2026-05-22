import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/models/achievements.dart';
import 'package:questup/models/season.dart';
import 'package:questup/models/quest_chain.dart';
import 'package:questup/services/revenuecat_service.dart';
import 'package:questup/theme/colors.dart';

void main() {
  group('Habit Model Tests', () {
    test('Habit creates with correct defaults', () {
      final habit = Habit(name: 'Test Habit');
      expect(habit.name, 'Test Habit');
      expect(habit.isArchived, false);
      expect(habit.streak, 0);
      expect(habit.xpReward, 10);
    });

    test('Habit.toJson serializes correctly', () {
      final habit = Habit(name: 'Test Habit');
      final json = habit.toJson();
      expect(json['name'], 'Test Habit');
    });

    test('Habit copyWith preserves unchanged fields', () {
      final habit = Habit(name: 'Original', xpReward: 20);
      final updated = habit.copyWith(name: 'Updated');
      expect(updated.name, 'Updated');
      expect(updated.xpReward, 20);
      expect(updated.id, habit.id);
    });
  });

  group('UserProfile Model Tests', () {
    test('UserProfile creates with correct defaults', () {
      final user = UserProfile(displayName: 'Test User');
      expect(user.displayName, 'Test User');
      expect(user.level, 1);
      expect(user.health, 100);
      expect(user.mana, 50);
    });

    test('UserProfile copies with modified fields', () {
      final user = UserProfile(displayName: 'Test User', level: 1);
      final updated = user.copyWith(level: 2, currentXp: 100);
      expect(updated.level, 2);
      expect(updated.currentXp, 100);
    });

    test('UserProfile has empty achievements by default', () {
      final user = UserProfile();
      expect(user.achievements, isEmpty);
    });
  });

  group('QuestChain Model Tests', () {
    test('QuestChain creates with correct structure', () {
      final chain = QuestChain(id: 'chain-1', title: 'Morning Routine');
      expect(chain.title, 'Morning Routine');
      expect(chain.isCompleted, false);
    });
  });

  group('StreakTier Tests', () {
    test('StreakTier values exist', () {
      expect(StreakTier.values, isNotEmpty);
    });

    test('StreakTier displayName returns strings', () {
      for (final tier in StreakTier.values) {
        expect(tier.displayName, isNotEmpty);
      }
    });

    test('StreakTier emoji returns strings', () {
      for (final tier in StreakTier.values) {
        expect(tier.emoji, isNotEmpty);
      }
    });
  });

  group('Achievement Definitions Tests', () {
    test('getById returns null for invalid id', () {
      final ach = AchievementDefinitions.getById('invalid_id_xyz');
      expect(ach, isNull);
    });

    test('all achievements have required fields', () {
      final allAchievements = AchievementDefinitions.all;
      expect(allAchievements, isNotEmpty);
      for (final ach in allAchievements) {
        expect(ach.id, isNotEmpty);
        expect(ach.name, isNotEmpty);
        expect(ach.xpReward, greaterThan(0));
      }
    });
  });

  group('RevenueCatService Tests', () {
    test('isInitialized starts as false', () {
      final service = RevenueCatService();
      expect(service.isInitialized, false);
    });

    test('PurchaseResult creates correctly', () {
      final result = PurchaseResult(success: true, message: 'Test', customerInfo: null);
      expect(result.success, true);
      expect(result.message, 'Test');
    });
  });

  group('Season Tests', () {
    test('currentSeason returns valid season', () {
      final season = SeasonDefinitions.currentSeason();
      expect(season, isNotNull);
      expect(season.name, isNotEmpty);
    });

    test('Season.isExpired calculates correctly', () {
      final now = DateTime.now();
      final activeSeason = Season(name: 'Active', startDate: now.subtract(const Duration(days: 1)), endDate: now.add(const Duration(days: 30)));
      final expiredSeason = Season(name: 'Expired', startDate: now.subtract(const Duration(days: 60)), endDate: now.subtract(const Duration(days: 1)));
      expect(activeSeason.isExpired, false);
      expect(expiredSeason.isExpired, true);
    });
  });

  group('App Colors Tests', () {
    test('Lime green is correctly defined (mapped to emerald)', () {
      // limeGreen is mapped to emerald for success/completion theme
      expect(AppColors.limeGreen, equals(AppColors.emerald));
    });

    test('All app core colors are defined', () {
      expect(AppColors.limeGreen, isNotNull);
      expect(AppColors.xpGold, isNotNull);
      expect(AppColors.healthRed, isNotNull);
      expect(AppColors.cyan, isNotNull);
    });

    test('AppColors has required static properties', () {
      expect(AppColors.cardColor, isNotNull);
      expect(AppColors.textPrimary, isNotNull);
      expect(AppColors.primaryGradient, isNotNull);
    });
  });

  group('HabitType Tests', () {
    test('HabitType has expected values', () {
      expect(HabitType.daily, isNotNull);
      expect(HabitType.weekly, isNotNull);
      expect(HabitType.todo, isNotNull);
    });
  });
}
