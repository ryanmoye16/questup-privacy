import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:questup/services/premium_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // ─────────────────────────────────────────────────────────────────────────
  // PremiumService is a true singleton (final _instance).  Tests are
  // ordered so "not premium" assertions run BEFORE any test calls init()
  // or activatePremium(), since those permanently flip the singleton state.
  // ─────────────────────────────────────────────────────────────────────────

  group('PremiumService (singleton)', () {
    test('factory returns singleton instance', () {
      expect(identical(PremiumService(), PremiumService()), isTrue);
    });

    test('isPremium defaults to false before init', () {
      expect(PremiumService().isPremium, isFalse);
      expect(PremiumService().tier, 0);
    });

    test('defaults for purchase type', () {
      expect(PremiumService().isLifetimePurchase, isFalse);
      expect(PremiumService().isSubscription, isFalse);
      expect(PremiumService().premiumSince, isNull);
    });
  });

  group('PremiumService (hasFeature / isFeatureLocked when NOT premium)', () {
    // Runs before any init/activate call — singleton is at tier 0.

    test('hasFeature allows non-premium features freely', () {
      expect(PremiumService().hasFeature('advanced_stats'), isTrue);
      expect(PremiumService().hasFeature('unlimited_export'), isTrue);
      expect(PremiumService().hasFeature('random_feature'), isTrue);
    });

    test('hasFeature blocks premium features when not premium', () {
      expect(PremiumService().hasFeature('ai_insights'), isFalse);
      expect(PremiumService().hasFeature('unlimited_buddies'), isFalse);
      expect(PremiumService().hasFeature('unlimited_habits'), isFalse);
    });

    test('isFeatureLocked returns true for premium features', () {
      expect(PremiumService().isFeatureLocked('ai_insights'), isTrue);
      expect(PremiumService().isFeatureLocked('unlimited_buddies'), isTrue);
      expect(PremiumService().isFeatureLocked('unlimited_habits'), isTrue);
    });

    test('isFeatureLocked returns false for non-premium features', () {
      expect(PremiumService().isFeatureLocked('advanced_stats'), isFalse);
    });
  });

  group('PremiumService (constants and definitions)', () {
    test('premiumFeatures contains exactly 3 entries', () {
      expect(PremiumService.premiumFeatures, hasLength(3));
    });

    test('premiumFeatures lists expected gated features', () {
      expect(
          PremiumService.premiumFeatures,
          containsAll(['ai_insights', 'unlimited_buddies', 'unlimited_habits']));
    });

    test('getAllFeatures returns 3 PremiumFeatureInfo entries', () {
      expect(PremiumService().getAllFeatures(), hasLength(3));
    });

    test('getAllFeatures entries have required fields', () {
      for (final f in PremiumService().getAllFeatures()) {
        expect(f.key, isNotEmpty);
        expect(f.name, isNotEmpty);
        expect(f.description, isNotEmpty);
        expect(f.icon, isNotNull);
        expect(f.freeAccess, isFalse);
      }
    });

    test('getAllFeatures keys match premiumFeatures list', () {
      final keys =
          PremiumService().getAllFeatures().map((f) => f.key).toSet();
      expect(keys, unorderedEquals(PremiumService.premiumFeatures));
    });
  });

  group('PremiumService (init from SharedPreferences cache)', () {
    test('init loads premium_tier=1 and enriches non-premium → premium',
        () async {
      SharedPreferences.setMockInitialValues({
        'premium_tier': 1,
        'purchase_type': 'lifetime',
        'premium_since': '2025-01-15T00:00:00.000',
      });
      final svc = PremiumService();
      await svc.init();

      expect(svc.isPremium, isTrue);
      expect(svc.tier, 1);
      expect(svc.isLifetimePurchase, isTrue);
      expect(svc.isSubscription, isFalse);
      expect(svc.premiumSince, isNotNull);
      expect(svc.premiumSince!.year, 2025);
      expect(svc.premiumSince!.month, 1);
      expect(svc.premiumSince!.day, 15);
    });

    test('init is idempotent — _initialized guard prevents re-load', () async {
      // Calling init() again should be a no-op (already initialized).
      SharedPreferences.setMockInitialValues({});
      final svc = PremiumService();
      await svc.init();

      // State from the previous init test persists.
      expect(svc.isPremium, isTrue);
    });
  });

  group('PremiumService (activatePremium)', () {
    test('activatePremium sets isPremium to true', () async {
      final svc = PremiumService();
      await svc.activatePremium(isLifetime: false);
      expect(svc.isPremium, isTrue);
      expect(svc.tier, 1);
    });

    test('activateLifetime sets purchase type to lifetime', () async {
      final svc = PremiumService();
      await svc.activateLifetime();
      expect(svc.isLifetimePurchase, isTrue);
      expect(svc.isSubscription, isFalse);
    });

    test('activateSubscription sets purchase type to subscription', () async {
      final svc = PremiumService();
      await svc.activateSubscription();
      expect(svc.isSubscription, isTrue);
      expect(svc.isLifetimePurchase, isFalse);
    });

    test('activatePremium with since parameter sets premiumSince', () async {
      final since = DateTime(2025, 6, 1);
      final svc = PremiumService();
      await svc.activatePremium(isLifetime: true, since: since);
      expect(svc.premiumSince, since);
    });

    test('activatePremium persists to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final svc = PremiumService();
      await svc.activatePremium(isLifetime: false, since: DateTime(2025, 3, 1));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('premium_tier'), 1);
      expect(prefs.getString('purchase_type'), 'subscription');
    });
  });

  group('PremiumService (hasFeature when premium)', () {
    test('hasFeature returns true for all premium features', () {
      expect(PremiumService().hasFeature('ai_insights'), isTrue);
      expect(PremiumService().hasFeature('unlimited_buddies'), isTrue);
      expect(PremiumService().hasFeature('unlimited_habits'), isTrue);
    });

    test('isFeatureLocked returns false for all features when premium', () {
      expect(PremiumService().isFeatureLocked('ai_insights'), isFalse);
      expect(PremiumService().isFeatureLocked('unlimited_buddies'), isFalse);
      expect(PremiumService().isFeatureLocked('unlimited_habits'), isFalse);
      expect(PremiumService().isFeatureLocked('advanced_stats'), isFalse);
    });
  });

  group('PremiumService (dispose)', () {
    test('dispose does not throw', () {
      expect(() => PremiumService().dispose(), returnsNormally);
    });
  });
}
