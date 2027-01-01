/// Shared form validation helpers for realtime field validation across the app.
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');

  static final RegExp _gstRegex = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$',
  );

  static final RegExp _ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');

  static final RegExp _pincodeRegex = RegExp(r'^[1-9][0-9]{5}$');

  static final RegExp _codeRegex = RegExp(r'^[A-Za-z0-9][A-Za-z0-9\-_/.\s]*$');

  static final RegExp _digitsOnlyRegex = RegExp(r'^[0-9]+$');

  /// Combines multiple validators and returns the first error encountered.
  static String? Function(String?) compose(
    List<String? Function(String?)> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  /// Ensures a value is non-empty after trimming.
  static String? requiredField(
    String? value, {
    String label = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  /// Validates minimum and optional maximum character length.
  static String? minLength(
    String? value,
    int min, {
    String label = 'This field',
    bool required = true,
    int? max,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    if (trimmed.length < min) {
      return '$label must be at least $min characters';
    }
    if (max != null && trimmed.length > max) {
      return '$label must not exceed $max characters';
    }
    return null;
  }

  /// Validates maximum character length.
  static String? maxLength(
    String? value,
    int max, {
    String label = 'This field',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > max) {
      return '$label must not exceed $max characters';
    }
    return null;
  }

  /// Validates email address format.
  static String? email(
    String? value, {
    bool required = false,
    String label = 'Email address',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Validates Indian or international phone numbers (10-15 digits).
  /// Accepts optional leading `+`, spaces, hyphens, and parentheses.
  static String? phone(
    String? value, {
    bool required = false,
    String label = 'Phone number',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    if (!RegExp(r'^\+?[0-9\s\-()]+$').hasMatch(trimmed)) {
      return 'Enter a valid phone number';
    }
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 10 || digits.length > 15) {
      return 'Phone number must be 10 to 15 digits';
    }
    // Common Indian 10-digit mobile sanity check when no country code.
    if (!trimmed.startsWith('+') && digits.length == 10) {
      if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(digits)) {
        return 'Enter a valid 10-digit mobile number';
      }
    }
    return null;
  }

  /// Validates Indian 6-digit PIN code.
  static String? pincode(
    String? value, {
    bool required = false,
    String label = 'Pincode',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    if (!_pincodeRegex.hasMatch(trimmed)) {
      return 'Enter a valid 6-digit pincode';
    }
    return null;
  }

  /// Validates 15-character Indian GSTIN.
  static String? gst(
    String? value, {
    bool required = false,
    String label = 'GST number',
  }) {
    final trimmed = value?.trim().toUpperCase() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    if (!_gstRegex.hasMatch(trimmed)) {
      return 'Enter a valid 15-character GSTIN';
    }
    return null;
  }

  /// Validates 10-character Indian PAN.
  static String? pan(
    String? value, {
    bool required = false,
    String label = 'PAN number',
  }) {
    final trimmed = value?.trim().toUpperCase() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    if (!_panRegex.hasMatch(trimmed)) {
      return 'Enter a valid 10-character PAN (e.g. ABCDE1234F)';
    }
    return null;
  }

  /// Validates 11-character Indian IFSC code.
  static String? ifsc(
    String? value, {
    bool required = false,
    String label = 'IFSC code',
  }) {
    final trimmed = value?.trim().toUpperCase() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    if (!_ifscRegex.hasMatch(trimmed)) {
      return 'Enter a valid 11-character IFSC code';
    }
    return null;
  }

  /// Validates bank account number (9-18 digits).
  static String? bankAccount(
    String? value, {
    bool required = false,
    String label = 'Account number',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    if (!_digitsOnlyRegex.hasMatch(trimmed) ||
        trimmed.length < 9 ||
        trimmed.length > 18) {
      return 'Enter a valid account number (9-18 digits)';
    }
    return null;
  }

  /// Validates a positive (or non-negative) decimal number.
  static String? positiveNumber(
    String? value, {
    bool required = false,
    bool allowZero = false,
    String label = 'Value',
    double? max,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return 'Enter a valid number';
    }
    if (allowZero ? parsed < 0 : parsed <= 0) {
      return allowZero
          ? '$label cannot be negative'
          : '$label must be greater than 0';
    }
    if (max != null && parsed > max) {
      return '$label must not exceed $max';
    }
    return null;
  }

  /// Validates an integer within optional [min] and [max] bounds.
  static String? integer(
    String? value, {
    bool required = false,
    String label = 'Value',
    int? min,
    int? max,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a valid whole number';
    }
    if (min != null && parsed < min) {
      return '$label must be at least $min';
    }
    if (max != null && parsed > max) {
      return '$label must not exceed $max';
    }
    return null;
  }

  /// Validates a 4-digit manufacturing or calendar year.
  static String? year(
    String? value, {
    bool required = false,
    int minYear = 1950,
    int? maxYear,
    String label = 'Year',
  }) {
    final upper = maxYear ?? (DateTime.now().year + 1);
    return integer(
      value,
      required: required,
      label: label,
      min: minYear,
      max: upper,
    );
  }

  /// Validates latitude (-90 to 90).
  static String? latitude(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Latitude is required' : null;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed < -90 || parsed > 90) {
      return 'Latitude must be between -90 and 90';
    }
    return null;
  }

  /// Validates longitude (-180 to 180).
  static String? longitude(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Longitude is required' : null;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed < -180 || parsed > 180) {
      return 'Longitude must be between -180 and 180';
    }
    return null;
  }

  /// Validates password length and basic presence.
  static String? password(
    String? value, {
    int minLen = 6,
    String label = 'Password',
  }) {
    if (value == null || value.isEmpty) {
      return '$label is required';
    }
    if (value.length < minLen) {
      return '$label must be at least $minLen characters';
    }
    return null;
  }

  /// Validates alphanumeric codes (serial numbers, license numbers, refs).
  static String? code(
    String? value, {
    bool required = false,
    String label = 'Code',
    int min = 2,
    int max = 60,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    if (trimmed.length < min || trimmed.length > max) {
      return '$label must be $min to $max characters';
    }
    if (!_codeRegex.hasMatch(trimmed)) {
      return 'Enter a valid $label';
    }
    return null;
  }

  /// Validates a non-negative decimal number (`>= 0`) with optional max bound.
  static String? nonNegativeNumber(
    String? value, {
    bool required = false,
    String label = 'Value',
    num? max,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$label is required' : null;
    }
    final parsed = num.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a valid number';
    }
    if (parsed < 0) {
      return '$label cannot be negative';
    }
    if (max != null && parsed > max) {
      return '$label must not exceed $max';
    }
    return null;
  }
}
