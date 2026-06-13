import '../models/boss.dart';
import '../models/inventory.dart';
import '../constants/game_balance.dart';

/// Single source of truth for boss damage calculation.
///
/// Used by both habit completion (`UserProvider.damageActiveBoss`) and the
/// manual "Attack!" button on the boss quest screen, so the two paths can
/// never disagree.
class BossDamageCalculator {
  BossDamageCalculator._();

  /// Damage dealt to the active boss on habit completion / attack.
  ///
  /// Formula: `base + (level × levelMultiplier) + (strength × equipmentFactor)`
  static int damage({
    required int userLevel,
    required int equipmentStrength,
  }) {
    final base = GameBalance.bossBaseDamage;
    final levelBonus = userLevel * GameBalance.bossLevelBonusMultiplier;
    final equipmentBonus =
        (equipmentStrength * GameBalance.bossEquipmentStrengthFactor).round();
    return base + levelBonus + equipmentBonus;
  }

  /// Convenience: total strength from a profile's equipped items.
  static int strengthFromEquipment(ItemStats stats) => stats.strength;

  /// Clamp damage into the boss's HP range and report whether the boss
  /// was defeated. Returns the new HP and a `defeated` flag.
  static BossHitResult apply({
    required int currentBossHealth,
    required int damageDealt,
    required BossQuest boss,
  }) {
    final newHealth = (currentBossHealth - damageDealt).clamp(0, boss.maxHealth);
    return BossHitResult(
      newHealth: newHealth,
      defeated: newHealth <= 0,
    );
  }
}

class BossHitResult {
  final int newHealth;
  final bool defeated;
  const BossHitResult({required this.newHealth, required this.defeated});
}
