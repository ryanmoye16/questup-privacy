import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// A single resource bar (e.g. Health or Mana) with label, icon, and current/max display.
class ResourceBar extends StatelessWidget {
  final String label;
  final int current;
  final int max;
  final Color color;
  final Widget icon;

  const ResourceBar({
    super.key,
    required this.label,
    required this.current,
    required this.max,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            icon,
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.forTextSecondary(context)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: current / max,
            minHeight: 8,
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$current / $max',
          style: TextStyle(fontSize: 11, color: AppColors.forTextSecondary(context)),
        ),
      ],
    );
  }
}
