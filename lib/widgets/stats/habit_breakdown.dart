import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// Habit breakdown card showing counts for Daily, Weekly, and To-Do habits.
class HabitBreakdown extends StatelessWidget {
  final int dailyCount;
  final int weeklyCount;
  final int todosCount;

  const HabitBreakdown({
    super.key,
    required this.dailyCount,
    required this.weeklyCount,
    required this.todosCount,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = dailyCount + weeklyCount + todosCount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Habit Breakdown',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.forTextPrimary(context),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildBreakdownItem(context, 'Daily', dailyCount, AppColors.limeGreen, total),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBreakdownItem(context, 'Weekly', weeklyCount, AppColors.cyan, total),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBreakdownItem(context, 'To-Do', todosCount, AppColors.levelPurple, total),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem(BuildContext context, String label, int count, Color color, int total) {
    final percentage = total > 0 ? (count / total * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.forTextSecondary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$percentage%',
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
