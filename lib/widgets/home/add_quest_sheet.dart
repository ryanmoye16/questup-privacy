import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../icons/icons.dart';
import '../../models/habit_template.dart';
import '../../screens/add_habit_screen.dart';
import '../../screens/template_picker_screen.dart';
import '../../screens/pomodoro_screen.dart';

/// Bottom sheet shown when the user taps the FAB — lets them create a custom
/// quest, pick a template, or start a pomodoro focus session.
class AddQuestSheet extends StatelessWidget {
  const AddQuestSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const AddQuestSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Add New Quest',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.forTextPrimary(context),
              ),
            ),
            const SizedBox(height: 20),
            _OptionTile(
              icon: const QuestIcon(
                size: 28,
                primaryColor: Colors.white,
                accentColor: Colors.white,
              ),
              title: 'Create Custom Quest',
              subtitle: 'Design your own quest from scratch',
              color: AppColors.emerald,
              onTap: () {
                final nav = Navigator.of(context);
                nav.pop();
                nav.push(
                  MaterialPageRoute(builder: (_) => const AddHabitScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            _OptionTile(
              icon: const LevelStarIcon(size: 28),
              title: 'Choose Template',
              subtitle: 'Start with a proven habit template',
              color: AppColors.royalPurple,
              onTap: () async {
                final nav = Navigator.of(context);
                nav.pop();
                final template = await nav.push(
                  MaterialPageRoute(builder: (_) => const TemplatePickerScreen()),
                );
                if (template != null && template is HabitTemplate) {
                  nav.push(
                    MaterialPageRoute(
                      builder: (_) => AddHabitScreen(template: template),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 12),
            _OptionTile(
              icon: const StreakFireIcon(size: 28),
              title: 'Pomodoro Timer',
              subtitle: 'Start a focus session',
              color: AppColors.fireRed,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PomodoroScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: color == AppColors.emerald
              ? AppColors.emeraldGradient
              : color == AppColors.royalPurple
                  ? AppColors.purpleGradient
                  : AppColors.fireGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: icon,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.forTextSecondary(context)),
          ],
        ),
      ),
    );
  }
}
