import 'package:flutter/material.dart';
import '../../models/quest_chain.dart';
import '../../theme/colors.dart';

/// A card showing a completed quest chain with a repeat action.
class CompletedQuestCard extends StatelessWidget {
  final QuestChain quest;
  final VoidCallback onRepeat;

  const CompletedQuestCard({
    super.key,
    required this.quest,
    required this.onRepeat,
  });

  @override
  Widget build(BuildContext context) {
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
            onPressed: onRepeat,
            child: const Text('Repeat'),
          ),
        ],
      ),
    );
  }
}
