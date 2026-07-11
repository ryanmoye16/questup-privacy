import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/habit_provider.dart';
import '../../services/premium_service.dart';
import '../../theme/colors.dart';
import '../icons/icons.dart';
import '../stat_tile.dart';

/// Three-up row: today's completion %, best streak, active habit count.
/// The third tile shows a lock icon for free users at the habit limit.
class QuickStatsRow extends StatelessWidget {
  const QuickStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final completionRate = context.select<HabitProvider, int>((p) => p.getCompletionRate());
    final totalStreak = context.select<HabitProvider, int>((p) => p.getTotalStreak());
    final activeHabitCount = context.select<HabitProvider, int>((p) => p.activeHabitCount);
    final isAtLimit = context.select<HabitProvider, bool>((p) => p.isAtHabitLimit);

    return Row(
      children: [
        Expanded(
          child: StatTile(
            icon: TrophyIcon(size: 26, primaryColor: AppColors.limeGreen),
            value: '$completionRate%',
            label: 'Today',
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatTile(
            icon: StreakFireIcon(size: 26, primaryColor: AppColors.streakFire),
            value: '$totalStreak',
            label: 'Best Streak',
            color: AppColors.streakFire,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Consumer<PremiumService>(
            builder: (context, premium, child) {
              final atLimit = !premium.isPremium && isAtLimit;
              return StatTile(
                icon: Stack(
                  children: [
                    QuestIcon(
                      size: 26,
                      primaryColor: AppColors.cyan,
                      accentColor: AppColors.levelPurple,
                    ),
                    if (atLimit)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Icon(Icons.lock, size: 10, color: AppColors.forTextSecondary(context)),
                      ),
                  ],
                ),
                value: '$activeHabitCount',
                label: 'Active',
                color: AppColors.cyan,
              );
            },
          ),
        ),
      ],
    );
  }
}
