import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/progression.dart';
import '../../providers/user_provider.dart';
import '../../theme/colors.dart';

/// Profile screen top section: avatar image, display name, level badge.
/// Tapping the name opens the edit-name dialog (caller wires this up).
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.onEditName});

  final VoidCallback onEditName;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final playerTitle = PlayerTitles.titleForLevel(user.level);
    final currentAvatar = AvatarLibrary.unlockedForLevel(user.level).last;

    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [currentAvatar.primaryColor, currentAvatar.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: currentAvatar.primaryColor.withValues(alpha: 0.4),
                blurRadius: 20,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Image.asset(currentAvatar.assetPath, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: onEditName,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                user.displayName,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.forTextPrimary(context),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.edit, size: 18, color: AppColors.forTextSecondary(context)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: currentAvatar.primaryColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: currentAvatar.primaryColor.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.workspace_premium, size: 14, color: AppColors.xpGold),
              const SizedBox(width: 4),
              Text(
                'Level ${user.level} $playerTitle',
                style: TextStyle(
                  fontSize: 12,
                  color: currentAvatar.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
