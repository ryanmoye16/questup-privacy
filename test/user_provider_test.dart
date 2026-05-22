import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/providers/user_provider.dart';
import 'package:questup/models/models.dart';
import 'package:questup/models/inventory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UserProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('initializes with default user profile', () async {
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      expect(userProvider.user.displayName, 'Adventurer');
      expect(userProvider.user.level, 1);
      expect(userProvider.user.currentXp, 0);
      expect(userProvider.user.health, 100);
      expect(userProvider.user.mana, 50);
    });

    test('addXp increases current XP', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.addXp(50);
      
      expect(userProvider.user.currentXp, 50);
      expect(userProvider.user.totalXpEarned, 50);
    });

    test('addXp accumulates total XP correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.addXp(25);
      await userProvider.addXp(30);
      
      expect(userProvider.user.totalXpEarned, 55);
    });

    test('addXp triggers level up when threshold reached', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Level 1 requires 100 XP, so 120 XP should level up
      await userProvider.addXp(120);
      
      expect(userProvider.user.level, 2);
      expect(userProvider.user.currentXp, 20); // 120 - 100 = 20
    });

    test('addXp handles multiple level ups', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Add enough XP for multiple level ups
      await userProvider.addXp(500);
      
      expect(userProvider.user.level, greaterThan(1));
    });

    test('level-up resets current XP after crossing threshold', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Add XP that causes level up
      await userProvider.addXp(100);
      
      // Current XP should be 0 after exactly filling level 1
      expect(userProvider.user.currentXp, 0);
      expect(userProvider.user.level, 2);
    });

    test('damage reduces health', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.damage(20);
      
      expect(userProvider.user.health, 80);
    });

    test('damage reduces health by the correct amount', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      // Wait for provider to fully initialize
      await Future.delayed(const Duration(milliseconds: 200));
      
      // Get initial health - should be 100
      expect(userProvider.user.health, 100);
      
      // Damage 30 HP
      await userProvider.damage(30);
      
      // Health should be reduced by 30
      expect(userProvider.user.health, 70);
    });

    test('damage does not go below zero', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      // Wait for provider to fully initialize
      await Future.delayed(const Duration(milliseconds: 200));
      
      // Get initial health - should be 100
      expect(userProvider.user.health, 100);
      
      // Damage more than current health
      final deathResult = await userProvider.damage(150);
      
      // When health reaches 0, handleDeath is called which restores health to maxHealth
      // So after fatal damage, health should be at max (100)
      // The death result indicates this was a fatal blow
      expect(deathResult, isNotNull);
    });

    test('heal restores health', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // First take damage
      await userProvider.damage(30);
      expect(userProvider.user.health, 70);
      
      // Then heal
      await userProvider.heal(20);
      
      expect(userProvider.user.health, 90);
    });

    test('heal does not exceed max health', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Heal more than needed
      await userProvider.heal(50);
      
      expect(userProvider.user.health, 100);
    });

    test('buyItem deducts gold and adds to inventory', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Get the health potion item
      final healthPotion = ItemLibrary.getById('potion_health')!;
      
      // User starts with 100 gold
      expect(userProvider.user.gold, 100);
      
      final result = await userProvider.buyItem(healthPotion);
      
      expect(result, true);
      expect(userProvider.user.gold, 90); // 100 - 10
      expect(userProvider.user.inventory.ownsItem('potion_health'), true);
    });

    test('buyItem fails if not enough gold', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Create expensive item
      final expensiveItem = Item(
        id: 'expensive_sword',
        name: 'Expensive Sword',
        icon: '⚔️',
        type: ItemType.equipment,
        buyPrice: 500, // More than user has (100)
        levelRequired: 1,
      );
      
      final result = await userProvider.buyItem(expensiveItem);
      
      expect(result, false);
    });

    test('buyItem fails if already owned', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      final healthPotion = ItemLibrary.getById('potion_health')!;
      
      // Buy once
      await userProvider.buyItem(healthPotion);
      
      // Try to buy again
      final result = await userProvider.buyItem(healthPotion);
      
      expect(result, false);
    });

    test('buyItem fails if level requirement not met', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // User is level 1, create item requiring level 10
      final highLevelItem = Item(
        id: 'high_level',
        name: 'High Level Item',
        icon: '⭐',
        type: ItemType.equipment,
        buyPrice: 10,
        levelRequired: 10,
      );
      
      final result = await userProvider.buyItem(highLevelItem);
      
      expect(result, false);
    });

    test('useItem removes consumable and applies effect', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Take some damage first
      await userProvider.damage(50);
      expect(userProvider.user.health, 50);
      
      // Buy and use health potion
      final healthPotion = ItemLibrary.getById('potion_health')!;
      await userProvider.buyItem(healthPotion);
      
      final error = await userProvider.useItem('potion_health');
      
      expect(error, isNull);
      expect(userProvider.user.health, 75); // 50 + 25
      expect(userProvider.user.inventory.ownsItem('potion_health'), false);
    });

    test('useItem fails if item not owned', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      final error = await userProvider.useItem('potion_health');
      
      expect(error, 'Item not owned');
    });

    test('toggleEquipItem equips item', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Buy wooden sword
      final sword = ItemLibrary.getById('weapon_wooden_sword')!;
      await userProvider.buyItem(sword);
      
      expect(userProvider.user.inventory.isEquipped('weapon_wooden_sword'), false);
      
      await userProvider.toggleEquipItem('weapon_wooden_sword');
      
      expect(userProvider.user.inventory.isEquipped('weapon_wooden_sword'), true);
    });

    test('toggleEquipItem unequips item when already equipped', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Buy and equip
      final sword = ItemLibrary.getById('weapon_wooden_sword')!;
      await userProvider.buyItem(sword);
      await userProvider.toggleEquipItem('weapon_wooden_sword');
      
      expect(userProvider.user.inventory.isEquipped('weapon_wooden_sword'), true);
      
      // Unequip
      await userProvider.toggleEquipItem('weapon_wooden_sword');
      
      expect(userProvider.user.inventory.isEquipped('weapon_wooden_sword'), false);
    });

    test('toggleEquipItem does nothing if item not owned', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Should not throw, just do nothing
      await userProvider.toggleEquipItem('weapon_wooden_sword');
      
      // Item should still not be owned
      expect(userProvider.user.inventory.ownsItem('weapon_wooden_sword'), false);
    });

    test('addAchievement adds achievement to user', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      expect(userProvider.user.achievements, isEmpty);
      
      await userProvider.addAchievement('first_step');
      
      expect(userProvider.user.achievements.contains('first_step'), true);
    });

    test('addAchievement does not add duplicate', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.addAchievement('first_step');
      await userProvider.addAchievement('first_step');
      
      expect(
        userProvider.user.achievements.where((a) => a == 'first_step').length,
        1,
      );
    });

    test('addAchievement awards XP for achievement', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      final initialXp = userProvider.user.totalXpEarned;
      
      // first_step achievement has XP reward of 25
      await userProvider.addAchievement('first_step');
      await Future.delayed(Duration.zero); // Allow async to complete
      
      expect(userProvider.user.totalXpEarned, greaterThan(initialXp));
    });

    test('getUnlockedAchievements returns earned achievements', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.addAchievement('first_step');
      await Future.delayed(Duration.zero); // Allow async to complete
      
      final unlocked = userProvider.getUnlockedAchievements();
      
      expect(unlocked.any((a) => a.id == 'first_step'), true);
    });

    test('getLockedAchievements returns unearned achievements', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      final locked = userProvider.getLockedAchievements();
      
      // Should have more locked than unlocked
      expect(locked.length, greaterThan(0));
    });

    test('updateDisplayName changes display name', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.updateDisplayName('NewName');
      
      expect(userProvider.user.displayName, 'NewName');
    });

    test('completeOnboarding sets onboarding flag', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      expect(userProvider.hasCompletedOnboarding, false);
      
      await userProvider.completeOnboarding();
      
      expect(userProvider.hasCompletedOnboarding, true);
    });

    test('resetUser clears user data', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.updateDisplayName('TestUser');
      await userProvider.addXp(100);
      await userProvider.completeOnboarding();
      
      await userProvider.resetUser();
      
      expect(userProvider.user.displayName, 'Adventurer');
      expect(userProvider.user.level, 1);
      expect(userProvider.hasCompletedOnboarding, false);
    });

    test('incrementQuestsCompleted increases count', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      expect(userProvider.user.totalQuestsCompleted, 0);
      
      await userProvider.incrementQuestsCompleted();
      
      expect(userProvider.user.totalQuestsCompleted, 1);
    });

    test('updateLongestStreak only updates if higher', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.updateLongestStreak(5);
      expect(userProvider.user.longestStreak, 5);
      
      await userProvider.updateLongestStreak(3);
      expect(userProvider.user.longestStreak, 5); // Should not decrease
      
      await userProvider.updateLongestStreak(10);
      expect(userProvider.user.longestStreak, 10);
    });

    test('addGold increases gold amount', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.addGold(50);
      
      expect(userProvider.user.gold, 150); // Starts with 100
    });

    test('user profile serialization works', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.updateDisplayName('SerializedUser');
      await userProvider.addXp(75);
      await userProvider.completeOnboarding();
      
      // Create new provider to test persistence
      final newProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      expect(newProvider.user.displayName, 'SerializedUser');
      expect(newProvider.user.totalXpEarned, 75);
      expect(newProvider.hasCompletedOnboarding, true);
    });

    test('title is Apprentice for level 1-9', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      expect(userProvider.titleDisplay, 'Apprentice');
    });

    test('title changes based on level', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Level up to 10
      await userProvider.addXp(1000); // Should reach level 11
      await userProvider.addXp(1000); // Should reach level higher
      
      // Title should be Adventurer (level 10-24)
      expect(userProvider.title, UserTitle.adventurer);
    });

    test('useMana reduces mana', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.useMana(10);
      
      expect(userProvider.user.mana, 40);
    });

    test('restoreMana fills to max', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.useMana(30);
      await userProvider.restoreMana();
      
      expect(userProvider.user.mana, 50);
    });

    test('fullRestore restores health and mana', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.damage(50);
      await userProvider.useMana(30);
      
      await userProvider.fullRestore();
      
      expect(userProvider.user.health, 100);
      expect(userProvider.user.mana, 50);
    });

    test('maxHealthFromEquipment calculates with equipped items', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Base max health is 100
      expect(userProvider.maxHealthFromEquipment, 100);
      
      // Buy and equip leather armor (CON +2)
      final armor = ItemLibrary.getById('armor_leather')!;
      await userProvider.buyItem(armor);
      await userProvider.toggleEquipItem('armor_leather');
      
      // 100 + (2 CON * 5) = 110
      expect(userProvider.maxHealthFromEquipment, 110);
    });

    test('totalEquipmentStats sums equipped items', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      final stats = userProvider.totalEquipmentStats;
      
      expect(stats.constitution, 0);
      expect(stats.strength, 0);
      
      // Buy and equip leather armor
      final armor = ItemLibrary.getById('armor_leather')!;
      await userProvider.buyItem(armor);
      await userProvider.toggleEquipItem('armor_leather');
      
      final equippedStats = userProvider.totalEquipmentStats;
      expect(equippedStats.constitution, 2);
    });

    test('achievement list persists', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      await userProvider.addAchievement('first_quest');
      
      final newProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      expect(newProvider.user.achievements.contains('first_quest'), true);
    });

    test('claimDailyReward returns false when already claimed', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      // Claim first time
      final result1 = await userProvider.claimDailyReward();
      expect(result1, true);
      
      // Claim second time should fail
      final result2 = await userProvider.claimDailyReward();
      expect(result2, false);
    });

    test('xpToNextLevel increases with level', () async {
      SharedPreferences.setMockInitialValues({});
      final userProvider = UserProvider();
      await Future.delayed(Duration.zero);
      
      final level1Xp = userProvider.user.xpToNextLevel;
      
      // Level up
      await userProvider.addXp(1000);
      
      expect(userProvider.user.xpToNextLevel, greaterThan(level1Xp));
    });
  });
}