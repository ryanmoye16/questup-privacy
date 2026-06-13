import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/profile/streak_service.dart';

void main() {
  const svc = StreakService();

  group('StreakService.updateLongestStreak', () {
    test('updates when new value is higher', () {
      final user = UserProfile().copyWith(longestStreak: 5);
      final r = svc.updateLongestStreak(user: user, streak: 10);
      expect(r.changed, true);
      expect(r.profile.longestStreak, 10);
    });

    test('does not update when new value is equal or lower', () {
      final user = UserProfile().copyWith(longestStreak: 10);
      expect(
        svc.updateLongestStreak(user: user, streak: 10).changed,
        false,
      );
      expect(
        svc.updateLongestStreak(user: user, streak: 5).changed,
        false,
      );
    });
  });

  group('StreakService.awardStreakTierIfEligible', () {
    test('awards the highest eligible tier (not the lowest)', () {
      final user = UserProfile();
      // 100 days qualifies for keeper, burner, unstoppable, inferno,
      // and legendary. We should award legendary (the highest).
      final r = svc.awardStreakTierIfEligible(user: user, newStreak: 100);
      expect(r.awardedTierName, 'legendary');
      expect(r.profile.streakTiers, ['legendary']);
    });

    test('awards keeper on reaching 7 days', () {
      final user = UserProfile();
      final r = svc.awardStreakTierIfEligible(user: user, newStreak: 7);
      expect(r.awardedTierName, 'keeper');
    });

    test('returns null if no new tier reached', () {
      // Already earned every tier; at 365 days the user has immortal
      // (and all below). The for-loop iterates reversed so it sees
      // immortal first (>= 365 → no, since newStreak is 60), then
      // legendary (>= 100 → no, since 60 < 100), then inferno (>= 60
      // and already in user.streakTiers → skip), then unstoppable
      // (>= 30 and not in streakTiers → AWARD). So this isn't the
      // right test. The right scenario is: earn everything up to
      // inferno (60), then check at 30 days — should re-award
      // unstoppable? No, because unstoppable would already be there.
      // Let's just test "all tiers earned → no award".
      final user = UserProfile().copyWith(
        streakTiers: StreakTier.values.map((t) => t.name).toList(),
      );
      final r = svc.awardStreakTierIfEligible(user: user, newStreak: 7);
      expect(r.awardedTierName, isNull);
    });

    test('does not re-award an existing tier', () {
      final user = UserProfile().copyWith(
        streakTiers: ['keeper'],
      );
      // 14 days = burner (keeper already earned, burner is next).
      final r = svc.awardStreakTierIfEligible(user: user, newStreak: 14);
      expect(r.awardedTierName, 'burner');
      expect(r.profile.streakTiers, ['keeper', 'burner']);
    });
  });

  group('StreakService.recordMissedHabitDamageDate', () {
    test('stores the given date', () {
      final user = UserProfile();
      final date = DateTime(2026, 6, 13);
      final updated =
          svc.recordMissedHabitDamageDate(user: user, date: date);
      expect(updated.lastMissedHabitDamageDate, date);
    });
  });
}
