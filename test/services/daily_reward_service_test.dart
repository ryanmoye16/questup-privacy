import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/models/rewards.dart';
import 'package:questup/services/profile/daily_reward_service.dart';

void main() {
  const service = DailyRewardService();

  group('DailyRewardService.claimToday', () {
    test('returns reward when no previous claim (lastClaimedDate is null)', () {
      final user = UserProfile(
        dailyRewardProgress: const DailyRewardProgress(),
      );
      final result = service.claimToday(user: user);
      expect(result.claimed, true);
      expect(result.reward, isNotNull);
      expect(result.profile.gold, user.gold + result.reward!.goldAmount);
      expect(result.profile.dailyRewardProgress.totalLifetimeClaims, 1);
      expect(result.profile.dailyRewardProgress.currentStreak, 1);
    });

    test('returns no reward when already claimed today', () {
      final user = UserProfile(
        dailyRewardProgress: DailyRewardProgress(
          lastClaimedDate: DateTime.now(),
          currentStreak: 5,
          totalLifetimeClaims: 5,
        ),
      );
      final result = service.claimToday(user: user);
      expect(result.claimed, false);
      expect(result.reward, isNull);
      expect(result.profile.dailyRewardProgress.currentStreak, 5);
      expect(result.profile.dailyRewardProgress.totalLifetimeClaims, 5);
    });

    test('returns reward when last claimed yesterday (streak continues)', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final user = UserProfile(
        gold: 50,
        dailyRewardProgress: DailyRewardProgress(
          currentStreak: 3,
          lastClaimedDate: yesterday,
          totalLifetimeClaims: 3,
        ),
      );
      final result = service.claimToday(user: user);
      expect(result.claimed, true);
      // Streak 3 + 1 = day 4 reward (100 gold)
      expect(result.reward!.day, 4);
      expect(result.reward!.goldAmount, 100);
      expect(result.profile.gold, 150);
      expect(result.profile.dailyRewardProgress.currentStreak, 4);
      expect(result.profile.dailyRewardProgress.totalLifetimeClaims, 4);
    });

    test('resets streak to 1 when streak is broken (missed a day)', () {
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      final user = UserProfile(
        gold: 0,
        dailyRewardProgress: DailyRewardProgress(
          currentStreak: 10,
          lastClaimedDate: twoDaysAgo,
          totalLifetimeClaims: 10,
        ),
      );
      final result = service.claimToday(user: user);
      // Streak broken → effectiveStreak = 0 → reward for day 1
      expect(result.claimed, true);
      expect(result.reward!.day, 1);
      expect(result.reward!.goldAmount, 50);
      expect(result.profile.dailyRewardProgress.currentStreak, 1);
    });

    test('returns no reward when streak exceeds all defined reward days', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final user = UserProfile(
        dailyRewardProgress: DailyRewardProgress(
          currentStreak: 28, // day 29 would be out of range
          lastClaimedDate: yesterday,
          totalLifetimeClaims: 28,
        ),
      );
      final result = service.claimToday(user: user);
      expect(result.claimed, false);
      expect(result.reward, isNull);
    });

    test('supports custom now parameter', () {
      final pastDate = DateTime(2025, 1, 1);
      final user = UserProfile(
        dailyRewardProgress: const DailyRewardProgress(),
      );
      final result = service.claimToday(user: user, now: pastDate);
      expect(result.claimed, true);
      expect(result.reward!.day, 1);
      expect(result.profile.dailyRewardProgress.lastClaimedDate, pastDate);
    });
  });

  group('DailyRewardClaim', () {
    test('claimed is true when reward is non-null', () {
      final claim = DailyRewardClaim(
        profile: UserProfile(),
        reward: DailyRewardSystem.rewards.first,
      );
      expect(claim.claimed, true);
    });

    test('claimed is false when reward is null', () {
      final claim = DailyRewardClaim(
        profile: UserProfile(),
        reward: null,
      );
      expect(claim.claimed, false);
    });
  });

  group('DailyReward.getters', () {
    test('goldAmount returns amount for gold-type reward', () {
      const reward = DailyReward(day: 1, type: 'gold', amount: 50, emoji: '💰');
      expect(reward.goldAmount, 50);
    });

    test('goldAmount returns 0 for non-gold reward', () {
      const reward = DailyReward(day: 5, type: 'gems', amount: 5, emoji: '💎');
      expect(reward.goldAmount, 0);
    });

    test('xpAmount returns amount~/4 for gold reward', () {
      const reward = DailyReward(day: 1, type: 'gold', amount: 50, emoji: '💰');
      expect(reward.xpAmount, 12); // 50 ~/ 4
    });

    test('xpAmount returns amount*50 for special reward', () {
      const reward = DailyReward(day: 7, type: 'special', amount: 1, emoji: '🎁');
      expect(reward.xpAmount, 50);
    });
  });

  group('DailyRewardSystem', () {
    test('has 28 rewards in the cycle', () {
      expect(DailyRewardSystem.rewards.length, 28);
    });

    test('rewards have unique days', () {
      final days = DailyRewardSystem.rewards.map((r) => r.day).toSet();
      expect(days.length, 28);
    });

    test('getRewardForDay returns correct reward', () {
      final reward = DailyRewardSystem.getRewardForDay(7);
      expect(reward, isNotNull);
      expect(reward!.day, 7);
      expect(reward.type, 'special');
    });

    test('getRewardForDay returns null for unknown day', () {
      expect(DailyRewardSystem.getRewardForDay(999), isNull);
    });
  });

  group('DailyRewardProgress', () {
    test('canClaimToday is true when lastClaimedDate is null', () {
      const progress = DailyRewardProgress();
      expect(progress.canClaimToday, true);
    });

    test('isStreakBroken is true when lastClaimedDate is null', () {
      const progress = DailyRewardProgress();
      expect(progress.isStreakBroken, true);
    });

    test('isStreakBroken is true when lastClaimedDate is not yesterday', () {
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      final progress = DailyRewardProgress(lastClaimedDate: twoDaysAgo);
      expect(progress.isStreakBroken, true);
    });

    test('isStreakBroken is false when lastClaimedDate is yesterday', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final progress = DailyRewardProgress(lastClaimedDate: yesterday);
      expect(progress.isStreakBroken, false);
    });
  });
}
