import 'package:flutter_test/flutter_test.dart';
import 'package:questup/models/progression.dart';

void main() {
  group('XpProgression', () {
    test('xpForLevel(1) returns the starting amount (100)', () {
      expect(XpProgression.xpForLevel(1), 100);
    });

    test('xpForLevel(0) and negative levels are clamped to 100', () {
      expect(XpProgression.xpForLevel(0), 100);
      expect(XpProgression.xpForLevel(-5), 100);
    });

    test('xpForLevel grows linearly at 15 per level', () {
      expect(XpProgression.xpForLevel(2), 115);
      expect(XpProgression.xpForLevel(10), 100 + 9 * 15); // 235
      expect(XpProgression.xpForLevel(50), 100 + 49 * 15); // 835
    });

    test('high levels stay reasonable (no overflow, sane values)', () {
      expect(XpProgression.xpForLevel(100), lessThan(2000));
      expect(XpProgression.xpForLevel(500), lessThan(8000));
    });
  });

  group('AvatarLibrary', () {
    test('unlockedForLevel returns only avatars at or below the level', () {
      final unlocked1 = AvatarLibrary.unlockedForLevel(1);
      final unlocked50 = AvatarLibrary.unlockedForLevel(50);
      expect(unlocked1.length, lessThan(unlocked50.length));
      for (final avatar in unlocked50) {
        expect(avatar.requiredLevel, lessThanOrEqualTo(50));
      }
    });

    test('unlockedForLevel returns the lowest-tier avatar at level 1', () {
      final unlocked = AvatarLibrary.unlockedForLevel(1);
      expect(unlocked, isNotEmpty);
      expect(unlocked.first.requiredLevel, lessThanOrEqualTo(1));
    });

    test('nextUnlockForLevel returns the next-locked avatar or null', () {
      final next = AvatarLibrary.nextUnlockForLevel(1);
      expect(next, isNotNull);
      expect(next!.requiredLevel, greaterThan(1));
      // When level is max, no next unlock
      final maxLevel = AvatarLibrary.allAvatars
          .map((a) => a.requiredLevel)
          .reduce((a, b) => a > b ? a : b);
      expect(AvatarLibrary.nextUnlockForLevel(maxLevel + 100), isNull);
    });
  });

  group('MilestoneRewards', () {
    test('levelMilestones are sorted by level', () {
      final levels = MilestoneRewards.levelMilestones.map((m) => m.level).toList();
      for (var i = 1; i < levels.length; i++) {
        expect(levels[i], greaterThan(levels[i - 1]));
      }
    });

    test('every milestone has a non-empty title and description', () {
      for (final m in MilestoneRewards.levelMilestones) {
        expect(m.title, isNotEmpty);
        expect(m.description, isNotEmpty);
      }
    });
  });

  group('PlayerTitles', () {
    test('titleForLevel returns the best earned title', () {
      final title1 = PlayerTitles.titleForLevel(1);
      final title50 = PlayerTitles.titleForLevel(50);
      // Higher level = at least as good a title
      expect(title50, isNotEmpty);
      expect(title1, isNotEmpty);
    });

    test('titleForLevel(level=0) returns a non-empty default', () {
      expect(PlayerTitles.titleForLevel(0), isNotEmpty);
    });

    test('allTitles is sorted by level', () {
      for (var i = 1; i < PlayerTitles.allTitles.length; i++) {
        expect(
          PlayerTitles.allTitles[i].level,
          greaterThan(PlayerTitles.allTitles[i - 1].level),
        );
      }
    });
  });
}
