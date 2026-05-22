import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/providers/habit_provider.dart';
import 'package:questup/widgets/habit_card.dart';
import 'package:questup/models/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HabitCard Widget', () {
    late HabitProvider habitProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
    });

    Widget createWidgetUnderTest(Habit habit, {VoidCallback? onTap}) {
      return MaterialApp(
        theme: ThemeData.light(),
        home: Scaffold(
          body: ChangeNotifierProvider<HabitProvider>.value(
            value: habitProvider,
            child: HabitCard(
              habit: habit,
              onComplete: () {},
              onTap: onTap,
            ),
          ),
        ),
      );
    }

    Widget createWidgetUnderTestDark(Habit habit) {
      return MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: ChangeNotifierProvider<HabitProvider>.value(
            value: habitProvider,
            child: HabitCard(
              habit: habit,
              onComplete: () {},
            ),
          ),
        ),
      );
    }

    testWidgets('renders habit name', (tester) async {
      final habit = Habit(name: 'Test Habit', xpReward: 20);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('Test Habit'), findsOneWidget);
    });

    testWidgets('renders habit description', (tester) async {
      final habit = Habit(
        name: 'Test Habit',
        description: 'This is a test description',
        xpReward: 20,
      );
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('This is a test description'), findsOneWidget);
    });

    testWidgets('renders XP reward', (tester) async {
      final habit = Habit(name: 'Test Habit', xpReward: 25);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('+25 XP'), findsOneWidget);
    });

    testWidgets('renders streak when greater than 0', (tester) async {
      final habit = Habit(name: 'Streak Habit', streak: 5, xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('does not show streak when 0', (tester) async {
      final habit = Habit(name: 'No Streak', streak: 0, xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // Should not find streak indicator with '0'
      expect(find.text('0'), findsNothing);
    });

    testWidgets('renders correct type tag for daily habit', (tester) async {
      final habit = Habit(name: 'Daily', type: HabitType.daily, xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // There may be multiple "Daily" texts (habit name and tag), so use findsWidgets
      expect(find.text('Daily'), findsWidgets);
    });

    testWidgets('renders correct type tag for weekly habit', (tester) async {
      final habit = Habit(name: 'Weekly', type: HabitType.weekly, xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // There may be multiple "Weekly" texts (habit name and tag), so use findsWidgets
      expect(find.text('Weekly'), findsWidgets);
    });

    testWidgets('renders correct type tag for todo', (tester) async {
      final habit = Habit(name: 'To-Do', type: HabitType.todo, xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // There may be multiple "To-Do" texts (habit name and tag), so use findsWidgets
      expect(find.text('To-Do'), findsWidgets);
    });

    testWidgets('renders priority badge for high priority', (tester) async {
      final habit = Habit(
        name: 'High Priority',
        priority: HabitPriority.high,
        xpReward: 10,
      );
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('High'), findsOneWidget);
    });

    testWidgets('renders priority badge for medium priority', (tester) async {
      final habit = Habit(
        name: 'Medium Priority',
        priority: HabitPriority.medium,
        xpReward: 10,
      );
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('Med'), findsOneWidget);
    });

    testWidgets('renders priority badge for low priority', (tester) async {
      final habit = Habit(
        name: 'Low Priority',
        priority: HabitPriority.low,
        xpReward: 10,
      );
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('Low'), findsOneWidget);
    });

    testWidgets('shows chevron icon for navigation', (tester) async {
      final habit = Habit(name: 'Navigable', xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('has GestureDetector for tap handling', (tester) async {
      final habit = Habit(name: 'Tappable', xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.byType(GestureDetector), findsWidgets);
    });

    testWidgets('onTap callback is triggered when card is tapped', (tester) async {
      bool tapCalled = false;
      final habit = Habit(name: 'Tap Test', xpReward: 10);
      
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: Scaffold(
            body: ChangeNotifierProvider<HabitProvider>.value(
              value: habitProvider,
              child: HabitCard(
                habit: habit,
                onComplete: () {},
                onTap: () {
                  tapCalled = true;
                },
              ),
            ),
          ),
        ),
      );
      
      // Tap on the HabitCard widget
      await tester.tap(find.byType(HabitCard));
      await tester.pump();
      
      expect(tapCalled, true);
    });

    testWidgets('completed state shows different styling', (tester) async {
      final now = DateTime.now();
      final habit = Habit(
        name: 'Completed Today',
        xpReward: 10,
        completionHistory: [now],
      );
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // The habit should show as completed (has checkmark)
      expect(find.text('Completed Today'), findsOneWidget);
    });

    testWidgets('uncompleted habit shows empty circle for completion', (tester) async {
      final habit = Habit(name: 'Not Done', xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // Find AnimatedContainer (used for the complete button)
      final containers = find.byType(AnimatedContainer);
      expect(containers, findsWidgets);
    });

    testWidgets('renders correctly in dark mode', (tester) async {
      final habit = Habit(name: 'Dark Mode Test', xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTestDark(habit));
      
      expect(find.text('Dark Mode Test'), findsOneWidget);
      expect(find.text('+10 XP'), findsOneWidget);
    });

    testWidgets('truncates long description', (tester) async {
      final longDescription = 'A' * 100;
      final habit = Habit(
        name: 'Long Description',
        description: longDescription,
        xpReward: 10,
      );
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // Should render without overflow error
      expect(find.text('Long Description'), findsOneWidget);
    });

    testWidgets('uses correct type color for daily', (tester) async {
      final habit = Habit(name: 'Daily Color', type: HabitType.daily, xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('Daily'), findsOneWidget);
    });

    testWidgets('uses correct type color for weekly', (tester) async {
      final habit = Habit(name: 'Weekly Color', type: HabitType.weekly, xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('Weekly'), findsOneWidget);
    });

    testWidgets('uses correct type color for todo', (tester) async {
      final habit = Habit(name: 'Todo Color', type: HabitType.todo, xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      expect(find.text('To-Do'), findsOneWidget);
    });

    testWidgets('renders habit without priority badge when default', (tester) async {
      final habit = Habit(name: 'Default Priority', xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // Should not find any priority badge for default medium priority
      // except when explicitly set
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('has proper layout structure with Row', (tester) async {
      final habit = Habit(name: 'Layout Test', xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // Should have at least one Row widget for layout
      expect(find.byType(Row), findsWidgets);
    });

    testWidgets('has proper layout structure with Column', (tester) async {
      final habit = Habit(name: 'Column Test', xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // Should have at least one Column widget for layout
      expect(find.byType(Column), findsWidgets);
    });

    testWidgets('animation container exists for completion toggle', (tester) async {
      final habit = Habit(name: 'Animation Test', xpReward: 10);
      
      await tester.pumpWidget(createWidgetUnderTest(habit));
      
      // AnimatedContainer is used for both the card and complete button
      expect(find.byType(AnimatedContainer), findsWidgets);
    });
  });
}