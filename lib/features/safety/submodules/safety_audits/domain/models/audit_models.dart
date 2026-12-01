enum AuditStatus {
  scheduled,
  inProgress,
  completed,
  closed,
}

class SafetyAuditItem {
  final String id;
  final String auditType;
  final String site;
  final DateTime auditDate;
  final String auditor;
  final String scope;
  final AuditStatus auditStatus;
  final int findingsCount;
  final int openActionsCount;
  final bool isClosed;

  const SafetyAuditItem({
    required this.id,
    required this.auditType,
    required this.site,
    required this.auditDate,
    required this.auditor,
    required this.scope,
    required this.auditStatus,
    required this.findingsCount,
    required this.openActionsCount,
    required this.isClosed,
  });

  SafetyAuditItem copyWith({
    String? id,
    String? auditType,
    String? site,
    DateTime? auditDate,
    String? auditor,
    String? scope,
    AuditStatus? auditStatus,
    int? findingsCount,
    int? openActionsCount,
    bool? isClosed,
  }) {
    return SafetyAuditItem(
      id: id ?? this.id,
      auditType: auditType ?? this.auditType,
      site: site ?? this.site,
      auditDate: auditDate ?? this.auditDate,
      auditor: auditor ?? this.auditor,
      scope: scope ?? this.scope,
      auditStatus: auditStatus ?? this.auditStatus,
      findingsCount: findingsCount ?? this.findingsCount,
      openActionsCount: openActionsCount ?? this.openActionsCount,
      isClosed: isClosed ?? this.isClosed,
    );
  }
}

class AuditFindingItem {
  final String id;
  final String auditId;
  final String description;
  final String nonConformity;
  final String severity;
  final String responsibleDepartment;
  final String responsiblePerson;
  final DateTime targetDate;
  final String? resolutionEvidence;
  final String verificationResult;
  final String? closureRemarks;

  const AuditFindingItem({
    required this.id,
    required this.auditId,
    required this.description,
    required this.nonConformity,
    required this.severity,
    required this.responsibleDepartment,
    required this.responsiblePerson,
    required this.targetDate,
    this.resolutionEvidence,
    required this.verificationResult,
    this.closureRemarks,
  });

  AuditFindingItem copyWith({
    String? id,
    String? auditId,
    String? description,
    String? nonConformity,
    String? severity,
    String? responsibleDepartment,
    String? responsiblePerson,
    DateTime? targetDate,
    String? resolutionEvidence,
    String? verificationResult,
    String? closureRemarks,
  }) {
    return AuditFindingItem(
      id: id ?? this.id,
      auditId: auditId ?? this.auditId,
      description: description ?? this.description,
      nonConformity: nonConformity ?? this.nonConformity,
      severity: severity ?? this.severity,
      responsibleDepartment: responsibleDepartment ?? this.responsibleDepartment,
      responsiblePerson: responsiblePerson ?? this.responsiblePerson,
      targetDate: targetDate ?? this.targetDate,
      resolutionEvidence: resolutionEvidence ?? this.resolutionEvidence,
      verificationResult: verificationResult ?? this.verificationResult,
      closureRemarks: closureRemarks ?? this.closureRemarks,
    );
  }
}
