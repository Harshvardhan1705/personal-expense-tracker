/// Reusable form field validators for authentication and expense entry.
class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static const int minPasswordLength = 6;
  static const int maxNameLength = 80;
  static const int maxTitleLength = 100;
  static const int maxNotesLength = 500;
  static const double maxAmount = 100000000;

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    if (trimmed.length > maxNameLength) {
      return 'Name must be $maxNameLength characters or fewer.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please enter your password.';
    }
    if (raw.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Please confirm your password.';
    }
    if (raw != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? expenseTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter an expense title.';
    }
    if (trimmed.length > maxTitleLength) {
      return 'Title must be $maxTitleLength characters or fewer.';
    }
    return null;
  }

  static String? amount(String? value) {
    final trimmed = value?.trim().replaceAll(',', '') ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter an amount.';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || !parsed.isFinite) {
      return 'Please enter a valid number.';
    }
    if (parsed <= 0) {
      return 'Amount must be greater than zero.';
    }
    if (parsed > maxAmount) {
      return 'Amount exceeds the maximum allowed limit.';
    }
    return null;
  }

  static String? notes(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > maxNotesLength) {
      return 'Notes must be $maxNotesLength characters or fewer.';
    }
    return null;
  }

  /// Parses a validated amount string into a double.
  static double parseAmount(String value) {
    return double.parse(value.trim().replaceAll(',', ''));
  }
}
