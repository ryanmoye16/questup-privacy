class HabitTemplate {
  final String id;
  final String name;
  final String description;
  final String icon;
  final int typeIndex;  // 0=daily, 1=weekly, 2=todo
  final int targetDays;
  final List<String> tags;

  const HabitTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.typeIndex,
    this.targetDays = 30,
    this.tags = const [],
  });
}

class HabitTemplates {
  static const List<HabitTemplate> all = [
    // Morning Routine Templates
    HabitTemplate(
      id: 'morning_routine',
      name: 'Morning Routine',
      description: 'Start your day right with this energizing morning routine',
      icon: '🌅',
      typeIndex: 0,
      tags: ['morning', 'routine', 'energy'],
    ),
    HabitTemplate(
      id: 'morning_water',
      name: 'Drink Morning Water',
      description: 'Drink a glass of water first thing in the morning',
      icon: '💧',
      typeIndex: 0,
      tags: ['morning', 'health', 'hydration'],
    ),
    HabitTemplate(
      id: 'morning_exercise',
      name: 'Morning Exercise',
      description: 'Get your body moving for at least 15 minutes',
      icon: '🏃',
      typeIndex: 0,
      tags: ['morning', 'fitness', 'health'],
    ),

    // Fitness Templates
    HabitTemplate(
      id: 'daily_exercise',
      name: 'Daily Exercise',
      description: 'Exercise for at least 30 minutes every day',
      icon: '💪',
      typeIndex: 0,
      targetDays: 30,
      tags: ['fitness', 'health', 'exercise'],
    ),
    HabitTemplate(
      id: 'pushup_challenge',
      name: 'Push-up Challenge',
      description: 'Complete 50 push-ups spread through the day',
      icon: '🏋️',
      typeIndex: 0,
      targetDays: 21,
      tags: ['fitness', 'strength', 'challenge'],
    ),
    HabitTemplate(
      id: 'walk_10000_steps',
      name: '10,000 Steps',
      description: 'Hit 10,000 steps today',
      icon: '🚶',
      typeIndex: 0,
      tags: ['fitness', 'steps', 'walking'],
    ),

    // Mind/Calm Templates
    HabitTemplate(
      id: 'meditation',
      name: 'Daily Meditation',
      description: 'Meditate for at least 10 minutes',
      icon: '🧘',
      typeIndex: 0,
      targetDays: 30,
      tags: ['mindfulness', 'calm', 'meditation'],
    ),
    HabitTemplate(
      id: 'journaling',
      name: 'Gratitude Journal',
      description: 'Write 3 things you\'re grateful for each day',
      icon: '📓',
      typeIndex: 0,
      tags: ['journaling', 'gratitude', 'mindfulness'],
    ),
    HabitTemplate(
      id: 'reading',
      name: 'Daily Reading',
      description: 'Read for at least 20 minutes',
      icon: '📚',
      typeIndex: 0,
      tags: ['learning', 'reading', 'knowledge'],
    ),

    // Productivity Templates
    HabitTemplate(
      id: 'no_phone_morning',
      name: 'Phone-Free Morning',
      description: 'Don\'t check your phone for the first hour after waking',
      icon: '📵',
      typeIndex: 0,
      targetDays: 14,
      tags: ['productivity', 'digital detox', 'focus'],
    ),
    HabitTemplate(
      id: 'deep_work',
      name: 'Deep Work Session',
      description: 'Complete one focused 2-hour work session',
      icon: '🎯',
      typeIndex: 0,
      tags: ['productivity', 'focus', 'work'],
    ),
    HabitTemplate(
      id: 'plan_tomorrow',
      name: 'Plan Tomorrow',
      description: 'Spend 5 minutes planning the next day',
      icon: '📝',
      typeIndex: 0,
      tags: ['planning', 'productivity', 'organization'],
    ),

    // Health Templates
    HabitTemplate(
      id: 'sleep_8hrs',
      name: '8 Hours of Sleep',
      description: 'Get at least 8 hours of quality sleep',
      icon: '😴',
      typeIndex: 0,
      tags: ['health', 'sleep', 'rest'],
    ),
    HabitTemplate(
      id: 'no_sugar',
      name: 'Sugar-Free Day',
      description: 'Avoid added sugars today',
      icon: '🚫',
      typeIndex: 0,
      targetDays: 7,
      tags: ['health', 'nutrition', 'challenge'],
    ),
    HabitTemplate(
      id: 'drink_2liters',
      name: 'Drink 2 Liters of Water',
      description: 'Stay hydrated with at least 2 liters of water',
      icon: '🚰',
      typeIndex: 0,
      tags: ['health', 'hydration', 'water'],
    ),

    // Weekly Templates
    HabitTemplate(
      id: 'weekly_review',
      name: 'Weekly Review',
      description: 'Review your week and plan for the next',
      icon: '📊',
      typeIndex: 1,
      tags: ['planning', 'productivity', 'review'],
    ),
    HabitTemplate(
      id: 'meal_prep',
      name: 'Meal Prep Sunday',
      description: 'Prepare meals for the week ahead',
      icon: '🍳',
      typeIndex: 1,
      tags: ['health', 'cooking', 'planning'],
    ),
    HabitTemplate(
      id: 'clean_house',
      name: 'Deep Clean House',
      description: 'Deep clean your living space',
      icon: '🧹',
      typeIndex: 1,
      tags: ['home', 'cleanliness', 'organization'],
    ),

    // Social/Personal Templates
    HabitTemplate(
      id: 'call_parent',
      name: 'Call a Family Member',
      description: 'Call or video chat with a family member',
      icon: '📞',
      typeIndex: 1,
      targetDays: 30,
      tags: ['social', 'family', 'connection'],
    ),
    HabitTemplate(
      id: 'learn_skill',
      name: 'Learn a New Skill',
      description: 'Spend 30 minutes learning something new',
      icon: '🎸',
      typeIndex: 1,
      tags: ['learning', 'growth', 'skills'],
    ),
    HabitTemplate(
      id: 'budget_review',
      name: 'Weekly Budget Review',
      description: 'Review your finances and spending',
      icon: '💰',
      typeIndex: 1,
      tags: ['finance', 'budget', 'planning'],
    ),

    // One-time / To-Do Templates
    HabitTemplate(
      id: 'deep_clean_closet',
      name: 'Clean Out Closet',
      description: 'Go through your closet and donate unused items',
      icon: '🗄️',
      typeIndex: 2,
      tags: ['home', 'declutter', 'organization'],
    ),
    HabitTemplate(
      id: 'schedule_annual_physical',
      name: 'Schedule Annual Physical',
      description: 'Book your yearly doctor\'s appointment',
      icon: '👨‍⚕️',
      typeIndex: 2,
      tags: ['health', 'medical', 'appointment'],
    ),
    HabitTemplate(
      id: 'update_resume',
      name: 'Update Resume',
      description: 'Freshen up your resume with latest experience',
      icon: '📄',
      typeIndex: 2,
      tags: ['career', 'job', 'productivity'],
    ),
  ];

  static List<HabitTemplate> byTag(String tag) {
    return all.where((t) => t.tags.contains(tag)).toList();
  }

  static List<HabitTemplate> byType(int typeIndex) {
    return all.where((t) => t.typeIndex == typeIndex).toList();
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
