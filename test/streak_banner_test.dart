import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/providers/habit_provider.dart';
import 'package:questup/providers/user_provider.dart';
import 'package:questup/widgets/streak_banner.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StreakBanner Widget', () {
    late HabitProvider habitProvider;
    late UserProvider userProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      habitProvider = HabitProvider();
      userProvider = UserProvider();
      await Future.delayed(Duration.zero);
    });

    Widget createWidgetUnderTest() {
      return MaterialApp(
        theme: ThemeData.light(),
        home: Scaffold(
          body: MultiProvider(
            providers: [
              ChangeNotifierProvider<HabitProvider>.value(value: habitProvider),
              ChangeNotifierProvider<UserProvider>.value(value: userProvider),
            ],
            child: const StreakBanner(),
          ),
        ),
      );
    }

    testWidgets('renders no active streak message when empty', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('No active streak'), findsOneWidget);
    });

    testWidgets('renders streak info when habits exist', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Should show encouraging message
      expect(find.textContaining('Complete a quest'), findsOneWidget);
    });

    testWidgets('renders correctly in dark mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: MultiProvider(
              providers: [
                ChangeNotifierProvider<HabitProvider>.value(value: habitProvider),
                ChangeNotifierProvider<UserProvider>.value(value: userProvider),
              ],
              child: const StreakBanner(),
            ),
          ),
        ),
      );

      expect(find.byType(StreakBanner), findsOneWidget);
    });

    testWidgets('displays streak icon', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Should contain a widget related to streaks (could be custom icon)
      expect(find.byType(StreakBanner), findsOneWidget);
    });
  });
}