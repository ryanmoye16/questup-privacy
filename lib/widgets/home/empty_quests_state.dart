import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../icons/icons.dart';

/// Empty state shown when the user has no daily habits.
class EmptyQuestsState extends StatelessWidget {
  const EmptyQuestsState({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [AppColors.royalPurple, AppColors.parchmentDark]
                    : [AppColors.parchmentLight, AppColors.parchmentCardLight],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPure.withValues(alpha: 0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Padding(
              padding: EdgeInsets.all(25),
              child: QuestIcon(size: 60),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.goldPure, size: 18),
              const SizedBox(width: 12),
              Text(
                'Your scroll awaits...',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.forTextPrimary(context),
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.auto_awesome, color: AppColors.goldPure, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Begin your adventure by adding your first quest!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: AppColors.forTextSecondary(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_circle_outline,
                    color: AppColors.textWarmDark, size: 20),
                SizedBox(width: 8),
                Text(
                  'Tap + New Quest to begin',
                  style: TextStyle(
                    color: AppColors.textWarmDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
