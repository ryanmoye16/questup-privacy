import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/boss.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/profile/health_service.dart';

void main() {
  final svc = HealthService();

  group('HealthService.applyDamage', () {
    test('reduces health by amount', () {
      final user = UserProfile().copyWith(health: 80, maxHealth: 100);
      final result = svc.applyDamage(user: user, amount: 20);
      expect(result.profile.health, 60);
      expect(result.deathResult, isNull);
    });

    test('clamps to 0 and triggers death penalty', () {
      // When health drops to 0 the death penalty fires, which restores
      // health to maxHealth. So the post-condition is health == maxHealth
      // plus a non-null deathResult.
      final user = UserProfile().copyWith(health: 10, maxHealth: 100);
      final result = svc.applyDamage(user: user, amount: 50);
      expect(result.profile.health, 100);
      expect(result.deathResult, isNotNull);
    });

    test('returns no death result for non-positive damage', () {
      final user = UserProfile().copyWith(health: 50, maxHealth: 100);
      final result = svc.applyDamage(user: user, amount: 0);
      expect(result.deathResult, isNull);
      expect(result.profile.health, 50);
    });
  });

  group('HealthService.applyDeathPenalty', () {
    test('strips 25% of total XP and 50% of gold', () {
      final user = UserProfile().copyWith(
        level: 5,
        totalXpEarned: 1000,
        gold: 200,
        health: 0,
        maxHealth: 100,
      );
      final result = svc.applyDeathPenalty(user);
      expect(result.deathResult.xpLost, 250);
      expect(result.deathResult.goldLost, 100);
      expect(result.profile.totalXpEarned, 750);
      expect(result.profile.gold, 100);
    });

    test('demotes at least 2 levels', () {
      final user = UserProfile().copyWith(
        level: 10,
        totalXpEarned: 1500, // comfortably level 9+
        gold: 0,
        health: 0,
        maxHealth: 100,
      );
      final result = svc.applyDeathPenalty(user);
      // Floor = 8; recompute from 1500 - 375 (25%) = 1125 should also
      // be around level 8 (100+115+130+145+160+175+190 = 1015; next 205 → 1220).
      expect(result.profile.level, lessThanOrEqualTo(8));
      expect(result.deathResult.leveledDown, true);
    });

    test('resets longest streak to 0', () {
      final user = UserProfile().copyWith(
        longestStreak: 42,
        totalXpEarned: 1000,
        gold: 0,
        health: 0,
        maxHealth: 100,
      );
      final result = svc.applyDeathPenalty(user);
      expect(result.profile.longestStreak, 0);
      expect(result.deathResult.streakLost, 42);
    });

    test('wipes active boss', () {
      final user = UserProfile().copyWith(
        bossProgress: const UserBossProgress(
          activeBossId: 'goblin',
          bossCurrentHealth: 30,
        ),
        totalXpEarned: 1000,
        gold: 0,
        health: 0,
        maxHealth: 100,
      );
      final result = svc.applyDeathPenalty(user);
      expect(result.profile.bossProgress.activeBossId, isNull);
      expect(result.profile.bossProgress.bossCurrentHealth, 0);
      expect(result.deathResult.bossWiped, true);
    });

    test('bossWiped is false if no active boss', () {
      final user = UserProfile().copyWith(
        bossProgress: const UserBossProgress(activeBossId: null),
        totalXpEarned: 1000,
        gold: 0,
        health: 0,
        maxHealth: 100,
      );
      final result = svc.applyDeathPenalty(user);
      expect(result.deathResult.bossWiped, false);
    });

    test('restores health to maxHealth on death', () {
      final user = UserProfile().copyWith(
        health: 0,
        maxHealth: 150,
        totalXpEarned: 0,
        gold: 0,
      );
      final result = svc.applyDeathPenalty(user);
      expect(result.profile.health, 150);
    });
  });

  group('HealthService.heal / useMana / restoreMana / fullRestore', () {
    test('heal clamps to maxHealth', () {
      final user = UserProfile().copyWith(health: 90, maxHealth: 100);
      expect(svc.heal(user: user, amount: 50).health, 100);
    });

    test('useMana clamps to 0', () {
      final user = UserProfile().copyWith(mana: 10, maxMana: 100);
      expect(svc.useMana(user: user, amount: 50).mana, 0);
    });

    test('restoreMana sets mana to maxMana', () {
      final user = UserProfile().copyWith(mana: 5, maxMana: 80);
      expect(svc.restoreMana(user).mana, 80);
    });

    test('fullRestore sets both to max', () {
      final user = UserProfile().copyWith(
        health: 10,
        mana: 10,
        maxHealth: 100,
        maxMana: 80,
      );
      final restored = svc.fullRestore(user);
      expect(restored.health, 100);
      expect(restored.mana, 80);
    });
  });
}
