/// Standard blood group enum shared across all modules (Workforce, Safety, Machinery).
enum BloodGroup {
  aPositive('A+', 'A+'),
  aNegative('A-', 'A-'),
  bPositive('B+', 'B+'),
  bNegative('B-', 'B-'),
  abPositive('AB+', 'AB+'),
  abNegative('AB-', 'AB-'),
  oPositive('O+', 'O+'),
  oNegative('O-', 'O-');

  final String apiValue;
  final String label;

  const BloodGroup(this.apiValue, this.label);

  /// Parses an API or free-text value into a [BloodGroup], returning `null`
  /// when empty or unrecognized.
  static BloodGroup? tryFromApi(String? raw) {
    if (raw == null) return null;
    final normalized = raw
        .trim()
        .toUpperCase()
        .replaceAll(' ', '')
        .replaceAll('POSITIVE', '+')
        .replaceAll('NEGATIVE', '-')
        .replaceAll('POS', '+')
        .replaceAll('NEG', '-')
        .replaceAll('VE', '');
    for (final group in BloodGroup.values) {
      if (group.apiValue == normalized) return group;
    }
    return null;
  }
}
