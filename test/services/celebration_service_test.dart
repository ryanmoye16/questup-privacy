import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:questup/services/celebration_service.dart';

/// CelebrationService tests.
///
/// CelebrationService creates dialogs with AnimationControllers and uses
/// Future.delayed for auto-dismiss. We advance the fake clock past the
/// timer durations in each test to avoid "Timer still pending" failures.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CelebrationService', () {
    testWidgets('showLevelUp creates a dialog without throwing',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => CelebrationService.showLevelUp(context, 5),
              child: const Text('Level Up'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Level Up'));
      await tester.pump();

      expect(find.text('LEVEL UP!'), findsOneWidget);
      expect(find.text('Level 5'), findsOneWidget);

      // Advance past the 3-second auto-dismiss timer
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('showQuestComplete creates a dialog with XP and pet bonus',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => CelebrationService.showQuestComplete(
                context,
                xpEarned: 100,
                petBonus: 20,
              ),
              child: const Text('Quest Complete'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Quest Complete'));
      await tester.pump();

      expect(find.text('Quest Complete!'), findsOneWidget);
      expect(find.text('+100 XP'), findsOneWidget);
      expect(find.text('+20 pet'), findsOneWidget);

      // Advance past the 2-second auto-dismiss timer
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('showQuestComplete without optional params works',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => CelebrationService.showQuestComplete(context),
              child: const Text('No XP'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('No XP'));
      await tester.pump();

      expect(find.text('Quest Complete!'), findsOneWidget);

      // Advance past the 2-second auto-dismiss timer
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('showStreakMilestone creates a dialog without throwing',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () =>
                  CelebrationService.showStreakMilestone(context, 30),
              child: const Text('Streak'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Streak'));
      await tester.pump();

      expect(find.text('30 Day Streak!'), findsOneWidget);
      expect(find.text('On fire! 🔥'), findsOneWidget);

      // Advance past the 2-second auto-dismiss timer
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('dialog dismisses on tap', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () =>
                  CelebrationService.showLevelUp(context, 10),
              child: const Text('Trigger'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger'));
      await tester.pump();

      expect(find.text('LEVEL UP!'), findsOneWidget);

      // Tap the dismiss area (the GestureDetector wraps the dialog)
      await tester.tap(find.text('LEVEL UP!'));
      await tester.pump(const Duration(milliseconds: 500));

      // Dialog should be dismissed
      expect(find.text('LEVEL UP!'), findsNothing);

      // Advance past the auto-dismiss timer so it fires without issue
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
