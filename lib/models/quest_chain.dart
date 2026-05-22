import 'package:uuid/uuid.dart';

enum QuestStepStatus { pending, completed, skipped }

class QuestStep {
  final String id;
  final String title;
  final String? description;
  final int dayOffset;
  final int xpReward;
  final QuestStepStatus status;

  QuestStep({
    String? id,
    required this.title,
    this.description,
    required this.dayOffset,
    this.xpReward = 10,
    this.status = QuestStepStatus.pending,
  }) : id = id ?? const Uuid().v4();

  QuestStep copyWith({
    String? title,
    String? description,
    int? dayOffset,
    int? xpReward,
    QuestStepStatus? status,
  }) {
    return QuestStep(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dayOffset: dayOffset ?? this.dayOffset,
      xpReward: xpReward ?? this.xpReward,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'dayOffset': dayOffset,
    'xpReward': xpReward,
    'status': status.index,
  };

  factory QuestStep.fromJson(Map<String, dynamic> json) {
    final statusIndex = json['status'] as int? ?? 0;
    // Bounds check to prevent RangeError if enum values change
    final safeStatus = statusIndex >= 0 && statusIndex < QuestStepStatus.values.length
        ? QuestStepStatus.values[statusIndex]
        : QuestStepStatus.pending;

    return QuestStep(
      id: json['id'] ?? const Uuid().v4(),
      title: json['title'] ?? 'Unknown Step',
      description: json['description'] ?? '',
      dayOffset: json['dayOffset'] ?? 0,
      xpReward: (json['xpReward'] as int?)?.clamp(0, 9999) ?? 10,
      status: safeStatus,
    );
  }
}

class QuestChain {
  final String id;
  final String title;
  final String description;
  final String icon;
  final List<QuestStep> steps;
  final int totalCoinReward;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final bool isCompleted;
  final int currentStep;

  QuestChain({
    required this.id,
    required this.title,
    this.description = '',
    this.icon = '⚔️',
    this.steps = const [],
    this.totalCoinReward = 50,
    DateTime? createdAt,
    this.startedAt,
    this.completedAt,
    this.isCompleted = false,
    this.currentStep = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  int get totalXpReward => steps.fold(0, (sum, step) => sum + step.xpReward);
  int get totalDays => steps.isEmpty ? 0 : steps.last.dayOffset + 1;
  int get daysRemaining {
    if (isCompleted) return 0;
    final start = startedAt ?? DateTime.now();
    final now = DateTime.now();
    final dayNumber = now.difference(start).inDays;
    return (totalDays - dayNumber).clamp(0, totalDays);
  }
  double get progress {
    if (steps.isEmpty) return 0;
    final completedCount = steps.where((s) => s.status == QuestStepStatus.completed).length;
    return completedCount / steps.length;
  }

  QuestChain copyWith({
    String? title,
    String? description,
    String? icon,
    List<QuestStep>? steps,
    int? totalCoinReward,
    DateTime? startedAt,
    DateTime? completedAt,
    bool? isCompleted,
    int? currentStep,
  }) {
    return QuestChain(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      steps: steps ?? this.steps,
      totalCoinReward: totalCoinReward ?? this.totalCoinReward,
      createdAt: createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      isCompleted: isCompleted ?? this.isCompleted,
      currentStep: currentStep ?? this.currentStep,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'icon': icon,
    'steps': steps.map((s) => s.toJson()).toList(),
    'totalXpReward': totalXpReward,
    'totalCoinReward': totalCoinReward,
    'createdAt': createdAt.toIso8601String(),
    'startedAt': startedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'isCompleted': isCompleted,
    'currentStep': currentStep,
  };

  factory QuestChain.fromJson(Map<String, dynamic> json) => QuestChain(
    id: json['id'],
    title: json['title'],
    description: json['description'] ?? '',
    icon: json['icon'] ?? '⚔️',
    steps: (json['steps'] as List?)?.map((s) => QuestStep.fromJson(s)).toList() ?? [],
    totalCoinReward: json['totalCoinReward'] ?? 50,
    createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    startedAt: json['startedAt'] != null ? DateTime.parse(json['startedAt']) : null,
    completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
    isCompleted: json['isCompleted'] ?? false,
    currentStep: json['currentStep'] ?? 0,
  );
}

class QuestChains {
  static final example21DayChallenge = QuestChain(
    id: '21_day_challenge',
    title: '21-Day New Habit',
    description: ' cement any habit by completing it every single day for 3 weeks',
    icon: '🔥',
    steps: [
      QuestStep(title: 'Complete Day 1', description: 'Do the habit at least once, no matter how small', dayOffset: 0, xpReward: 10),
      QuestStep(title: '3 Days Done', description: '3 days in a row — it\'s becoming a pattern', dayOffset: 2, xpReward: 20),
      QuestStep(title: 'First Week Done', description: '7 days straight — you\'ve officially started', dayOffset: 6, xpReward: 35),
      QuestStep(title: 'Halfway There', description: '10+ days — your brain is starting to expect it', dayOffset: 10, xpReward: 40),
      QuestStep(title: '14-Day Streak', description: 'Two full weeks. The habit is taking hold.', dayOffset: 13, xpReward: 50),
      QuestStep(title: '21 Days Complete', description: 'You did it. This is now just part of who you are.', dayOffset: 20, xpReward: 75),
    ],
  );

  static final example30DayFitness = QuestChain(
    id: '30_day_fitness',
    title: '30-Day Fitness Foundations',
    description: 'Build a consistent workout habit with progressive training',
    icon: '💪',
    steps: [
      QuestStep(title: '3 Workouts Done', description: 'Complete 3 sessions this week — any type of movement counts', dayOffset: 0, xpReward: 30),
      QuestStep(title: '1 Week Streak', description: 'Work out 4+ times. You\'re building the habit.', dayOffset: 6, xpReward: 45),
      QuestStep(title: '10 Sessions Done', description: '10 total workouts — you\'re ahead of most people', dayOffset: 14, xpReward: 55),
      QuestStep(title: '3-Week Streak', description: '21 days of movement. You show up consistently.', dayOffset: 20, xpReward: 65),
      QuestStep(title: '30 Days Complete', description: 'Full month. You have a workout habit.', dayOffset: 29, xpReward: 80),
    ],
  );

  static final morningRoutineQuest = QuestChain(
    id: 'morning_routine_mastery',
    title: 'Morning Routine Builder',
    description: 'Build a morning routine that actually sticks',
    icon: '🌅',
    steps: [
      QuestStep(title: 'Wake Up on Time 5 Days', description: 'Set an alarm and actually get up. 5 out of 7 days.', dayOffset: 0, xpReward: 20),
      QuestStep(title: 'First Habit Stacked', description: 'Attach one new habit to your wake-up time (e.g., make bed, drink water)', dayOffset: 4, xpReward: 25),
      QuestStep(title: 'Routine 3 Deep', description: 'You now have 3 habits tied to your morning. Write them down.', dayOffset: 10, xpReward: 35),
      QuestStep(title: 'No Phone First Hour', description: 'Don\'t touch your phone for the first 60 minutes after waking', dayOffset: 14, xpReward: 40),
      QuestStep(title: '14-Day Morning Streak', description: 'Your morning routine ran without missing a beat for 2 weeks', dayOffset: 20, xpReward: 50),
    ],
  );

  static List<QuestChain> get all => [
    example21DayChallenge,
    example30DayFitness,
    morningRoutineQuest,
  ];
}
