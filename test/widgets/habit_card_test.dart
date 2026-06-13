import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/widgets/habit_card.dart';

void main() {
  testWidgets(
    'complete button tap does NOT also trigger the card onTap',
    (tester) async {
      var cardTaps = 0;
      var completeTaps = 0;
      final habit = Habit(
        name: 'Morning Walk',
        description: 'A test habit',
        type: HabitType.daily,
        xpReward: 15,
        streak: 0,
        createdAt: DateTime(2026, 6, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 350,
                child: HabitCard(
                  habit: habit,
                  isCompletedToday: false,
                  onComplete: () => completeTaps++,
                  onTap: () => cardTaps++,
                ),
              ),
            ),
          ),
        ),
      );

      // The complete button is positioned at left:16, top:16 of the card
      // with 48x48 size, so its center is at (40, 40) within the card.
      // For a 1200x900 test viewport and a 350-wide card centered,
      // card top-left x = (1200-350)/2 = 425. Button center x = 425+40 = 465.
      // Card top y depends on the content height.
      final cardRect = tester.getRect(find.byType(HabitCard));
      final buttonCenter = Offset(
        cardRect.left + 40,
        cardRect.top + 40,
      );
      await tester.tapAt(buttonCenter);
      await tester.pump();

      expect(completeTaps, 1, reason: 'complete button should have been tapped');
      expect(cardTaps, 0, reason: 'card onTap should NOT have fired');
    },
  );

  testWidgets(
    'tapping the card body (away from the button) still opens edit',
    (tester) async {
      var cardTaps = 0;
      var completeTaps = 0;
      final habit = Habit(
        name: 'Morning Walk',
        description: 'A test habit',
        type: HabitType.daily,
        xpReward: 15,
        streak: 0,
        createdAt: DateTime(2026, 6, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 350,
                child: HabitCard(
                  habit: habit,
                  isCompletedToday: false,
                  onComplete: () => completeTaps++,
                  onTap: () => cardTaps++,
                ),
              ),
            ),
          ),
        ),
      );

      // Tap the right side of the card, well away from the complete button.
      final cardRect = tester.getRect(find.byType(HabitCard));
      await tester.tapAt(Offset(cardRect.right - 30, cardRect.center.dy));
      await tester.pump();

      expect(cardTaps, 1, reason: 'card onTap should fire for body taps');
      expect(completeTaps, 0, reason: 'complete button should NOT fire');
    },
  );

  testWidgets(
    'card has separate Mark complete and Edit semantics for screen readers',
    (tester) async {
      final habit = Habit(
        name: 'Morning Walk',
        description: 'A test habit',
        type: HabitType.daily,
        xpReward: 15,
        streak: 0,
        createdAt: DateTime(2026, 6, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 350,
                child: HabitCard(
                  habit: habit,
                  isCompletedToday: false,
                  onComplete: () {},
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );

      // Both a "Mark complete" and an "Edit" button should be exposed
      // separately in the semantics tree so screen readers can announce
      // them as distinct actions.
      expect(
        find.bySemanticsLabel(RegExp(r'Mark complete: Morning Walk')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Edit Morning Walk'),
        findsOneWidget,
      );
    },
  );
}
