import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../theme/colors.dart';
import 'custom_icons.dart';

/// Shows today's completion progress as a filled bar with "3/5 done" label.
class DailyProgressBar extends StatelessWidget {
  const DailyProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Consumer<HabitProvider>(
      builder: (context, habitProvider, _) {
        final allHabits = habitProvider.habits
            .where((h) => !h.isArchived && h.shouldShowToday())
            .toList();
        final completed = allHabits.where((h) => habitProvider.isCompletedToday(h.id)).length;
        final total = allHabits.length;
        final percent = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;
        final isComplete = total > 0 && completed == total;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isComplete
                ? AppColors.limeGreen.withValues(alpha: 0.12)
                : (isDark ? AppColors.parchmentCardDark : AppColors.cardBackground),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isComplete
                  ? AppColors.limeGreen.withValues(alpha: 0.4)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: isComplete
                            ? CheckCompleteIcon(size: 16, primaryColor: AppColors.limeGreen)
                            : Icon(
                                Icons.radio_button_unchecked,
                                size: 16,
                                color: isDark ? Colors.white54 : AppColors.textSecondary,
                              ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isComplete ? 'All done for today!' : "Today's Progress",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isComplete
                              ? AppColors.limeGreen
                              : (isDark ? AppColors.textWarmLight : AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '$completed/$total',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isComplete
                          ? AppColors.limeGreen
                          : (isDark ? Colors.white70 : AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percent,
                  minHeight: 6,
                  backgroundColor: AppColors.textSecondary.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isComplete ? AppColors.limeGreen : AppColors.cyan,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
