import 'package:flutter/material.dart';
import '../../models/boss.dart';
import '../../theme/colors.dart';
import '../../utils/boss_damage_calculator.dart';

/// Displays the currently-active boss: name, icon, description,
/// health bar, rewards, and an Attack button. Extracted from
/// `boss_quest_screen.dart` so the screen's `build` method stays
/// focused on composition.
class ActiveBossCard extends StatelessWidget {
  const ActiveBossCard({
    super.key,
    required this.boss,
    required this.bossProgress,
    required this.userLevel,
    required this.equipmentStrength,
    required this.onAttack,
  });

  final BossQuest boss;
  final UserBossProgress bossProgress;
  final int userLevel;
  final int equipmentStrength;
  final VoidCallback onAttack;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final healthPercent =
        (bossProgress.bossCurrentHealth / boss.maxHealth).clamp(0.0, 1.0);
    final damage = BossDamageCalculator.damage(
      userLevel: userLevel,
      equipmentStrength: equipmentStrength,
    );

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.healthRed.withValues(alpha: 0.15),
            AppColors.healthRed.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.healthRed.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        children: [
          _buildHeader(boss, isDark),
          const SizedBox(height: 20),
          _buildHealthBar(boss, bossProgress, healthPercent, isDark),
          const SizedBox(height: 16),
          _buildRewardsRow(boss, isDark),
          const SizedBox(height: 20),
          _buildAttackButton(damage),
        ],
      ),
    );
  }

  Widget _buildHeader(BossQuest boss, bool isDark) {
    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.healthRed.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(boss.icon, style: const TextStyle(fontSize: 40)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                boss.name,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                boss.description,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.textWarmSecondaryLight
                      : AppColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHealthBar(
    BossQuest boss,
    UserBossProgress bossProgress,
    double healthPercent,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Boss Health',
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppColors.textWarmSecondaryLight
                    : AppColors.textSecondary,
              ),
            ),
            Text(
              '${bossProgress.bossCurrentHealth}/${boss.maxHealth}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.healthRed,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.healthRed.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: healthPercent,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.healthRed,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRewardsRow(BossQuest boss, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.fireAmber.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStat('⚔️ Damage/Day', '${boss.damagePerTick}', isDark),
          Container(width: 1, height: 30, color: Colors.grey.withValues(alpha: 0.3)),
          _buildStat('💰 Reward', '${boss.goldReward}', isDark),
          Container(width: 1, height: 30, color: Colors.grey.withValues(alpha: 0.3)),
          _buildStat('⭐ XP', '${boss.xpReward}', isDark),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark
                ? AppColors.textWarmSecondaryLight
                : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildAttackButton(int damage) {
    return ElevatedButton(
      onPressed: onAttack,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.healthRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('⚔️', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Text(
            'Attack! (Deal $damage damage)',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
