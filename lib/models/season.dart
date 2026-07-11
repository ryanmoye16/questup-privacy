import 'package:uuid/uuid.dart';

/// A 90-day season with season-specific achievements and rewards.
class Season {
  final String id;
  final String name;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String themeColor; // hex color for season theming
  final String emoji;
  final List<String> seasonAchievements; // achievement IDs specific to this season
  final bool isActive;

  Season({
    String? id,
    required this.name,
    this.description = '',
    required this.startDate,
    required this.endDate,
    this.themeColor = '#10B981',
    this.emoji = '🏆',
    this.seasonAchievements = const [],
    bool? isActive,
  })  : id = id ?? const Uuid().v4(),
        isActive = isActive ?? _computeIsActive(startDate, endDate);

  static bool _computeIsActive(DateTime start, DateTime end) {
    final now = DateTime.now();
    return now.isAfter(start) && now.isBefore(end);
  }

  bool get isExpired => DateTime.now().isAfter(endDate);
  bool get hasStarted => DateTime.now().isAfter(startDate);

  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays;
  }

  int get totalDays => endDate.difference(startDate).inDays;

  double get progressPercent {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0;
    if (now.isAfter(endDate)) return 100;
    final elapsed = now.difference(startDate).inDays;
    return (elapsed / totalDays * 100).clamp(0, 100);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'themeColor': themeColor,
        'emoji': emoji,
        'seasonAchievements': seasonAchievements,
        'isActive': isActive,
      };

  factory Season.fromJson(Map<String, dynamic> json) => Season(
        id: json['id'] ?? '',
        name: json['name'] ?? 'Unknown Season',
        description: json['description'] ?? '',
        startDate: _parseDate(json['startDate']),
        endDate: _parseDate(json['endDate']),
        themeColor: json['themeColor'] ?? '#10B981',
        emoji: json['emoji'] ?? '🏆',
        seasonAchievements: List<String>.from(json['seasonAchievements'] ?? []),
        isActive: json['isActive'] ?? false,
      );

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }
}

class SeasonDefinitions {
  static Season currentSeason() {
    final now = DateTime.now();
    // Seasons run in 90-day windows starting from epoch
    // Season 1: Jan 1 - Mar 31
    // Season 2: Apr 1 - Jun 30
    // Season 3: Jul 1 - Sep 30
    // Season 4: Oct 1 - Dec 31
    final year = now.year;
    final month = now.month;

    int seasonNum;
    DateTime startDate;
    DateTime endDate;

    if (month <= 3) {
      seasonNum = 1;
      startDate = DateTime(year, 1, 1);
      endDate = DateTime(year, 3, 31, 23, 59, 59);
    } else if (month <= 6) {
      seasonNum = 2;
      startDate = DateTime(year, 4, 1);
      endDate = DateTime(year, 6, 30, 23, 59, 59);
    } else if (month <= 9) {
      seasonNum = 3;
      startDate = DateTime(year, 7, 1);
      endDate = DateTime(year, 9, 30, 23, 59, 59);
    } else {
      seasonNum = 4;
      startDate = DateTime(year, 10, 1);
      endDate = DateTime(year, 12, 31, 23, 59, 59);
    }

    final seasonName = _getSeasonName(seasonNum, year);

    return Season(
      id: 'season_${year}_$seasonNum',
      name: seasonName,
      description: _getSeasonDescription(seasonNum),
      startDate: startDate,
      endDate: endDate,
      themeColor: _getSeasonColor(seasonNum),
      emoji: _getSeasonEmoji(seasonNum),
      seasonAchievements: _getSeasonAchievements(seasonNum),
      isActive: true,
    );
  }

  static String _getSeasonName(int num, int year) {
    switch (num) {
      case 1: return 'New Year Resolve';
      case 2: return 'Spring Awakening';
      case 3: return 'Summer Grind';
      case 4: return 'Fall Conquest';
    }
    return 'Season $num';
  }

  static String _getSeasonDescription(int num) {
    switch (num) {
      case 1: return 'A fresh year brings fresh habits. Build the foundation.';
      case 2: return 'Time to bloom. Let your habits grow stronger.';
      case 3: return 'Long days, hot streaks. Keep the momentum going.';
      case 4: return 'The final stretch. Finish the year strong.';
    }
    return '';
  }

  static String _getSeasonColor(int num) {
    switch (num) {
      case 1: return '#EF4444'; // Red - New Year
      case 2: return '#10B981'; // Green - Spring
      case 3: return '#F59E0B'; // Amber - Summer
      case 4: return '#8B5CF6'; // Purple - Fall
    }
    return '#10B981';
  }

  static String _getSeasonEmoji(int num) {
    switch (num) {
      case 1: return '🎯';
      case 2: return '🌱';
      case 3: return '☀️';
      case 4: return '🍂';
    }
    return '🏆';
  }

  static List<String> _getSeasonAchievements(int num) {
    // Season-specific achievement IDs (defined in achievements.dart)
    switch (num) {
      case 1: return ['season_s1_dedicated', 'season_s1_legend'];
      case 2: return ['season_s2_dedicated', 'season_s2_legend'];
      case 3: return ['season_s3_dedicated', 'season_s3_legend'];
      case 4: return ['season_s4_dedicated', 'season_s4_legend'];
    }
    return [];
  }
}
