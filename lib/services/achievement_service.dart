import '../models/achievements.dart';
import '../models/models.dart';
import '../models/season.dart';

/// Pure-logic service for checking and awarding achievements.
///
/// Stateless — operates on a [UserProfile] passed in, returns a list of
/// newly-awarded achievement IDs. The caller (typically `UserProvider`)
/// is responsible for saving state and notifying listeners.
class AchievementService {
  const AchievementService();

  /// Returns the IDs of achievements that should be awarded given the
  /// user's current level and longest streak (time-based achievements).
  List<String> checkTimeBased(UserProfile user) {
    final newAchievements = <String>[];
    for (final achievement in AchievementDefinitions.all) {
      if (user.achievements.contains(achievement.id)) continue;

      bool shouldAward = false;
      if (achievement.type == AchievementType.streak &&
          user.longestStreak >= achievement.requirement) {
        shouldAward = true;
      }
      if (achievement.type == AchievementType.level &&
          user.level >= achievement.requirement) {
        shouldAward = true;
      }

      if (shouldAward) newAchievements.add(achievement.id);
    }
    return newAchievements;
  }

  /// Season-scoped achievements (the season's `seasonAchievements` list
  /// gated on a minimum completion count).
  List<String> checkSeason(UserProfile user, int seasonCompletions, String seasonId) {
    if (seasonCompletions == 0) return [];
    final season = SeasonDefinitions.currentSeason();
    if (season.id != seasonId) return [];

    final awarded = <String>[];
    for (final achId in season.seasonAchievements) {
      if (user.achievements.contains(achId)) continue;
      final ach = AchievementDefinitions.getById(achId);
      if (ach != null && seasonCompletions >= ach.requirement) {
        awarded.add(achId);
      }
    }
    return awarded;
  }

  /// Perfect day / week-of-perfection achievements. Returns the IDs to
  /// award, plus the updated perfect-day count (so the caller can write
  /// it into `user.stats['perfectDays']`).
  ({List<String> newAchievements, int newPerfectDayCount}) checkPerfectDay(
    UserProfile user,
    List<Habit> allHabits,
    int completedToday,
  ) {
    final newAchievements = <String>[];
    final scheduledToday = allHabits
        .where((h) => !h.isArchived && h.shouldShowToday())
        .length;
    if (scheduledToday == 0 || completedToday < scheduledToday) {
      return (newAchievements: newAchievements, newPerfectDayCount: user.stats['perfectDays'] ?? 0);
    }

    final perfDayAch = AchievementDefinitions.getById('perfect_day');
    if (perfDayAch != null && !user.achievements.contains('perfect_day')) {
      newAchievements.add('perfect_day');
    }

    final currentPerfectDays = user.stats['perfectDays'] ?? 0;
    final newPerfectCount = currentPerfectDays + 1;

    final weekAch = AchievementDefinitions.getById('week_perfect');
    if (weekAch != null &&
        !user.achievements.contains('week_perfect') &&
        newPerfectCount >= weekAch.requirement) {
      newAchievements.add('week_perfect');
    }

    return (newAchievements: newAchievements, newPerfectDayCount: newPerfectCount);
  }

  /// Returns the achievement object for an ID, or null if not found.
  Achievement? lookup(String id) => AchievementDefinitions.getById(id);
}
