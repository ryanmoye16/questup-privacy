import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/models/pets.dart';
import 'package:questup/services/pet_service.dart';

void main() {
  const service = PetService();

  Pet _makePet({
    String id = 'pet_1',
    int happiness = 50,
    int hunger = 100,
    bool isHatched = true,
    PetRarity rarity = PetRarity.common,
    DateTime? hatchTime,
  }) {
    return Pet(
      id: id,
      name: 'Test Pet',
      icon: '🐾',
      type: PetType.fire,
      rarity: rarity,
      happiness: happiness,
      hunger: hunger,
      isHatched: isHatched,
      hatchTime: hatchTime,
    );
  }

  PetEgg _makeEgg({
    String id = 'egg_fire_common',
    int buyPrice = 25,
    PetRarity rarity = PetRarity.common,
  }) {
    return PetEgg(
      id: id,
      name: 'Fire Egg',
      icon: '🥚🔥',
      type: PetType.fire,
      rarity: rarity,
      buyPrice: buyPrice,
    );
  }

  group('PetService.buyEgg', () {
    test('returns updated profile with egg purchased', () {
      final user = UserProfile(gold: 100);
      final result = service.buyEgg(user, _makeEgg(buyPrice: 25));
      expect(result, isNotNull);
      expect(result!.gold, 75);
      expect(result.pets.ownedEggIds, contains('egg_fire_common'));
      expect(result.pets.pets.length, 1);
    });

    test('returns null when user cannot afford', () {
      final user = UserProfile(gold: 10);
      final result = service.buyEgg(user, _makeEgg(buyPrice: 25));
      expect(result, isNull);
    });
  });

  group('PetService.feed', () {
    test('returns updated profile with pet fed', () {
      final pet = _makePet(hunger: 30, rarity: PetRarity.common);
      final user = UserProfile(
        gold: 100,
        pets: UserPets(pets: [pet]),
      );
      final result = service.feed(user, pet.id);
      expect(result, isNotNull);
      // Common rarity happinessGain = 20, so hunger goes 30 → 50
      expect(result!.pets.pets.first.hunger, 50);
      expect(result.gold, 95);
    });

    test('returns null when pet not found', () {
      final user = UserProfile();
      expect(service.feed(user, 'nonexistent'), isNull);
    });

    test('returns null when pet is not hungry (hunger >= 80)', () {
      final pet = _makePet(hunger: 90);
      final user = UserProfile(
        gold: 100,
        pets: UserPets(pets: [pet]),
      );
      expect(service.feed(user, pet.id), isNull);
    });

    test('returns null when user cannot afford feeding cost', () {
      // Common rarity feedingCost = 5
      final pet = _makePet(hunger: 30, rarity: PetRarity.common);
      final user = UserProfile(
        gold: 3,
        pets: UserPets(pets: [pet]),
      );
      expect(service.feed(user, pet.id), isNull);
    });

    test('clamps hunger at 100 when overfed', () {
      // Start at 40, mythic happinessGain = 75 → 40+75=115 → clamped to 100
      final pet = _makePet(hunger: 40, rarity: PetRarity.mythic);
      final user = UserProfile(
        gold: 500,
        pets: UserPets(pets: [pet]),
      );
      final result = service.feed(user, pet.id);
      expect(result, isNotNull);
      expect(result!.pets.pets.first.hunger, 100);
    });
  });

  group('PetService.play', () {
    test('returns updated profile with happiness increased', () {
      final pet = _makePet(happiness: 30, rarity: PetRarity.common);
      final user = UserProfile(
        pets: UserPets(pets: [pet]),
      );
      final result = service.play(user, pet.id);
      expect(result, isNotNull);
      // Common rarity happinessGain = 20, so 30 → 50
      expect(result!.pets.pets.first.happiness, 50);
    });

    test('returns null when pet not found', () {
      final user = UserProfile();
      expect(service.play(user, 'nonexistent'), isNull);
    });

    test('clamps happiness at 100', () {
      final pet = _makePet(happiness: 90, rarity: PetRarity.mythic);
      final user = UserProfile(
        pets: UserPets(pets: [pet]),
      );
      final result = service.play(user, pet.id);
      // Mythic happinessGain = 75, 90 + 75 = 165, clamped to 100
      expect(result!.pets.pets.first.happiness, 100);
    });
  });

  group('PetService.hatch', () {
    test('returns updated profile with pet hatched', () {
      final pet = _makePet(
        isHatched: false,
        hatchTime: DateTime.now().subtract(const Duration(seconds: 1)),
      );
      final user = UserProfile(
        pets: UserPets(pets: [pet]),
      );
      final result = service.hatch(user, pet.id);
      expect(result, isNotNull);
      expect(result!.pets.pets.first.isHatched, true);
    });

    test('returns null when pet not found', () {
      final user = UserProfile();
      expect(service.hatch(user, 'nonexistent'), isNull);
    });

    test('returns null when pet already hatched', () {
      final pet = _makePet(isHatched: true);
      final user = UserProfile(
        pets: UserPets(pets: [pet]),
      );
      expect(service.hatch(user, pet.id), isNull);
    });

    test('returns null when hatchTime is null', () {
      final pet = _makePet(isHatched: false, hatchTime: null);
      final user = UserProfile(
        pets: UserPets(pets: [pet]),
      );
      expect(service.hatch(user, pet.id), isNull);
    });

    test('returns null when hatch time has not arrived yet', () {
      final pet = _makePet(
        isHatched: false,
        hatchTime: DateTime.now().add(const Duration(hours: 1)),
      );
      final user = UserProfile(
        pets: UserPets(pets: [pet]),
      );
      expect(service.hatch(user, pet.id), isNull);
    });
  });

  group('PetService.xpBonus', () {
    test('returns 0 when no hatched pet', () {
      final user = UserProfile();
      expect(service.xpBonus(user, 100), 0);
    });

    test('returns 0 when pet happiness < 30', () {
      final pet = _makePet(happiness: 20, isHatched: true);
      final user = UserProfile(
        pets: UserPets(pets: [pet]),
      );
      expect(service.xpBonus(user, 100), 0);
    });

    test('returns 20% of base XP when happiness >= 30', () {
      final pet = _makePet(happiness: 50, isHatched: true);
      final user = UserProfile(
        pets: UserPets(pets: [pet]),
      );
      expect(service.xpBonus(user, 100), 20);
    });

    test('returns 0 for base Xp 0', () {
      final pet = _makePet(happiness: 80, isHatched: true);
      final user = UserProfile(
        pets: UserPets(pets: [pet]),
      );
      expect(service.xpBonus(user, 0), 0);
    });
  });
}
