import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/profile/xp_service.dart';

void main() {
  const svc = XpService();

  group('XpService.addXp', () {
    test('adds XP and returns no achievements for a low level (no XP yet)', () {
      // 0 XP added → no completions triggered (totalCompletions stays 0)
      final user = UserProfile().copyWith(level: 1, currentXp: 0, totalXpEarned: 0);
      final result = svc.addXp(
        user: user,
        amount: 0,
        previousLongestStreak: 0,
      );
      expect(result.levelsGained, 0);
      expect(result.newAchievements, isEmpty);
    });

    test('first 10 XP triggers first_step and perfect_day', () {
      // The legacy achievement stub interprets totalXpEarned ~/ 10 as
      // total completions. The first quest therefore unlocks first_step
      // and perfect_day (both have requirement: 1).
      final user = UserProfile().copyWith(level: 1, currentXp: 0, totalXpEarned: 0);
      final result = svc.addXp(
        user: user,
        amount: 10,
        previousLongestStreak: 0,
      );
      expect(result.levelsGained, 0);
      expect(result.profile.currentXp, 10);
      expect(result.profile.totalXpEarned, 10);
      expect(result.profile.level, 1);
      expect(result.newAchievements, containsAll(['first_step', 'perfect_day']));
    });

    test('levels up once when XP fills the level', () {
      // xpForLevel(1) = 100, so 100 XP at level 1 should level up to 2.
      final user = UserProfile().copyWith(
        level: 1,
        currentXp: 0,
        xpToNextLevel: 100,
        totalXpEarned: 0,
      );
      final result = svc.addXp(
        user: user,
        amount: 100,
        previousLongestStreak: 0,
      );
      expect(result.levelsGained, 1);
      expect(result.profile.level, 2);
      expect(result.profile.currentXp, 0);
    });

    test('chains multiple level-ups from a single big XP grant', () {
      // xpForLevel(1) = 100, xpForLevel(2) = 115, xpForLevel(3) = 130
      // 100 + 115 = 215 → should reach level 3 with 0 XP.
      final user = UserProfile().copyWith(
        level: 1,
        currentXp: 0,
        xpToNextLevel: 100,
        totalXpEarned: 0,
      );
      final result = svc.addXp(
        user: user,
        amount: 215,
        previousLongestStreak: 0,
      );
      expect(result.levelsGained, 2);
      expect(result.profile.level, 3);
      expect(result.profile.currentXp, 0);
    });

    test('returns the same profile for non-positive amounts', () {
      final user = UserProfile().copyWith(currentXp: 50, totalXpEarned: 50);
      final result = svc.addXp(
        user: user,
        amount: 0,
        previousLongestStreak: 0,
      );
      expect(result.profile, same(user));
      expect(result.levelsGained, 0);
      expect(result.newAchievements, isEmpty);
    });

    test('preserves totalXpEarned across level-ups', () {
      final user = UserProfile().copyWith(
        level: 1,
        currentXp: 0,
        xpToNextLevel: 100,
        totalXpEarned: 200,
      );
      final result = svc.addXp(
        user: user,
        amount: 100,
        previousLongestStreak: 0,
      );
      expect(result.profile.totalXpEarned, 300);
      expect(result.profile.level, 2);
    });
  });

  group('XpService.recomputeFromTotalXp', () {
    test('returns level 1 for a user with no XP', () {
      final user = UserProfile().copyWith(totalXpEarned: 0, level: 5);
      final result = svc.recomputeFromTotalXp(user);
      expect(result.profile.level, 1);
      expect(result.demoted, true);
    });

    test('recomputes level after a large XP loss', () {
      // Pretend the user had 1000 XP (about level 7) and lost 50% → 500 XP.
      // 500 XP should land in the level-5 bucket: 100+115+130+145 = 490,
      // so level 5 with 10 XP into that level (next at 160).
      final user = UserProfile().copyWith(
        totalXpEarned: 500,
        level: 7,
        currentXp: 0,
        xpToNextLevel: 0,
      );
      final result = svc.recomputeFromTotalXp(user);
      expect(result.profile.level, 5);
      expect(result.profile.currentXp, 10);
      expect(result.demoted, true);
    });

    test('does not demote when total XP still fits the original level', () {
      final user = UserProfile().copyWith(totalXpEarned: 200, level: 1);
      final result = svc.recomputeFromTotalXp(user);
      // 200 XP = 100 (lvl1) + 100 (lvl2 cumulative), so level 2 with 0 XP.
      expect(result.profile.level, 2);
      expect(result.demoted, false);
    });
  });

  group('XpService.xpForLevel', () {
    test('returns the table value', () {
      expect(svc.xpForLevel(1), 100);
      expect(svc.xpForLevel(10), 100 + 9 * 15);
    });
  });
}
