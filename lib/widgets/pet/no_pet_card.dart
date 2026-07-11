import 'package:flutter/material.dart';
import '../../theme/colors.dart';

/// A card shown when the user has no pet yet, inviting them to buy an egg.
class NoPetCard extends StatelessWidget {
  final bool isDark;

  const NoPetCard({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.royalPurple.withValues(alpha: 0.15),
            AppColors.purpleDeep.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.royalPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Text('🥚', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'No Pet Yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Buy an egg from the shop to hatch your first companion!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
