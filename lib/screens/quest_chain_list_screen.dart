import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/quest_chain_provider.dart';
import '../providers/user_provider.dart';
import '../models/quest_chain.dart';
import '../models/boss.dart';
import '../theme/colors.dart';
import '../utils/haptics.dart';
import '../widgets/common/confirm_dialog.dart';
import 'quest_chain_detail_screen.dart';
import 'boss_quest_screen.dart';

class QuestChainListScreen extends StatelessWidget {
  const QuestChainListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Quest Chains'),
        actions: [
          Consumer<UserProvider>(
            builder: (context, userProvider, _) {
              final hasActive = userProvider.user.bossProgress.activeBossId != null;
              return IconButton(
                icon: Stack(
                  children: [
                    const Icon(Icons.sports_mma),
                    if (hasActive)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.healthRed,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                        ),
                      ),
                  ],
                ),
                tooltip: 'Boss Quests',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BossQuestScreen()),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<QuestChainProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBossSection(context),
                const SizedBox(height: 24),
                if (provider.activeQuests.isNotEmpty) ...[
                  _buildSectionHeader(context, 'Active Quests', provider.activeCount),
                  const SizedBox(height: 12),
                  ...provider.activeQuests.map((q) => _buildActiveQuestCard(context, q)),
                  const SizedBox(height: 24),
                ],
                _buildSectionHeader(context, 'Available Quests', QuestChains.all.length),
                const SizedBox(height: 12),
                ...QuestChains.all
                    .where((q) => !provider.activeQuests.any((a) => a.id == q.id))
                    .where((q) => !provider.completedQuests.any((c) => c.id == q.id))
                    .map((q) => _buildAvailableQuestCard(context, q)),
                if (provider.completedQuests.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildSectionHeader(context, 'Completed', provider.completedCount),
                  const SizedBox(height: 12),
                  ...provider.completedQuests.map((q) => _buildCompletedQuestCard(context, q)),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "quest_fab",
        onPressed: () => _showCreateQuestDialog(context),
        backgroundColor: AppColors.levelPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Custom Quest'),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, int count) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.limeGreen.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.limeGreen,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveQuestCard(BuildContext context, QuestChain quest) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => QuestChainDetailScreen(quest: quest)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(quest.icon, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quest.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${quest.currentStep}/${quest.steps.length} steps • ${quest.daysRemaining} days left',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: isDark ? Colors.white70 : AppColors.textSecondary),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: quest.progress,
                minHeight: 6,
                backgroundColor: AppColors.limeGreen.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation(AppColors.limeGreen),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(quest.progress * 100).round()}% complete',
                  style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : AppColors.textSecondary),
                ),
                Row(
                  children: [
                    Icon(Icons.star, size: 14, color: AppColors.xpGold),
                    const SizedBox(width: 2),
                    Text(
                      '${quest.totalXpReward} XP',
                      style: TextStyle(fontSize: 11, color: AppColors.xpGold),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableQuestCard(BuildContext context, QuestChain quest) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => _showStartQuestDialog(context, quest),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Text(quest.icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quest.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    quest.description,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white70 : AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                Icon(Icons.star, size: 16, color: AppColors.xpGold),
                Text(
                  '${quest.totalXpReward}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.xpGold,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.levelPurple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Start',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedQuestCard(BuildContext context, QuestChain quest) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(quest.icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quest.title,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                Text(
                  'Completed',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.limeGreen,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              final confirmed = await ConfirmDialog.show(
                context,
                title: 'Restart quest?',
                message:
                    'Restart "${quest.title}"? Your progress on this completed quest will be reset to the beginning.',
                confirmLabel: 'Restart',
                isDestructive: false,
                icon: Icons.replay,
              );
              if (confirmed && context.mounted) {
                context.read<QuestChainProvider>().resetQuest(quest.id);
                Haptics.success();
              }
            },
            child: const Text('Repeat'),
          ),
        ],
      ),
    );
  }

  Widget _buildBossSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userProvider = context.watch<UserProvider>();
    final activeBossId = userProvider.user.bossProgress.activeBossId;
    final boss = activeBossId != null ? BossQuestLibrary.getBossById(activeBossId) : null;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BossQuestScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: boss != null
                ? [AppColors.healthRed.withValues(alpha: 0.3), AppColors.healthRed.withValues(alpha: 0.1)]
                : [AppColors.levelPurple.withValues(alpha: 0.2), AppColors.levelPurple.withValues(alpha: 0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: boss != null
                ? AppColors.healthRed.withValues(alpha: 0.5)
                : AppColors.levelPurple.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: boss != null
                        ? AppColors.healthRed.withValues(alpha: 0.2)
                        : AppColors.levelPurple.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.sports_mma,
                    color: boss != null ? AppColors.healthRed : AppColors.levelPurple,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '⚔️ Boss Quests',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        boss != null
                            ? 'Fight: ${boss.name}'
                            : 'Challenge powerful bosses for big rewards',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: boss != null ? AppColors.healthRed : AppColors.levelPurple,
                ),
              ],
            ),
            if (boss != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: userProvider.user.bossProgress.bossCurrentHealth / boss.maxHealth,
                  minHeight: 8,
                  backgroundColor: AppColors.healthRed.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(AppColors.healthRed),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${userProvider.user.bossProgress.bossCurrentHealth.toInt()} / ${boss.maxHealth} HP',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.healthRed,
                    ),
                  ),
                  Text(
                    '🏆 ${boss.xpReward} XP  💰 ${boss.goldReward}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.xpGold,
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                'Start fighting now — each quest you complete deals damage!',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showStartQuestDialog(BuildContext context, QuestChain quest) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Text(quest.icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                quest.title,
                style: const TextStyle(fontSize: 16),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                quest.description,
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              Text(
                '${quest.steps.length} steps over ${quest.totalDays} days',
                style: TextStyle(fontSize: 12, color: AppColors.forTextSecondary(context)),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.star, size: 14, color: AppColors.xpGold),
                  const SizedBox(width: 4),
                  Text(
                    '${quest.totalXpReward} XP',
                    style: TextStyle(fontSize: 12, color: AppColors.xpGold),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<QuestChainProvider>().startQuestChain(quest);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.levelPurple,
            ),
            child: const Text('Start Quest'),
          ),
        ],
      ),
    );
  }

  void _showCreateQuestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const _CreateQuestDialogContent(),
    );
  }
}

class _CreateQuestDialogContent extends StatefulWidget {
  const _CreateQuestDialogContent();

  @override
  State<_CreateQuestDialogContent> createState() => _CreateQuestDialogContentState();
}

class _CreateQuestDialogContentState extends State<_CreateQuestDialogContent> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Custom Quest'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Quest Title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 2,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_titleController.text.isNotEmpty) {
              final quest = QuestChain(
                id: const Uuid().v4(),
                title: _titleController.text,
                description: _descController.text,
                steps: [
                  QuestStep(title: 'Step 1', dayOffset: 0),
                  QuestStep(title: 'Step 2', dayOffset: 1),
                  QuestStep(title: 'Step 3', dayOffset: 2),
                ],
              );
              context.read<QuestChainProvider>().startQuestChain(quest);
              Navigator.pop(context);
            }
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}
