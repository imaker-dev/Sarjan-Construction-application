enum MachineOwnershipType {
  companyOwned('COMPANY_OWNED', 'Company Owned'),
  rented('RENTED', 'Rented'),
  clientProvided('CLIENT_PROVIDED', 'Client Provided'),
  subcontractorProvided('SUBCONTRACTOR_PROVIDED', 'Subcontractor Provided');

  final String apiValue;
  final String label;

  const MachineOwnershipType(this.apiValue, this.label);

  bool get isProvided =>
      this == MachineOwnershipType.clientProvided ||
      this == MachineOwnershipType.subcontractorProvided;

  static MachineOwnershipType fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineOwnershipType.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineOwnershipType.companyOwned,
    );
  }
}

enum MachineStatus {
  draft('DRAFT', 'Draft'),
  submitted('SUBMITTED', 'Submitted'),
  underReview('UNDER_REVIEW', 'Under Review'),
  returned('RETURNED', 'Returned'),
  registered('REGISTERED', 'Registered'),
  cancelled('CANCELLED', 'Cancelled');

  final String apiValue;
  final String label;

  const MachineStatus(this.apiValue, this.label);

  bool get isEditable =>
      this == MachineStatus.draft || this == MachineStatus.returned;

  static MachineStatus fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineStatus.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineStatus.draft,
    );
  }
}

enum MachineRegisterState {
  activeEntry('ACTIVE_ENTRY', 'Active Entry'),
  deactivatedEntry('DEACTIVATED_ENTRY', 'Deactivated Entry'),
  retired('RETIRED', 'Retired');

  final String apiValue;
  final String label;

  const MachineRegisterState(this.apiValue, this.label);

  static MachineRegisterState? fromApi(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final normalized = value.trim().toUpperCase();
    for (final item in MachineRegisterState.values) {
      if (item.apiValue == normalized) return item;
    }
    return null;
  }
}

enum MachineSubmissionOutcome {
  pending('PENDING', 'Pending'),
  returned('RETURNED', 'Returned'),
  registered('REGISTERED', 'Registered');

  final String apiValue;
  final String label;

  const MachineSubmissionOutcome(this.apiValue, this.label);

  static MachineSubmissionOutcome fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineSubmissionOutcome.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineSubmissionOutcome.pending,
    );
  }
}

enum MachineEnergyType {
  diesel('DIESEL', 'Diesel'),
  petrol('PETROL', 'Petrol'),
  electric('ELECTRIC', 'Electric'),
  hybrid('HYBRID', 'Hybrid'),
  cng('CNG', 'CNG'),
  manual('MANUAL', 'Manual'),
  other('OTHER', 'Other'),
  none('NONE', 'None');

  final String apiValue;
  final String label;

  const MachineEnergyType(this.apiValue, this.label);

  static MachineEnergyType fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineEnergyType.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineEnergyType.diesel,
    );
  }
}

enum MachineCondition {
  newCondition('NEW', 'New'),
  good('GOOD', 'Good'),
  fair('FAIR', 'Fair'),
  poor('POOR', 'Poor'),
  damaged('DAMAGED', 'Damaged');

  final String apiValue;
  final String label;

  const MachineCondition(this.apiValue, this.label);

  bool get requiresDamageNote =>
      this == MachineCondition.poor || this == MachineCondition.damaged;

  static MachineCondition fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineCondition.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineCondition.good,
    );
  }
}

enum MachineReceiptSource {
  purchase('PURCHASE', 'Purchase'),
  rentalStart('RENTAL_START', 'Rental Start'),
  clientHandover('CLIENT_HANDOVER', 'Client Handover'),
  transferIn('TRANSFER_IN', 'Transfer In'),
  existingAsset('EXISTING_ASSET', 'Existing Asset'),
  other('OTHER', 'Other');

  final String apiValue;
  final String label;

  const MachineReceiptSource(this.apiValue, this.label);

  static MachineReceiptSource fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineReceiptSource.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineReceiptSource.purchase,
    );
  }
}

