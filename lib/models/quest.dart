import 'package:uuid/uuid.dart';
import 'user_profile.dart';

class Quest {
  final String id;
  final String title;
  final String description;
  final List<String> habitIds;
  final int xpReward;
  final int coinReward;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCompleted;

  Quest({
    String? id,
    required this.title,
    this.description = '',
    this.habitIds = const [],
    this.xpReward = 50,
    this.coinReward = 25,
    required this.startDate,
    required this.endDate,
    this.isCompleted = false,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'habitIds': habitIds,
      'xpReward': xpReward,
      'coinReward': coinReward,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory Quest.fromJson(Map<String, dynamic> json) {
    return Quest(
      id: json['id'],
      title: json['title'] ?? 'Unknown Quest',
      description: json['description'] ?? '',
      habitIds: List<String>.from(json['habitIds'] ?? []),
      xpReward: json['xpReward'] ?? 50,
      coinReward: json['coinReward'] ?? 25,
      startDate: UserProfile.parseDateTime(json['startDate']),
      endDate: UserProfile.parseDateTime(json['endDate']),
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}
