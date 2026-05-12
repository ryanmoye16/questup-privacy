import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/progression.dart';
import '../models/avatar.dart';
import '../theme/colors.dart';

class AvatarCollectionScreen extends StatelessWidget {
  final int userLevel;
  final String displayName;

  const AvatarCollectionScreen({
    super.key,
    required this.userLevel,
    required this.displayName,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unlockedAvatars = AvatarLibrary.unlockedForLevel(userLevel);
    final nextUnlock = AvatarLibrary.nextUnlockForLevel(userLevel);
    final nextMilestone = MilestoneRewards.getRewardForLevel(userLevel + 1);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Avatar Collection'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Avatar Display
            _buildCurrentAvatar(context, isDark),
            const SizedBox(height: 32),

            // Level Progress to Next Avatar
            if (nextUnlock != null) ...[
              _buildNextUnlockProgress(context, isDark, nextUnlock),
              const SizedBox(height: 32),
            ],

            // Avatar Evolution Preview
            _buildEvolutionPreview(context, isDark),
            const SizedBox(height: 32),

            // All Avatars by Tier
            _buildAvatarsByTier(context, isDark),
            const SizedBox(height: 32),

            // Milestone Rewards
            _buildMilestoneSection(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentAvatar(BuildContext context, bool isDark) {
    final currentAvatar = AvatarLibrary.unlockedForLevel(userLevel).last;
    final playerTitle = PlayerTitles.titleForLevel(userLevel);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF2D1B4E), const Color(0xFF1E1E1E)]
              : [const Color(0xFFFAF6F0), const Color(0xFFE8DCC8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AvatarLibrary.tierColor(currentAvatar.tier).withValues(alpha: 0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AvatarLibrary.tierColor(currentAvatar.tier).withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          // Tier badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AvatarLibrary.tierColor(currentAvatar.tier),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              AvatarLibrary.tierDisplayName(currentAvatar.tier),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Avatar illustration
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  currentAvatar.primaryColor,
                  currentAvatar.secondaryColor,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: currentAvatar.primaryColor.withValues(alpha: 0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SvgPicture.asset(
                currentAvatar.svgAsset,
                colorFilter: ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Avatar name and title
          Text(
            currentAvatar.name,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: currentAvatar.primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            currentAvatar.description,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // Player title
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.workspace_premium, color: Color(0xFFFFD700), size: 20),
                const SizedBox(width: 8),
                Text(
                  playerTitle.isNotEmpty ? '$playerTitle $displayName' : displayName,
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextUnlockProgress(BuildContext context, bool isDark, AvatarDefinition next) {
    final xpToNextLevel = XpProgression.xpForLevel(userLevel + 1);
    final progress = 1.0 - (0 / xpToNextLevel); // Simplified - show how close to next avatar

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D44) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AvatarLibrary.tierColor(next.tier).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.withValues(alpha: 0.3),
                  border: Border.all(color: Colors.grey, width: 2),
                ),
                child: const Icon(Icons.lock, color: Colors.grey, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next Unlock: ${next.name}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Reach Level ${next.requiredLevel}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AvatarLibrary.tierColor(next.tier),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (userLevel % 10) / 10, // Progress within current 10-level tier
              backgroundColor: Colors.grey.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(AvatarLibrary.tierColor(next.tier)),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${10 - (userLevel % 10)} levels until ${next.name}',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white54 : Colors.black45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvolutionPreview(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Avatar Evolution',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: AvatarLibrary.allAvatars.map((avatar) {
              final isUnlocked = avatar.requiredLevel <= userLevel;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isUnlocked
                            ? avatar.primaryColor.withValues(alpha: 0.2)
                            : Colors.grey.withValues(alpha: 0.2),
                        border: Border.all(
                          color: isUnlocked ? avatar.primaryColor : Colors.grey,
                          width: 2,
                        ),
                        boxShadow: isUnlocked
                            ? [
                                BoxShadow(
                                  color: avatar.primaryColor.withValues(alpha: 0.4),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: isUnlocked
                          ? ClipOval(
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: SvgPicture.asset(
                                  avatar.svgAsset,
                                  colorFilter: ColorFilter.mode(
                                    Colors.white,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            )
                          : const Icon(Icons.lock, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lv ${avatar.requiredLevel}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked ? avatar.primaryColor : Colors.grey,
                      ),
                    ),
                    Text(
                      avatar.name,
                      style: TextStyle(
                        fontSize: 10,
                        color: isUnlocked
                            ? (isDark ? Colors.white70 : Colors.black54)
                            : Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarsByTier(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All Avatars',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...AvatarTier.values.map((tier) {
          final tierAvatars = AvatarLibrary.allAvatars
              .where((a) => a.tier == tier)
              .toList();
          if (tierAvatars.isEmpty) return const SizedBox.shrink();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AvatarLibrary.tierColor(tier),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${AvatarLibrary.tierDisplayName(tier)} Tier',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AvatarLibrary.tierColor(tier),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: tierAvatars.map((avatar) {
                  final isUnlocked = avatar.requiredLevel <= userLevel;
                  return _buildAvatarCard(context, isDark, avatar, isUnlocked);
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildAvatarCard(BuildContext context, bool isDark, AvatarDefinition avatar, bool isUnlocked) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D44) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? avatar.primaryColor.withValues(alpha: 0.5)
              : Colors.grey.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isUnlocked
                  ? avatar.primaryColor.withValues(alpha: 0.2)
                  : Colors.grey.withValues(alpha: 0.2),
            ),
            child: isUnlocked
                ? ClipOval(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: SvgPicture.asset(
                        avatar.svgAsset,
                        colorFilter: ColorFilter.mode(
                          avatar.primaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  )
                : const Icon(Icons.lock, color: Colors.grey, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            avatar.name,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isUnlocked
                  ? (isDark ? Colors.white : AppColors.textPrimary)
                  : Colors.grey,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'Lv ${avatar.requiredLevel}',
            style: TextStyle(
              fontSize: 10,
              color: isUnlocked
                  ? AvatarLibrary.tierColor(avatar.tier)
                  : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneSection(BuildContext context, bool isDark) {
    final recentMilestones = MilestoneRewards.levelMilestones
        .where((m) => m.level <= userLevel + 20)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Milestone Rewards',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...recentMilestones.take(10).map((milestone) {
          final isEarned = milestone.level <= userLevel;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isEarned
                  ? const Color(0xFFFFD700).withValues(alpha: 0.1)
                  : (isDark ? const Color(0xFF2D2D44) : Colors.white),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isEarned
                    ? const Color(0xFFFFD700).withValues(alpha: 0.3)
                    : Colors.grey.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Text(
                  isEarned ? milestone.icon : '🔒',
                  style: TextStyle(
                    fontSize: 24,
                    color: isEarned ? null : Colors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        milestone.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isEarned
                              ? (isDark ? Colors.white : AppColors.textPrimary)
                              : Colors.grey,
                        ),
                      ),
                      Text(
                        milestone.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: isEarned
                              ? (isDark ? Colors.white70 : Colors.black54)
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isEarned
                        ? const Color(0xFFFFD700)
                        : Colors.grey.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Lv ${milestone.level}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isEarned ? const Color(0xFF1E1E1E) : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
