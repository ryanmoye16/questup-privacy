import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/user_provider.dart';
import '../../theme/colors.dart';
import '../stat_tile.dart';

/// Three-up row of profile stats: quests done, total completions, best streak.
class ProfileStatsGrid extends StatelessWidget {
  const ProfileStatsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final habitProvider = context.watch<HabitProvider>();
    return Row(
      children: [
        Expanded(
          child: StatTile(
            icon: const Icon(Icons.flag, size: 24),
            value: '${user.totalQuestsCompleted}',
            label: 'Quests Done',
            color: AppColors.limeGreen,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatTile(
            icon: const Icon(Icons.check_circle, size: 24),
            value: '${habitProvider.getTotalCompletions()}',
            label: 'Completions',
            color: AppColors.cyan,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatTile(
            icon: const Icon(Icons.local_fire_department, size: 24),
            value: '${user.longestStreak}',
            label: 'Best Streak',
            color: AppColors.streakFire,
          ),
        ),
      ],
    );
  }
}
