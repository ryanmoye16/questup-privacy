import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/boss.dart';
import 'package:questup/models/models.dart';
import 'package:questup/widgets/boss/active_boss_card.dart';
import 'package:questup/widgets/boss/boss_list_item.dart';

void main() {
  const boss = BossQuest(
    id: 'test_boss',
    name: 'Test Boss',
    description: 'A test boss for unit tests',
    icon: '👹',
    maxHealth: 100,
    damagePerTick: 10,
    xpReward: 50,
    goldReward: 25,
    requiredLevel: 1,
  );

  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  group('ActiveBossCard', () {
    testWidgets('renders boss name, description, and Attack button', (tester) async {
      var attacked = false;
      await tester.pumpWidget(wrap(ActiveBossCard(
        boss: boss,
        bossProgress: const UserBossProgress(
          activeBossId: 'test_boss',
          bossCurrentHealth: 80,
        ),
        userLevel: 5,
        equipmentStrength: 0,
        onAttack: () => attacked = true,
      )));
      expect(find.text('Test Boss'), findsOneWidget);
      expect(find.text('A test boss for unit tests'), findsOneWidget);
      expect(find.textContaining('Attack!'), findsOneWidget);
      await tester.tap(find.textContaining('Attack!'));
      await tester.pump();
      expect(attacked, true);
    });

    testWidgets('shows correct health fraction', (tester) async {
      await tester.pumpWidget(wrap(ActiveBossCard(
        boss: boss,
        bossProgress: const UserBossProgress(
          activeBossId: 'test_boss',
          bossCurrentHealth: 33,
        ),
        userLevel: 1,
        equipmentStrength: 0,
        onAttack: () {},
      )));
      // Boss health: 33/100.
      expect(find.text('33/100'), findsOneWidget);
    });

    testWidgets('damage scales with level + equipment', (tester) async {
      // 10 + 1*2 + 10*0.5 = 17
      await tester.pumpWidget(wrap(ActiveBossCard(
        boss: boss,
        bossProgress: const UserBossProgress(
          activeBossId: 'test_boss',
          bossCurrentHealth: 100,
        ),
        userLevel: 1,
        equipmentStrength: 10,
        onAttack: () {},
      )));
      expect(find.textContaining('Deal 17 damage'), findsOneWidget);
    });
  });

  group('BossListItem', () {
    testWidgets('renders name + level + rewards', (tester) async {
      await tester.pumpWidget(wrap(BossListItem(
        boss: boss,
        isDefeated: false,
        isActive: false,
        isDisabled: false,
        onTap: () {},
      )));
      expect(find.text('Test Boss'), findsOneWidget);
      expect(find.textContaining('Lvl 1'), findsOneWidget);
      // 25 gold, 50 XP
      expect(find.text('25'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);
    });

    testWidgets('shows Active badge when isActive', (tester) async {
      await tester.pumpWidget(wrap(BossListItem(
        boss: boss,
        isDefeated: false,
        isActive: true,
        isDisabled: true,
        onTap: () {},
      )));
      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('shows check_circle when isDefeated', (tester) async {
      await tester.pumpWidget(wrap(BossListItem(
        boss: boss,
        isDefeated: true,
        isActive: false,
        isDisabled: true,
        onTap: () {},
      )));
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('shows chevron when available and not disabled', (tester) async {
      await tester.pumpWidget(wrap(BossListItem(
        boss: boss,
        isDefeated: false,
        isActive: false,
        isDisabled: false,
        onTap: () {},
      )));
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('invokes onTap when tappable', (tester) async {
      var tapped = false;
      await tester.pumpWidget(wrap(BossListItem(
        boss: boss,
        isDefeated: false,
        isActive: false,
        isDisabled: false,
        onTap: () => tapped = true,
      )));
      await tester.tap(find.byType(BossListItem));
      await tester.pump();
      expect(tapped, true);
    });

    testWidgets('does not invoke onTap when disabled', (tester) async {
      var tapped = false;
      await tester.pumpWidget(wrap(BossListItem(
        boss: boss,
        isDefeated: false,
        isActive: false,
        isDisabled: true,
        onTap: () => tapped = true,
      )));
      await tester.tap(find.byType(BossListItem), warnIfMissed: false);
      await tester.pump();
      expect(tapped, false);
    });
  });
}
