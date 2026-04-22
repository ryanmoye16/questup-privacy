import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/colors.dart';

class HomeDashboardWidget extends StatelessWidget {
  final List<Habit> habits;
  final int level;
  final int streak;
  final int completionsToday;

  const HomeDashboardWidget({
    super.key,
    required this.habits,
    required this.level,
    required this.streak,
    required this.completionsToday,
  });

  @override
  Widget build(BuildContext context) {
    final nextHabit = _getNextIncompleteHabit();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF059669)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.limeGreen.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Text(
                    '⚔️',
                    style: TextStyle(fontSize: 24),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'QuestUp',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Level $level',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Your Next Quest',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            nextHabit?.name ?? 'Add your first quest!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (nextHabit != null) ...[
            const SizedBox(height: 4),
            Text(
              '${nextHabit.xpReward} XP • ${_getTypeLabel(nextHabit.type)}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStat(Icons.local_fire_department, '🔥', '$streak day streak'),
              const SizedBox(width: 24),
              _buildStat(Icons.check_circle, '✓', '$completionsToday done today'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(IconData icon, String emoji, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Habit? _getNextIncompleteHabit() {
    for (final habit in habits) {
      if (!habit.isArchived && !habit.isCompletedToday()) {
        return habit;
      }
    }
    return habits.isNotEmpty ? habits.first : null;
  }

  String _getTypeLabel(HabitType type) {
    switch (type) {
      case HabitType.daily:
        return 'Daily';
      case HabitType.weekly:
        return 'Weekly';
      case HabitType.todo:
        return 'To-Do';
    }
  }
}

class SmallStatWidget extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;

  const SmallStatWidget({
    super.key,
    required this.emoji,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
