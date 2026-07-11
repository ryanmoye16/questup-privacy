import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../models/achievements.dart';

/// Preview card showing unlocked achievement badges in a wrap layout.
class AchievementsPreview extends StatelessWidget {
  final List<Achievement> unlockedAchievements;

  const AchievementsPreview({
    super.key,
    required this.unlockedAchievements,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                  color: AppColors.forTextPrimary(context),
                ),
              ),
              Text(
                '${unlockedAchievements.length} unlocked',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.forTextSecondary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (unlockedAchievements.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 48,
                      color: AppColors.forTextSecondary(context).withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Complete quests to earn achievements!',
                      style: TextStyle(color: AppColors.forTextSecondary(context)),
                    ),
                  ],
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: unlockedAchievements.take(8).map((a) => _buildAchievementBadge(a)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(Achievement achievement) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.xpGold, AppColors.xpGold.withValues(alpha: 0.8)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(achievement.icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            achievement.name,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textWarmDark,
            ),
          ),
        ],
      ),
    );
  }
}
