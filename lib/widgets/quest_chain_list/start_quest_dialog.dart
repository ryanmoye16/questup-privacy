import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/quest_chain.dart';
import '../../providers/quest_chain_provider.dart';
import '../../theme/colors.dart';

/// Shows a dialog to confirm starting a quest chain.
void showStartQuestDialog(BuildContext context, QuestChain quest) {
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
