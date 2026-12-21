enum RegisterScopeType {
  site('SITE', 'Site Register'),
  project('PROJECT', 'Project Register');

  final String apiValue;
  final String label;
  const RegisterScopeType(this.apiValue, this.label);
}

enum OrgDocumentType {
  masterPlan('MASTER_PLAN', 'Master Plan'),
  layoutPlan('LAYOUT_PLAN', 'Layout Plan'),
  drawing('DRAWING', 'Drawing'),
  boq('BOQ', 'BOQ'),
  contract('CONTRACT', 'Contract'),
  workOrder('WORK_ORDER', 'Work Order'),
  landRecord('LAND_RECORD', 'Land Record'),
  survey('SURVEY', 'Survey'),
  geotechReport('GEOTECH_REPORT', 'Geotech Report'),
  approvalLetter('APPROVAL_LETTER', 'Approval Letter'),
  handoverRecord('HANDOVER_RECORD', 'Handover Record'),
  sitePhoto('SITE_PHOTO', 'Site Photo'),
  safetyPlan('SAFETY_PLAN', 'Safety Plan'),
  other('OTHER', 'Other');

  final String apiValue;
  final String label;
  const OrgDocumentType(this.apiValue, this.label);

  static OrgDocumentType fromApi(String? raw) {
    final upper = (raw ?? '').trim().toUpperCase();
    for (final v in OrgDocumentType.values) {
      if (v.apiValue == upper) return v;
    }
    return OrgDocumentType.other;
  }
}

enum DrawingDiscipline {
  architectural('ARCHITECTURAL', 'Architectural'),
  structural('STRUCTURAL', 'Structural'),
  civil('CIVIL', 'Civil'),
  mep('MEP', 'MEP'),
  electrical('ELECTRICAL', 'Electrical'),
  plumbing('PLUMBING', 'Plumbing'),
  hvac('HVAC', 'HVAC'),
  fireSafety('FIRE_SAFETY', 'Fire Safety'),
  survey('SURVEY', 'Survey'),
  geotechnical('GEOTECHNICAL', 'Geotechnical'),
  other('OTHER', 'Other');

  final String apiValue;
  final String label;
  const DrawingDiscipline(this.apiValue, this.label);

  static DrawingDiscipline? fromApi(String? raw) {
    final upper = (raw ?? '').trim().toUpperCase();
    if (upper.isEmpty) return null;
    for (final v in DrawingDiscipline.values) {
      if (v.apiValue == upper) return v;
    }
    return null;
  }
}

enum OrgDocumentLinkStatus {
  draft('DRAFT', 'Draft'),
  issued('ISSUED', 'Issued'),
  forConstruction('FOR_CONSTRUCTION', 'For Construction'),
  superseded('SUPERSEDED', 'Superseded'),
  voidStatus('VOID', 'Void');

  final String apiValue;
  final String label;
  const OrgDocumentLinkStatus(this.apiValue, this.label);

  static OrgDocumentLinkStatus fromApi(String? raw) {
    final upper = (raw ?? '').trim().toUpperCase();
    for (final v in OrgDocumentLinkStatus.values) {
      if (v.apiValue == upper) return v;
    }
    return OrgDocumentLinkStatus.issued;
  }
}

enum DocumentStatus {
  uploading('UPLOADING', 'Uploading'),
  quarantined('QUARANTINED', 'Quarantined'),
  available('AVAILABLE', 'Available'),
  rejected('REJECTED', 'Rejected'),
  archived('ARCHIVED', 'Archived');

  final String apiValue;
  final String label;
  const DocumentStatus(this.apiValue, this.label);

  bool get isAvailable => this == DocumentStatus.available;

  static DocumentStatus? fromApi(String? raw) {
    final upper = (raw ?? '').trim().toUpperCase();
    if (upper.isEmpty) return null;
    for (final v in DocumentStatus.values) {
      if (v.apiValue == upper) return v;
    }
    return null;
  }
}
