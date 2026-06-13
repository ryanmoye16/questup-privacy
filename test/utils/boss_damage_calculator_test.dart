import 'package:flutter_test/flutter_test.dart';
import 'package:questup/utils/boss_damage_calculator.dart';
import 'package:questup/models/boss.dart';

void main() {
  group('BossDamageCalculator.damage', () {
    test('returns base damage alone at level 1 with no equipment', () {
      expect(
        BossDamageCalculator.damage(userLevel: 1, equipmentStrength: 0),
        12,
      );
    });

    test('scales linearly with level', () {
      expect(
        BossDamageCalculator.damage(userLevel: 10, equipmentStrength: 0),
        30,
      );
      expect(
        BossDamageCalculator.damage(userLevel: 20, equipmentStrength: 0),
        50,
      );
    });

    test('adds half the equipment strength, rounded', () {
      expect(
        BossDamageCalculator.damage(userLevel: 1, equipmentStrength: 10),
        12 + 5,
      );
      expect(
        BossDamageCalculator.damage(userLevel: 1, equipmentStrength: 11),
        12 + 6, // 11 * 0.5 = 5.5, rounds to 6
      );
    });

    test('matches the prior in-line formula at user_provider.dart:478', () {
      // The user-provider formula was 10 + level*2 + (strength*0.5).round().
      // We assert equivalence for a few representative inputs.
      int legacy(int level, int strength) =>
          10 + level * 2 + (strength * 0.5).round();
      for (final lvl in [1, 5, 10, 25, 50, 99]) {
        for (final str in [0, 3, 10, 25, 100]) {
          final expected = legacy(lvl, str);
          final actual =
              BossDamageCalculator.damage(userLevel: lvl, equipmentStrength: str);
          expect(actual, expected,
              reason: 'lvl=$lvl str=$str expected=$expected actual=$actual');
        }
      }
    });
  });

  group('BossDamageCalculator.apply', () {
    const boss = BossQuest(
      id: 'test',
      name: 'Test Boss',
      description: 'A test boss',
      icon: '🧪',
      maxHealth: 100,
      damagePerTick: 5,
      xpReward: 50,
      goldReward: 25,
      requiredLevel: 1,
    );

    test('returns new health and defeated=false when damage does not kill', () {
      final result = BossDamageCalculator.apply(
        currentBossHealth: 80,
        damageDealt: 20,
        boss: boss,
      );
      expect(result.newHealth, 60);
      expect(result.defeated, false);
    });

    test('returns defeated=true when health drops to 0', () {
      final result = BossDamageCalculator.apply(
        currentBossHealth: 30,
        damageDealt: 30,
        boss: boss,
      );
      expect(result.newHealth, 0);
      expect(result.defeated, true);
    });

    test('clamps negative results to 0 (overkill damage)', () {
      final result = BossDamageCalculator.apply(
        currentBossHealth: 5,
        damageDealt: 1000,
        boss: boss,
      );
      expect(result.newHealth, 0);
      expect(result.defeated, true);
    });

    test('returns 0 damage → no change', () {
      final result = BossDamageCalculator.apply(
        currentBossHealth: 50,
        damageDealt: 0,
        boss: boss,
      );
      expect(result.newHealth, 50);
      expect(result.defeated, false);
    });
  });
}
