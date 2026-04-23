import 'package:flutter/material.dart';
import '../models/season.dart';
import '../theme/colors.dart';

/// Shows the current active season with a progress bar.
class SeasonBanner extends StatelessWidget {
  final Season season;
  final VoidCallback? onTap;

  const SeasonBanner({super.key, required this.season, this.onTap});

  Color get _seasonColor {
    try {
      final hex = season.themeColor.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return AppColors.limeGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final daysLeft = season.daysRemaining;
    final progress = season.progressPercent / 100;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _seasonColor.withValues(alpha: 0.15),
              _seasonColor.withValues(alpha: 0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _seasonColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(season.emoji, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    season.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _seasonColor,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _seasonColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$daysLeft days left',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _seasonColor,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: _seasonColor.withValues(alpha: 0.5),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: _seasonColor.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(_seasonColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
