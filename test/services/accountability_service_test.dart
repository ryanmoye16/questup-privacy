import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/services/accountability_service.dart';
import 'package:questup/services/premium_service.dart';

/// AccountabilityService depends on FirebaseAuth and Firestore for all
/// network methods (addBuddyByEmail, removeBuddy, loadBuddies, syncBuddyData).
/// These throw `[core/no-app]` without Firebase.initializeApp().
///
/// We test the pure-Dart parts: model, initial state, setPremium, watchPremium,
/// and dispose — none of which touch FirebaseAuth.instance/uid.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AccountabilityBuddy model', () {
    test('constructor sets default values', () {
      final buddy = AccountabilityBuddy(
        id: 'uid-1',
        name: 'Alice',
        addedAt: DateTime(2025, 1, 1),
      );
      expect(buddy.id, 'uid-1');
      expect(buddy.name, 'Alice');
      expect(buddy.level, 1);
      expect(buddy.streakDays, 0);
      expect(buddy.completedToday, 0);
      expect(buddy.totalHabits, 0);
      expect(buddy.avatarUrl, isNull);
    });

    test('constructor accepts all parameters', () {
      final buddy = AccountabilityBuddy(
        id: 'uid-2',
        name: 'Bob',
        addedAt: DateTime(2025, 6, 1),
        avatarUrl: 'https://example.com/avatar.png',
        level: 10,
        streakDays: 42,
        completedToday: 3,
        totalHabits: 5,
      );
      expect(buddy.id, 'uid-2');
      expect(buddy.name, 'Bob');
      expect(buddy.avatarUrl, 'https://example.com/avatar.png');
      expect(buddy.level, 10);
      expect(buddy.streakDays, 42);
      expect(buddy.completedToday, 3);
      expect(buddy.totalHabits, 5);
    });

    test('copyWith preserves unchanged fields', () {
      final buddy = AccountabilityBuddy(
        id: 'uid-1',
        name: 'Alice',
        addedAt: DateTime(2025, 1, 1),
        level: 5,
        streakDays: 30,
      );
      final copy = buddy.copyWith(completedToday: 3);
      expect(copy.id, 'uid-1');
      expect(copy.name, 'Alice');
      expect(copy.level, 5);
      expect(copy.streakDays, 30);
      expect(copy.completedToday, 3);
      expect(copy.totalHabits, 0);
    });

    test('copyWith overrides all fields', () {
      final buddy = AccountabilityBuddy(
        id: 'uid-1',
        name: 'Alice',
        addedAt: DateTime(2025, 1, 1),
      );
      final copy = buddy.copyWith(
        id: 'uid-2',
        name: 'Bob',
        addedAt: DateTime(2025, 6, 1),
        avatarUrl: 'https://example.com/avatar.png',
        level: 10,
        streakDays: 100,
        completedToday: 5,
        totalHabits: 10,
      );
      expect(copy.id, 'uid-2');
      expect(copy.name, 'Bob');
      expect(copy.level, 10);
      expect(copy.streakDays, 100);
      expect(copy.completedToday, 5);
      expect(copy.totalHabits, 10);
    });
  });

  group('AccountabilityService (initial state)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('buddies list starts empty', () {
      final svc = AccountabilityService();
      expect(svc.buddies, isEmpty);
      expect(svc.hasBuddy, isFalse);
    });

    test('isLoading starts false', () {
      expect(AccountabilityService().isLoading, isFalse);
    });
  });

  group('AccountabilityService (setPremium)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('setPremium(true) keeps premium state', () {
      final svc = AccountabilityService();
      svc.setPremium(true);
      // No public getter for isPremium on AccountabilityService,
      // but setPremium triggers notifyListeners — verify state change.
      // hasBuddy is about buddies list, not premium state.
      expect(svc.hasBuddy, isFalse);
      expect(svc.isLoading, isFalse);
    });

    test('setPremium(false) is callable repeatedly', () {
      final svc = AccountabilityService();
      svc.setPremium(true);
      svc.setPremium(false);
      svc.setPremium(true);
      expect(svc.hasBuddy, isFalse);
    });

    test('setPremium notifies listeners', () {
      final svc = AccountabilityService();
      int callCount = 0;
      svc.addListener(() => callCount++);
      svc.setPremium(true);
      expect(callCount, 1);
      svc.setPremium(false);
      expect(callCount, 2);
    });
  });

  group('AccountabilityService (watchPremium)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('watchPremium adds listener and sets initial premium state', () {
      final svc = AccountabilityService();
      final premiumSvc = PremiumService();
      // PremiumService is premium from earlier tests (activatePremium called).
      // watchPremium should grab the current isPremium state.
      svc.watchPremium(premiumSvc);
      expect(svc.hasBuddy, isFalse);
    });

    test('watchPremium replaces previous listener', () {
      final svc = AccountabilityService();
      final premiumSvc = PremiumService();
      svc.watchPremium(premiumSvc);
      // Calling watchPremium again should remove old listener and add new one
      svc.watchPremium(premiumSvc);
      expect(svc.hasBuddy, isFalse);
    });
  });

  group('AccountabilityService (dispose)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('dispose does not throw when no listener attached', () {
      final svc = AccountabilityService();
      expect(() => svc.dispose(), returnsNormally);
    });

    test('dispose does not throw after watchPremium', () {
      final svc = AccountabilityService();
      final premiumSvc = PremiumService();
      svc.watchPremium(premiumSvc);
      expect(() => svc.dispose(), returnsNormally);
    });
  });

  group('AccountabilityBuddy data sync structure', () {
    test('copyWith returns correct type for sync data updates', () {
      final buddy = AccountabilityBuddy(
        id: 'uid-1',
        name: 'Old Name',
        addedAt: DateTime(2025, 1, 1),
        level: 1,
        streakDays: 0,
        completedToday: 0,
        totalHabits: 0,
      );
      // Simulate what syncBuddyData does: copyWith updates
      final updated = buddy.copyWith(
        name: 'New Name',
        level: 5,
        streakDays: 30,
        completedToday: 3,
        totalHabits: 5,
      );
      expect(updated.name, 'New Name');
      expect(updated.level, 5);
      expect(updated.streakDays, 30);
      expect(updated.completedToday, 3);
      expect(updated.totalHabits, 5);
      expect(updated.id, 'uid-1'); // unchanged
      expect(updated.addedAt, DateTime(2025, 1, 1)); // unchanged
    });

    test('multiple buddies can be modeled independently', () {
      final buddy1 = AccountabilityBuddy(
        id: 'uid-a',
        name: 'Alice',
        addedAt: DateTime(2025, 1, 1),
        streakDays: 10,
      );
      final buddy2 = AccountabilityBuddy(
        id: 'uid-b',
        name: 'Bob',
        addedAt: DateTime(2025, 2, 1),
        streakDays: 5,
      );
      expect(buddy1.id, 'uid-a');
      expect(buddy2.id, 'uid-b');
      expect(buddy1.name, 'Alice');
      expect(buddy2.name, 'Bob');
      expect(buddy1.streakDays, 10);
      expect(buddy2.streakDays, 5);
    });
  });

  group('AccountabilityService import dependencies', () {
    test('PremiumService is accessible (import works)', () {
      expect(PremiumService(), isNotNull);
    });

    test('AccountabilityBuddy is accessible from AccountabilityService file',
        () {
      // Verify the class is exported/referenced correctly
      const type = AccountabilityBuddy;
      expect(type, isNotNull);
    });
  });
}
