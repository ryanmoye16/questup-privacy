import 'package:flutter/material.dart';
import '../../models/models.dart' show HabitSchedule, HabitScheduleType;
import '../../theme/colors.dart';

/// A widget for selecting a habit's schedule (e.g., everyday, specific days).
///
/// This is a flexible schedule selector that supports the three schedule
/// types from [HabitScheduleType]: everyday, several days per week,
/// and specific weekdays.
class ScheduleSelector extends StatelessWidget {
  final HabitSchedule schedule;
  final ValueChanged<HabitSchedule> onChanged;

  const ScheduleSelector({
    super.key,
    required this.schedule,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Schedule',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.forTextPrimary(context),
          ),
        ),
        const SizedBox(height: 12),
        _buildScheduleOption(
          context: context,
          type: HabitScheduleType.everyday,
          icon: Icons.calendar_view_week,
          label: 'Every Day',
        ),
        const SizedBox(height: 8),
        _buildScheduleOption(
          context: context,
          type: HabitScheduleType.severalDaysPerWeek,
          icon: Icons.repeat,
          label: 'Several Days',
        ),
        const SizedBox(height: 8),
        _buildScheduleOption(
          context: context,
          type: HabitScheduleType.specificDays,
          icon: Icons.toggle_on,
          label: 'Specific Days',
        ),
      ],
    );
  }

  Widget _buildScheduleOption({
    required BuildContext context,
    required HabitScheduleType type,
    required IconData icon,
    required String label,
  }) {
    final isSelected = schedule.type == type;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => onChanged(schedule.copyWith(type: type)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.limeGreen.withValues(alpha: 0.15)
              : (isDark ? AppColors.parchmentCardDark : AppColors.cardBackground),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.limeGreen : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.limeGreen : AppColors.forTextSecondary(context),
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.limeGreen : AppColors.forTextPrimary(context),
              ),
            ),
            if (isSelected) ...[
              const Spacer(),
              Icon(
                Icons.check_circle,
                color: AppColors.limeGreen,
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
