import 'package:flutter/material.dart';
import '../../models/pets.dart';
import '../../theme/colors.dart';

/// A card showing pet bonuses (health, XP, streak).
class PetBonusesCard extends StatelessWidget {
  final Pet? pet;
  final bool isDark;

  const PetBonusesCard({
    super.key,
    required this.pet,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pet Bonuses',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (pet == null)
            Text(
              'Hatch a pet to earn bonuses!',
              style: TextStyle(
                color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                fontSize: 14,
              ),
            )
          else ...[
            _buildBonusRow('🏥 Health Bonus', '+10 HP', AppColors.healthRed, isDark),
            _buildBonusRow('✨ XP Bonus', '+5% XP', AppColors.xpGold, isDark),
            _buildBonusRow('🔥 Streak Bonus', '+1 day', AppColors.fireAmber, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildBonusRow(String label, String value, Color color, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
