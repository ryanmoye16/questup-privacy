import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/providers/theme_provider.dart';
import 'package:questup/providers/user_provider.dart';
import 'package:questup/providers/habit_provider.dart';
import 'package:questup/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeProvider', () {
    test('initializes with light theme by default', () async {
      SharedPreferences.setMockInitialValues({});
      final themeProvider = ThemeProvider();
      await themeProvider.init();
      
      expect(themeProvider.isDarkMode, isFalse);
    });

    test('toggles theme and persists', () async {
      SharedPreferences.setMockInitialValues({});
      final themeProvider = ThemeProvider();
      await themeProvider.init();
      
      await themeProvider.toggleTheme();
      expect(themeProvider.isDarkMode, isTrue);
      
      // Verify persistence by creating a new provider with same mock
      final prefs = await SharedPreferences.getInstance();
      final savedValue = prefs.getBool('dark_mode');
      expect(savedValue, isTrue);
    });

    test('loads saved theme on init', () async {
      SharedPreferences.setMockInitialValues({'dark_mode': true});
      final themeProvider = ThemeProvider();
      await themeProvider.init();
      
      expect(themeProvider.isDarkMode, isTrue);
    });
  });

  group('UserProvider', () {
    test('initializes with default user', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Default display name is 'Adventurer'
      expect(userProvider.user.displayName, 'Adventurer');
      expect(userProvider.hasCompletedOnboarding, isFalse);
    });

    test('updateDisplayName updates the user', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.updateDisplayName('TestUser');
      expect(userProvider.user.displayName, 'TestUser');
    });

    test('completeOnboarding sets the flag', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      expect(userProvider.hasCompletedOnboarding, isFalse);
      
      await userProvider.completeOnboarding();
      
      expect(userProvider.hasCompletedOnboarding, isTrue);
    });

    test('completeOnboarding only runs once', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.completeOnboarding();
      await userProvider.completeOnboarding(); // Should not throw
      expect(userProvider.hasCompletedOnboarding, isTrue);
    });

    test('onboarding persists across provider re-initialization', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.completeOnboarding();
      
      // Create new provider instance
      final userProvider2 = UserProvider();
      await Future.delayed(Duration.zero);
      expect(userProvider2.hasCompletedOnboarding, isTrue);
    });
  });

  group('HabitProvider', () {
    test('habits list is empty initially', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      expect(habitProvider.habits, isEmpty);
    });

    test('addSampleHabitsIfEmpty adds 3 habits when empty', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      await habitProvider.addSampleHabitsIfEmpty();
      
      expect(habitProvider.habits.length, 3);
    });

    test('sample habits have correct properties', () async {
      SharedPreferences.setMockInitialValues({});
      final habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
      
      await habitProvider.addSampleHabitsIfEmpty();
      
      final habits = habitProvider.habits;
      
      // Check names
      expect(habits.any((h) => h.name == 'Morning Walk'), isTrue);
      expect(habits.any((h) => h.name == 'Read 10 Pages'), isTrue);
      expect(habits.any((h) => h.name == 'Drink Water'), isTrue);
      
      // Check they are daily habits
      for (final habit in habits) {
        expect(habit.type, HabitType.daily);
      }
    });
  });

  group('Onboarding Flow Integration', () {
    test('full onboarding flow works end to end', () async {
      // Setup
      SharedPreferences.setMockInitialValues({});
      
      final userProvider = UserProvider();
      final habitProvider = HabitProvider();
      
      // Wait for async initialization
      await Future.delayed(Duration.zero);
      
      // Step 1: User has not completed onboarding
      expect(userProvider.hasCompletedOnboarding, isFalse);
      expect(habitProvider.habits, isEmpty);
      
      // Step 2: User completes onboarding
      await userProvider.updateDisplayName('TestUser');
      await userProvider.completeOnboarding();
      
      // Step 3: Sample habits are added
      await habitProvider.addSampleHabitsIfEmpty();
      
      // Verify
      expect(userProvider.user.displayName, 'TestUser');
      expect(userProvider.hasCompletedOnboarding, isTrue);
      expect(habitProvider.habits.length, 3);
    });

    test('returning user skips onboarding', () async {
      // Simulate returning user with completed onboarding
      SharedPreferences.setMockInitialValues({
        'user_onboarding_completed': true,
        'user_profile': '{"displayName":"ReturningUser","level":1,"currentXp":0,"totalXpEarned":0,"xpToNextLevel":100,"achievements":[],"onboardingCompleted":true}',
      });
      
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      expect(userProvider.hasCompletedOnboarding, isTrue);
      expect(userProvider.user.displayName, 'ReturningUser');
    });
  });

  group('UserProfile Model', () {
    test('copyWith creates correct copy', () {
      final user = UserProfile(
        displayName: 'Original',
        level: 5,
        currentXp: 100,
      );
      
      final updated = user.copyWith(displayName: 'Updated');
      
      expect(updated.displayName, 'Updated');
      expect(updated.level, 5);
      expect(updated.currentXp, 100);
    });

    test('toJson and fromJson work correctly', () {
      final user = UserProfile(
        displayName: 'TestUser',
        onboardingCompleted: true,
      );
      
      final json = user.toJson();
      final restored = UserProfile.fromJson(json);
      
      expect(restored.displayName, 'TestUser');
      expect(restored.onboardingCompleted, isTrue);
    });

    test('onboardingCompleted defaults to false', () {
      final user = UserProfile();
      expect(user.onboardingCompleted, isFalse);
    });
  });
}
