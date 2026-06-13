import '../../models/models.dart';
import '../../models/pets.dart';

/// Pure logic for computing the XP bonus granted by the user's active pet.
///
/// "Active" means: the first hatched pet whose hunger is above the
/// `hungerThreshold`. The bonus tiers are:
/// - Happy  (80+) → +10%
/// - Content (50+) → +5%
/// - Neutral (20+) → +2%
/// - Sad    (else) →  0%
class PetBonusService {
  static const int happinessHappy = 80;
  static const int happinessContent = 50;
  static const int happinessNeutral = 20;
  static const int hungerThreshold = 20;

  const PetBonusService();

  /// The pet that currently grants an XP bonus, or null.
  Pet? activePetOf(UserProfile user) {
    final hatched =
        user.pets.pets.where((p) => p.isHatched && p.hunger > hungerThreshold);
    return hatched.isNotEmpty ? hatched.first : null;
  }

  /// Multiplier in the range [1.0, 1.10] based on the active pet's happiness.
  double multiplier(UserProfile user) {
    final pet = activePetOf(user);
    if (pet == null) return 1.0;
    if (pet.happiness >= happinessHappy) return 1.10;
    if (pet.happiness >= happinessContent) return 1.05;
    if (pet.happiness >= happinessNeutral) return 1.02;
    return 1.0;
  }

  /// The bonus XP amount to add to `baseXp` (rounded). Returns 0 if no
  /// active pet or the pet is sad.
  int bonusFor({required UserProfile user, required int baseXp}) {
    if (baseXp <= 0) return 0;
    final m = multiplier(user);
    return (baseXp * m).round() - baseXp;
  }
}
