import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:questup/providers/user_provider.dart';
import 'package:questup/widgets/profile/profile_nav_card.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      home: ChangeNotifierProvider<UserProvider>(
        create: (_) => UserProvider(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('ProfileNavCard renders title and subtitle', (tester) async {
    await tester.pumpWidget(
      wrap(
        const ProfileNavCard(
          title: 'Equipment Shop',
          subtitle: 'Buy weapons, armor & items',
          icon: Text('🏪'),
          gradient: [Colors.amber, Colors.orange],
          onTap: _noop,
        ),
      ),
    );
    expect(find.text('Equipment Shop'), findsOneWidget);
    expect(find.text('Buy weapons, armor & items'), findsOneWidget);
  });

  testWidgets('ProfileNavCard fires onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      wrap(
        ProfileNavCard(
          title: 'Inventory',
          subtitle: '0 items equipped',
          icon: const Text('🎒'),
          gradient: [Colors.purple, Colors.deepPurple],
          onTap: () => tapped = true,
        ),
      ),
    );
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(tapped, true);
  });

  testWidgets('ProfileNavCard shows the optional badge', (tester) async {
    await tester.pumpWidget(
      wrap(
        const ProfileNavCard(
          title: 'Premium',
          subtitle: 'Unlock all features',
          icon: Icon(Icons.star),
          gradient: [Colors.amber, Colors.amberAccent],
          onTap: _noop,
          badge: 'NEW',
        ),
      ),
    );
    expect(find.text('NEW'), findsOneWidget);
  });
}

void _noop() {}
