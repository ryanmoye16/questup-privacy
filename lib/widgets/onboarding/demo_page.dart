import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// The demo animation page that shows a quest being completed with XP gains.
class DemoPage extends StatelessWidget {
  final AnimationController animationController;
  final bool demoCompleted;

  const DemoPage({
    super.key,
    required this.animationController,
    required this.demoCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = animationController.value;
    final xpGained = (progress * 25).round();
    final levelProgress = (progress * 100).clamp(0.0, 100.0);

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Quest being completed animation
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.limeGreen.withValues(alpha: 0.3),
                  AppColors.emerald.withValues(alpha: 0.1),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.3 + (progress * 0.4)),
                  blurRadius: 30 + (progress * 20),
                  spreadRadius: 5 + (progress * 10),
                ),
              ],
            ),
            child: Center(
              child: AnimatedBuilder(
                animation: animationController,
                builder: (context, child) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        progress > 0.3 ? Icons.check_circle : Icons.check_circle_outline,
                        size: 48 + (progress * 8),
                        color: AppColors.success.withValues(alpha: 0.5 + (progress * 0.5)),
                      ),
                      if (progress > 0.5) ...[
                        const SizedBox(height: 4),
                        Text(
                          '+$xpGained XP',
                          style: TextStyle(
                            fontSize: 14 + (progress * 4),
                            fontWeight: FontWeight.bold,
                            color: AppColors.xpGold.withValues(alpha: progress),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 40),
          Text(
            demoCompleted ? 'Quest Complete!' : 'Completing Quest...',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (!demoCompleted)
            Text(
              '"Morning workout" +$xpGained XP',
              style: TextStyle(
                fontSize: 16,
                color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textWarmSecondaryDark,
              ),
            ),
          const SizedBox(height: 32),
          // XP progress bar
          _buildXpProgressBar(isDark),
          const SizedBox(height: 8),
          Text(
            '${levelProgress.round()}% to Level 2',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textWarmSecondaryDark,
            ),
          ),
          const SizedBox(height: 24),
          if (demoCompleted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.xpGold.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.arrow_upward, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Level Up!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildXpProgressBar(bool isDark) {
    return Container(
      height: 12,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: isDark ? Colors.white10 : Colors.grey.shade200,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: AnimatedBuilder(
          animation: animationController,
          builder: (context, child) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: animationController.value.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.xpGold.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
