import '../../models/models.dart';
import '../../models/progression.dart';
import '../../models/achievements.dart';

/// Pure logic for adding XP to a user, handling level-ups, and awarding
/// any achievements that trigger as a side effect.
///
/// Stateless: every method takes a `UserProfile` and returns a new one
/// (or a result tuple). The orchestrating `UserProvider` is responsible
/// for persistence and `notifyListeners()`.
class XpService {
  const XpService();

  /// Add XP to the user, handling level-ups in a loop until the remainder
  /// fits in the new level's XP requirement. Returns the new profile plus
  /// metadata about the change.
  ///
  /// `previousLongestStreak` is used to detect streak-related achievements
  /// that may unlock as a side effect.
  XpGainResult addXp({
    required UserProfile user,
    required int amount,
    required int previousLongestStreak,
  }) {
    if (amount <= 0) {
      return XpGainResult(
        profile: user,
        levelsGained: 0,
        newAchievements: const [],
      );
    }

    int newXp = user.currentXp + amount;
    int newTotalXp = user.totalXpEarned + amount;
    int newLevel = user.level;
    int xpToNext = user.xpToNextLevel;

    int levelsGained = 0;
    while (newXp >= xpToNext) {
      newXp -= xpToNext;
      newLevel++;
      levelsGained++;
      xpToNext = _xpForLevel(newLevel);
    }

    var updated = user.copyWith(
      currentXp: newXp,
      totalXpEarned: newTotalXp,
      level: newLevel,
      xpToNextLevel: xpToNext,
    );

    final newAchievements = AchievementDefinitions.checkNewAchievements(
      user: updated,
      habits: const [],
      previousLongestStreak: previousLongestStreak,
    );

    if (newAchievements.isNotEmpty) {
      final updatedAchievements = [...updated.achievements];
      for (final id in newAchievements) {
        if (!updatedAchievements.contains(id)) {
          updatedAchievements.add(id);
        }
      }
      updated = updated.copyWith(achievements: updatedAchievements);
    }

    return XpGainResult(
      profile: updated,
      levelsGained: levelsGained,
      newAchievements: newAchievements,
    );
  }

  /// XP needed to reach the next level. Delegates to the shared table.
  int xpForLevel(int level) => XpProgression.xpForLevel(level);

  /// Recompute the level/XP fields from a total XP value. Used to recover
  /// the right level after a death penalty strips XP.
  LevelRecomputeResult recomputeFromTotalXp(UserProfile user) {
    if (user.totalXpEarned <= 0) {
      return LevelRecomputeResult(
        profile: user.copyWith(
          level: 1,
          currentXp: 0,
          xpToNextLevel: _xpForLevel(1),
        ),
        demoted: user.level > 1,
      );
    }

    int level = 1;
    int cumulative = 0;
    while (cumulative + _xpForLevel(level) <= user.totalXpEarned) {
      cumulative += _xpForLevel(level);
      level++;
    }
    final currentXp = user.totalXpEarned - cumulative;
    final xpToNext = _xpForLevel(level);
    return LevelRecomputeResult(
      profile: user.copyWith(
        level: level,
        currentXp: currentXp.clamp(0, xpToNext - 1),
        xpToNextLevel: xpToNext,
      ),
      demoted: level < user.level,
    );
  }

  int _xpForLevel(int level) => XpProgression.xpForLevel(level);
}

class XpGainResult {
  final UserProfile profile;
  final int levelsGained;
  final List<String> newAchievements;
  const XpGainResult({
    required this.profile,
    required this.levelsGained,
    required this.newAchievements,
  });
}

class LevelRecomputeResult {
  final UserProfile profile;
  final bool demoted;
  const LevelRecomputeResult({required this.profile, required this.demoted});
}
