import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/pomodoro_service.dart';
import '../theme/colors.dart';

class PomodoroWidget extends StatelessWidget {
  const PomodoroWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PomodoroService>(
      builder: (context, pomodoro, _) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _getBorderColor(pomodoro.state),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    pomodoro.stateLabel,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _getBorderColor(pomodoro.state),
                    ),
                  ),
                  if (pomodoro.completedSessions > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.limeGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${pomodoro.completedSessions} sessions',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.limeGreen,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              // Timer display
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: pomodoro.progress,
                      strokeWidth: 8,
                      backgroundColor: AppColors.textSecondary.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation(_getBorderColor(pomodoro.state)),
                    ),
                  ),
                  Text(
                    pomodoro.displayTime,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildControlButton(
                    context,
                    icon: Icons.stop,
                    label: 'Stop',
                    onTap: pomodoro.stop,
                    color: AppColors.coral,
                  ),
                  if (pomodoro.state == PomodoroState.idle)
                    _buildControlButton(
                      context,
                      icon: Icons.play_arrow,
                      label: 'Start',
                      onTap: () => pomodoro.startWork(),
                      color: AppColors.limeGreen,
                      isPrimary: true,
                    )
                  else if (pomodoro.isRunning)
                    _buildControlButton(
                      context,
                      icon: Icons.pause,
                      label: 'Pause',
                      onTap: pomodoro.pause,
                      color: AppColors.cyan,
                    )
                  else
                    _buildControlButton(
                      context,
                      icon: Icons.play_arrow,
                      label: 'Resume',
                      onTap: pomodoro.resume,
                      color: AppColors.limeGreen,
                    ),
                  _buildControlButton(
                    context,
                    icon: Icons.skip_next,
                    label: 'Skip',
                    onTap: pomodoro.state == PomodoroState.working
                        ? pomodoro.skipToBreak
                        : pomodoro.skipToWork,
                    color: AppColors.levelPurple,
                  ),
                ],
              ),
              if (pomodoro.linkedHabitId != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Linked to habit',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildControlButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isPrimary ? color : color.withOpacity(0.15),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
        child: Icon(
          icon,
          color: isPrimary ? Colors.white : color,
          size: 24,
        ),
      ),
    );
  }

  Color _getBorderColor(PomodoroState state) {
    switch (state) {
      case PomodoroState.working:
        return AppColors.limeGreen;
      case PomodoroState.onBreak:
        return AppColors.cyan;
      case PomodoroState.paused:
        return AppColors.levelPurple;
      case PomodoroState.idle:
        return AppColors.textSecondary;
    }
  }
}
