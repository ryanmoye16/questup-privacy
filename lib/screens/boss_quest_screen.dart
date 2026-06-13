import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/boss.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';
import '../utils/boss_damage_calculator.dart';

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
                  _buildActiveBossCard(context, bossProgress, isDark, userProvider),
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

  Widget _buildActiveBossCard(BuildContext context, UserBossProgress bossProgress, bool isDark, UserProvider userProvider) {
    final boss = BossQuestLibrary.getBossById(bossProgress.activeBossId!);
    if (boss == null) return const SizedBox();

    final healthPercent = (bossProgress.bossCurrentHealth / boss.maxHealth).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.healthRed.withValues(alpha: 0.15),
            AppColors.healthRed.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.healthRed.withValues(alpha: 0.4), width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.healthRed.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(boss.icon, style: const TextStyle(fontSize: 40)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      boss.name,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      boss.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Health bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Boss Health',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '${bossProgress.bossCurrentHealth}/${boss.maxHealth}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.healthRed,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.healthRed.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: healthPercent,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.healthRed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Damage info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.fireAmber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBossStat('⚔️ Damage/Day', '${boss.damagePerTick}', isDark),
                Container(width: 1, height: 30, color: Colors.grey.withValues(alpha: 0.3)),
                _buildBossStat('💰 Reward', '${boss.goldReward}', isDark),
                Container(width: 1, height: 30, color: Colors.grey.withValues(alpha: 0.3)),
                _buildBossStat('⭐ XP', '${boss.xpReward}', isDark),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Attack button
          ElevatedButton(
            onPressed: () => _dealDamageToBoss(context, userProvider),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.healthRed,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('⚔️', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  'Attack! (Deal ${_calculateDamage(userProvider.user.level, userProvider.totalEquipmentStats.strength)} damage)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBossStat(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildBossList(UserBossProgress bossProgress, int userLevel, bool isDark, UserProvider userProvider) {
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
        const SizedBox(height: 12),
        if (!hasAvailableBosses)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary)
                    .withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                const Text('🔒', style: TextStyle(fontSize: 36)),
                const SizedBox(height: 12),
                Text(
                  'No bosses yet',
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
            margin: const EdgeInsets.only(bottom: 12),
            child: _buildBossListItem(boss, isDefeated, isActive, isDark, userProvider),
          );
        }),
      ],
    );
  }

  Widget _buildBossListItem(BossQuest boss, bool isDefeated, bool isActive, bool isDark, UserProvider userProvider) {
    final hasActiveBoss = userProvider.user.bossProgress.activeBossId != null;
    final rarityColor = isDefeated ? Colors.grey : AppColors.healthRed;

    return GestureDetector(
      onTap: isDefeated || isActive || hasActiveBoss
          ? null
          : () => _startBossFight(boss, userProvider),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.parchmentCardLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? AppColors.healthRed
                : (isDefeated ? Colors.grey.withValues(alpha: 0.3) : rarityColor.withValues(alpha: 0.4)),
            width: isActive ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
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
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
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
                      color: isDark ? AppColors.textWarmSecondaryLight : AppColors.textSecondary,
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
              ),
            ),
            if (isActive)
              Container(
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
              )
            else if (isDefeated)
              const Icon(Icons.check_circle, color: Colors.grey)
            else
              Icon(Icons.chevron_right, color: rarityColor),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniReward(String emoji, int value, bool isDefeated) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: TextStyle(fontSize: 11, color: isDefeated ? Colors.grey : null)),
        const SizedBox(width: 2),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDefeated ? Colors.grey : AppColors.goldPrimary,
          ),
        ),
      ],
    );
  }

  void _startBossFight(BossQuest boss, UserProvider userProvider) {
    final newProgress = UserBossProgress(
      activeBossId: boss.id,
      bossCurrentHealth: boss.maxHealth,
      lastDamagedAt: DateTime.now(),
      defeatedBossIds: userProvider.user.bossProgress.defeatedBossIds,
    );

    userProvider.updateBossProgress(newProgress);
  }

  int _calculateDamage(int level, int strength) {
    return BossDamageCalculator.damage(
      userLevel: level,
      equipmentStrength: strength,
    );
  }

  void _dealDamageToBoss(BuildContext context, UserProvider userProvider) {
    final boss = BossQuestLibrary.getBossById(userProvider.user.bossProgress.activeBossId!);
    if (boss == null) return;

    // Guard against already defeated boss
    if (userProvider.user.bossProgress.defeatedBossIds.contains(boss.id)) {
      return;
    }

    final damage = _calculateDamage(
      userProvider.user.level,
      userProvider.totalEquipmentStats.strength,
    );
    final newHealth = (userProvider.user.bossProgress.bossCurrentHealth - damage).clamp(0, boss.maxHealth);

    if (newHealth <= 0) {
      // Boss defeated!
      userProvider.addXp(boss.xpReward);
      userProvider.addGold(boss.goldReward);
      final updatedProgress = userProvider.user.bossProgress.copyWith(
        activeBossId: null,
        bossCurrentHealth: 0,
        defeatedBossIds: [...userProvider.user.bossProgress.defeatedBossIds, boss.id],
      );
      userProvider.updateBossProgress(updatedProgress);

      // Show victory dialog
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 8),
              const Text('Victory!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('You defeated ${boss.name}!'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      const Text('💰', style: TextStyle(fontSize: 24)),
                      Text('+$boss.goldReward gold'),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 24)),
                      Text('+$boss.xpReward XP'),
                    ],
                  ),
                ],
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Awesome!'),
            ),
          ],
        ),
      );
    } else {
      final updatedProgress = userProvider.user.bossProgress.copyWith(
        bossCurrentHealth: newHealth,
        lastDamagedAt: DateTime.now(),
      );
      userProvider.updateBossProgress(updatedProgress);
    }
  }
}