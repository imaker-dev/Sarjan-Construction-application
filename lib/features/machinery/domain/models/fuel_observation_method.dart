/// Supported fuel observation methods for machinery allocation evidence reports.
enum FuelObservationMethod {
  visualPercent('VISUAL_PERCENT', 'Visual Percent'),
  gauge('GAUGE', 'Gauge'),
  measuredLitres('MEASURED_LITRES', 'Measured Litres');

  final String apiValue;
  final String label;

  const FuelObservationMethod(this.apiValue, this.label);
}
