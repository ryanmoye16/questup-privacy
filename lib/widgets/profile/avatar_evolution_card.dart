import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/avatar.dart' show AvatarEvolutionPreview;
import '../../models/progression.dart';
import '../../providers/user_provider.dart';
import '../../screens/avatar_collection_screen.dart';
import '../../theme/colors.dart';

/// Gradient card that links to the full Avatar Collection screen.
/// Shows the player's title and a preview row of avatars at milestone levels.
class AvatarEvolutionCard extends StatelessWidget {
  const AvatarEvolutionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final playerTitle = PlayerTitles.titleForLevel(user.level);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AvatarCollectionScreen(
            userLevel: user.level,
            currentXp: user.currentXp,
            displayName: user.displayName,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [AppColors.parchmentCardDark, AppColors.purpleDeep]
                : [AppColors.cardBackground, AppColors.goldLight.withValues(alpha: 0.5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.goldPure.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Avatar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.goldPure.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, color: AppColors.goldPure, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        playerTitle,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldPure,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AvatarEvolutionPreview(currentLevel: user.level),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'View Collection',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.goldPure,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: AppColors.goldPure, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
