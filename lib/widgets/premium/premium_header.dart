import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class PremiumHeader extends StatelessWidget {
  final bool isDark;

  const PremiumHeader({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.levelPurple.withValues(alpha: 0.3),
                  AppColors.levelPurple.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.star_border, size: 48, color: AppColors.levelPurple),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Never Lose a Streak Again',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Predict streak risks, know your best habit times, build unlimited quests, '
          'and connect with more accountability buddies.',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white70 : AppColors.textSecondary,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
