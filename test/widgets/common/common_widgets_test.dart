import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:questup/providers/theme_provider.dart';
import 'package:questup/widgets/common/empty_state.dart';
import 'package:questup/widgets/common/loading_button.dart';
import 'package:questup/widgets/common/confirm_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(WidgetTester tester, Widget child) async {
    final themeProvider = ThemeProvider();
    await themeProvider.init();
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<ThemeProvider>.value(
          value: themeProvider,
          child: Scaffold(body: child),
        ),
      ),
    );
  }

  group('EmptyState', () {
    testWidgets('renders title + subtitle with an emoji', (tester) async {
      await pump(
        tester,
        const EmptyState(
          emoji: '🎯',
          title: 'Nothing here',
          subtitle: 'Try adding something.',
        ),
      );
      expect(find.text('🎯'), findsOneWidget);
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Try adding something.'), findsOneWidget);
    });

    testWidgets('renders the action button when provided', (tester) async {
      var tapped = false;
      await pump(
        tester,
        EmptyState(
          emoji: '🎯',
          title: 'Nothing here',
          subtitle: 'Try adding something.',
          actionLabel: 'Add',
          onAction: () => tapped = true,
        ),
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(tapped, true);
    });

    testWidgets('does not render the action button when omitted', (tester) async {
      await pump(
        tester,
        const EmptyState(
          emoji: '🎯',
          title: 'Nothing here',
          subtitle: 'Try adding something.',
        ),
      );
      expect(find.byType(ElevatedButton), findsNothing);
    });
  });

  group('LoadingButton', () {
    testWidgets('shows child and calls onPressed when not loading', (tester) async {
      var tapped = false;
      await pump(
        tester,
        LoadingButton(
          onPressed: () => tapped = true,
          child: const Text('Tap me'),
        ),
      );
      expect(find.text('Tap me'), findsOneWidget);
      await tester.tap(find.byType(LoadingButton));
      await tester.pumpAndSettle();
      expect(tapped, true);
    });

    testWidgets('shows spinner and ignores taps when loading', (tester) async {
      var tapped = false;
      await pump(
        tester,
        LoadingButton(
          isLoading: true,
          onPressed: () => tapped = true,
          child: const Text('Tap me'),
        ),
      );
      expect(find.text('Tap me'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(LoadingButton), warnIfMissed: false);
      await tester.pump();
      expect(tapped, false);
    });
  });

  group('ConfirmDialog', () {
    testWidgets('returns true when user confirms', (tester) async {
      bool? result;
      await pump(
        tester,
        Builder(
          builder: (ctx) => TextButton(
            onPressed: () async {
              result = await ConfirmDialog.show(
                ctx,
                title: 'Delete?',
                message: 'Are you sure?',
                confirmLabel: 'Delete',
                isDestructive: true,
              );
            },
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(result, true);
    });

    testWidgets('returns false when user cancels', (tester) async {
      bool? result;
      await pump(
        tester,
        Builder(
          builder: (ctx) => TextButton(
            onPressed: () async {
              result = await ConfirmDialog.show(
                ctx,
                title: 'Delete?',
                message: 'Are you sure?',
                confirmLabel: 'Delete',
                cancelLabel: 'No',
              );
            },
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      expect(result, false);
    });
  });
}