enum MachineBillingBasis {
  hourly('HOURLY', 'Hourly'),
  daily('DAILY', 'Daily'),
  weekly('WEEKLY', 'Weekly'),
  monthly('MONTHLY', 'Monthly'),
  perKm('PER_KM', 'Per Km'),
  perTrip('PER_TRIP', 'Per Trip'),
  lumpsum('LUMPSUM', 'Lumpsum');

  final String apiValue;
  final String label;

  const MachineBillingBasis(this.apiValue, this.label);

  static MachineBillingBasis fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineBillingBasis.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineBillingBasis.monthly,
    );
  }
}

enum MachineResponsibility {
  owner('OWNER', 'Owner'),
  vendor('VENDOR', 'Vendor'),
  shared('SHARED', 'Shared'),
  na('NA', 'N/A');

  final String apiValue;
  final String label;

  const MachineResponsibility(this.apiValue, this.label);

  static MachineResponsibility? fromApi(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final normalized = value.trim().toUpperCase();
    for (final item in MachineResponsibility.values) {
      if (item.apiValue == normalized) return item;
    }
    return null;
  }
}

enum MachineryProviderRole {
  supplier('SUPPLIER', 'Supplier'),
  rentalVendor('RENTAL_VENDOR', 'Rental Vendor'),
  client('CLIENT', 'Client'),
  otherProvider('OTHER_PROVIDER', 'Other Provider');

  final String apiValue;
  final String label;

  const MachineryProviderRole(this.apiValue, this.label);

  static MachineryProviderRole fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineryProviderRole.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineryProviderRole.otherProvider,
    );
  }
}

enum MachineryMasterStatus {
  active('ACTIVE', 'Active'),
  inactive('INACTIVE', 'Inactive'),
  archived('ARCHIVED', 'Archived');

  final String apiValue;
  final String label;

  const MachineryMasterStatus(this.apiValue, this.label);

  static MachineryMasterStatus fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineryMasterStatus.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineryMasterStatus.active,
    );
  }
}

enum MachineryCategoryStatus {
  draft('DRAFT', 'Draft'),
  published('PUBLISHED', 'Published'),
  archived('ARCHIVED', 'Archived');

  final String apiValue;
  final String label;

  const MachineryCategoryStatus(this.apiValue, this.label);

  static MachineryCategoryStatus fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineryCategoryStatus.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineryCategoryStatus.published,
    );
  }
}

enum MachineEventType {
  created('CREATED', 'Created'),
  updated('UPDATED', 'Updated'),
  categoryRepined('CATEGORY_REPINED', 'Category Repinned'),
  photosChanged('PHOTOS_CHANGED', 'Photos Changed'),
  documentAttached('DOCUMENT_ATTACHED', 'Document Attached'),
  documentUpdated('DOCUMENT_UPDATED', 'Document Updated'),
  documentVerified('DOCUMENT_VERIFIED', 'Document Verified'),
  documentRejected('DOCUMENT_REJECTED', 'Document Rejected'),
  submitted('SUBMITTED', 'Submitted'),
  reviewStarted('REVIEW_STARTED', 'Review Started'),
  returned('RETURNED', 'Returned'),
  resubmitted('RESUBMITTED', 'Resubmitted'),
  registered('REGISTERED', 'Registered'),
  cancelled('CANCELLED', 'Cancelled'),
  registerStateChanged('REGISTER_STATE_CHANGED', 'Register State Changed'),
  qrIssued('QR_ISSUED', 'QR Issued'),
  qrReissued('QR_REISSUED', 'QR Reissued'),
  qrRevoked('QR_REVOKED', 'QR Revoked');

  final String apiValue;
  final String label;

  const MachineEventType(this.apiValue, this.label);

  static MachineEventType? fromApi(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final normalized = value.trim().toUpperCase();
    for (final item in MachineEventType.values) {
      if (item.apiValue == normalized) return item;
    }
    return null;
  }
}
