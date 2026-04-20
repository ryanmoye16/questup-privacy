import 'package:uuid/uuid.dart';

enum QuestStepStatus { pending, completed, skipped }

class QuestStep {
  final String id;
  final String title;
  final String? description;
  final int dayOffset; // Days from quest start
  final int xpReward;
  final QuestStepStatus status;

  const QuestStep({
    String? id,
    required this.title,
    this.description,
    required this.dayOffset,
    this.xpReward = 10,
    this.status = QuestStepStatus.pending,
  }) : id = id ?? Uuid().v4();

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

  factory QuestStep.fromJson(Map<String, dynamic> json) => QuestStep(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    dayOffset: json['dayOffset'],
    xpReward: json['xpReward'] ?? 10,
    status: QuestStepStatus.values[json['status'] ?? 0],
  );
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
    DateTime? createdAt,
    this.startedAt,
    this.completedAt,
    this.isCompleted = false,
    this.currentStep = 0,
  })  : createdAt = createdAt ?? DateTime.now();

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
      id: id,  // id is required, so we keep the existing one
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

// Pre-made Quest Chains
class QuestChains {
  static final example21DayChallenge = QuestChain(
    id: '21_day_challenge',
    title: '21-Day Challenge',
    description: 'Build a new habit by completing it every day for 21 days',
    icon: '🔥',
    steps: [
      QuestStep(title: 'Day 1: Start Small', description: 'Complete your habit for just 5 minutes', dayOffset: 0, xpReward: 5),
      QuestStep(title: 'Day 2-3: Build Momentum', dayOffset: 1, xpReward: 10),
      QuestStep(title: 'Day 4-7: First Week', description: 'You are building a routine', dayOffset: 3, xpReward: 25),
      QuestStep(title: 'Day 8-14: Second Week', description: 'Getting easier now', dayOffset: 7, xpReward: 35),
      QuestStep(title: 'Day 15-21: Final Push', description: 'Almost there!', dayOffset: 14, xpReward: 50),
    ],
  );

  static final example30DayFitness = QuestChain(
    id: '30_day_fitness',
    title: '30-Day Fitness Journey',
    description: 'A month-long fitness quest with progressive difficulty',
    icon: '💪',
    steps: [
      QuestStep(title: 'Week 1: Foundation', description: 'Light exercise, focus on form', dayOffset: 0, xpReward: 30),
      QuestStep(title: 'Week 2: Increase Intensity', description: 'Step it up a notch', dayOffset: 7, xpReward: 40),
      QuestStep(title: 'Week 3: Push Through', description: 'This is where most people quit', dayOffset: 14, xpReward: 50),
      QuestStep(title: 'Week 4: Finish Strong', description: 'Show yourself what you are made of', dayOffset: 21, xpReward: 60),
    ],
  );

  static final morningRoutineQuest = QuestChain(
    id: 'morning_routine_mastery',
    title: 'Morning Routine Mastery',
    description: 'Build the perfect morning routine step by step',
    icon: '🌅',
    steps: [
      QuestStep(title: 'Add One Thing', description: 'Start with just one morning habit', dayOffset: 0, xpReward: 15),
      QuestStep(title: 'Stack Two', description: 'Add a second habit to your routine', dayOffset: 3, xpReward: 20),
      QuestStep(title: 'Stack Three', description: 'Your routine is taking shape', dayOffset: 7, xpReward: 25),
      QuestStep(title: 'Optimize', description: 'Find your ideal timing', dayOffset: 14, xpReward: 30),
    ],
  );

  static List<QuestChain> get all => [
    example21DayChallenge,
    example30DayFitness,
    morningRoutineQuest,
  ];
}
