/// Game balance constants for QuestUp.
///
/// Centralizes magic numbers that were previously scattered across
/// `home_screen.dart`, `user_provider.dart`, and `prediction_engine.dart` so
/// tuning is a one-file change.
class GameBalance {
  GameBalance._();

  // ── Streaks ───────────────────────────────────────────────────────────
  /// Streak day counts that trigger a celebration banner.
  static const List<int> streakMilestoneDays = [3, 7, 14, 30, 60, 90, 100];

  /// XP awarded when a streak tier is reached (indexed by milestone).
  static const List<int> streakMilestoneXp = [50, 100, 200, 500, 750, 1000, 1500];

  // ── Missed-habit damage ───────────────────────────────────────────────
  /// HP lost per missed daily habit, applied once per day on app resume.
  static const int missedHabitDamagePerHabit = 10;

  /// Cap on missed-habit damage applied in a single day.
  static const int maxMissedHabitDamagePerDay = 30;

  // ── Death penalty ─────────────────────────────────────────────────────
  /// Fraction of total XP lost on death (0.0–1.0).
  static const double deathXpLossPercent = 0.25;

  /// Fraction of gold lost on death.
  static const double deathGoldLossPercent = 0.50;

  /// Number of levels the character is demoted on death.
  static const int deathLevelDemotion = 2;

  // ── Boss damage ───────────────────────────────────────────────────────
  /// Base damage dealt to the active boss per habit completion.
  static const int bossBaseDamage = 10;

  /// Per-level damage bonus multiplier.
  static const int bossLevelBonusMultiplier = 2;

  /// Equipment strength contribution factor (strength × this).
  static const double bossEquipmentStrengthFactor = 0.5;

  // ── Character base stats ──────────────────────────────────────────────
  static const int baseMaxHealth = 100;
  static const int constitutionPerHealth = 5;
  static const int freeHabitLimit = 3;

  // ── Pomodoro XP ───────────────────────────────────────────────────────
  /// XP per minute of focused pomodoro work.
  static const int pomodoroXpPerMinute = 2;

  /// Floor for pomodoro XP reward.
  static const int pomodoroXpFloor = 5;

  /// Ceiling for pomodoro XP reward.
  static const int pomodoroXpCeiling = 50;

  // ── Consumable item effects ───────────────────────────────────────────
  /// HP restored by health potion.
  static const int healthPotionRestore = 25;

  /// XP granted by XP potion.
  static const int xpPotionBonus = 25;
}
