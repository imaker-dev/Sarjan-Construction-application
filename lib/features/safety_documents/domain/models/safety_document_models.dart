enum DocumentVerificationStatus {
  verified,
  pendingVerification,
  rejected,
  expired,
}

class SafetyDocument {
  final String id;
  final String documentType;
  final String title;
  final String relatedEntity;
  final String site;
  final String documentNumber;
  final DateTime issueDate;
  final DateTime expiryDate;
  final DocumentVerificationStatus verificationStatus;
  final String verifiedBy;
  final String version;
  final String? remarks;
  final String fileUrl;

  const SafetyDocument({
    required this.id,
    required this.documentType,
    required this.title,
    required this.relatedEntity,
    required this.site,
    required this.documentNumber,
    required this.issueDate,
    required this.expiryDate,
    required this.verificationStatus,
    required this.verifiedBy,
    required this.version,
    this.remarks,
    required this.fileUrl,
  });

  SafetyDocument copyWith({
    String? id,
    String? documentType,
    String? title,
    String? relatedEntity,
    String? site,
    String? documentNumber,
    DateTime? issueDate,
    DateTime? expiryDate,
    DocumentVerificationStatus? verificationStatus,
    String? verifiedBy,
    String? version,
    String? remarks,
    String? fileUrl,
  }) {
    return SafetyDocument(
      id: id ?? this.id,
      documentType: documentType ?? this.documentType,
      title: title ?? this.title,
      relatedEntity: relatedEntity ?? this.relatedEntity,
      site: site ?? this.site,
      documentNumber: documentNumber ?? this.documentNumber,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      version: version ?? this.version,
      remarks: remarks ?? this.remarks,
      fileUrl: fileUrl ?? this.fileUrl,
    );
  }
}
