import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class ReminderSetup extends StatelessWidget {
  final bool enabled;
  final int hour;
  final int minute;
  final ValueChanged<bool> onEnabledChanged;
  final VoidCallback onTimeTap;

  const ReminderSetup({
    super.key,
    required this.enabled,
    required this.hour,
    required this.minute,
    required this.onEnabledChanged,
    required this.onTimeTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Daily Reminder',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.forTextPrimary(context),
              ),
            ),
            Switch(
              value: enabled,
              activeThumbColor: AppColors.limeGreen,
              onChanged: onEnabledChanged,
            ),
          ],
        ),
        if (enabled) ...[
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onTimeTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.access_time, color: AppColors.limeGreen, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    TimeOfDay(hour: hour, minute: minute).format(context),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.forTextPrimary(context),
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.edit, color: AppColors.forTextSecondary(context), size: 18),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
