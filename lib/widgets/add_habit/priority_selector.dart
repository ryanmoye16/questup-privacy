import 'package:flutter/material.dart';
import '../../models/models.dart' show HabitPriority;
import '../../theme/colors.dart';

class PrioritySelector extends StatelessWidget {
  final HabitPriority selectedPriority;
  final ValueChanged<HabitPriority> onChanged;

  const PrioritySelector({
    super.key,
    required this.selectedPriority,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.forTextPrimary(context),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildOption(
              priority: HabitPriority.low,
              label: 'Low',
              color: AppColors.forTextSecondary(context),
              context: context,
            )),
            const SizedBox(width: 12),
            Expanded(child: _buildOption(
              priority: HabitPriority.medium,
              label: 'Medium',
              color: AppColors.cyan,
              context: context,
            )),
            const SizedBox(width: 12),
            Expanded(child: _buildOption(
              priority: HabitPriority.high,
              label: 'High',
              color: AppColors.coral,
              context: context,
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildOption({
    required HabitPriority priority,
    required String label,
    required Color color,
    required BuildContext context,
  }) {
    final isSelected = selectedPriority == priority;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => onChanged(priority),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.15)
              : (isDark ? AppColors.parchmentCardDark : AppColors.cardBackground),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? color : AppColors.forTextSecondary(context),
            ),
          ),
        ),
      ),
    );
  }
}
