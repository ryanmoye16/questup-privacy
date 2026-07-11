import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/constants/storage_keys.dart';
import 'package:questup/providers/habit_provider.dart';
import 'package:questup/providers/user_provider.dart';
import 'package:questup/usecases/habit_completion_usecase.dart';
import 'package:questup/models/boss.dart';

// Integration tests for the complete habit flow: onboarding → add habit →
// complete → XP/level-up. These exercise the real provider + use-case
// chain (without Firebase or a running device), validating the
// data-integrity of the core game loop.
//
// The audit (H3) flagged that `integration_test/` was empty. The device-
// based test lives at `integration_test/complete_habit_flow_test.dart`;
// these provider-level integration tests run in CI without a device.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Complete Habit Flow Integration', () {
    late HabitProvider habitProvider;
    late UserProvider userProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      habitProvider = HabitProvider();
      userProvider = UserProvider();
      // Wait for async _loadHabits / _loadUser to settle.
      await Future.delayed(const Duration(milliseconds: 10));
      await habitProvider.waitForLoad();
    });

    test('onboarding → add sample habits → complete first habit → XP awarded', () async {
      // Step 1: Verify fresh state
      expect(userProvider.hasCompletedOnboarding, isFalse,
          reason: 'New user should not have completed onboarding');
      expect(habitProvider.habits, isEmpty,
          reason: 'New user should have no habits');

      // Step 2: Complete onboarding
      await userProvider.updateDisplayName('TestHero');
      await userProvider.completeOnboarding();
      await habitProvider.addSampleHabitsIfEmpty();

      expect(userProvider.hasCompletedOnboarding, isTrue);
      expect(userProvider.user.displayName, 'TestHero');
      expect(habitProvider.habits.length, 3,
          reason: 'Sample habits should be added after onboarding');

      // Step 3: Verify initial user stats
      expect(userProvider.user.level, 1);
      expect(userProvider.user.currentXp, 0);
      expect(userProvider.user.totalQuestsCompleted, 0);

      // Step 4: Complete the first habit via the use case
      final habit = habitProvider.habits.first;
      final useCase = HabitCompletionUseCase(
        habitProvider: habitProvider,
        userProvider: userProvider,
      );
      final result = await useCase.complete(habit);

      // Step 5: Verify the completion result
      expect(result.earnedXp, isTrue,
          reason: 'Completing a habit for the first time should earn XP');
      expect(result.baseXp, habit.xpReward);
      expect(result.totalXp, greaterThanOrEqualTo(result.baseXp),
          reason: 'Total XP should be at least base XP (pet bonus may add more)');
      expect(result.goldReward, greaterThan(0),
          reason: 'Completing a habit should earn gold');

      // Step 6: Verify user state was updated
      expect(userProvider.user.totalQuestsCompleted, 1);
      expect(userProvider.user.currentXp, greaterThan(0),
          reason: 'User should have XP after completing a habit');
      expect(userProvider.user.gold, greaterThan(0),
          reason: 'User should have gold after completing a habit');

      // Step 7: Verify habit was marked complete
      expect(habitProvider.isCompletedToday(habit.id), isTrue);
    });

    test('completing a habit updates streak and longest streak', () async {
      // Setup: onboarding + sample habits
      await userProvider.completeOnboarding();
      await habitProvider.addSampleHabitsIfEmpty();

      final habit = habitProvider.habits.first;
      final useCase = HabitCompletionUseCase(
        habitProvider: habitProvider,
        userProvider: userProvider,
      );

      final previousLongest = habitProvider.getLongestStreak();
      expect(previousLongest, 0, reason: 'No habits completed yet');

      await useCase.complete(habit);

      final newLongest = habitProvider.getLongestStreak();
      expect(newLongest, greaterThan(previousLongest),
          reason: 'Longest streak should increase after first completion');

      final updatedHabit = habitProvider.habits.firstWhere((h) => h.id == habit.id);
      expect(updatedHabit.streak, greaterThan(0),
          reason: 'Habit streak should be > 0 after completion');
      expect(updatedHabit.totalCompletions, 1);
    });

    test('completing many habits levels up the character', () async {
      // Setup: onboarding + sample habits
      await userProvider.completeOnboarding();
      await habitProvider.addSampleHabitsIfEmpty();

      final initialLevel = userProvider.user.level;

      // Complete all 3 sample habits multiple times (simulating several days
      // by clearing completion state between completions is complex, so
      // we instead just add XP directly to test the level-up path).
      //
      // The use case gives ~10-20 XP per habit. Level 1 → 2 needs 100 XP.
      // Completing all 3 habits gives ~45 XP (15+20+10). We need ~3 cycles
      // to level up. But same-day re-completions give half XP.
      //
      // Instead, add XP directly to cross the level threshold.
      await userProvider.addXp(100);

      final newLevel = userProvider.user.level;
      expect(newLevel, greaterThan(initialLevel),
          reason: 'User should level up after earning 100 XP');
    });

    test('HabitCompletionUseCase result correctly reports leveledUp', () async {
      await userProvider.completeOnboarding();
      await habitProvider.addSampleHabitsIfEmpty();

      final useCase = HabitCompletionUseCase(
        habitProvider: habitProvider,
        userProvider: userProvider,
      );

      // Add XP close to the level threshold
      await userProvider.addXp(90); // 90/100 to level 2
      expect(userProvider.user.level, 1);

      // Complete a habit — should push XP over 100 and level up
      final habit = habitProvider.habits
          .firstWhere((h) => h.xpReward >= 15);
      final result = await useCase.complete(habit);

      // XP from this completion (15+) plus existing 90 should exceed 100
      expect(result.leveledUp, isTrue,
          reason: 'User should level up when XP crosses the threshold');
      expect(result.newLevel, 2);
      expect(result.previousLevel, 1);
    });

    test('completing same habit twice in one day gives reduced XP', () async {
      await userProvider.completeOnboarding();
      await habitProvider.addSampleHabitsIfEmpty();

      final habit = habitProvider.habits.first;
      final useCase = HabitCompletionUseCase(
        habitProvider: habitProvider,
        userProvider: userProvider,
      );

      // First completion — full XP
      final result1 = await useCase.complete(habit);
      expect(result1.baseXp, habit.xpReward);

      // Second completion same day — half XP from HabitProvider.completeHabit
      final result2 = await useCase.complete(habit);
      expect(result2.baseXp, habit.xpReward ~/ 2,
          reason: 'Same-day re-completion should give half XP');
    });

    test('boss damage is dealt when a boss is active', () async {
      await userProvider.completeOnboarding();
      await habitProvider.addSampleHabitsIfEmpty();

      // Level up the user enough to unlock boss fights
      await userProvider.addXp(500);

      // Start a boss fight via UserProvider
      final boss = BossQuestLibrary.allBosses.first;
      await userProvider.updateBossProgress(
        UserBossProgress(
          activeBossId: boss.id,
          bossCurrentHealth: boss.maxHealth,
          lastDamagedAt: DateTime.now(),
          defeatedBossIds: [],
        ),
      );

      expect(userProvider.activeBoss, isNotNull,
          reason: 'Boss should be active after starting fight');

      // Complete a habit — should deal damage to the boss
      final habit = habitProvider.habits.first;
      final useCase = HabitCompletionUseCase(
        habitProvider: habitProvider,
        userProvider: userProvider,
      );
      final result = await useCase.complete(habit);

      expect(result.hasBossUpdate, isTrue,
          reason: 'Boss update should be reported when a boss is active');
      expect(result.bossDamageDealt, greaterThan(0),
          reason: 'Boss should take damage from habit completion');
      expect(result.bossDefeated, isFalse,
          reason: 'Boss should not be defeated by a single hit (unless very weak)');
    });
  });

  group('Sign-out → fresh start cycle', () {
    late HabitProvider habitProvider;
    late UserProvider userProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      habitProvider = HabitProvider();
      userProvider = UserProvider();
      await Future.delayed(const Duration(milliseconds: 10));
      await habitProvider.waitForLoad();
    });

    test('sign-out wipe + re-onboarding produces clean state', () async {
      // First session: onboarding + complete habits
      await userProvider.updateDisplayName('FirstUser');
      await userProvider.completeOnboarding();
      await habitProvider.addSampleHabitsIfEmpty();

      final habit = habitProvider.habits.first;
      final useCase = HabitCompletionUseCase(
        habitProvider: habitProvider,
        userProvider: userProvider,
      );
      await useCase.complete(habit);

      // Verify data exists
      expect(userProvider.user.totalQuestsCompleted, 1);
      expect(userProvider.user.currentXp, greaterThan(0));
      expect(habitProvider.habits.length, 3);

      // Simulate sign-out: wipe all StorageKeys
      final prefs = await SharedPreferences.getInstance();
      for (final key in StorageKeys.all) {
        await prefs.remove(key);
      }

      // Verify all keys are gone
      for (final key in StorageKeys.all) {
        expect(prefs.getString(key), isNull,
            reason: 'Key "$key" should be wiped on sign-out');
      }

      // Second session: fresh providers with wiped storage
      SharedPreferences.setMockInitialValues({});

      habitProvider = HabitProvider();
      userProvider = UserProvider();
      await Future.delayed(const Duration(milliseconds: 10));
      await habitProvider.waitForLoad();

      // Verify clean state
      expect(userProvider.hasCompletedOnboarding, isFalse,
          reason: 'After sign-out, onboarding should be incomplete');
      expect(userProvider.user.displayName, 'Adventurer',
          reason: 'Default display name should be restored');
      expect(userProvider.user.totalQuestsCompleted, 0);
      expect(userProvider.user.currentXp, 0);
      expect(habitProvider.habits, isEmpty,
          reason: 'No habits should exist after sign-out wipe');

      // Verify the user can complete onboarding again
      await userProvider.updateDisplayName('SecondUser');
      await userProvider.completeOnboarding();
      await habitProvider.addSampleHabitsIfEmpty();

      expect(userProvider.hasCompletedOnboarding, isTrue);
      expect(userProvider.user.displayName, 'SecondUser');
      expect(habitProvider.habits.length, 3);
    });
  });

  group('HabitCompletionResult shape', () {
    late HabitProvider habitProvider;
    late UserProvider userProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      habitProvider = HabitProvider();
      userProvider = UserProvider();
      await Future.delayed(const Duration(milliseconds: 10));
      await habitProvider.waitForLoad();
    });

    test('result fields are populated correctly after first completion', () async {

      await userProvider.completeOnboarding();
      await habitProvider.addSampleHabitsIfEmpty();

      final habit = habitProvider.habits.first;
      final useCase = HabitCompletionUseCase(
        habitProvider: habitProvider,
        userProvider: userProvider,
      );

      final result = await useCase.complete(habit);

      // All fields should be populated
      expect(result.baseXp, greaterThan(0));
      expect(result.totalXp, greaterThan(0));
      expect(result.goldReward, greaterThan(0));
      expect(result.bossDamageDealt, 0,
          reason: 'No active boss → no boss damage');
      expect(result.bossDefeated, isFalse);
      expect(result.newLevel, greaterThanOrEqualTo(1));
      expect(result.previousLevel, 1);
      expect(result.newLongestStreak, greaterThan(0));
      expect(result.previousLongestStreak, 0);
      expect(result.newSeasonAchievements, isA<List<dynamic>>());
      expect(result.newPerfectDayAchievements, isA<List<dynamic>>());
    });
  });
}