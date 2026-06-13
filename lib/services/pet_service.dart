import '../models/models.dart';
import '../models/pets.dart';

/// Pure-logic service for pet management (buy egg, feed, play, hatch, XP bonus).
class PetService {
  const PetService();

  /// Returns an updated profile with the egg purchased and a new pet
  /// incubating from the egg, or null if the user can't afford it.
  UserProfile? buyEgg(UserProfile user, PetEgg egg) {
    if (egg.buyPrice > user.gold) return null;

    final newPet = PetLibrary.createPetFromEgg(egg);
    final updatedPets = UserPets(
      pets: [...user.pets.pets, newPet],
      ownedEggIds: [...user.pets.ownedEggIds, egg.id],
    );
    return user.copyWith(
      gold: user.gold - egg.buyPrice,
      pets: updatedPets,
    );
  }

  /// Returns an updated profile with the pet fed, or null if the pet
  /// doesn't exist, isn't hungry, or the user can't afford the food.
  UserProfile? feed(UserProfile user, String petId) {
    final idx = user.pets.pets.indexWhere((p) => p.id == petId);
    if (idx == -1) return null;
    final pet = user.pets.pets[idx];
    if (pet.hunger >= 80) return null; // not hungry
    final cost = pet.rarity.feedingCost;
    if (user.gold < cost) return null;

    final fed = pet.copyWith(
      hunger: (pet.hunger + pet.rarity.happinessGain).clamp(0, 100),
      lastFed: DateTime.now(),
    );
    final newPets = List<Pet>.from(user.pets.pets);
    newPets[idx] = fed;
    return user.copyWith(
      gold: user.gold - cost,
      pets: user.pets.copyWith(pets: newPets),
    );
  }

  /// Returns an updated profile with the pet's happiness increased.
  UserProfile? play(UserProfile user, String petId) {
    final idx = user.pets.pets.indexWhere((p) => p.id == petId);
    if (idx == -1) return null;
    final pet = user.pets.pets[idx];
    final happy = pet.copyWith(
      happiness: (pet.happiness + pet.rarity.happinessGain).clamp(0, 100),
    );
    final newPets = List<Pet>.from(user.pets.pets);
    newPets[idx] = happy;
    return user.copyWith(pets: user.pets.copyWith(pets: newPets));
  }

  /// Returns an updated profile with the pet hatched (if hatch time has
  /// passed), or null if it can't hatch yet.
  UserProfile? hatch(UserProfile user, String petId) {
    final idx = user.pets.pets.indexWhere((p) => p.id == petId);
    if (idx == -1) return null;
    final pet = user.pets.pets[idx];
    if (pet.isHatched) return null;
    if (pet.hatchTime == null) return null;
    if (DateTime.now().isBefore(pet.hatchTime!)) return null;

    final newPets = List<Pet>.from(user.pets.pets);
    newPets[idx] = pet.copyWith(isHatched: true);
    return user.copyWith(pets: user.pets.copyWith(pets: newPets));
  }

  /// Returns the XP bonus from the user's active pet (if any).
  int xpBonus(UserProfile user, int baseXp) {
    final pet = user.pets.getHatchedPet();
    if (pet == null) return 0;
    if (pet.happiness < 30) return 0; // unhappy pet = no bonus
    return (baseXp * 0.2).round();
  }
}
