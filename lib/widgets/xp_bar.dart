import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../models/models.dart';
import '../theme/colors.dart';
import 'icons/icons.dart';

class XpBar extends StatelessWidget {
  const XpBar({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<UserProvider, UserProfile>((p) => p.user);
    final progressPercent = user.xpProgress;
    final progressFraction = progressPercent / 100;

    return Semantics(
      label: 'Level ${user.level}, $progressPercent% progress to next level',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.forCard(context),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const LevelStarIcon(size: 16),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Level ${user.level}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.forTextPrimary(context),
                          ),
                        ),
                        Text(
                          '${user.currentXp} / ${user.xpToNextLevel} XP',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.forTextSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  '${user.xpProgress}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.emerald,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Semantics(
              label: 'XP progress bar, $progressPercent% complete',
              value: '$progressPercent%',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progressFraction,
                  minHeight: 8,
                  backgroundColor: AppColors.emerald.withValues(alpha: 0.2),
                  valueColor: const AlwaysStoppedAnimation(AppColors.emerald),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
