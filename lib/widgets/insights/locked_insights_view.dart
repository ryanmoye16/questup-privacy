import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/colors.dart';
import 'insight_cards.dart';

/// Empty state shown when premium user has no habits yet.
class EmptyInsightsView extends StatelessWidget {
  final bool isDark;

  const EmptyInsightsView({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [AppColors.royalPurple, AppColors.parchmentDark]
                      : [AppColors.parchmentLight, AppColors.parchmentCardLight],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: SvgPicture.asset(
                  'assets/svg/map_icon.svg',
                  colorFilter: ColorFilter.mode(
                    const Color(0xFFFFD700),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'The Tome Awaits',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Complete quests to unlock insights about your patterns and streaks.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            TipCard(
              title: '\u{1F4A1} Tip',
              message: 'Complete at least 5 instances of a habit to start seeing patterns.',
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}

/// Locked (non-premium) state showing basic stats and upsell.
class LockedInsightsView extends StatelessWidget {
  final bool isDark;
  final int todayCompleted;
  final int todayTotal;
  final int totalCompletions;
  final int longestStreak;
  final int completionRate;
  final List<Map<String, dynamic>> weeklySummary;
  final VoidCallback onUpgradeTap;

  const LockedInsightsView({
    super.key,
    required this.isDark,
    required this.todayCompleted,
    required this.todayTotal,
    required this.totalCompletions,
    required this.longestStreak,
    required this.completionRate,
    required this.weeklySummary,
    required this.onUpgradeTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Today\u2019s Progress', isDark),
          const SizedBox(height: 12),
          _buildTodayProgressCard(isDark, todayCompleted, todayTotal),
          const SizedBox(height: 24),
          _buildSectionHeader('Your Stats', isDark),
          const SizedBox(height: 12),
          _buildFreeStatsRow(
            isDark, totalCompletions, longestStreak, completionRate),
          const SizedBox(height: 24),
          _buildSectionHeader('This Week', isDark),
          const SizedBox(height: 12),
          _buildWeeklyOverview(isDark, weeklySummary),
          const SizedBox(height: 24),
          _buildPremiumUpsell(isDark, onUpgradeTap),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
      ),
    );
  }

  Widget _buildFreeStatsRow(
      bool isDark, int totalCompletions, int longestStreak, int rate) {
    return Row(
      children: [
        Expanded(
          child: _buildStatBox(
              isDark, 'Total Done', '$totalCompletions',
              Icons.check_circle, AppColors.limeGreen),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatBox(
              isDark, 'Best Streak', '$longestStreak days',
              Icons.local_fire_department, AppColors.streakFire),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatBox(
              isDark, 'Today', '$rate%', Icons.today, AppColors.cyan),
        ),
      ],
    );
  }

  Widget _buildStatBox(bool isDark, String label, String value,
      IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayProgressCard(
      bool isDark, int completed, int total) {
    final percent = total > 0 ? ((completed / total) * 100).round() : 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.limeGreen.withValues(alpha: 0.15),
            AppColors.limeGreen.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.limeGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completed / $total quests done today',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              Text(
                '$percent%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.limeGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? completed / total : 0,
              minHeight: 8,
              backgroundColor: AppColors.textSecondary.withValues(alpha: 0.2),
              valueColor:
                  const AlwaysStoppedAnimation(AppColors.limeGreen),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyOverview(
      bool isDark, List<Map<String, dynamic>> summary) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (i) {
              final stats =
                  i < summary.length ? summary[i] : <String, dynamic>{'total': 0, 'completed': 0};
              final total = (stats['total'] ?? 0) as int;
              final completed = (stats['completed'] ?? 0) as int;
              final done = total > 0 && completed == total;
              return Column(
                children: [
                  Text(
                    days[i],
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? Colors.white70 : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: done
                          ? AppColors.limeGreen.withValues(alpha: 0.2)
                          : (isDark
                              ? Colors.white10
                              : Colors.grey.withValues(alpha: 0.1)),
                      shape: BoxShape.circle,
                      border:
                          done ? Border.all(color: AppColors.limeGreen) : null,
                    ),
                    child: Center(
                      child: done
                          ? const Icon(Icons.check,
                              size: 14, color: AppColors.limeGreen)
                          : null,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumUpsell(bool isDark, VoidCallback onUpgradeTap) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.levelPurple.withValues(alpha: 0.2),
            AppColors.levelPurple.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.levelPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.psychology,
                  color: AppColors.levelPurple, size: 24),
              const SizedBox(width: 8),
              Text(
                'Deep AI Insights',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Get streak risk forecasts, your Early Bird/Night Owl pattern, '
            'habit group correlations, smart tips, and weekly XP predictions '
            '\u2014 all on-device and private.',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onUpgradeTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.levelPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Unlock with Premium',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
