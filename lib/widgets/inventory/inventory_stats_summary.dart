import 'package:flutter/material.dart';
import '../../models/inventory.dart';
import '../../theme/colors.dart';

/// A card showing the total equipment stat bonuses.
class InventoryStatsSummary extends StatelessWidget {
  final ItemStats stats;
  final bool isDark;

  const InventoryStatsSummary({
    super.key,
    required this.stats,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.limeGreen.withValues(alpha: 0.15),
            AppColors.emerald.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Equipment Bonuses',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('💪', 'STR', stats.strength, isDark),
              _buildStatItem('🧠', 'INT', stats.intelligence, isDark),
              _buildStatItem('🛡️', 'CON', stats.constitution, isDark),
              _buildStatItem('👁️', 'PER', stats.perception, isDark),
              _buildStatItem('⚡', 'SPD', stats.speed, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String emoji, String label, int value, bool isDark) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value > 0 ? '+$value' : '$value',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: value >= 0 ? AppColors.limeGreen : AppColors.healthRed,
          ),
        ),
      ],
    );
  }
}
