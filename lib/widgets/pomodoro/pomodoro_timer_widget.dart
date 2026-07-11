import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/pomodoro_session.dart';
import '../../theme/colors.dart';

/// A self-refreshing timer display for the pomodoro screen.
///
/// Uses its own [Timer.periodic] at 1-second intervals rather than relying on
/// the parent widget's `setState`, so that only the timer circle and labels
/// rebuild on each tick — the rest of the screen stays untouched.
class PomodoroTimerWidget extends StatefulWidget {
  final PomodoroSession session;
  final bool isDark;

  const PomodoroTimerWidget({
    super.key,
    required this.session,
    required this.isDark,
  });

  @override
  State<PomodoroTimerWidget> createState() => _PomodoroTimerWidgetState();
}

class _PomodoroTimerWidgetState extends State<PomodoroTimerWidget> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Tick every second so the displayed time and progress ring stay current
    // without forcing a rebuild of the entire PomodoroScreen.
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final isDark = widget.isDark;
    final isWorking = session.state == PomodoroState.working;
    final isOnBreak = session.state == PomodoroState.onBreak;
    final isPaused = session.state == PomodoroState.paused;

    Color timerColor;
    if (isWorking) {
      timerColor = AppColors.healthRed;
    } else if (isOnBreak) {
      timerColor = AppColors.limeGreen;
    } else if (isPaused) {
      timerColor = Colors.orange;
    } else {
      timerColor = AppColors.levelPurple;
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 280,
          height: 280,
          child: CircularProgressIndicator(
            value:
                session.state == PomodoroState.idle ? 0 : session.progress,
            strokeWidth: 12,
            backgroundColor: isDark ? Colors.grey[800] : Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(timerColor),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              session.state == PomodoroState.idle
                  ? '25:00'
                  : session.formattedTime,
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.textWarmLight
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _stateLabel(session.state),
              style: TextStyle(
                fontSize: 18,
                color: timerColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _stateLabel(PomodoroState state) {
    switch (state) {
      case PomodoroState.idle:
        return 'Ready to Focus';
      case PomodoroState.working:
        return 'Stay Focused!';
      case PomodoroState.onBreak:
        return 'Take a Break';
      case PomodoroState.paused:
        return 'Paused';
    }
  }
}
