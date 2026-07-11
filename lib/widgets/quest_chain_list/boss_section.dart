import 'package:flutter/material.dart';
import '../../models/boss.dart';
import '../../theme/colors.dart';

/// A prominent card showing the active boss quest or inviting the user to
/// start a boss fight.
class BossSection extends StatelessWidget {
  final BossQuest? boss;
  final int bossCurrentHealth;
  final VoidCallback onTap;

  const BossSection({
    super.key,
    required this.boss,
    required this.bossCurrentHealth,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final b = boss;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: b != null
                ? [AppColors.healthRed.withValues(alpha: 0.3), AppColors.healthRed.withValues(alpha: 0.1)]
                : [AppColors.levelPurple.withValues(alpha: 0.2), AppColors.levelPurple.withValues(alpha: 0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: b != null
                ? AppColors.healthRed.withValues(alpha: 0.5)
                : AppColors.levelPurple.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: b != null
                        ? AppColors.healthRed.withValues(alpha: 0.2)
                        : AppColors.levelPurple.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.sports_mma,
                    color: b != null ? AppColors.healthRed : AppColors.levelPurple,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '⚔️ Boss Quests',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        b != null
                            ? 'Fight: ${b.name}'
                            : 'Challenge powerful bosses for big rewards',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: b != null ? AppColors.healthRed : AppColors.levelPurple,
                ),
              ],
            ),
            if (b != null)
              _buildActiveBossContent(b, isDark)
            else
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Start fighting now — each quest you complete deals damage!',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveBossContent(BossQuest b, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: bossCurrentHealth / b.maxHealth,
            minHeight: 8,
            backgroundColor: AppColors.healthRed.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation(AppColors.healthRed),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$bossCurrentHealth / ${b.maxHealth} HP',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.healthRed,
              ),
            ),
            Text(
              '🏆 ${b.xpReward} XP  💰 ${b.goldReward}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.xpGold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
