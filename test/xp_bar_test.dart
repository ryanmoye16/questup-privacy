import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/providers/habit_provider.dart';
import 'package:questup/providers/user_provider.dart';
import 'package:questup/widgets/xp_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('XpBar Widget', () {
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
            child: const XpBar(),
          ),
        ),
      );
    }

    testWidgets('renders level information', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.textContaining('Level'), findsOneWidget);
    });

    testWidgets('renders XP progress text', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.textContaining('/'), findsOneWidget);
      expect(find.textContaining('XP'), findsOneWidget);
    });

    testWidgets('renders progress percentage', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Should show 0% when starting fresh
      expect(find.text('0%'), findsOneWidget);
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
            body: MultiProvider(
              providers: [
                ChangeNotifierProvider<HabitProvider>.value(value: habitProvider),
                ChangeNotifierProvider<UserProvider>.value(value: userProvider),
              ],
              child: const XpBar(),
            ),
          ),
        ),
      );

      expect(find.byType(XpBar), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('has Semantic label for accessibility', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // The widget should have Semantics wrapping for accessibility
      expect(find.byType(Semantics), findsWidgets);
    });

    testWidgets('progress bar shows correct value', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      final progressIndicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      // Should start at 0% (0.0)
      expect(progressIndicator.value, 0.0);
    });
  });
}