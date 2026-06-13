import '../../models/models.dart';
import '../../models/rewards.dart';

/// Pure logic for daily reward claims.
///
/// Stateless: every method takes a `UserProfile` and returns a new one
/// (or a result tuple). The orchestrating `UserProvider` is responsible
/// for persistence and `notifyListeners()`.
class DailyRewardService {
  const DailyRewardService();

  /// Claim today's daily reward. Returns the new profile and the reward
  /// given, or null if no reward is claimable today.
  DailyRewardClaim claimToday({required UserProfile user, DateTime? now}) {
    final progress = user.dailyRewardProgress;
    if (!progress.canClaimToday) {
      return DailyRewardClaim(profile: user, reward: null);
    }

    final effectiveStreak =
        progress.isStreakBroken ? 0 : progress.currentStreak;
    final reward = DailyRewardSystem.getRewardForDay(effectiveStreak + 1);
    if (reward == null) {
      return DailyRewardClaim(profile: user, reward: null);
    }

    final claimedAt = now ?? DateTime.now();
    final updated = user.copyWith(
      gold: user.gold + reward.goldAmount,
      dailyRewardProgress: progress.copyWith(
        currentStreak: effectiveStreak + 1,
        lastClaimedDate: claimedAt,
        totalLifetimeClaims: progress.totalLifetimeClaims + 1,
      ),
    );
    return DailyRewardClaim(profile: updated, reward: reward);
  }
}

class DailyRewardClaim {
  final UserProfile profile;
  final DailyReward? reward;
  const DailyRewardClaim({required this.profile, required this.reward});

  bool get claimed => reward != null;
}
