import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pomodoro_session.dart';
import '../models/models.dart';
import '../providers/habit_provider.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  late PomodoroSession _session;
  bool _linkedToHabit = false;
  String? _linkedHabitId;
  
  @override
  void initState() {
    super.initState();
    _session = PomodoroSession(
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
      // Award XP for focus session
      userProvider.addXp(5); // Small XP reward for completing focus
    }
    setState(() {});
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
  
  void _reset() {
    setState(() {
      _session.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Pomodoro Focus'),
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
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (dailyHabits.isEmpty)
            Text(
              'No daily habits to link. Create one first!',
              style: TextStyle(
                color: isDark ? Colors.white70 : AppColors.textSecondary,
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
                          : (isDark ? const Color(0xFF3A3A3A) : Colors.grey[200]),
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
                color: isDark ? Colors.white : AppColors.textPrimary,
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
              color: isDark ? Colors.white : AppColors.textPrimary,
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
                color: isDark ? Colors.white : AppColors.textPrimary,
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
    
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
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
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            _buildSettingRow('Work Duration', '25 min'),
            _buildSettingRow('Short Break', '5 min'),
            _buildSettingRow('Long Break', '15 min'),
            _buildSettingRow('Sessions before Long Break', '4'),
            const SizedBox(height: 16),
            Text(
              'Settings are presets for now',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSettingRow(String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: AppColors.limeGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
