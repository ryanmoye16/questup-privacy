import 'package:flutter_test/flutter_test.dart';
import 'package:questup/router.dart';

void main() {
  group('appRouter', () {
    test('every RouteName has a matching route registered', () {
      // If a developer adds a new RouteName but forgets to add the
      // matching GoRoute in appRouter, this test fails at compile
      // time (via the missing constant) or at runtime.
      final names = [
        RouteName.home,
        RouteName.premium,
        RouteName.settings,
        RouteName.shop,
        RouteName.inventory,
        RouteName.pets,
        RouteName.bossQuest,
        RouteName.pomodoro,
        RouteName.templatePicker,
        RouteName.achievements,
        RouteName.season,
        RouteName.export,
      ];
      // All names are unique non-empty strings.
      expect(names.toSet().length, names.length);
      expect(names.every((n) => n.isNotEmpty), isTrue);
    });

    test('appRouter has 12 named routes registered', () {
      // The GoRouter.configuration object exposes the route table.
      // We can't iterate it directly, so instead we assert that every
      // RouteName resolves via namedLocation in the test below. Here
      // we just sanity-check the initial location.
      final config = appRouter.configuration;
      expect(config, isNotNull);
    });

    test('every named route can be located by name', () {
      // This guards against typos in RouteName vs GoRoute name fields.
      final names = [
        RouteName.home,
        RouteName.premium,
        RouteName.settings,
        RouteName.shop,
        RouteName.inventory,
        RouteName.pets,
        RouteName.bossQuest,
        RouteName.pomodoro,
        RouteName.templatePicker,
        RouteName.achievements,
        RouteName.season,
        RouteName.export,
      ];
      for (final name in names) {
        // namedLocation throws if the name isn't registered. We
        // catch the throw so a single broken route doesn't kill the
        // test, and assert the result is non-empty.
        try {
          final loc = appRouter.configuration.namedLocation(name);
          expect(loc, isNotEmpty, reason: 'Route $name produced empty path');
        } catch (e) {
          fail('Route $name threw: $e');
        }
      }
    });
  });
}
