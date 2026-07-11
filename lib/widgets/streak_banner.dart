import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../models/models.dart';
import '../theme/colors.dart';
import 'icons/icons.dart';

class StreakBanner extends StatelessWidget {
  const StreakBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final longestStreak = context.select<HabitProvider, int>((p) => p.getTotalStreak());
    final earnedTiers = context.select<UserProvider, List<StreakTier>>((p) =>
        p.streakTiers
            .map((name) {
              try {
                return StreakTier.values.firstWhere((t) => t.name == name);
              } catch (_) {
                return null;
              }
            })
            .whereType<StreakTier>()
            .toList());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.streakFire.withValues(alpha: 0.15),
            AppColors.streakFire.withValues(alpha: 0.05),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.streakFire.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.streakFire.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const StreakFireIcon(size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  longestStreak > 0 ? '$longestStreak Day Streak!' : 'No active streak',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: longestStreak > 0 ? AppColors.streakFire : AppColors.textSecondary,
                  ),
                ),
                if (earnedTiers.isNotEmpty)
                  Text(
                    earnedTiers.map((t) => t.emoji).join(' '),
                    style: const TextStyle(fontSize: 14),
                  )
                else
                  Text(
                    longestStreak > 0
                        ? 'Keep it going! Don\'t break the chain.'
                        : 'Complete a quest to start a streak!',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.forTextSecondary(context),
                    ),
                  ),
              ],
            ),
          ),
          if (earnedTiers.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.xpGold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    earnedTiers.last.emoji,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    earnedTiers.last.displayName,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.xpGold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
