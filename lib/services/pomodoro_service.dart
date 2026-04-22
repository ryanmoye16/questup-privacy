import 'dart:async';
import 'package:flutter/foundation.dart';

enum PomodoroState { idle, working, onBreak, paused }

class PomodoroService extends ChangeNotifier {
  static const int defaultWorkMinutes = 25;
  static const int defaultBreakMinutes = 5;
  static const int defaultLongBreakMinutes = 15;
  static const int sessionsBeforeLongBreak = 4;

  Timer? _timer;
  int _remainingSeconds = defaultWorkMinutes * 60;
  int _completedSessions = 0;
  PomodoroState _state = PomodoroState.idle;
  String? _linkedHabitId;
  int _workMinutes = defaultWorkMinutes;
  int _breakMinutes = defaultBreakMinutes;
  int _longBreakMinutes = defaultLongBreakMinutes;
  bool _isRunning = false;

  // Callbacks for notifications/sounds
  VoidCallback? onComplete;
  VoidCallback? onTick;

  int get remainingSeconds => _remainingSeconds;
  int get completedSessions => _completedSessions;
  PomodoroState get state => _state;
  String? get linkedHabitId => _linkedHabitId;
  bool get isRunning => _isRunning;
  
  int get workMinutes => _workMinutes;
  int get breakMinutes => _breakMinutes;
  int get longBreakMinutes => _longBreakMinutes;

  String get displayTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get stateLabel {
    switch (_state) {
      case PomodoroState.idle:
        return 'Ready';
      case PomodoroState.working:
        return 'Focus Time';
      case PomodoroState.onBreak:
        return 'Break Time';
      case PomodoroState.paused:
        return 'Paused';
    }
  }

  double get progress {
    int totalSeconds;
    switch (_state) {
      case PomodoroState.working:
        totalSeconds = _workMinutes * 60;
        break;
      case PomodoroState.onBreak:
        totalSeconds = _completedSessions % sessionsBeforeLongBreak == 0
            ? _longBreakMinutes * 60
            : _breakMinutes * 60;
        break;
      default:
        totalSeconds = _workMinutes * 60;
    }
    return 1 - (_remainingSeconds / totalSeconds);
  }

  void setDurations({int? work, int? breakTime, int? longBreak}) {
    _workMinutes = work ?? _workMinutes;
    _breakMinutes = breakTime ?? _breakMinutes;
    _longBreakMinutes = longBreak ?? _longBreakMinutes;
    notifyListeners();
  }

  void startWork({String? habitId}) {
    _linkedHabitId = habitId;
    _state = PomodoroState.working;
    _remainingSeconds = _workMinutes * 60;
    _isRunning = true;
    _startTimer();
    notifyListeners();
  }

  void startBreak() {
    _state = PomodoroState.onBreak;
    // Check if it's time for a long break
    if (_completedSessions > 0 && _completedSessions % sessionsBeforeLongBreak == 0) {
      _remainingSeconds = _longBreakMinutes * 60;
    } else {
      _remainingSeconds = _breakMinutes * 60;
    }
    _isRunning = true;
    _startTimer();
    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _isRunning = false;
    _state = PomodoroState.paused;
    notifyListeners();
  }

  void resume() {
    if (_state == PomodoroState.paused) {
      _state = _remainingSeconds <= (_workMinutes * 60) * 0.5
          ? PomodoroState.working
          : PomodoroState.onBreak;
      _isRunning = true;
      _startTimer();
      notifyListeners();
    }
  }

  void stop() {
    _timer?.cancel();
    _isRunning = false;
    _state = PomodoroState.idle;
    _remainingSeconds = _workMinutes * 60;
    _linkedHabitId = null;
    notifyListeners();
  }

  void reset() {
    stop();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        onTick?.call();
        notifyListeners();
      } else {
        _timer?.cancel();
        _onTimerComplete();
      }
    });
  }

  void _onTimerComplete() {
    _isRunning = false;
    
    if (_state == PomodoroState.working) {
      // Work session complete
      _completedSessions++;
      onComplete?.call();
      startBreak();
    } else {
      // Break complete
      _state = PomodoroState.idle;
      notifyListeners();
    }
  }

  void skipToBreak() {
    _timer?.cancel();
    _isRunning = false;
    startBreak();
  }

  void skipToWork() {
    _timer?.cancel();
    _isRunning = false;
    _state = PomodoroState.idle;
    _remainingSeconds = _workMinutes * 60;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
