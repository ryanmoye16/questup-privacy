import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/boss.dart';
import '../../providers/user_provider.dart';
import '../../screens/boss_quest_screen.dart';
import '../../theme/colors.dart';

/// Active boss health bar. Renders nothing if no boss is active.
class BossHealthBar extends StatelessWidget {
  const BossHealthBar({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final activeBossId = userProvider.user.bossProgress.activeBossId;
    if (activeBossId == null) return const SizedBox.shrink();

    final boss = BossQuestLibrary.getBossById(activeBossId);
    if (boss == null) return const SizedBox.shrink();

    final currentHealth = userProvider.user.bossProgress.bossCurrentHealth;
    final maxHealth = boss.maxHealth;
    final healthPercent =
        maxHealth > 0 ? (currentHealth / maxHealth).clamp(0.0, 1.0) : 0.0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BossQuestScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.healthRed.withValues(alpha: 0.2),
              AppColors.healthRed.withValues(alpha: 0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.healthRed.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sports_mma, color: AppColors.healthRed, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    boss.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '${currentHealth.toInt()} / $maxHealth',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.healthRed,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: AppColors.healthRed, size: 20),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: healthPercent,
                minHeight: 8,
                backgroundColor: AppColors.healthRed.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation(AppColors.healthRed),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '⚔️ Every quest deals damage!',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),
                Text(
                  '🏆 ${boss.xpReward} XP  💰 ${boss.goldReward}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.xpGold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
