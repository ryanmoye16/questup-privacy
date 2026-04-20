class HabitTemplate {
  final String id;
  final String name;
  final String description;
  final String icon;
  final HabitType type;
  final int targetDays;
  final List<String> tags;

  const HabitTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.type,
    this.targetDays = 30,
    this.tags = const [],
  });
}

enum HabitType { daily, weekly, todo }

class HabitTemplates {
  static const List<HabitTemplate> all = [
    // Morning Routine Templates
    HabitTemplate(
      id: 'morning_routine',
      name: 'Morning Routine',
      description: 'Start your day right with this energizing morning routine',
      icon: '🌅',
      type: HabitType.daily,
      tags: ['morning', 'routine', 'energy'],
    ),
    HabitTemplate(
      id: 'morning_water',
      name: 'Drink Morning Water',
      description: 'Drink a glass of water first thing in the morning',
      icon: '💧',
      type: HabitType.daily,
      tags: ['morning', 'health', 'hydration'],
    ),
    HabitTemplate(
      id: 'morning_exercise',
      name: 'Morning Exercise',
      description: 'Get your body moving for at least 15 minutes',
      icon: '🏃',
      type: HabitType.daily,
      tags: ['morning', 'fitness', 'health'],
    ),

    // Fitness Templates
    HabitTemplate(
      id: 'daily_exercise',
      name: 'Daily Exercise',
      description: 'Exercise for at least 30 minutes every day',
      icon: '💪',
      type: HabitType.daily,
      targetDays: 30,
      tags: ['fitness', 'health', 'exercise'],
    ),
    HabitTemplate(
      id: 'pushup_challenge',
      name: 'Push-up Challenge',
      description: 'Complete 50 push-ups spread through the day',
      icon: '🏋️',
      type: HabitType.daily,
      targetDays: 21,
      tags: ['fitness', 'strength', 'challenge'],
    ),
    HabitTemplate(
      id: 'walk_10000_steps',
      name: '10,000 Steps',
      description: 'Hit 10,000 steps today',
      icon: '🚶',
      type: HabitType.daily,
      tags: ['fitness', 'steps', 'walking'],
    ),

    // Mind/Calm Templates
    HabitTemplate(
      id: 'meditation',
      name: 'Daily Meditation',
      description: 'Meditate for at least 10 minutes',
      icon: '🧘',
      type: HabitType.daily,
      targetDays: 30,
      tags: ['mindfulness', 'calm', 'meditation'],
    ),
    HabitTemplate(
      id: 'journaling',
      name: 'Gratitude Journal',
      description: 'Write 3 things you\'re grateful for each day',
      icon: '📓',
      type: HabitType.daily,
      tags: ['journaling', 'gratitude', 'mindfulness'],
    ),
    HabitTemplate(
      id: 'reading',
      name: 'Daily Reading',
      description: 'Read for at least 20 minutes',
      icon: '📚',
      type: HabitType.daily,
      tags: ['learning', 'reading', 'knowledge'],
    ),

    // Productivity Templates
    HabitTemplate(
      id: 'no_phone_morning',
      name: 'Phone-Free Morning',
      description: 'Don\'t check your phone for the first hour after waking',
      icon: '📵',
      type: HabitType.daily,
      targetDays: 14,
      tags: ['productivity', 'digital detox', 'focus'],
    ),
    HabitTemplate(
      id: 'deep_work',
      name: 'Deep Work Session',
      description: 'Complete one focused 2-hour work session',
      icon: '🎯',
      type: HabitType.daily,
      tags: ['productivity', 'focus', 'work'],
    ),
    HabitTemplate(
      id: 'plan_tomorrow',
      name: 'Plan Tomorrow',
      description: 'Spend 5 minutes planning the next day',
      icon: '📝',
      type: HabitType.daily,
      tags: ['planning', 'productivity', 'organization'],
    ),

    // Health Templates
    HabitTemplate(
      id: 'sleep_8hrs',
      name: '8 Hours of Sleep',
      description: 'Get at least 8 hours of quality sleep',
      icon: '😴',
      type: HabitType.daily,
      tags: ['health', 'sleep', 'rest'],
    ),
    HabitTemplate(
      id: 'no_sugar',
      name: 'Sugar-Free Day',
      description: 'Avoid added sugars today',
      icon: '🚫',
      type: HabitType.daily,
      targetDays: 7,
      tags: ['health', 'nutrition', 'challenge'],
    ),
    HabitTemplate(
      id: 'drink_2liters',
      name: 'Drink 2 Liters of Water',
      description: 'Stay hydrated with at least 2 liters of water',
      icon: '🚰',
      type: HabitType.daily,
      tags: ['health', 'hydration', 'water'],
    ),

    // Weekly Templates
    HabitTemplate(
      id: 'weekly_review',
      name: 'Weekly Review',
      description: 'Review your week and plan for the next',
      icon: '📊',
      type: HabitType.weekly,
      tags: ['planning', 'productivity', 'review'],
    ),
    HabitTemplate(
      id: 'meal_prep',
      name: 'Meal Prep Sunday',
      description: 'Prepare meals for the week ahead',
      icon: '🍳',
      type: HabitType.weekly,
      tags: ['health', 'cooking', 'planning'],
    ),
    HabitTemplate(
      id: 'clean_house',
      name: 'Deep Clean House',
      description: 'Deep clean your living space',
      icon: '🧹',
      type: HabitType.weekly,
      tags: ['home', 'cleanliness', 'organization'],
    ),

    // Social/Personal Templates
    HabitTemplate(
      id: 'call_parent',
      name: 'Call a Family Member',
      description: 'Call or video chat with a family member',
      icon: '📞',
      type: HabitType.weekly,
      targetDays: 30,
      tags: ['social', 'family', 'connection'],
    ),
    HabitTemplate(
      id: 'learn_skill',
      name: 'Learn a New Skill',
      description: 'Spend 30 minutes learning something new',
      icon: '🎸',
      type: HabitType.weekly,
      tags: ['learning', 'growth', 'skills'],
    ),
    HabitTemplate(
      id: 'budget_review',
      name: 'Weekly Budget Review',
      description: 'Review your finances and spending',
      icon: '💰',
      type: HabitType.weekly,
      tags: ['finance', 'budget', 'planning'],
    ),

    // One-time / To-Do Templates
    HabitTemplate(
      id: 'deep_clean_closet',
      name: 'Clean Out Closet',
      description: 'Go through your closet and donate unused items',
      icon: '🗄️',
      type: HabitType.todo,
      tags: ['home', 'declutter', 'organization'],
    ),
    HabitTemplate(
      id: 'schedule_annual_physical',
      name: 'Schedule Annual Physical',
      description: 'Book your yearly doctor\'s appointment',
      icon: '👨‍⚕️',
      type: HabitType.todo,
      tags: ['health', 'medical', 'appointment'],
    ),
    HabitTemplate(
      id: 'update_resume',
      name: 'Update Resume',
      description: 'Freshen up your resume with latest experience',
      icon: '📄',
      type: HabitType.todo,
      tags: ['career', 'job', 'productivity'],
    ),
  ];

  static List<HabitTemplate> byTag(String tag) {
    return all.where((t) => t.tags.contains(tag)).toList();
  }

  static List<HabitTemplate> byType(HabitType type) {
    return all.where((t) => t.type == type).toList();
  }

  static List<HabitTemplate> search(String query) {
    final q = query.toLowerCase();
    return all.where((t) =>
      t.name.toLowerCase().contains(q) ||
      t.description.toLowerCase().contains(q) ||
      t.tags.any((tag) => tag.toLowerCase().contains(q))
    ).toList();
  }

  static const List<String> allTags = [
    'morning', 'routine', 'fitness', 'health', 'mindfulness', 
    'meditation', 'exercise', 'productivity', 'focus', 'work',
    'learning', 'reading', 'planning', 'social', 'family',
    'finance', 'budget', 'home', 'cleanliness', 'challenge',
    'hydration', 'sleep', 'nutrition', 'digital detox',
  ];
}
