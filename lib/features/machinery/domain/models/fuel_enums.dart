/// Fuel level observation method for pre-fill and post-fill checks.
enum FuelLevelMethod {
  measuredLitres('MEASURED_LITRES', 'Measured Litres'),
  gaugeLitres('GAUGE_LITRES', 'Gauge Litres'),
  visualPercent('VISUAL_PERCENT', 'Visual Percent'),
  unknown('UNKNOWN', 'Unknown');

  final String apiValue;
  final String label;

  const FuelLevelMethod(this.apiValue, this.label);

  static FuelLevelMethod fromApi(String? raw) {
    final norm = raw?.trim().toUpperCase();
    return FuelLevelMethod.values.firstWhere(
      (e) => e.apiValue == norm,
      orElse: () => FuelLevelMethod.measuredLitres,
    );
  }
}

/// Physical tank measurement method for storage setup, opening balance, and counts.
enum FuelMeasurementMethod {
  dipRod('DIP_ROD', 'Dip Rod'),
  gauge('GAUGE', 'Gauge'),
  flowmeter('FLOWMETER', 'Flowmeter'),
  manualEstimate('MANUAL_ESTIMATE', 'Manual Estimate');

  final String apiValue;
  final String label;

  const FuelMeasurementMethod(this.apiValue, this.label);

  static FuelMeasurementMethod fromApi(String? raw) {
    final norm = raw?.trim().toUpperCase();
    return FuelMeasurementMethod.values.firstWhere(
      (e) => e.apiValue == norm,
      orElse: () => FuelMeasurementMethod.dipRod,
    );
  }
}

/// Outcome options when acknowledging a posted fuel issue.
enum FuelAckOutcome {
  confirmed('CONFIRMED', 'Confirmed'),
  disputed('DISPUTED', 'Disputed'),
  waived('WAIVED', 'Waived');

  final String apiValue;
  final String label;

  const FuelAckOutcome(this.apiValue, this.label);

  bool get requiresNote =>
      this == FuelAckOutcome.disputed || this == FuelAckOutcome.waived;

  static FuelAckOutcome fromApi(String? raw) {
    final norm = raw?.trim().toUpperCase();
    return FuelAckOutcome.values.firstWhere(
      (e) => e.apiValue == norm,
      orElse: () => FuelAckOutcome.confirmed,
    );
  }
}

/// Current acknowledgement state on a fuel issue.
enum FuelAckStatus {
  pending('PENDING', 'Pending'),
  confirmed('CONFIRMED', 'Confirmed'),
  disputed('DISPUTED', 'Disputed'),
  waived('WAIVED', 'Waived');

  final String apiValue;
  final String label;

  const FuelAckStatus(this.apiValue, this.label);

  static FuelAckStatus fromApi(String? raw) {
    final norm = raw?.trim().toUpperCase();
    return FuelAckStatus.values.firstWhere(
      (e) => e.apiValue == norm,
      orElse: () => FuelAckStatus.pending,
    );
  }
}

/// Kind of stock adjustment entry.
enum FuelAdjustmentKind {
  gain('GAIN', 'Gain'),
  loss('LOSS', 'Loss');

  final String apiValue;
  final String label;

  const FuelAdjustmentKind(this.apiValue, this.label);

  static FuelAdjustmentKind fromApi(String? raw) {
    final norm = raw?.trim().toUpperCase();
    return FuelAdjustmentKind.values.firstWhere(
      (e) => e.apiValue == norm,
      orElse: () => FuelAdjustmentKind.loss,
    );
  }
}

/// Lifecycle status of a supplier fuel receipt.
enum FuelReceiptStatus {
  draft('DRAFT', 'Draft'),
  posted('POSTED', 'Posted'),
  discarded('DISCARDED', 'Discarded');

  final String apiValue;
  final String label;

  const FuelReceiptStatus(this.apiValue, this.label);

  static FuelReceiptStatus fromApi(String? raw) {
    final norm = raw?.trim().toUpperCase();
    return FuelReceiptStatus.values.firstWhere(
      (e) => e.apiValue == norm,
      orElse: () => FuelReceiptStatus.draft,
    );
  }
}

/// Decision action on a non-direct fuel request.
enum FuelRequestDecision {
  approve('APPROVE', 'Approve'),
  partiallyApprove('PARTIALLY_APPROVE', 'Partially Approve'),
  reject('REJECT', 'Reject');

  final String apiValue;
  final String label;

  const FuelRequestDecision(this.apiValue, this.label);

  static FuelRequestDecision fromApi(String? raw) {
    final norm = raw?.trim().toUpperCase();
    return FuelRequestDecision.values.firstWhere(
      (e) => e.apiValue == norm,
      orElse: () => FuelRequestDecision.approve,
    );
  }
}

/// Kind of fuel return back to a storage or supplier.
enum FuelReturnKind {
  machineReturn('MACHINE_RETURN', 'Machine Return'),
  supplierReturn('SUPPLIER_RETURN', 'Supplier Return');

  final String apiValue;
  final String label;

  const FuelReturnKind(this.apiValue, this.label);

  static FuelReturnKind fromApi(String? raw) {
    final norm = raw?.trim().toUpperCase();
    return FuelReturnKind.values.firstWhere(
      (e) => e.apiValue == norm,
      orElse: () => FuelReturnKind.machineReturn,
    );
  }
}
