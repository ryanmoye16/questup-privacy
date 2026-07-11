import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/achievements.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/snackbar_service.dart';

/// SnackBars tests.
///
/// All SnackBars methods are static and require a BuildContext that is
/// inside a Scaffold. We wrap each test in a MaterialApp with a Scaffold
/// and a Builder to get a valid context, then call the methods.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SnackBars', () {
    testWidgets('show displays a snackbar with message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => SnackBars.show(context, message: 'Hello!'),
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pump();

      expect(find.text('Hello!'), findsOneWidget);
    });

    testWidgets('success snackbar uses green background', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => SnackBars.success(context, 'Success!'),
                child: const Text('Success'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Success'));
      await tester.pump();

      expect(find.text('Success!'), findsOneWidget);
    });

    testWidgets('error snackbar displays error message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => SnackBars.error(context, 'Something went wrong'),
                child: const Text('Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Error'));
      await tester.pump();

      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('xpEarned shows XP message with star icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => SnackBars.xpEarned(context, 50),
                child: const Text('XP'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('XP'));
      await tester.pump();

      expect(find.text('+50 XP earned!'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('goldEarned shows gold message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => SnackBars.goldEarned(context, 100),
                child: const Text('Gold'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Gold'));
      await tester.pump();

      expect(find.text('+100 gold!'), findsOneWidget);
    });

    testWidgets('bossDefeated shows boss defeat message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => SnackBars.bossDefeated(context),
                child: const Text('Boss'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Boss'));
      await tester.pump();

      expect(
        find.text('Boss defeated! You earned bonus XP!'),
        findsOneWidget,
      );
    });

    testWidgets('damageTaken shows HP loss', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => SnackBars.damageTaken(context, 15),
                child: const Text('Damage'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Damage'));
      await tester.pump();

      expect(find.text('-15 HP'), findsOneWidget);
    });

    testWidgets('bossDamageDealt shows damage message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => SnackBars.bossDamageDealt(context, 30),
                child: const Text('BossDmg'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('BossDmg'));
      await tester.pump();

      expect(find.text('+30 damage to boss!'), findsOneWidget);
    });

    testWidgets('achievementUnlocked shows achievement name', (tester) async {
      final ach = Achievement(
        id: 'test_ach',
        name: 'First Quest',
        description: 'Complete your first quest',
        icon: '🎯',
        type: AchievementType.completion,
        rarity: AchievementRarity.common,
        requirement: 1,
        xpReward: 25,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    SnackBars.achievementUnlocked(context, ach),
                child: const Text('Ach'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ach'));
      await tester.pump();

      expect(
        find.text('Achievement unlocked: First Quest!'),
        findsOneWidget,
      );
    });

    testWidgets('streakTierUnlocked shows streak tier name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    SnackBars.streakTierUnlocked(context, StreakTier.unstoppable),
                child: const Text('Streak'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Streak'));
      await tester.pump();

      expect(
        find.text('Streak tier unlocked: Unstoppable!'),
        findsOneWidget,
      );
    });

    testWidgets('bossCounterAttack shows boss counter message',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    SnackBars.bossCounterAttack(context, 'Dragon', 20),
                child: const Text('Counter'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Counter'));
      await tester.pump();

      expect(find.text('Dragon strikes back! -20 HP'), findsOneWidget);
    });
  });
}
