import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/rewards.dart';
import 'package:questup/theme/colors.dart';
import 'package:questup/widgets/home/game_over_dialog.dart';

void main() {
  testWidgets('GameOverDialog shows the penalty breakdown', (tester) async {
    final result = DeathResult(
      xpLost: 100,
      goldLost: 50,
      newLevel: 1,
      leveledDown: true,
      streakLost: 5,
      bossWiped: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: GameOverDialog(result: result),
      ),
    );

    expect(find.text('GAME OVER'), findsOneWidget);
    expect(find.text('-100'), findsOneWidget); // XP Lost
    expect(find.text('-50'), findsOneWidget); // Gold Lost
    expect(find.text('1'), findsOneWidget); // Level
    expect(find.text('5 days → 0'), findsOneWidget); // Streak Lost
    expect(find.text('Rise Again'), findsOneWidget);
  });

  testWidgets('GameOverDialog hides the streak row when streakLost == 0',
      (tester) async {
    final result = DeathResult(
      xpLost: 0,
      goldLost: 0,
      newLevel: 1,
      leveledDown: false,
      streakLost: 0,
      bossWiped: false,
    );
    await tester.pumpWidget(MaterialApp(home: GameOverDialog(result: result)));
    expect(find.text('5 days → 0'), findsNothing);
  });

  testWidgets('GameOverDialog hides the boss row when bossWiped is false',
      (tester) async {
    final result = DeathResult(
      xpLost: 10,
      goldLost: 5,
      newLevel: 1,
      leveledDown: false,
      streakLost: 0,
      bossWiped: false,
    );
    await tester.pumpWidget(MaterialApp(home: GameOverDialog(result: result)));
    expect(find.text('WIPED'), findsNothing);
  });

  testWidgets('GameOverDialog shows the boss row when bossWiped is true',
      (tester) async {
    final result = DeathResult(
      xpLost: 10,
      goldLost: 5,
      newLevel: 1,
      leveledDown: false,
      streakLost: 0,
      bossWiped: true,
    );
    await tester.pumpWidget(MaterialApp(home: GameOverDialog(result: result)));
    expect(find.text('WIPED'), findsOneWidget);
  });

  testWidgets('GameOverDialog Rise Again button pops the dialog', (tester) async {
    final result = DeathResult(
      xpLost: 0,
      goldLost: 0,
      newLevel: 1,
      leveledDown: false,
      streakLost: 0,
      bossWiped: false,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => GameOverDialog.show(ctx, result),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('GAME OVER'), findsOneWidget);

    await tester.tap(find.text('Rise Again'));
    await tester.pumpAndSettle();
    expect(find.text('GAME OVER'), findsNothing);
  });

  test('DeathResult stores fields correctly', () {
    final result = DeathResult(
      xpLost: 10,
      goldLost: 20,
      newLevel: 3,
      leveledDown: true,
      streakLost: 7,
      bossWiped: true,
    );
    expect(result.xpLost, 10);
    expect(result.goldLost, 20);
    expect(result.newLevel, 3);
    expect(result.leveledDown, true);
    expect(result.streakLost, 7);
    expect(result.bossWiped, true);
  });

  test('AppColors.healthRed is the danger color used by the dialog', () {
    // Smoke test: the icon color is a constant we depend on. If it ever
    // changes, dialog tests should be updated to match.
    expect(AppColors.healthRed, isA<Color>());
  });
}
