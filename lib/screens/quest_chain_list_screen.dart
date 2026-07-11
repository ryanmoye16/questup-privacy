import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quest_chain_provider.dart';
import '../providers/user_provider.dart';
import '../models/quest_chain.dart';
import '../models/boss.dart';
import '../theme/colors.dart';
import '../utils/haptics.dart';
import '../widgets/common/confirm_dialog.dart';
import '../widgets/quest_chain_list/section_header.dart';
import '../widgets/quest_chain_list/active_quest_card.dart';
import '../widgets/quest_chain_list/available_quest_card.dart';
import '../widgets/quest_chain_list/completed_quest_card.dart';
import '../widgets/quest_chain_list/boss_section.dart';
import '../widgets/quest_chain_list/create_quest_dialog.dart';
import '../widgets/quest_chain_list/start_quest_dialog.dart';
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
                  SectionHeader(title: 'Active Quests', count: provider.activeCount),
                  const SizedBox(height: 12),
                  ...provider.activeQuests.map((q) => ActiveQuestCard(
                    quest: q,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => QuestChainDetailScreen(quest: q)),
                    ),
                  )),
                  const SizedBox(height: 24),
                ],
                SectionHeader(title: 'Available Quests', count: QuestChains.all.length),
                const SizedBox(height: 12),
                ...QuestChains.all
                    .where((q) => !provider.activeQuests.any((a) => a.id == q.id))
                    .where((q) => !provider.completedQuests.any((c) => c.id == q.id))
                    .map((q) => AvailableQuestCard(
                      quest: q,
                      onStart: () => showStartQuestDialog(context, q),
                    )),
                if (provider.completedQuests.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SectionHeader(title: 'Completed', count: provider.completedCount),
                  const SizedBox(height: 12),
                  ...provider.completedQuests.map((q) => CompletedQuestCard(
                    quest: q,
                    onRepeat: () async {
                      final confirmed = await ConfirmDialog.show(
                        context,
                        title: 'Restart quest?',
                        message:
                            'Restart "${q.title}"? Your progress on this completed quest will be reset to the beginning.',
                        confirmLabel: 'Restart',
                        isDestructive: false,
                        icon: Icons.replay,
                      );
                      if (confirmed && context.mounted) {
                        context.read<QuestChainProvider>().resetQuest(q.id);
                        Haptics.success();
                      }
                    },
                  )),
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

  Widget _buildBossSection(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final activeBossId = userProvider.user.bossProgress.activeBossId;
    final boss = activeBossId != null ? BossQuestLibrary.getBossById(activeBossId) : null;

    return BossSection(
      boss: boss,
      bossCurrentHealth: userProvider.user.bossProgress.bossCurrentHealth,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BossQuestScreen()),
      ),
    );
  }

  void _showCreateQuestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const CreateQuestDialogContent(),
    );
  }
}
