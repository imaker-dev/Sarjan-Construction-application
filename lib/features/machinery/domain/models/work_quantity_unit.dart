/// Standardized work quantity units for machinery allocation work-finish & reporting.
enum WorkQuantityUnit {
  // Volume / Earthwork / Concrete
  cum('CUM', 'CUM (m³)'),
  cft('CFT', 'CFT'),
  litres('LITRES', 'Litres'),

  // Weight / Lifting / Hauling
  ton('TON', 'Ton'),
  mt('MT', 'MT'),
  kg('KG', 'KG'),

  // Trips / Count
  trips('TRIPS', 'Trips'),
  loads('LOADS', 'Loads'),
  nos('NOS', 'Nos'),
  lifts('LIFTS', 'Lifts'),
  piles('PILES', 'Piles'),

  // Length / Area
  m('M', 'M'),
  rmt('RMT', 'RMT'),
  sqm('SQM', 'SQM'),
  sqft('SQFT', 'SQFT'),
  km('KM', 'KM'),

  // Time
  hrs('HRS', 'Hours'),
  days('DAYS', 'Days'),
  shifts('SHIFTS', 'Shifts');

  final String apiValue;
  final String label;

  const WorkQuantityUnit(this.apiValue, this.label);

  static WorkQuantityUnit? tryFromApi(String? raw) {
    if (raw == null) return null;
    final normalized = raw.trim().toUpperCase();
    if (normalized.isEmpty) return null;
    for (final unit in values) {
      if (unit.apiValue == normalized) return unit;
    }
    return null;
  }
}
