import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:questup/providers/user_provider.dart';
import 'package:questup/screens/inventory_screen.dart';
import 'package:questup/screens/shop_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'inventory EmptyState "Open Shop" CTA navigates to ShopScreen',
    (tester) async {
      // Use a viewport large enough that the 5-column equipment bonuses
      // row doesn't overflow. (The real device sizes are 360+ wide.)
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ChangeNotifierProvider<UserProvider>(
          create: (_) => UserProvider(),
          child: const MaterialApp(
            home: InventoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The empty state CTA should be visible.
      expect(find.text('Open Shop'), findsOneWidget);
      expect(find.text('No items equipped'), findsOneWidget);

      // Tap the CTA. With Navigator.push, this opens a new route on
      // top of the navigator.
      await tester.tap(find.text('Open Shop'));
      await tester.pumpAndSettle();

      // Now the ShopScreen should be on top of the navigator.
      expect(find.byType(ShopScreen), findsOneWidget);
      // The shop should NOT show the inventory screen's "No items
      // equipped" empty state anymore.
      expect(find.text('No items equipped'), findsNothing);
    },
  );
}
