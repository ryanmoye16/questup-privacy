import 'package:flutter/material.dart';
import '../models/achievements.dart';
import '../models/models.dart';
import '../theme/colors.dart';

/// Centralized snackbar styling + the handful of themed variants used across
/// the app. Replaces ~40 inline `ScaffoldMessenger.of(context).showSnackBar`
/// blocks that were nearly identical (icon + text + background).
class SnackBars {
  SnackBars._();

  /// Show a generic themed snackbar.
  static void show(
    BuildContext context, {
    required String message,
    String? emoji,
    IconData? icon,
    Color iconColor = Colors.white,
    Color backgroundColor = AppColors.parchmentCardDark,
    Color textColor = Colors.white,
    Duration duration = const Duration(seconds: 2),
    bool bold = true,
  }) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (emoji != null)
              Text(emoji, style: const TextStyle(fontSize: 20))
            else if (icon != null)
              Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: textColor,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        duration: duration,
      ),
    );
  }

  static void success(BuildContext context, String message) => show(
        context,
        message: message,
        backgroundColor: AppColors.limeGreen,
        textColor: AppColors.textWarmDark,
      );

  static void error(BuildContext context, String message) => show(
        context,
        message: message,
        backgroundColor: AppColors.healthRed,
        duration: const Duration(seconds: 4),
      );

  static void xpEarned(BuildContext context, int xp) => show(
        context,
        message: '+$xp XP earned!',
        icon: Icons.star,
        iconColor: AppColors.xpGold,
        backgroundColor: AppColors.parchmentCardDark,
      );

  static void goldEarned(BuildContext context, int gold) => show(
        context,
        message: '+$gold gold!',
        emoji: '💰',
        backgroundColor: AppColors.goldPrimary,
        textColor: AppColors.textWarmDark,
      );

  static void damageTaken(BuildContext context, int amount, {String? reason}) =>
      show(
        context,
        message: reason == null
            ? '-$amount HP'
            : '$reason -$amount HP',
        icon: Icons.favorite,
        backgroundColor: AppColors.healthRed,
        duration: const Duration(seconds: 4),
      );

  static void bossDamageDealt(BuildContext context, int amount) => show(
        context,
        message: '+$amount damage to boss!',
        emoji: '⚔️',
        backgroundColor: AppColors.healthRed.withValues(alpha: 0.8),
      );

  static void bossDefeated(BuildContext context) => show(
        context,
        message: 'Boss defeated! You earned bonus XP!',
        emoji: '🏆',
        backgroundColor: AppColors.xpGold,
        textColor: AppColors.textWarmDark,
        bold: true,
      );

  static void bossCounterAttack(BuildContext context, String bossName, int amount) =>
      show(
        context,
        message: '$bossName strikes back! -$amount HP',
        icon: Icons.sports_mma,
        backgroundColor: AppColors.healthRed,
        duration: const Duration(seconds: 4),
      );

  static void achievementUnlocked(BuildContext context, Achievement ach) => show(
        context,
        message: 'Achievement unlocked: ${ach.name}!',
        emoji: ach.icon,
        backgroundColor: AppColors.limeGreen,
        textColor: AppColors.textWarmDark,
      );

  static void streakTierUnlocked(BuildContext context, StreakTier tier) => show(
        context,
        message: 'Streak tier unlocked: ${tier.displayName}!',
        emoji: tier.emoji,
        backgroundColor: AppColors.limeGreen,
        textColor: AppColors.textWarmDark,
      );

  static void seasonAchievementUnlocked(BuildContext context, Achievement ach) =>
      show(
        context,
        message: 'Season achievement: ${ach.name}!',
        emoji: ach.icon,
        backgroundColor: AppColors.limeGreen,
        textColor: AppColors.textWarmDark,
      );
}
