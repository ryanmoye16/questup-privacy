import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/models.dart';
import 'package:questup/models/pets.dart';
import 'package:questup/services/profile/pet_bonus_service.dart';

void main() {
  const svc = PetBonusService();

  Pet petWithHappiness(int happiness) => Pet(
        name: 'Sparky',
        icon: '🦊',
        type: PetType.fire,
        rarity: PetRarity.common,
        happiness: happiness,
        hunger: 80,
        isHatched: true,
      );

  test('returns 1.0 multiplier with no pet', () {
    final user = UserProfile();
    expect(svc.multiplier(user), 1.0);
    expect(svc.bonusFor(user: user, baseXp: 100), 0);
    expect(svc.activePetOf(user), isNull);
  });

  test('returns Happy tier for 80+ happiness', () {
    final user = UserProfile().copyWith(
      pets: UserPets(pets: [petWithHappiness(85)], ownedEggIds: const []),
    );
    expect(svc.multiplier(user), 1.10);
    // 100 base XP × 1.10 = 110, bonus = 10.
    expect(svc.bonusFor(user: user, baseXp: 100), 10);
  });

  test('returns Content tier for 50–79 happiness', () {
    final user = UserProfile().copyWith(
      pets: UserPets(pets: [petWithHappiness(60)], ownedEggIds: const []),
    );
    expect(svc.multiplier(user), 1.05);
  });

  test('returns Neutral tier for 20–49 happiness', () {
    final user = UserProfile().copyWith(
      pets: UserPets(pets: [petWithHappiness(30)], ownedEggIds: const []),
    );
    expect(svc.multiplier(user), 1.02);
  });

  test('returns 1.0 for sad (under 20) pet', () {
    final user = UserProfile().copyWith(
      pets: UserPets(pets: [petWithHappiness(10)], ownedEggIds: const []),
    );
    expect(svc.multiplier(user), 1.0);
    expect(svc.bonusFor(user: user, baseXp: 100), 0);
  });

  test('skips a hungry pet (hunger <= 20)', () {
    final hungry = Pet(
      name: 'Hungry',
      icon: '🦊',
      type: PetType.fire,
      rarity: PetRarity.common,
      happiness: 85,
      hunger: 10,
      isHatched: true,
    );
    final user = UserProfile().copyWith(
      pets: UserPets(pets: [hungry], ownedEggIds: const []),
    );
    expect(svc.activePetOf(user), isNull);
    expect(svc.multiplier(user), 1.0);
  });

  test('bonus is 0 for non-positive base XP', () {
    final user = UserProfile().copyWith(
      pets: UserPets(pets: [petWithHappiness(85)], ownedEggIds: const []),
    );
    expect(svc.bonusFor(user: user, baseXp: 0), 0);
  });
}
