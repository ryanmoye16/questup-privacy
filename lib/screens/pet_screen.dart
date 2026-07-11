import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/colors.dart';
import '../widgets/pet/pet_card.dart';
import '../widgets/pet/no_pet_card.dart';
import '../widgets/pet/incubating_card.dart';
import '../widgets/pet/egg_shop_card.dart';
import '../widgets/pet/pet_bonuses_card.dart';

class PetScreen extends StatelessWidget {
  const PetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.parchmentDark : AppColors.parchmentLight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.parchmentDark : AppColors.parchmentLight,
        elevation: 0,
        title: Row(
          children: [
            const Text('🐾', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              'Pet Stable',
              style: TextStyle(
                color: isDark ? AppColors.textWarmLight : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          final pets = userProvider.user.pets;
          final pet = pets.getHatchedPet();
          final incubating = pets.incubatingPet;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pet != null)
                  PetCard(
                    pet: pet,
                    isDark: isDark,
                    onFeed: pet.hunger < 100
                        ? () => userProvider.feedPet(pet.id)
                        : null,
                    onPlay: pet.happiness < 100
                        ? () => userProvider.playWithPet(pet.id)
                        : null,
                  )
                else
                  NoPetCard(isDark: isDark),
                const SizedBox(height: 20),
                if (incubating != null)
                  IncubatingCard(
                    incubating: incubating,
                    isDark: isDark,
                    userProvider: userProvider,
                  )
                else
                  EggShopCard(isDark: isDark, userProvider: userProvider),
                const SizedBox(height: 20),
                PetBonusesCard(pet: pet, isDark: isDark),
              ],
            ),
          );
        },
      ),
    );
  }
}
