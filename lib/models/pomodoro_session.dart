import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/storage_keys.dart';

enum PomodoroState { idle, working, onBreak, paused }

class PomodoroSession {
  final int workDuration; // in minutes
  final int shortBreakDuration;
  final int longBreakDuration;
  final int sessionsBeforeLongBreak;
  
  PomodoroState state = PomodoroState.idle;
  int secondsRemaining = 0;
  int completedSessions = 0;
  int totalFocusMinutes = 0;
  Timer? _timer;
  PomodoroState _prePauseState = PomodoroState.idle;
  
  final void Function()? onComplete;
  final void Function(int seconds)? onTick;
  
  static const String _prefsKey = StorageKeys.pomodoroStats;
  
  PomodoroSession({
    this.workDuration = 25,
    this.shortBreakDuration = 5,
    this.longBreakDuration = 15,
    this.sessionsBeforeLongBreak = 4,
    this.onComplete,
    this.onTick,
  }) {
    _loadStats();
  }
  
  Future<void> _loadStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_prefsKey);
      if (data != null) {
        final json = jsonDecode(data);
        completedSessions = json['completedSessions'] ?? 0;
        totalFocusMinutes = json['totalFocusMinutes'] ?? 0;
      }
    } catch (e) {
      // Ignore - use defaults
    }
  }
  
  Future<void> _saveStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode({
        'completedSessions': completedSessions,
        'totalFocusMinutes': totalFocusMinutes,
      }));
    } catch (e) {
      // Ignore save failures
    }
  }
  
  void startWork() {
    _timer?.cancel();
    state = PomodoroState.working;
    secondsRemaining = workDuration * 60;
    _startTimer();
  }
  
  void startBreak() {
    _timer?.cancel();
    final isLongBreak = (completedSessions + 1) % sessionsBeforeLongBreak == 0;
    state = PomodoroState.onBreak;
    secondsRemaining = isLongBreak 
        ? longBreakDuration * 60 
        : shortBreakDuration * 60;
    _startTimer();
  }
  
  void pause() {
    _timer?.cancel();
    _prePauseState = state;
    state = PomodoroState.paused;
  }
  
  void resume() {
    if (state == PomodoroState.paused) {
      state = _prePauseState;
      _startTimer();
    }
  }
  
  void reset() {
    _timer?.cancel();
    state = PomodoroState.idle;
    secondsRemaining = 0;
  }
  
  void skip() {
    _timer?.cancel();
    if (state == PomodoroState.working) {
      completedSessions++;
      totalFocusMinutes += workDuration;
      _saveStats();
      startBreak();
    } else if (state == PomodoroState.onBreak) {
      startWork();
    }
  }
  
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining > 0) {
        secondsRemaining--;
        onTick?.call(secondsRemaining);
      } else {
        timer.cancel();
        _onPhaseComplete();
      }
    });
  }
  
  void _onPhaseComplete() {
    if (state == PomodoroState.working) {
      completedSessions++;
      totalFocusMinutes += workDuration;
      _saveStats();
      startBreak();
    } else if (state == PomodoroState.onBreak) {
      startWork();
    }
    onComplete?.call();
  }
  
  String get formattedTime {
    final minutes = secondsRemaining ~/ 60;
    final seconds = secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  
  double get progress {
    if (state == PomodoroState.idle) return 0;
    final total = state == PomodoroState.working 
        ? workDuration * 60 
        : (secondsRemaining > shortBreakDuration * 60 
            ? longBreakDuration * 60 
            : shortBreakDuration * 60);
    return 1 - (secondsRemaining / total);
  }
  
  bool get isRunning => _timer?.isActive ?? false;
  
  void dispose() {
    _timer?.cancel();
  }
}
