import 'package:flutter/material.dart';
import '../../models/quest_chain.dart';
import '../../theme/colors.dart';

/// A card showing an active quest chain with progress bar.
class ActiveQuestCard extends StatelessWidget {
  final QuestChain quest;
  final VoidCallback onTap;

  const ActiveQuestCard({
    super.key,
    required this.quest,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(quest.icon, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quest.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${quest.currentStep}/${quest.steps.length} steps • ${quest.daysRemaining} days left',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: isDark ? Colors.white70 : AppColors.textSecondary),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: quest.progress,
                minHeight: 6,
                backgroundColor: AppColors.limeGreen.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation(AppColors.limeGreen),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(quest.progress * 100).round()}% complete',
                  style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : AppColors.textSecondary),
                ),
                Row(
                  children: [
                    Icon(Icons.star, size: 14, color: AppColors.xpGold),
                    const SizedBox(width: 2),
                    Text(
                      '${quest.totalXpReward} XP',
                      style: TextStyle(fontSize: 11, color: AppColors.xpGold),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
