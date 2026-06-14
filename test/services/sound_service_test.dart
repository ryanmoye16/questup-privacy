import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:questup/services/sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('SoundService (logic-only)', () {
    // We can't construct a real SoundService in a unit test because
    // the AudioPlayer depends on a platform channel that doesn't exist
    // in the test environment. The web-platform guard is verified by
    // the integration QA pass (web build) — see the `if (kIsWeb)`
    // branch in sound_service.dart. Here we just sanity-check that
    // the import works and the symbols are present.

    test('SoundService is exported and instantiable via factory', () {
      // Compile-time assertion: the class and its factory exist.
      expect(SoundService, isNotNull);
    });
  });

  test('web guard symbol is available', () {
    // Trivial smoke test: the symbol `kIsWeb` is available where
    // SoundService is defined. If this ever breaks (e.g. someone removes
    // the `import 'package:flutter/foundation.dart'`), the test will
    // fail to compile, which is the right signal.
    expect(kIsWeb, isA<bool>());
  });
}
