import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/colors.dart';
import 'icons/icons.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final bool isCompletedToday;
  final VoidCallback onComplete;
  final VoidCallback? onTap;

  const HabitCard({
    super.key,
    required this.habit,
    required this.isCompletedToday,
    required this.onComplete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // The complete-button MUST sit above the card's outer GestureDetector
    // (which opens the edit screen). Otherwise a tap anywhere in the
    // 48dp hit area of the button still routes to the parent's onTap.
    // We use a Stack with the complete button as a positioned overlay
    // that consumes the hit before it reaches the card body.
    return IntrinsicHeight(
      child: Stack(
        children: [
          // The card body is the "edit this quest" target. We use a
          // Semantics wrapper with `onTap` so screen readers announce it
          // as a separate "Edit Morning Walk" button, and so the
          // accessibility tree exposes it as a button (which Flutter
          // requires `button: true` + `onTap` together).
          Semantics(
            button: true,
            label: 'Edit ${habit.name}',
            onTap: onTap,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isCompletedToday
                    ? AppColors.forSubtleBackground(context)
                    : (isDark
                        ? AppColors.parchmentCardDark
                        : AppColors.cardBackground),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isCompletedToday
                      ? AppColors.success.withValues(alpha: 0.5)
                      : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 48dp spacer reserves room for the overlaid complete button
                  // so the title and XP row don't shift.
                  const SizedBox(width: 48),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                habit.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isCompletedToday
                                      ? (isDark
                                          ? Colors.white54
                                          : AppColors.textSecondary)
                                      : (isDark
                                          ? AppColors.textWarmLight
                                          : AppColors.textPrimary),
                                  decoration: isCompletedToday
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                            _buildPriorityBadge(),
                          ],
                        ),
                        if (habit.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            habit.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.white60
                                  : AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildTag(_getTypeLabel(), _getTypeColor()),
                            const SizedBox(width: 8),
                            if (habit.streak > 0) ...[
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: StreakFireIcon(
                                  size: 14,
                                  primaryColor: AppColors.streakFire,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${habit.streak}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.streakFire,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: LevelStarIcon(size: 14),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '+${habit.xpReward} XP',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.xpGold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: AppColors.forTextSecondary(context).withValues(alpha: 0.5),
                  ),
                ],
              ),
            ),
            ),
          ),
          // The complete button is a positioned overlay so its gesture wins
          // over the card body's GestureDetector (otherwise the parent always
          // intercepts the tap, making the button un-tappable).
          Positioned(
            left: 16,
            top: 16,
            child: _buildCompleteButton(context, isCompletedToday),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteButton(BuildContext context, bool isCompleted) {
    final label = isCompleted
        ? 'Completed for today: ${habit.name}'
        : 'Mark complete: ${habit.name}, +${habit.xpReward} XP';
    return Semantics(
      label: label,
      button: true,
      enabled: !isCompleted,
      excludeSemantics: true,
      child: Tooltip(
        message: isCompleted
            ? 'Completed for today'
            : 'Mark complete (+${habit.xpReward} XP)',
        child: GestureDetector(
          onTap: isCompleted ? null : onComplete,
          // 48dp minimum tap target (per Material accessibility guidance)
          // — wrap the 32dp visual in a 48dp hit area centered on it.
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.success : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted
                      ? AppColors.success
                      : AppColors.textSecondary.withValues(alpha: 0.4),
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const CheckCompleteIcon(size: 18, primaryColor: Colors.white)
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityBadge() {
    Color color;
    String label;
    
    switch (habit.priority) {
      case HabitPriority.high:
        color = AppColors.fireAmber;  // Was coral - warm amber fits high priority
        label = 'High';
        break;
      case HabitPriority.medium:
        color = AppColors.royalPurple;  // Was cyan - royal purple for medium
        label = 'Med';
        break;
      case HabitPriority.low:
        color = AppColors.textSecondary;
        label = 'Low';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  String _getTypeLabel() {
    switch (habit.type) {
      case HabitType.daily:
        return 'Daily';
      case HabitType.weekly:
        return 'Weekly';
      case HabitType.todo:
        return 'To-Do';
    }
  }

  Color _getTypeColor() {
    switch (habit.type) {
      case HabitType.daily:
        return AppColors.emerald;  // Was limeGreen - success/completion
      case HabitType.weekly:
        return AppColors.royalPurple;  // Was cyan - purple for weekly
      case HabitType.todo:
        return AppColors.levelPurple;
    }
  }
}
