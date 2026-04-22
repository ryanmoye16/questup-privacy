import 'package:flutter/material.dart';

enum AvatarState { beginner, adventurer, warrior, champion, legend }

class Avatar {
  final String name;
  final AvatarState state;
  final int level;
  final List<String> accessories;

  const Avatar({
    required this.name,
    required this.state,
    required this.level,
    this.accessories = const [],
  });

  String get emoji {
    switch (state) {
      case AvatarState.beginner:
        return '🧙';
      case AvatarState.adventurer:
        return '🧝';
      case AvatarState.warrior:
        return '⚔️';
      case AvatarState.champion:
        return '🦸';
      case AvatarState.legend:
        return '👑';
    }
  }

  String get title {
    switch (state) {
      case AvatarState.beginner:
        return 'Novice';
      case AvatarState.adventurer:
        return 'Adventurer';
      case AvatarState.warrior:
        return 'Warrior';
      case AvatarState.champion:
        return 'Champion';
      case AvatarState.legend:
        return 'Legend';
    }
  }

  Color get primaryColor {
    switch (state) {
      case AvatarState.beginner:
        return const Color(0xFF8B5CF6); // Purple
      case AvatarState.adventurer:
        return const Color(0xFF06B6D4); // Cyan
      case AvatarState.warrior:
        return const Color(0xFF10B981); // Green
      case AvatarState.champion:
        return const Color(0xFFF59E0B); // Gold
      case AvatarState.legend:
        return const Color(0xFFEF4444); // Red
    }
  }

  static AvatarState stateForLevel(int level) {
    if (level >= 50) return AvatarState.legend;
    if (level >= 30) return AvatarState.champion;
    if (level >= 15) return AvatarState.warrior;
    if (level >= 5) return AvatarState.adventurer;
    return AvatarState.beginner;
  }

  static Avatar fromLevel(int level, {String name = 'Hero'}) {
    final state = stateForLevel(level);
    return Avatar(
      name: name,
      state: state,
      level: level,
    );
  }
}

class AvatarDisplay extends StatelessWidget {
  final Avatar avatar;
  final double size;

  const AvatarDisplay({
    super.key,
    required this.avatar,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                avatar.primaryColor,
                avatar.primaryColor.withValues(alpha: 0.6),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: avatar.primaryColor.withValues(alpha: 0.4),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              avatar.emoji,
              style: TextStyle(fontSize: size * 0.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: avatar.primaryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: avatar.primaryColor.withValues(alpha: 0.5)),
          ),
          child: Text(
            avatar.title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: avatar.primaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

class AvatarEvolutionPreview extends StatelessWidget {
  final int currentLevel;

  const AvatarEvolutionPreview({super.key, required this.currentLevel});

  @override
  Widget build(BuildContext context) {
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
          children: AvatarState.values.map((state) {
            final level = _levelForState(state);
            final isUnlocked = currentLevel >= level;
            final avatar = Avatar.fromLevel(level);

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
                    child: Text(
                      isUnlocked ? avatar.emoji : '🔒',
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lv $level',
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

  int _levelForState(AvatarState state) {
    switch (state) {
      case AvatarState.beginner:
        return 1;
      case AvatarState.adventurer:
        return 5;
      case AvatarState.warrior:
        return 15;
      case AvatarState.champion:
        return 30;
      case AvatarState.legend:
        return 50;
    }
  }
}
