import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quest_chain_provider.dart';
import '../providers/user_provider.dart';
import '../models/quest_chain.dart';
import '../theme/colors.dart';
import '../utils/haptics.dart';

class QuestChainDetailScreen extends StatelessWidget {
  final QuestChain quest;

  const QuestChainDetailScreen({super.key, required this.quest});

  @override
  Widget build(BuildContext context) {
    final currentQuest = context.watch<QuestChainProvider>().activeQuests.firstWhere(
      (q) => q.id == quest.id,
      orElse: () => quest,
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(currentQuest.title),
        actions: [
          PopupMenuButton(
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'abandon',
                child: Text('Abandon Quest'),
              ),
            ],
            onSelected: (value) {
              if (value == 'abandon') {
                _showAbandonDialog(context, currentQuest);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(currentQuest),
            const SizedBox(height: 24),
            _buildStepsList(context, currentQuest),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(QuestChain quest) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.levelPurple, AppColors.levelPurple.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(quest.icon, style: const TextStyle(fontSize: 40)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quest.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quest.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat('Days', '${quest.totalDays}', Icons.calendar_today),
              _buildStat('Steps', '${quest.steps.length}', Icons.flag),
              _buildStat('XP', '${quest.totalXpReward}', Icons.star),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: quest.progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation(AppColors.xpGold),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(quest.progress * 100).round()}% Complete',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildStepsList(BuildContext context, QuestChain quest) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Steps',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.forTextPrimary(context),
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(quest.steps.length, (index) {
          final step = quest.steps[index];
          final isCompleted = step.status == QuestStepStatus.completed;
          final isSkipped = step.status == QuestStepStatus.skipped;
          final isCurrent = index == quest.currentStep && !isCompleted && !isSkipped;

          return _buildStepCard(context, quest, step, index, isCompleted, isSkipped, isCurrent);
        }),
      ],
    );
  }

  Widget _buildStepCard(
    BuildContext context,
    QuestChain quest,
    QuestStep step,
    int index,
    bool isCompleted,
    bool isSkipped,
    bool isCurrent,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userProvider = context.read<UserProvider>();
    final chainProvider = context.read<QuestChainProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.parchmentCardDark : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: isCurrent
            ? Border.all(color: AppColors.limeGreen, width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: isCurrent
                    ? () {
                        Haptics.success();
                        chainProvider.completeStep(quest.id, index);
                        userProvider.addXp(step.xpReward);
                        _showXpSnackbar(context, step.xpReward);
                      }
                    : null,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.limeGreen
                        : isSkipped
                            ? AppColors.forTextSecondary(context)
                            : isCurrent
                                ? AppColors.limeGreen.withValues(alpha: 0.2)
                                : AppColors.cardBackground,
                    shape: BoxShape.circle,
                    border: isCurrent
                        ? Border.all(color: AppColors.limeGreen, width: 2)
                        : null,
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : isSkipped
                            ? const Icon(Icons.skip_next, color: Colors.white, size: 20)
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isCurrent ? AppColors.limeGreen : AppColors.forTextSecondary(context),
                                ),
                              ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isCompleted || isSkipped
                            ? AppColors.forTextSecondary(context)
                            : AppColors.forTextPrimary(context),
                        decoration: isSkipped ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (step.description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        step.description!,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.forTextSecondary(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.limeGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Current',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              if (!isCompleted && !isSkipped && !isCurrent)
                IconButton(
                  icon: Icon(Icons.skip_next, color: AppColors.forTextSecondary(context)),
                  onPressed: () {
                    chainProvider.skipStep(quest.id, index);
                  },
                ),
            ],
          ),
          if (isCurrent) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Haptics.success();
                  chainProvider.completeStep(quest.id, index);
                  userProvider.addXp(step.xpReward);
                  _showXpSnackbar(context, step.xpReward);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.limeGreen,
                  foregroundColor: AppColors.forTextPrimary(context),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.check_circle),
                label: Text(
                  'Complete & Earn ${step.xpReward} XP',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showXpSnackbar(BuildContext context, int xp) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.star, color: AppColors.xpGold),
            const SizedBox(width: 8),
            Text('+$xp XP earned!'),
          ],
        ),
        backgroundColor: AppColors.levelPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showAbandonDialog(BuildContext context, QuestChain quest) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Abandon Quest?'),
        content: const Text('You will lose all progress on this quest.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Going'),
          ),
          ElevatedButton(
            onPressed: () {
              Haptics.heavy();
              context.read<QuestChainProvider>().abandonQuest(quest.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.healthRed),
            child: const Text('Abandon'),
          ),
        ],
      ),
    );
  }
}
