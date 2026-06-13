import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pomodoro_session.dart';
import '../models/models.dart';
import '../constants/game_balance.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';
import '../widgets/common/confirm_dialog.dart';
import '../widgets/common/empty_state.dart';
import 'add_habit_screen.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  late PomodoroSession _session;
  bool _linkedToHabit = false;
  String? _linkedHabitId;
  int _workDuration = 25;
  int _shortBreak = 5;
  int _longBreak = 15;
  int _sessionsBeforeLongBreak = 4;

  @override
  void initState() {
    super.initState();
    _session = PomodoroSession(
      onComplete: _onPhaseComplete,
      onTick: _onTick,
    );
  }

  void _recreateSession() {
    _session.dispose();
    _session = PomodoroSession(
      workDuration: _workDuration,
      shortBreakDuration: _shortBreak,
      longBreakDuration: _longBreak,
      sessionsBeforeLongBreak: _sessionsBeforeLongBreak,
      onComplete: _onPhaseComplete,
      onTick: _onTick,
    );
  }
  
  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }
  
  void _onTick(int seconds) {
    if (mounted) setState(() {});
  }
  
  void _onPhaseComplete() {
    if (_linkedToHabit && _linkedHabitId != null) {
      final userProvider = context.read<UserProvider>();
      final xpReward = (_session.workDuration * GameBalance.pomodoroXpPerMinute)
          .clamp(GameBalance.pomodoroXpFloor, GameBalance.pomodoroXpCeiling);
      userProvider.addXp(xpReward);
    }
    if (mounted) setState(() {});
  }
  
  void _startFocus() {
    setState(() {
      _session.startWork();
    });
  }
  
  void _togglePause() {
    setState(() {
      if (_session.state == PomodoroState.paused) {
        _session.resume();
      } else {
        _session.pause();
      }
    });
  }
  
  void _skipPhase() {
    setState(() {
      _session.skip();
    });
  }
  
  Future<void> _reset() async {
    if (_session.state == PomodoroState.idle) {
      setState(() => _session.reset());
      return;
    }
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'End session?',
      message:
          'You will lose your current progress in this focus block. Completed sessions are still counted.',
      confirmLabel: 'End Session',
      isDestructive: true,
      icon: Icons.stop_circle,
    );
    if (confirmed) {
      setState(() => _session.reset());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Focus Chamber'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showSettingsDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Linked Habit Card
            if (_session.state == PomodoroState.idle) _buildLinkedHabitCard(isDark),
            
            const SizedBox(height: 32),
            
            // Timer Circle
            _buildTimerCircle(isDark),
            
            const SizedBox(height: 32),
            
            // Session Info
            _buildSessionInfo(),
            
            const SizedBox(height: 32),
            
            // Controls
            _buildControls(),
            
            const SizedBox(height: 32),
            
            // Stats
            _buildStatsCard(isDark),
          ],
        ),
      ),
    );
  }
  
  Widget _buildLinkedHabitCard(bool isDark) {
    final habits = context.watch<HabitProvider>().habits;
    final dailyHabits = habits.where((h) => h.type == HabitType.daily && !h.isArchived).toList();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.link, color: AppColors.limeGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'Link to Habit (earn bonus XP)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (dailyHabits.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: EmptyState(
                emoji: '⏱️',
                title: 'No daily habits yet',
                subtitle:
                    'Create a daily habit to link it to your focus sessions.',
                actionLabel: 'Create Habit',
                onAction: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddHabitScreen()),
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: dailyHabits.map((habit) {
                final isSelected = _linkedHabitId == habit.id;
                final isCompleted = context.watch<HabitProvider>().isCompletedToday(habit.id);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _linkedToHabit = !isSelected;
                      _linkedHabitId = !isSelected ? habit.id : null;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.limeGreen.withValues(alpha: 0.3)
                          : (isDark ? AppColors.parchmentCardDark : Colors.grey[200]),
                      borderRadius: BorderRadius.circular(20),
                      border: isSelected
                          ? Border.all(color: AppColors.limeGreen, width: 2)
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isCompleted)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Icon(Icons.check_circle, size: 14, color: AppColors.limeGreen),
                          ),
                        Text(
                          habit.name,
                          style: TextStyle(
                            color: isSelected 
                                ? AppColors.limeGreen 
                                : (isDark ? Colors.white : AppColors.textPrimary),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          if (_linkedHabitId != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.xpGold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, size: 12, color: AppColors.xpGold),
                  const SizedBox(width: 4),
                  Text(
                    '+5 XP bonus on completion',
                    style: TextStyle(fontSize: 10, color: AppColors.xpGold),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildTimerCircle(bool isDark) {
    final isWorking = _session.state == PomodoroState.working;
    final isOnBreak = _session.state == PomodoroState.onBreak;
    final isPaused = _session.state == PomodoroState.paused;
    
    Color getColor() {
      if (isWorking) return AppColors.healthRed;
      if (isOnBreak) return AppColors.limeGreen;
      if (isPaused) return Colors.orange;
      return AppColors.levelPurple;
    }
    
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 280,
          height: 280,
          child: CircularProgressIndicator(
            value: _session.state == PomodoroState.idle ? 0 : _session.progress,
            strokeWidth: 12,
            backgroundColor: isDark ? Colors.grey[800] : Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(getColor()),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _session.state == PomodoroState.idle 
                  ? '25:00' 
                  : _session.formattedTime,
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getStateText(),
              style: TextStyle(
                fontSize: 18,
                color: getColor(),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  String _getStateText() {
    switch (_session.state) {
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
  
  Widget _buildSessionInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildInfoItem('Sessions', _session.completedSessions.toString()),
        _buildInfoItem('Focus Time', '${_session.totalFocusMinutes}m'),
        _buildInfoItem('Next Break', _session.completedSessions % 4 == 3 ? '15m' : '5m'),
      ],
    );
  }
  
  Widget _buildInfoItem(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.limeGreen,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white70 : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
  
  Widget _buildControls() {
    if (_session.state == PomodoroState.idle) {
      return ElevatedButton.icon(
        onPressed: _startFocus,
        icon: const Icon(Icons.play_arrow),
        label: const Text('Start Focus Session'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.healthRed,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      );
    }
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _togglePause,
          icon: Icon(
            _session.state == PomodoroState.paused ? Icons.play_arrow : Icons.pause,
            size: 32,
          ),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.levelPurple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(width: 16),
        IconButton(
          onPressed: _skipPhase,
          icon: const Icon(Icons.skip_next, size: 32),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.limeGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(width: 16),
        IconButton(
          onPressed: _reset,
          icon: const Icon(Icons.stop, size: 32),
          style: IconButton.styleFrom(
            backgroundColor: Colors.grey,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }
  
  Widget _buildStatsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Today\'s Stats',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatRow(
                  Icons.check_circle,
                  'Sessions',
                  _session.completedSessions.toString(),
                  AppColors.limeGreen,
                ),
              ),
              Expanded(
                child: _buildStatRow(
                  Icons.timer,
                  'Minutes',
                  _session.totalFocusMinutes.toString(),
                  AppColors.levelPurple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatRow(IconData icon, String label, String value, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  void _showSettingsDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    int tempWork = _workDuration;
    int tempShort = _shortBreak;
    int tempLong = _longBreak;
    int tempSessions = _sessionsBeforeLongBreak;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF2A2D2A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Timer Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              _buildEditableSettingRow(
                'Work Duration',
                tempWork,
                (v) => setModalState(() => tempWork = v),
                isDark,
                5, 60,
              ),
              _buildEditableSettingRow(
                'Short Break',
                tempShort,
                (v) => setModalState(() => tempShort = v),
                isDark,
                1, 30,
              ),
              _buildEditableSettingRow(
                'Long Break',
                tempLong,
                (v) => setModalState(() => tempLong = v),
                isDark,
                5, 60,
              ),
              _buildEditableSettingRow(
                'Sessions before Long Break',
                tempSessions,
                (v) => setModalState(() => tempSessions = v),
                isDark,
                2, 10,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _workDuration = tempWork;
                      _shortBreak = tempShort;
                      _longBreak = tempLong;
                      _sessionsBeforeLongBreak = tempSessions;
                      _recreateSession();
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.limeGreen,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Save Settings', style: TextStyle(color: Colors.black)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditableSettingRow(
    String label,
    int value,
    void Function(int) onChanged,
    bool isDark,
    int min,
    int max,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
              ),
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: value > min ? () => onChanged(value - 1) : null,
                color: AppColors.limeGreen,
              ),
              Container(
                width: 50,
                alignment: Alignment.center,
                child: Text(
                  '$value',
                  style: TextStyle(
                    color: AppColors.limeGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: value < max ? () => onChanged(value + 1) : null,
                color: AppColors.limeGreen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
