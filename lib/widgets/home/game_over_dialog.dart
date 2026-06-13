import 'package:flutter/material.dart';
import '../../models/rewards.dart';
import '../../theme/colors.dart';

/// Modal that appears when the player dies. Non-dismissible — they have to
/// press "Rise Again" to acknowledge the penalty and continue.
class GameOverDialog extends StatelessWidget {
  const GameOverDialog({super.key, required this.result});

  final DeathResult result;

  static Future<void> show(BuildContext context, DeathResult result) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameOverDialog(result: result),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.sentiment_very_dissatisfied, color: AppColors.healthRed, size: 32),
          SizedBox(width: 12),
          Text('GAME OVER', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('You have fallen! Here is your penalty:', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          _PenaltyRow(icon: Icons.trending_down, label: 'XP Lost', value: '-${result.xpLost}'),
          _PenaltyRow(icon: Icons.monetization_on, label: 'Gold Lost', value: '-${result.goldLost}'),
          _PenaltyRow(icon: Icons.arrow_downward, label: 'Level', value: '${result.newLevel}'),
          if (result.streakLost > 0)
            _PenaltyRow(
              icon: Icons.local_fire_department,
              label: 'Streak Lost',
              value: '${result.streakLost} days → 0',
            ),
          if (result.bossWiped)
            const _PenaltyRow(
              icon: Icons.warning,
              label: 'Boss Progress',
              value: 'WIPED',
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Rise Again'),
        ),
      ],
    );
  }
}

class _PenaltyRow extends StatelessWidget {
  const _PenaltyRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.healthRed),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.healthRed,
            ),
          ),
        ],
      ),
    );
  }
}
