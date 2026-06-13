import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/achievements.dart';
import '../../providers/user_provider.dart';
import '../../screens/achievements_screen.dart';
import '../../theme/colors.dart';

/// Card showing a wrap of unlocked + first few locked achievements.
/// "View All" pushes the full achievements screen.
class AchievementsCard extends StatelessWidget {
  const AchievementsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final all = AchievementDefinitions.all;
    final unlocked = all.where((a) => user.achievements.contains(a.id)).toList();
    final locked = all.where((a) => !user.achievements.contains(a.id)).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Achievements',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.xpGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${unlocked.length}/${all.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.xpGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (unlocked.isNotEmpty) ...[
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ...unlocked.map(_UnlockedBadge.new),
                ...locked.take(5).map(_LockedBadge.new),
              ],
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AchievementsScreen()),
              ),
              child: Text(
                'View All Achievements',
                style: TextStyle(color: AppColors.limeGreen),
              ),
            ),
          ] else
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 48,
                    color: isDark ? Colors.white24 : AppColors.textSecondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Complete habits to earn achievements!',
                    style: TextStyle(
                      color: isDark
                          ? AppColors.textWarmTertiaryLight
                          : AppColors.textSecondary,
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

class _UnlockedBadge extends StatelessWidget {
  const _UnlockedBadge(this.achievement);

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: achievement.name,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.xpGold.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.xpGold.withValues(alpha: 0.5)),
        ),
        child: Text(achievement.icon, style: const TextStyle(fontSize: 24)),
      ),
    );
  }
}

class _LockedBadge extends StatelessWidget {
  const _LockedBadge(this.achievement);

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${achievement.name} - ${achievement.description}',
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.textSecondary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.lock,
          size: 24,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
