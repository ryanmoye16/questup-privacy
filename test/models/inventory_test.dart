import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/inventory.dart';

void main() {
  group('ItemRarity', () {
    test('displayName returns the human label', () {
      expect(ItemRarity.common.displayName, 'Common');
      expect(ItemRarity.uncommon.displayName, 'Uncommon');
      expect(ItemRarity.rare.displayName, 'Rare');
      expect(ItemRarity.legendary.displayName, 'Legendary');
      expect(ItemRarity.mythic.displayName, 'Mythic');
    });

    test('goldMultiplier grows with rarity', () {
      expect(ItemRarity.common.goldMultiplier, lessThan(ItemRarity.mythic.goldMultiplier));
      expect(ItemRarity.legendary.goldMultiplier, greaterThan(ItemRarity.rare.goldMultiplier));
    });

    test('dropChancePercent sums to <= 100', () {
      final total = ItemRarity.values
          .map((r) => r.dropChancePercent)
          .reduce((a, b) => a + b);
      expect(total, lessThanOrEqualTo(100));
    });
  });

  group('ItemType', () {
    test('displayName returns the human label', () {
      expect(ItemType.equipment.displayName, 'Equipment');
      expect(ItemType.consumable.displayName, 'Consumable');
      expect(ItemType.questItem.displayName, 'Quest Item');
      expect(ItemType.material.displayName, 'Material');
      expect(ItemType.gem.displayName, 'Gem');
    });
  });

  group('ItemStats', () {
    test('operator+ sums two stats', () {
      const a = ItemStats(strength: 5, constitution: 3);
      const b = ItemStats(strength: 2, intelligence: 1);
      final sum = a + b;
      expect(sum.strength, 7);
      expect(sum.constitution, 3);
      expect(sum.intelligence, 1);
    });

    test('defaults are all zero', () {
      const stats = ItemStats();
      expect(stats.strength, 0);
      expect(stats.intelligence, 0);
      expect(stats.constitution, 0);
      expect(stats.perception, 0);
      expect(stats.speed, 0);
    });
  });

  group('Item.toJson / fromJson', () {
    test('round-trips a basic item', () {
      final original = ItemLibrary.allItems.first;
      final json = original.toJson();
      final restored = Item.fromJson(json);
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.rarity, original.rarity);
      expect(restored.slot, original.slot);
      expect(restored.buyPrice, original.buyPrice);
      expect(restored.levelRequired, original.levelRequired);
      expect(restored.stats.strength, original.stats.strength);
      expect(restored.stats.constitution, original.stats.constitution);
    });
  });

  group('ItemLibrary', () {
    test('allItems combines every category', () {
      final all = ItemLibrary.allItems;
      expect(all, isNotEmpty);
      // Every weapon should be in allItems
      for (final w in ItemLibrary.weapons) {
        expect(all, contains(w));
      }
      for (final c in ItemLibrary.consumables) {
        expect(all, contains(c));
      }
    });

    test('getById finds known items and returns null for missing', () {
      expect(ItemLibrary.getById('potion_health'), isNotNull);
      expect(ItemLibrary.getById('does_not_exist'), isNull);
    });
  });

  group('UserInventory', () {
    test('ownsItem reflects ownedItemIds', () {
      const inv = UserInventory(ownedItemIds: ['a', 'b']);
      expect(inv.ownsItem('a'), true);
      expect(inv.ownsItem('c'), false);
    });

    test('isEquipped reflects equippedItems map', () {
      const inv = UserInventory(equippedItems: {'a': true, 'b': false});
      expect(inv.isEquipped('a'), true);
      expect(inv.isEquipped('b'), false);
      expect(inv.isEquipped('c'), false);
    });

    test('toJson + fromJson round-trips', () {
      const original = UserInventory(
        ownedItemIds: ['a', 'b', 'c'],
        equippedItems: {'a': true},
      );
      final restored = UserInventory.fromJson(original.toJson());
      expect(restored.ownedItemIds, ['a', 'b', 'c']);
      expect(restored.equippedItems['a'], true);
    });
  });
}
