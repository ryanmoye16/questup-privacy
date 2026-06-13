/// Length / character validation for user-supplied strings that get persisted
/// to Firestore and shown to other users (display name, buddy email).
class InputValidation {
  InputValidation._();

  static const int displayNameMaxLength = 30;
  static const int emailMaxLength = 254;
  static const int buddyEmailMaxLength = 254;
  static const int habitNameMaxLength = 60;
  static const int habitDescriptionMaxLength = 200;

  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@"
    r'[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?'
    r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$',
  );

  static final RegExp _controlChars = RegExp(r'[\u0000-\u001F\u007F]');

  /// Trim, strip control characters, and clamp to the max length. Returns the
  /// sanitized string (always non-null; possibly empty).
  static String sanitizeDisplayName(String input) {
    final cleaned = input.replaceAll(_controlChars, '').trim();
    if (cleaned.length > displayNameMaxLength) {
      return cleaned.substring(0, displayNameMaxLength);
    }
    return cleaned;
  }

  /// Returns null if the email is valid, or an error message otherwise.
  static String? validateEmail(String? input) {
    if (input == null || input.isEmpty) return 'Enter an email address';
    final trimmed = input.trim();
    if (trimmed.length > emailMaxLength) {
      return 'Email is too long';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Returns null if the name is valid, or an error message otherwise.
  static String? validateDisplayName(String? input) {
    if (input == null || input.isEmpty) return 'Enter a name';
    final cleaned = sanitizeDisplayName(input);
    if (cleaned.isEmpty) return 'Enter a name';
    return null;
  }
}
