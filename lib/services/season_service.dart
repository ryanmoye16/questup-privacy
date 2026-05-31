import 'package:flutter/foundation.dart';
import '../models/season.dart';
import '../models/models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SeasonService extends ChangeNotifier {
  Season? _currentSeason;
  bool _isLoading = false;

  Season? get currentSeason => _currentSeason;
  bool get isLoading => _isLoading;
  bool get hasActiveSeason => _currentSeason != null && !_currentSeason!.isExpired;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    _currentSeason = SeasonDefinitions.currentSeason();
    _isLoading = false;
    notifyListeners();
  }

  /// Returns the current active season (from local definition)
  Season get currentSeasonDefinition => SeasonDefinitions.currentSeason();

  /// Count how many of the user's habits were completed in the season window.
  /// Used for season achievement progress.
  Future<int> getSeasonCompletions(
      List<Habit> habits, Season season) async {
    int count = 0;
    final now = DateTime.now();
    for (final habit in habits) {
      for (final completed in habit.completionHistory) {
        if (completed.isAfter(season.startDate) &&
            completed.isBefore(season.endDate) &&
            completed.isBefore(now)) {
          count++;
        }
      }
    }
    return count;
  }

  /// Returns season achievement progress for a given season.
  Future<Map<String, int>> getSeasonAchievementProgress(
      List<Habit> habits, Season season) async {
    final completions = await getSeasonCompletions(habits, season);
    final progress = <String, int>{};
    for (final achId in season.seasonAchievements) {
      progress[achId] = completions;
    }
    return progress;
  }

  /// Save season participation data to Firestore for the current user.
  Future<void> syncSeasonToCloud(Season season) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('seasons')
          .doc(season.id)
          .set({
        'seasonId': season.id,
        'name': season.name,
        'startDate': season.startDate.toIso8601String(),
        'endDate': season.endDate.toIso8601String(),
        'joinedAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Failed to sync season: $e');
    }
  }

  /// Load seasons the user has participated in from Firestore.
  Future<List<String>> getJoinedSeasons() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('seasons')
          .get();
      return snap.docs.map((d) => d.id).toList();
    } catch (e) {
      debugPrint('Failed to load seasons: $e');
      return [];
    }
  }
}
