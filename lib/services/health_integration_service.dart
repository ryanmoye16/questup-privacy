import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

enum HealthServiceType { appleHealth, googleFit, none }

class HealthIntegrationService extends ChangeNotifier {
  final HealthFactory _healthFactory = HealthFactory();
  
  HealthServiceType _connectedService = HealthServiceType.none;
  bool _isInitialized = false;
  bool _permissionsGranted = false;
  List<HealthDataPoint> _healthData = [];

  // Cached data for habits
  int _stepsToday = 0;
  int _activeMinutesToday = 0;
  int _sleepMinutesLastNight = 0;
  double _heartRateAvg = 0;

  HealthServiceType get connectedService => _connectedService;
  bool get isInitialized => _isInitialized;
  bool get permissionsGranted => _permissionsGranted;
  int get stepsToday => _stepsToday;
  int get activeMinutesToday => _activeMinutesToday;
  int get sleepMinutesLastNight => _sleepMinutesLastNight;
  double get heartRateAvg => _heartRateAvg;

  /// Check if health integration is available on this platform
  static bool get isSupported {
    return defaultTargetPlatform == TargetPlatform.iOS ||
           defaultTargetPlatform == TargetPlatform.android;
  }

  /// Request permissions for health data
  Future<bool> requestPermissions() async {
    if (!isSupported) return false;

    // Request relevant permissions based on platform
    final permissions = [
      Permission.healthRead,
      Permission.activityRecognition,
    ];

    final statuses = await permissions.request();
    
    _permissionsGranted = statuses[Permission.healthRead]?.isGranted == true ||
                         statuses[Permission.activityRecognition]?.isGranted == true;

    return _permissionsGranted;
  }

  /// Initialize the health service and detect available sources
  Future<void> initialize() async {
    if (!isSupported) {
      _isInitialized = true;
      return;
    }

    try {
      final hasPermission = await requestPermissions();
      if (!hasPermission) {
        _isInitialized = true;
        return;
      }

      // Get list of available health data types
      _connectedService = defaultTargetPlatform == TargetPlatform.iOS
          ? HealthServiceType.appleHealth
          : HealthServiceType.googleFit;

      _isInitialized = true;
      await refreshData();
    } catch (e) {
      debugPrint('Health initialization failed: $e');
      _connectedService = HealthServiceType.none;
      _isInitialized = true;
    }
  }

  /// Refresh all health data from Apple Health / Google Fit
  Future<void> refreshData() async {
    if (!_permissionsGranted || !_isInitialized) return;

    try {
      await Future.wait([
        _fetchSteps(),
        _fetchActiveMinutes(),
        _fetchSleep(),
        _fetchHeartRate(),
      ]);
    } catch (e) {
      debugPrint('Failed to refresh health data: $e');
    }
  }

  Future<void> _fetchSteps() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);

      final steps = await _healthFactory.queryData(
        DataType.STEP_COUNT,
        startTime: startOfDay,
        endTime: now,
      );

      _stepsToday = steps.fold(0, (sum, point) => sum + point.value.round());
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to fetch steps: $e');
    }
  }

  Future<void> _fetchActiveMinutes() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);

      final activeMinutes = await _healthFactory.queryData(
        DataType.ACTIVE_ENERGY_BURNED,
        startTime: startOfDay,
        endTime: now,
      );

      // Convert calories to rough active minutes (assume ~5 cal/min)
      final calories = activeMinutes.fold(0, (sum, point) => sum + point.value.round());
      _activeMinutesToday = (calories / 5).round();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to fetch active minutes: $e');
    }
  }

  Future<void> _fetchSleep() async {
    try {
      final now = DateTime.now();
      final startOfYesterday = DateTime(now.year, now.month, now.day - 1);

      final sleepData = await _healthFactory.queryData(
        DataType.SLEEP_ASLEEP,
        startTime: startOfYesterday,
        endTime: now,
      );

      if (sleepData.isNotEmpty) {
        // Get last night's sleep
        final lastSleep = sleepData.last;
        _sleepMinutesLastNight = (lastSleep.value / 60).round();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to fetch sleep: $e');
    }
  }

  Future<void> _fetchHeartRate() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);

      final heartRates = await _healthFactory.queryData(
        DataType.HEART_RATE,
        startTime: startOfDay,
        endTime: now,
      );

      if (heartRates.isNotEmpty) {
        double total = 0;
        for (final hr in heartRates) {
          total += hr.value;
        }
        _heartRateAvg = total / heartRates.length;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to fetch heart rate: $e');
    }
  }

  /// Create a habit from health data (auto-tracking)
  /// Returns true if a health-based habit should auto-complete today
  bool shouldAutoCompleteHabit(String habitName) {
    final nameLower = habitName.toLowerCase();

    // Walking goal
    if (nameLower.contains('walk') || nameLower.contains('steps')) {
      return _stepsToday >= 10000; // 10k steps goal
    }

    // Exercise / active minutes
    if (nameLower.contains('exercise') || nameLower.contains('active')) {
      return _activeMinutesToday >= 30; // 30 min goal
    }

    // Sleep
    if (nameLower.contains('sleep')) {
      return _sleepMinutesLastNight >= 420; // 7 hours goal
    }

    return false;
  }

  /// Get a summary of today's health metrics
  Map<String, dynamic> getTodayHealthSummary() {
    return {
      'steps': _stepsToday,
      'activeMinutes': _activeMinutesToday,
      'sleepMinutes': _sleepMinutesLastNight,
      'heartRate': _heartRateAvg,
      'stepsGoalMet': _stepsToday >= 10000,
      'exerciseGoalMet': _activeMinutesToday >= 30,
      'sleepGoalMet': _sleepMinutesLastNight >= 420,
    };
  }

  /// Clean up when done
  @override
  void dispose() {
    super.dispose();
  }
}
