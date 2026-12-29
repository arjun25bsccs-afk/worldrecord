/// Shared, pure validation rules for login and account registration forms.
///
/// Kept free of widget state so both [LoginScreen] and [RegisterScreen] enforce
/// identical rules and unit tests can verify them directly without pumping UI.
abstract final class AuthValidators {
  static const int minPasswordLength = 6;
  static const int minNameLength = 2;

  static final RegExp _emailPattern = RegExp(
    r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$',
  );

  /// Full name: required, at least [minNameLength] characters after trimming.
  static String? fullName(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter your full name';
    }
    if (trimmed.length < minNameLength) {
      return 'Name must be at least $minNameLength characters';
    }
    return null;
  }

  /// Email: required and must match a basic address pattern.
  static String? email(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter your email address';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Password: required and at least [minPasswordLength] characters.
  static String? password(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) {
      return 'Enter your password';
    }
    if (text.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    return null;
  }

  /// Confirm password: required and must match [password].
  static String? confirmPassword(String? value, String password) {
    final String text = value ?? '';
    if (text.isEmpty) {
      return 'Confirm your password';
    }
    if (text != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}
