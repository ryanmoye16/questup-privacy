import 'package:flutter/material.dart';
import '../../models/inventory.dart';
import '../../theme/colors.dart';

/// A row of stat chips showing non-zero equipment stats.
class StatsRow extends StatelessWidget {
  final ItemStats stats;
  final bool isDark;

  const StatsRow({super.key, required this.stats, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    if (stats.strength != 0) chips.add(StatChip(emoji: '💪', value: stats.strength));
    if (stats.intelligence != 0) chips.add(StatChip(emoji: '🧠', value: stats.intelligence));
    if (stats.constitution != 0) chips.add(StatChip(emoji: '🛡️', value: stats.constitution));
    if (stats.perception != 0) chips.add(StatChip(emoji: '👁️', value: stats.perception));
    if (stats.speed != 0) chips.add(StatChip(emoji: '⚡', value: stats.speed));

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips,
    );
  }
}

/// A single stat chip showing emoji and signed value.
class StatChip extends StatelessWidget {
  final String emoji;
  final int value;

  const StatChip({super.key, required this.emoji, required this.value});

  @override
  Widget build(BuildContext context) {
    final sign = value > 0 ? '+' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.limeGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.limeGreen.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 2),
          Text(
            '$sign$value',
            style: const TextStyle(
              color: AppColors.limeGreen,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small info chip for displaying labels like level requirement or sell price.
class InfoChip extends StatelessWidget {
  final String text;
  final bool isDark;

  const InfoChip({super.key, required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isDark ? Colors.white70 : AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
