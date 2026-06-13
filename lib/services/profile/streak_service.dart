import '../../models/models.dart';

/// Pure logic for streak tracking and streak-tier awards.
///
/// Stateless: every method takes a `UserProfile` and returns a new one
/// (or a result tuple). The orchestrating `UserProvider` is responsible
/// for persistence and `notifyListeners()`.
class StreakService {
  const StreakService();

  /// Update longest streak if the new value is higher. Returns the new
  /// profile and a flag indicating whether the value actually changed.
  StreakUpdateResult updateLongestStreak({
    required UserProfile user,
    required int streak,
  }) {
    if (streak <= user.longestStreak) {
      return StreakUpdateResult(profile: user, changed: false);
    }
    return StreakUpdateResult(
      profile: user.copyWith(longestStreak: streak),
      changed: true,
    );
  }

  /// Award the highest streak tier the user has just reached. Iterates the
  /// tiers in reverse so the highest eligible tier wins (not the lowest).
  /// Returns the new profile and the awarded tier name, or null if no
  /// new tier was reached.
  StreakTierAward awardStreakTierIfEligible({
    required UserProfile user,
    required int newStreak,
  }) {
    for (final tier in StreakTier.values.reversed) {
      if (newStreak >= tier.requiredDays &&
          !user.streakTiers.contains(tier.name)) {
        final updated = user.copyWith(
          streakTiers: [...user.streakTiers, tier.name],
        );
        return StreakTierAward(profile: updated, awardedTierName: tier.name);
      }
    }
    return StreakTierAward(profile: user, awardedTierName: null);
  }

  /// Record the date when missed-habit damage was last applied. Used to
  /// enforce the once-per-day damage cap.
  UserProfile recordMissedHabitDamageDate({
    required UserProfile user,
    required DateTime date,
  }) {
    return user.copyWith(lastMissedHabitDamageDate: date);
  }
}

class StreakUpdateResult {
  final UserProfile profile;
  final bool changed;
  const StreakUpdateResult({required this.profile, required this.changed});
}

class StreakTierAward {
  final UserProfile profile;
  final String? awardedTierName;
  const StreakTierAward({required this.profile, required this.awardedTierName});
}
