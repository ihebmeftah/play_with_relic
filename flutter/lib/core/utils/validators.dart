/// Form validators matching the `String? Function(String)` signature that
/// `ShadInputFormField.validator` expects. Return `null` when valid.
///
/// Rules mirror the Relic API request schemas (Swagger UI at `/docs`), so
/// users see errors before a round trip; the server stays the source of
/// truth (422 `details` are mapped back onto fields).
typedef Validator = String? Function(String value);

abstract final class Validators {
  /// Runs [validators] in order and returns the first error.
  static Validator compose(List<Validator> validators) => (value) {
    for (final validate in validators) {
      final error = validate(value);
      if (error != null) return error;
    }
    return null;
  };

  static Validator required([String message = 'This field is required']) =>
      (value) => value.trim().isEmpty ? message : null;

  static Validator minLength(int min, [String? message]) =>
      (value) => value.length < min
      ? message ?? 'Must be at least $min characters'
      : null;

  static Validator maxLength(int max, [String? message]) =>
      (value) => value.length > max
      ? message ?? 'Must be at most $max characters'
      : null;

  static final _emailPattern = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  static Validator email([String message = 'Enter a valid email address']) =>
      (value) => _emailPattern.hasMatch(value.trim()) ? null : message;

  /// Equality with another field, read lazily (for "confirm password").
  static Validator matches(
    String Function() other, [
    String message = "Values don't match",
  ]) =>
      (value) => value == other() ? null : message;

  // ---- Field presets (keep in sync with the API rules) ----

  static final Validator name = compose([
    required('Enter your name'),
    (v) => v.trim().length > 100 ? 'Must be at most 100 characters' : null,
  ]);

  static final Validator emailAddress = compose([
    required('Enter your email'),
    maxLength(254),
    email(),
  ]);

  /// Login: any non-empty password up to bcrypt's 72-char limit.
  static final Validator loginPassword = compose([
    required('Enter your password'),
    maxLength(72),
  ]);

  /// Account creation: 8–72 characters.
  static final Validator newPassword = compose([
    required('Choose a password'),
    minLength(8),
    maxLength(72),
  ]);
}

/// Rough password strength (0–4) for the strength meter. Guidance only;
/// the server enforces the real rules.
int passwordStrength(String value) {
  if (value.isEmpty) return 0;
  var score = 0;
  if (value.length >= 8) score++;
  if (value.length >= 12) score++;
  if (RegExp('[a-z]').hasMatch(value) && RegExp('[A-Z]').hasMatch(value)) {
    score++;
  }
  if (RegExp(r'\d').hasMatch(value) &&
      RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
    score++;
  }
  return score.clamp(1, 4);
}
