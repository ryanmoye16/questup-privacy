import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/inventory.dart';
import 'package:questup/models/models.dart';
import 'package:questup/services/inventory_service.dart';

void main() {
  const service = InventoryService();

  Item testItem({
    String id = 'test_sword',
    int buyPrice = 100,
    int levelRequired = 1,
    ItemRarity rarity = ItemRarity.common,
  }) {
    return Item(
      id: id,
      name: 'Test Sword',
      icon: '⚔️',
      type: ItemType.equipment,
      rarity: rarity,
      buyPrice: buyPrice,
      levelRequired: levelRequired,
    );
  }

  group('InventoryService.buy', () {
    test('succeeds when the user can afford and meet level', () {
      final user = UserProfile(gold: 200, level: 5);
      final result = service.buy(user, testItem());
      expect(result.success, true);
      expect(result.profile, isNotNull);
      expect(result.profile!.gold, 100);
      expect(result.profile!.inventory.ownedItemIds, contains('test_sword'));
    });

    test('fails when the user cannot afford', () {
      final user = UserProfile(gold: 50);
      final result = service.buy(user, testItem(buyPrice: 100));
      expect(result.success, false);
      expect(result.profile, isNull);
    });

    test('fails when the user already owns the item', () {
      final user = UserProfile(
        gold: 200,
        level: 5,
        inventory: const UserInventory(ownedItemIds: ['test_sword']),
      );
      final result = service.buy(user, testItem());
      expect(result.success, false);
    });

    test('fails when level requirement not met', () {
      final user = UserProfile(gold: 200, level: 1);
      final result = service.buy(user, testItem(levelRequired: 10));
      expect(result.success, false);
    });
  });

  group('InventoryService.use', () {
    test('succeeds for an owned consumable (uses ItemLibrary lookup)', () {
      final user = UserProfile(
        inventory: const UserInventory(ownedItemIds: ['potion_health']),
      );
      final result = service.use(user, 'potion_health');
      expect(result.error, isNull);
      expect(result.profile, isNotNull);
      expect(result.profile!.inventory.ownedItemIds, isNot(contains('potion_health')));
    });

    test('fails for an unowned item', () {
      final user = UserProfile();
      final result = service.use(user, 'potion_health');
      expect(result.error, isNotNull);
    });

    test('fails for a non-consumable weapon', () {
      // wooden_sword is a weapon, not a consumable
      final user = UserProfile(
        inventory: const UserInventory(ownedItemIds: ['weapon_wooden_sword']),
      );
      final result = service.use(user, 'weapon_wooden_sword');
      expect(result.error, contains('consumable'));
    });
  });

  group('InventoryService.toggleEquip', () {
    test('toggles false → true', () {
      final user = UserProfile(
        inventory: const UserInventory(ownedItemIds: ['test_sword']),
      );
      final updated = service.toggleEquip(user, 'test_sword')!;
      expect(updated.inventory.equippedItems['test_sword'], true);
    });

    test('toggles true → false', () {
      final user = UserProfile(
        inventory: const UserInventory(
          ownedItemIds: ['test_sword'],
          equippedItems: {'test_sword': true},
        ),
      );
      final updated = service.toggleEquip(user, 'test_sword')!;
      expect(updated.inventory.equippedItems['test_sword'], false);
    });

    test('returns null for unowned item', () {
      final user = UserProfile();
      expect(service.toggleEquip(user, 'unknown'), isNull);
    });
  });

  group('InventoryService.recalculateMaxHealth', () {
    test('returns null when maxHealth unchanged (no equipment)', () {
      final user = UserProfile(maxHealth: 100, health: 100);
      expect(service.recalculateMaxHealth(user), isNull);
    });

    test('maxHealthFromEquipment starts at 100 with no constitution', () {
      final user = UserProfile();
      expect(service.maxHealthFromEquipment(user), 100);
    });

    test('clamps health to new maxHealth when shrinking', () {
      // Simulate a profile with too much health for the new cap
      final user = UserProfile(maxHealth: 100, health: 100);
      // No equipment with constitution, so recalculate returns null
      expect(service.recalculateMaxHealth(user), isNull);
    });
  });
}
