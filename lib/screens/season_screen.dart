import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/achievements.dart';
import '../models/models.dart';
import '../providers/user_provider.dart';
import '../services/season_service.dart';
import '../theme/colors.dart';

class SeasonScreen extends StatelessWidget {
  const SeasonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final seasonService = context.watch<SeasonService>();
    final season = seasonService.currentSeasonDefinition;
    final seasonColor = _parseColor(season.themeColor);
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Text(season.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Text(season.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.forTextPrimary(context),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Season progress card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    seasonColor.withValues(alpha: 0.2),
                    seasonColor.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: seasonColor.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    season.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.forTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Season Progress',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.forTextSecondary(context),
                        ),
                      ),
                      Text(
                        '${season.progressPercent.round()}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: seasonColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: season.progressPercent / 100,
                      minHeight: 8,
                      backgroundColor: seasonColor.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(seasonColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${season.daysRemaining} days remaining',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.forTextSecondary(context),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Season achievements section
            Text(
              'Season Achievements',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.forTextPrimary(context),
              ),
            ),
            const SizedBox(height: 12),
            if (season.seasonAchievements.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No season achievements yet.',
                    style: TextStyle(color: AppColors.forTextSecondary(context)),
                  ),
                ),
              )
            else
              ...season.seasonAchievements.map((achId) {
                final ach = AchievementDefinitions.getById(achId);
                if (ach == null) return const SizedBox.shrink();
                final unlocked = userProvider.achievements.contains(achId);
                return _buildSeasonAchievementTile(context, ach, unlocked, seasonColor);
              }),

            const SizedBox(height: 28),

            // Streak tiers section
            Text(
              'Streak Tiers',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.forTextPrimary(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Earned tiers are kept forever, even after a streak breaks.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.forTextSecondary(context),
              ),
            ),
            const SizedBox(height: 12),
            ...StreakTier.values.map((tier) {
              final earned = userProvider.streakTiers.contains(tier.name);
              return _buildStreakTierTile(context, tier, earned);
            }),

            const SizedBox(height: 28),

            // Titles section
            Text(
              'Titles',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.forTextPrimary(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Titles are earned by reaching certain levels.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.forTextSecondary(context),
              ),
            ),
            const SizedBox(height: 12),
            ...UserTitle.values.map((title) {
              final currentTitle = userProvider.title;
              final isActive = title == currentTitle;
              final levelReq = _getTitleLevelReq(title);
              return _buildTitleTile(context, title, isActive, levelReq);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSeasonAchievementTile(
      BuildContext context, Achievement ach, bool unlocked, Color seasonColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unlocked
            ? seasonColor.withValues(alpha: 0.1)
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked
              ? seasonColor.withValues(alpha: 0.4)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Text(ach.icon, style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ach.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: unlocked
                        ? AppColors.forTextPrimary(context)
                        : AppColors.forTextSecondary(context),
                  ),
                ),
                Text(
                  ach.description,
                  style: TextStyle(fontSize: 12, color: AppColors.forTextSecondary(context)),
                ),
              ],
            ),
          ),
          if (unlocked)
            Icon(Icons.check_circle, color: seasonColor, size: 22)
          else
            Icon(Icons.lock_outline,
                color: AppColors.forTextSecondary(context).withValues(alpha: 0.4), size: 22),
        ],
      ),
    );
  }

  Widget _buildStreakTierTile(BuildContext context, StreakTier tier, bool earned) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: earned
            ? AppColors.streakFire.withValues(alpha: 0.1)
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: earned
              ? AppColors.streakFire.withValues(alpha: 0.4)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Text(tier.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tier.displayName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: earned ? AppColors.forTextPrimary(context) : AppColors.forTextSecondary(context),
                  ),
                ),
                Text(
                  '${tier.requiredDays}-day streak',
                  style: TextStyle(fontSize: 12, color: AppColors.forTextSecondary(context)),
                ),
              ],
            ),
          ),
          if (earned)
            Icon(Icons.emoji_events, color: AppColors.xpGold, size: 22)
          else
            Icon(Icons.lock_outline,
                color: AppColors.forTextSecondary(context).withValues(alpha: 0.4), size: 22),
        ],
      ),
    );
  }

  Widget _buildTitleTile(BuildContext context, UserTitle title, bool isActive, int levelReq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.xpGold.withValues(alpha: 0.1)
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive
              ? AppColors.xpGold.withValues(alpha: 0.4)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Text(title.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title.displayName,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color:
                            isActive ? AppColors.forTextPrimary(context) : AppColors.forTextSecondary(context),
                      ),
                    ),
                    if (isActive) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.xpGold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Active',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: AppColors.xpGold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  'Reach level $levelReq',
                  style: TextStyle(fontSize: 12, color: AppColors.forTextSecondary(context)),
                ),
              ],
            ),
          ),
          if (isActive)
            Icon(Icons.star, color: AppColors.xpGold, size: 22)
          else
            Icon(Icons.lock_outline,
                color: AppColors.forTextSecondary(context).withValues(alpha: 0.4), size: 22),
        ],
      ),
    );
  }

  int _getTitleLevelReq(UserTitle title) {
    switch (title) {
      case UserTitle.apprentice:  return 1;
      case UserTitle.adventurer:  return 10;
      case UserTitle.veteran:      return 25;
      case UserTitle.legend:       return 50;
      case UserTitle.immortal:    return 100;
    }
  }

  Color _parseColor(String hex) {
    try {
      final clean = hex.replaceFirst('#', '');
      return Color(int.parse('FF$clean', radix: 16));
    } catch (_) {
      return AppColors.limeGreen;
    }
  }
}
