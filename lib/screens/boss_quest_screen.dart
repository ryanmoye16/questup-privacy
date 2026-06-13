import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/boss.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';
import '../widgets/boss/active_boss_card.dart';
import '../widgets/boss/boss_list_item.dart';

class BossQuestScreen extends StatelessWidget {
  const BossQuestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.parchmentDark : AppColors.parchmentLight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.parchmentDark : AppColors.parchmentLight,
        elevation: 0,
        title: Row(
          children: [
            const Text('⚔️', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              'Boss Quests',
              style: TextStyle(
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          final bossProgress = userProvider.user.bossProgress;
          final userLevel = userProvider.user.level;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (bossProgress.activeBossId != null) ...[
                  _buildActiveSection(context, bossProgress, userProvider),
                ] else ...[
                  _buildNoActiveBossCard(isDark),
                ],
                const SizedBox(height: 24),
                _buildBossList(bossProgress, userLevel, isDark, userProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveSection(
    BuildContext context,
    UserBossProgress bossProgress,
    UserProvider userProvider,
  ) {
    final boss = BossQuestLibrary.getBossById(bossProgress.activeBossId!);
    if (boss == null) return const SizedBox();
    return ActiveBossCard(
      boss: boss,
      bossProgress: bossProgress,
      userLevel: userProvider.user.level,
      equipmentStrength: userProvider.totalEquipmentStats.strength,
      onAttack: () => _dealDamageToBoss(context, userProvider),
    );
  }

  Widget _buildNoActiveBossCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.fireAmber.withValues(alpha: 0.15),
            AppColors.fireRed.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.fireAmber.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          const Text('🗡️', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'No Active Boss',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pick a boss below to challenge. Each quest you complete deals damage to it.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBossList(
    UserBossProgress bossProgress,
    int userLevel,
    bool isDark,
    UserProvider userProvider,
  ) {
    final availableBosses = BossQuestLibrary.availableForLevel(userLevel);
    final nextBoss = BossQuestLibrary.allBosses.firstWhere(
      (b) => b.requiredLevel > userLevel,
      orElse: () => BossQuestLibrary.allBosses.last,
    );
    final hasAvailableBosses = availableBosses.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Bosses',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        if (!hasAvailableBosses)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text('🛡️', style: TextStyle(fontSize: 40)),
                const SizedBox(height: 8),
                Text(
                  'No bosses available yet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Reach level ${nextBoss.requiredLevel} to unlock ${nextBoss.icon} ${nextBoss.name}. Keep completing quests!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ...availableBosses.map((boss) {
            final isDefeated = bossProgress.defeatedBossIds.contains(boss.id);
            final isActive = bossProgress.activeBossId == boss.id;
            return Container(
              margin: const EdgeInsets.only(top: 12),
              child: BossListItem(
                boss: boss,
                isDefeated: isDefeated,
                isActive: isActive,
                isDisabled: bossProgress.activeBossId != null,
                onTap: () => _startBossFight(boss, userProvider),
              ),
            );
          }),
      ],
    );
  }

  void _startBossFight(BossQuest boss, UserProvider userProvider) {
    userProvider.updateBossProgress(UserBossProgress(
      activeBossId: boss.id,
      bossCurrentHealth: boss.maxHealth,
      lastDamagedAt: DateTime.now(),
      defeatedBossIds: userProvider.user.bossProgress.defeatedBossIds,
    ));
  }

  void _dealDamageToBoss(BuildContext context, UserProvider userProvider) {
    final boss = BossQuestLibrary.getBossById(
      userProvider.user.bossProgress.activeBossId!,
    );
    if (boss == null) return;
    if (userProvider.user.bossProgress.defeatedBossIds.contains(boss.id)) {
      return;
    }

    userProvider.updateBossProgress(UserBossProgress(
      activeBossId: boss.id,
      bossCurrentHealth: 0,
      lastDamagedAt: DateTime.now(),
      defeatedBossIds: [
        ...userProvider.user.bossProgress.defeatedBossIds,
        boss.id,
      ],
    ));
    userProvider.addXp(boss.xpReward);
    userProvider.addGold(boss.goldReward);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Text('🏆', style: TextStyle(fontSize: 32)),
            SizedBox(width: 8),
            Text('Victory!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You defeated ${boss.name}!'),
            const SizedBox(height: 12),
            Text('+${boss.xpReward} XP'),
            Text('+${boss.goldReward} gold'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
