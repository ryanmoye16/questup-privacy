import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// Productivity insights card with avg completion rate, best day, best streak, and total completions.
class ProductivityInsights extends StatelessWidget {
  final int avgRate;
  final int bestDayIndex;
  final int longestStreak;
  final int totalCompletions;

  const ProductivityInsights({
    super.key,
    required this.avgRate,
    required this.bestDayIndex,
    required this.longestStreak,
    required this.totalCompletions,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.limeGreen.withValues(alpha: 0.15), AppColors.limeGreen.withValues(alpha: 0.05)]
              : [AppColors.limeGreen.withValues(alpha: 0.1), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights, color: AppColors.limeGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'Productivity Insights',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.forTextPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildInsightItem(
                  context: context,
                  icon: Icons.calendar_today,
                  value: '$avgRate%',
                  label: 'Avg. Completion',
                  color: _getInsightColor(avgRate),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInsightItem(
                  context: context,
                  icon: Icons.star,
                  value: dayNames[bestDayIndex],
                  label: 'Most Productive',
                  color: AppColors.xpGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInsightItem(
                  context: context,
                  icon: Icons.local_fire_department,
                  value: '$longestStreak days',
                  label: 'Best Streak',
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInsightItem(
                  context: context,
                  icon: Icons.check_circle,
                  value: '$totalCompletions',
                  label: 'All-Time Done',
                  color: AppColors.cyan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem({
    required BuildContext context,
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.forTextSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getInsightColor(int rate) {
    if (rate >= 80) return AppColors.limeGreen;
    if (rate >= 50) return AppColors.xpGold;
    if (rate >= 30) return Colors.orange;
    return AppColors.healthRed;
  }
}
