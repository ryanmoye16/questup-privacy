import '../models/inventory.dart';
import '../models/models.dart';

/// Pure-logic service for inventory operations (buy, use, equip).
///
/// Stateless — operates on a [UserProfile] passed in. The caller
/// (`UserProvider`) writes the result back and notifies listeners.
class InventoryService {
  const InventoryService();

  static const int _baseMaxHealth = 100;
  static const int _constitutionPerHealth = 5;

  /// Returns a new [UserProfile] with the item purchased (or the same
  /// profile if the purchase cannot be made).
  ({UserProfile? profile, bool success}) buy(UserProfile user, Item item) {
    if (item.buyPrice > user.gold) return (profile: null, success: false);
    if (user.inventory.ownedItemIds.contains(item.id)) {
      return (profile: null, success: false);
    }
    if (item.levelRequired > user.level) {
      return (profile: null, success: false);
    }

    final updated = user.copyWith(
      gold: user.gold - item.buyPrice,
      inventory: user.inventory.copyWith(
        ownedItemIds: [...user.inventory.ownedItemIds, item.id],
      ),
    );
    return (profile: updated, success: true);
  }

  /// Returns a new [UserProfile] with the consumable removed, or an error
  /// string if the item is not owned / not consumable.
  ({UserProfile? profile, String? error}) use(UserProfile user, String itemId) {
    if (!user.inventory.ownedItemIds.contains(itemId)) {
      return (profile: null, error: 'Item not owned');
    }
    final item = ItemLibrary.getById(itemId);
    if (item == null || item.type != ItemType.consumable) {
      return (profile: null, error: 'Not a consumable');
    }

    final updated = user.copyWith(
      inventory: user.inventory.copyWith(
        ownedItemIds: user.inventory.ownedItemIds.where((id) => id != itemId).toList(),
      ),
    );
    return (profile: updated, error: null);
  }

  /// Toggle equip/unequip an item. Returns a new profile or null if not owned.
  UserProfile? toggleEquip(UserProfile user, String itemId) {
    if (!user.inventory.ownedItemIds.contains(itemId)) return null;

    final equipped = user.inventory.equippedItems[itemId] ?? false;
    final newEquipped = Map<String, bool>.from(user.inventory.equippedItems);
    newEquipped[itemId] = !equipped;

    return user.copyWith(
      inventory: user.inventory.copyWith(equippedItems: newEquipped),
    );
  }

  int maxHealthFromEquipment(UserProfile user) {
    return _baseMaxHealth +
        (user.inventory.totalEquipmentStats.constitution * _constitutionPerHealth);
  }

  /// Returns an updated profile with maxHealth recomputed from equipment
  /// constitution. If maxHealth grows, also tops up current health.
  UserProfile? recalculateMaxHealth(UserProfile user) {
    final newMax = maxHealthFromEquipment(user);
    if (newMax == user.maxHealth) return null;

    if (newMax > user.maxHealth) {
      final delta = newMax - user.maxHealth;
      return user.copyWith(
        maxHealth: newMax,
        health: (user.health + delta).clamp(0, newMax),
      );
    }
    return user.copyWith(maxHealth: newMax);
  }
}
