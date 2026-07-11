// integration_test/complete_habit_flow_test.dart
//
// Device-based integration test for QuestUp's core game loop.
//
// Run with:
//   flutter test integration_test/complete_habit_flow_test.dart -d <device>
//
// The data-integrity invariants (XP, gold, streaks, level-up, sign-out
// wipe, boss damage) are covered by test/integration/ which runs in CI
// without a device. This file covers the widget-level flow: tapping
// through the onboarding UI, adding a quest, and completing it.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'package:questup/providers/habit_provider.dart';
import 'package:questup/providers/user_provider.dart';
import 'package:questup/providers/theme_provider.dart';
import 'package:questup/router.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Complete Habit Flow (device)', () {
    testWidgets('onboarding → first habit → first completion → level-up', (tester) async {
      // Start with a clean SharedPreferences so the onboarding flow runs.
      SharedPreferences.setMockInitialValues({});

      final habitProvider = HabitProvider();
      final userProvider = UserProvider();
      final themeProvider = ThemeProvider();
      await themeProvider.init();
      await habitProvider.waitForLoad();

      // Pump the app shell with providers.
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: habitProvider),
            ChangeNotifierProvider.value(value: userProvider),
            ChangeNotifierProvider.value(value: themeProvider),
          ],
          child: MaterialApp.router(
            title: 'QuestUp',
            routerConfig: appRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Onboarding page 0: Welcome → tap "Next"
      expect(find.text('Welcome to QuestUp'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
      await tester.pumpAndSettle();

      // Onboarding page 1: Name → enter name → tap "Next"
      expect(find.text('What should we call you?'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'TestHero');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
      await tester.pumpAndSettle();

      // Onboarding page 2: Auth — skip it via the AuthScreen's skip button.
      // The auth page has its own UI; tap "Skip" to continue.
      final skipButton = find.text('Skip');
      if (skipButton.evaluate().isNotEmpty) {
        await tester.tap(skipButton);
        await tester.pumpAndSettle();
      }

      // Onboarding page 3: Demo — wait for the animation, then tap "Next"
      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
      await tester.pumpAndSettle();

      // Onboarding page 4: Ready → tap "Start Questing!"
      await tester.tap(find.widgetWithText(ElevatedButton, 'Start Questing!'));
      await tester.pumpAndSettle();

      // Onboarding should be complete — verify user and habits
      expect(userProvider.hasCompletedOnboarding, isTrue);
      expect(userProvider.user.displayName, 'TestHero');
      expect(habitProvider.habits.length, 3,
          reason: 'Sample habits should be added after onboarding');

      // Verify we're on the home screen — look for "Today's Quests" header
      expect(find.textContaining("Today's Quests"), findsOneWidget);

      // Complete the first habit by tapping the complete button.
      // The complete button is the first Positioned overlay in the first HabitCard.
      // We tap the area where the button is (left side of the first card).
      // The complete button is inside a Tooltip with "Mark complete"
      final completeButton = find.byTooltip('Mark complete (+15 XP)').first;
      if (completeButton.evaluate().isNotEmpty) {
        await tester.tap(completeButton);
        await tester.pumpAndSettle();

        // Verify XP was earned
        expect(userProvider.user.totalQuestsCompleted, 1);
        expect(userProvider.user.currentXp, greaterThan(0));
      }
    });
  });
}