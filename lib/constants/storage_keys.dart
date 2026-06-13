/// Centralized list of SharedPreferences keys used across the app.
///
/// Having these in one place keeps key strings from drifting between the
/// provider that writes a key and the service that reads it, and lets
/// `CloudSyncService.signOut()` wipe every key the next user should not
/// inherit.
class StorageKeys {
  StorageKeys._();

  // User profile
  static const String userProfile = 'user_profile';

  // Habits
  static const String habits = 'habits';

  // Quest chains
  static const String activeQuestChains = 'active_quest_chains';
  static const String completedQuestChains = 'completed_quest_chains';

  // Theme
  static const String darkMode = 'dark_mode';
  static const String selectedTheme = 'selected_theme';

  // Premium
  static const String premiumTier = 'premium_tier';
  static const String purchaseType = 'purchase_type';
  static const String premiumSince = 'premium_since';

  // Settings
  static const String notificationsEnabled = 'notifications_enabled';
  static const String reminderHour = 'reminder_hour';
  static const String reminderMinute = 'reminder_minute';
  static const String soundEnabled = 'sound_enabled';

  // Pomodoro
  static const String pomodoroStats = 'pomodoro_stats';

  // Home-screen widget
  static const String widgetLevel = 'widget_level';
  static const String widgetStreak = 'widget_streak';
  static const String widgetCompletionsToday = 'widget_completions_today';
  static const String widgetNextHabit = 'widget_next_habit';

  /// All keys owned by the app's local data layer. `CloudSyncService.signOut`
  /// iterates this list to wipe state for the next user.
  static const List<String> all = [
    userProfile,
    habits,
    activeQuestChains,
    completedQuestChains,
    darkMode,
    selectedTheme,
    premiumTier,
    purchaseType,
    premiumSince,
    notificationsEnabled,
    reminderHour,
    reminderMinute,
    soundEnabled,
    pomodoroStats,
    widgetLevel,
    widgetStreak,
    widgetCompletionsToday,
    widgetNextHabit,
  ];
}
