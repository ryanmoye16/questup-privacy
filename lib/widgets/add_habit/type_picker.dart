import 'package:flutter/material.dart';
import '../../models/models.dart' show HabitType;
import '../../theme/colors.dart';

class TypePicker extends StatelessWidget {
  final HabitType selectedType;
  final ValueChanged<HabitType> onChanged;

  const TypePicker({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quest Type',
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
              type: HabitType.daily,
              icon: Icons.today,
              label: 'Daily',
              color: AppColors.limeGreen,
              context: context,
            )),
            const SizedBox(width: 12),
            Expanded(child: _buildOption(
              type: HabitType.weekly,
              icon: Icons.date_range,
              label: 'Weekly',
              color: AppColors.cyan,
              context: context,
            )),
            const SizedBox(width: 12),
            Expanded(child: _buildOption(
              type: HabitType.todo,
              icon: Icons.check_box,
              label: 'To-Do',
              color: AppColors.levelPurple,
              context: context,
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildOption({
    required HabitType type,
    required IconData icon,
    required String label,
    required Color color,
    required BuildContext context,
  }) {
    final isSelected = selectedType == type;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => onChanged(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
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
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? color : AppColors.forTextSecondary(context),
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color : AppColors.forTextSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
