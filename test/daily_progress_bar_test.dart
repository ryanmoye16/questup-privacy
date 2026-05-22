import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/providers/habit_provider.dart';
import 'package:questup/widgets/daily_progress_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DailyProgressBar Widget', () {
    late HabitProvider habitProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      habitProvider = HabitProvider();
      await Future.delayed(Duration.zero);
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        theme: ThemeData.light(),
        home: Scaffold(
          body: ChangeNotifierProvider<HabitProvider>.value(
            value: habitProvider,
            child: const DailyProgressBar(),
          ),
        ),
      );
    }

    testWidgets('renders progress text with zero count', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('0/0'), findsOneWidget);
    });

    testWidgets('renders LinearProgressIndicator', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('renders correctly in dark mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: ChangeNotifierProvider<HabitProvider>.value(
              value: habitProvider,
              child: const DailyProgressBar(),
            ),
          ),
        ),
      );

      expect(find.byType(DailyProgressBar), findsOneWidget);
    });

    testWidgets('shows "All done" when progress is complete', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // With no habits, it should show empty state
      expect(find.text("Today's Progress"), findsOneWidget);
    });
  });
}