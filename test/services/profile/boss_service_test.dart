import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/models/boss.dart';
import 'package:questup/services/profile/boss_service.dart';

void main() {
  const svc = BossService();

  group('BossService.applyDamage', () {
    test('returns noActiveBoss when there is no active boss', () {
      final user = UserProfile().copyWith(
        bossProgress: const UserBossProgress(),
      );
      final outcome = svc.applyDamage(user: user, equipmentStrength: 0);
      expect(outcome.hasActiveBoss, false);
    });

    test('deals positive damage when boss is alive', () {
      final user = UserProfile().copyWith(
        level: 5,
        bossProgress: const UserBossProgress(
          activeBossId: 'boss_procrastination',
          bossCurrentHealth: 100,
        ),
      );
      final outcome = svc.applyDamage(user: user, equipmentStrength: 0);
      // Damage = 10 + 5*2 = 20, new health 80.
      expect(outcome.damageDealt, 20);
      expect(outcome.bossDefeated, false);
      expect(outcome.profile!.bossProgress.bossCurrentHealth, 80);
    });

    test('marks defeated when health drops to 0 and grants gold', () {
      final user = UserProfile().copyWith(
        level: 1,
        gold: 0,
        bossProgress: const UserBossProgress(
          activeBossId: 'boss_procrastination',
          bossCurrentHealth: 5,
        ),
      );
      final outcome = svc.applyDamage(user: user, equipmentStrength: 0);
      // Damage = 10 + 1*2 = 12, overkill to 0.
      expect(outcome.bossDefeated, true);
      expect(outcome.damageDealt, lessThan(0));
      expect(outcome.profile!.bossProgress.activeBossId, isNull);
      expect(outcome.profile!.bossProgress.bossCurrentHealth, 0);
      expect(outcome.profile!.bossProgress.defeatedBossIds,
          contains('boss_procrastination'));
      // The procrastination demon grants 75 gold.
      expect(outcome.profile!.gold, 75);
    });
  });

  group('BossService.applyCounterAttackTick', () {
    test('returns null when no active boss', () {
      final user = UserProfile().copyWith(
        bossProgress: const UserBossProgress(),
      );
      expect(svc.applyCounterAttackTick(user: user, today: DateTime(2026, 6, 1)),
          isNull);
    });

    test('applies tick damage on a fresh day', () {
      final user = UserProfile().copyWith(
        bossProgress: const UserBossProgress(
          activeBossId: 'boss_procrastination',
          bossCurrentHealth: 100,
        ),
      );
      final tick = svc.applyCounterAttackTick(
        user: user,
        today: DateTime(2026, 6, 1),
      );
      expect(tick, isNotNull);
      expect(tick!.healthLost, 10);
      expect(tick.profile.bossProgress.lastBossDamageTickDate,
          DateTime(2026, 6, 1));
    });

    test('is a no-op on the same day', () {
      var user = UserProfile().copyWith(
        bossProgress: const UserBossProgress(
          activeBossId: 'boss_procrastination',
          bossCurrentHealth: 100,
        ),
      );
      // First call records the tick.
      final first = svc.applyCounterAttackTick(
        user: user,
        today: DateTime(2026, 6, 1, 10, 0),
      );
      expect(first, isNotNull);
      user = first!.profile;
      // Second call on the same day is a no-op.
      final second = svc.applyCounterAttackTick(
        user: user,
        today: DateTime(2026, 6, 1, 23, 59),
      );
      expect(second, isNull);
    });

    test('applies on a different day', () {
      var user = UserProfile().copyWith(
        bossProgress: const UserBossProgress(
          activeBossId: 'boss_procrastination',
          bossCurrentHealth: 100,
        ),
      );
      user = svc
          .applyCounterAttackTick(user: user, today: DateTime(2026, 6, 1))!
          .profile;
      final next = svc.applyCounterAttackTick(
        user: user,
        today: DateTime(2026, 6, 2, 1, 0),
      );
      expect(next, isNotNull);
    });
  });

  group('BossService.startFight', () {
    test('sets active boss and resets HP to maxHealth', () {
      final user = UserProfile();
      const boss = BossQuest(
        id: 'test_boss',
        name: 'Test Boss',
        description: 'Test',
        icon: '🧪',
        maxHealth: 200,
        damagePerTick: 0,
        xpReward: 100,
        goldReward: 50,
        requiredLevel: 1,
      );
      final updated = svc.startFight(user: user, boss: boss);
      expect(updated.bossProgress.activeBossId, 'test_boss');
      expect(updated.bossProgress.bossCurrentHealth, 200);
    });
  });

  group('BossService.mergeBossProgress', () {
    test('replaces active boss + health but preserves old defeated IDs', () {
      final user = UserProfile().copyWith(
        bossProgress: const UserBossProgress(
          defeatedBossIds: ['goblin', 'imp'],
        ),
      );
      const newProgress = UserBossProgress(
        activeBossId: 'dragon',
        bossCurrentHealth: 50,
      );
      final updated =
          svc.mergeBossBossProgressOf(user: user, newProgress: newProgress);
      expect(updated.bossProgress.activeBossId, 'dragon');
      expect(updated.bossProgress.bossCurrentHealth, 50);
      expect(updated.bossProgress.defeatedBossIds, containsAll(['goblin', 'imp']));
    });
  });
}

// Extension to expose a friendly name for the mergeBossProgress test.
extension _BossServiceX on BossService {
  UserProfile mergeBossBossProgressOf({
    required UserProfile user,
    required UserBossProgress newProgress,
  }) =>
      mergeBossProgress(user: user, newProgress: newProgress);
}
