import 'package:flutter/material.dart';
import 'progression.dart';

class AvatarEvolutionPreview extends StatelessWidget {
  final int currentLevel;

  const AvatarEvolutionPreview({super.key, required this.currentLevel});

  @override
  Widget build(BuildContext context) {
    final avatars = [
      AvatarLibrary.allAvatars.where((a) => a.requiredLevel == 1).firstOrNull,
      AvatarLibrary.allAvatars.where((a) => a.requiredLevel == 5).firstOrNull,
      AvatarLibrary.allAvatars.where((a) => a.requiredLevel == 15).firstOrNull,
      AvatarLibrary.allAvatars.where((a) => a.requiredLevel == 30).firstOrNull,
      AvatarLibrary.allAvatars.where((a) => a.requiredLevel == 50).firstOrNull,
    ].whereType<AvatarDefinition>().toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Avatar Evolution',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: avatars.map((avatar) {
            final isUnlocked = currentLevel >= avatar.requiredLevel;

            return Column(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isUnlocked
                        ? avatar.primaryColor.withValues(alpha: 0.2)
                        : Colors.grey.withValues(alpha: 0.2),
                    border: Border.all(
                      color: isUnlocked ? avatar.primaryColor : Colors.grey,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: isUnlocked
                        ? ClipOval(
                            child: Image.asset(
                              avatar.assetPath,
                              fit: BoxFit.cover,
                              width: 40,
                              height: 40,
                            ),
                          )
                        : const Icon(Icons.lock, color: Colors.grey, size: 20),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lv ${avatar.requiredLevel}',
                  style: TextStyle(
                    fontSize: 10,
                    color: isUnlocked ? avatar.primaryColor : Colors.grey,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
