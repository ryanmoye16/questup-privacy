import 'package:flutter/material.dart';
import '../../models/boss.dart';
import '../../theme/colors.dart';

/// A single row in the boss list. Shows the boss icon, name, level
/// requirement, rewards, and a status badge (Active / Defeated / chevron).
/// Extracted from `boss_quest_screen.dart` so the screen stays focused.
class BossListItem extends StatelessWidget {
  const BossListItem({
    super.key,
    required this.boss,
    required this.isDefeated,
    required this.isActive,
    required this.isDisabled,
    required this.onTap,
  });

  final BossQuest boss;
  final bool isDefeated;
  final bool isActive;

  /// True when the user already has an active boss fight — prevents
  /// starting a new one until the current fight is finished.
  final bool isDisabled;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rarityColor = isDefeated ? Colors.grey : AppColors.healthRed;
    final canTap = !isDefeated && !isActive && !isDisabled;

    return GestureDetector(
      onTap: canTap ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.parchmentCardDark
              : AppColors.parchmentCardLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? AppColors.healthRed
                : (isDefeated
                    ? Colors.grey.withValues(alpha: 0.3)
                    : rarityColor.withValues(alpha: 0.4)),
            width: isActive ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            _buildIcon(boss, isDefeated, rarityColor),
            const SizedBox(width: 12),
            Expanded(child: _buildInfo(boss, isDefeated, isDark)),
            _buildTrailing(isActive, isDefeated, rarityColor),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(BossQuest boss, bool isDefeated, Color rarityColor) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: (isDefeated ? Colors.grey : rarityColor).withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: isDefeated
            ? const Icon(Icons.check, color: Colors.grey, size: 24)
            : Text(boss.icon, style: const TextStyle(fontSize: 24)),
      ),
    );
  }

  Widget _buildInfo(BossQuest boss, bool isDefeated, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          boss.name,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isDefeated
                ? Colors.grey
                : (isDark ? Colors.white : AppColors.textPrimary),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '📊 Lvl ${boss.requiredLevel}',
          style: TextStyle(
            fontSize: 11,
            color: isDark
                ? AppColors.textWarmSecondaryLight
                : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            _buildMiniReward('💰', boss.goldReward, isDefeated),
            const SizedBox(width: 8),
            _buildMiniReward('⭐', boss.xpReward, isDefeated),
          ],
        ),
      ],
    );
  }

  Widget _buildMiniReward(String emoji, int value, bool isDefeated) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          emoji,
          style: TextStyle(fontSize: 11, color: isDefeated ? Colors.grey : null),
        ),
        const SizedBox(width: 2),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isDefeated ? Colors.grey : null,
          ),
        ),
      ],
    );
  }

  Widget _buildTrailing(bool isActive, bool isDefeated, Color rarityColor) {
    if (isActive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.healthRed.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Active',
          style: TextStyle(
            color: AppColors.healthRed,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      );
    }
    if (isDefeated) {
      return const Icon(Icons.check_circle, color: Colors.grey);
    }
    return Icon(Icons.chevron_right, color: rarityColor);
  }
}
