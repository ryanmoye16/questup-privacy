import 'package:flutter_test/flutter_test.dart';
import 'package:questup/utils/input_validation.dart';

void main() {
  group('InputValidation.sanitizeDisplayName', () {
    test('trims leading and trailing whitespace', () {
      expect(InputValidation.sanitizeDisplayName('  Hero  '), 'Hero');
    });

    test('strips control characters', () {
      expect(
        InputValidation.sanitizeDisplayName('He\u0000llo\u0007'),
        'Hello',
      );
    });

    test('clamps to 30 characters', () {
      final long = 'A' * 100;
      expect(InputValidation.sanitizeDisplayName(long).length, 30);
    });

    test('preserves internal spaces and emoji', () {
      expect(
        InputValidation.sanitizeDisplayName('Sir Lancelot ⚔️'),
        'Sir Lancelot ⚔️',
      );
    });

    test('returns empty string for whitespace-only input', () {
      expect(InputValidation.sanitizeDisplayName('   \n  '), '');
    });
  });

  group('InputValidation.validateEmail', () {
    test('rejects empty input', () {
      expect(InputValidation.validateEmail(null), isNotNull);
      expect(InputValidation.validateEmail(''), isNotNull);
    });

    test('rejects malformed addresses', () {
      expect(InputValidation.validateEmail('x'), isNotNull);
      expect(InputValidation.validateEmail('user@'), isNotNull);
      expect(InputValidation.validateEmail('user@host'), isNotNull);
      expect(InputValidation.validateEmail('user@@host.com'), isNotNull);
    });

    test('accepts well-formed addresses', () {
      expect(InputValidation.validateEmail('user@example.com'), isNull);
      expect(
        InputValidation.validateEmail('first.last+tag@sub.example.co.uk'),
        isNull,
      );
    });

    test('rejects overly long emails (RFC 5321 limit)', () {
      final long = '${'a' * 250}@x.com';
      expect(InputValidation.validateEmail(long), isNotNull);
    });
  });

  group('InputValidation.validateDisplayName', () {
    test('rejects null/empty', () {
      expect(InputValidation.validateDisplayName(null), isNotNull);
      expect(InputValidation.validateDisplayName(''), isNotNull);
      expect(InputValidation.validateDisplayName('   '), isNotNull);
    });

    test('accepts non-empty trimmed name', () {
      expect(InputValidation.validateDisplayName('Hero'), isNull);
    });
  });
}
