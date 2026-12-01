class ContractorSafetyProfileItem {
  final String id;
  final String name;
  final String contactPerson;
  final String contactPhone;
  final String site;
  final String responsiblePI;
  final int workforceCount;
  final double compliancePercentage;
  final int documentComplianceCount;
  final int openFindings;
  final int incidentCount;
  final double inductionRate;
  final double ppeComplianceRate;

  const ContractorSafetyProfileItem({
    required this.id,
    required this.name,
    required this.contactPerson,
    required this.contactPhone,
    required this.site,
    required this.responsiblePI,
    required this.workforceCount,
    required this.compliancePercentage,
    required this.documentComplianceCount,
    required this.openFindings,
    required this.incidentCount,
    required this.inductionRate,
    required this.ppeComplianceRate,
  });
}

class ContractorDocItem {
  final String id;
  final String contractorName;
  final String docType;
  final String docNumber;
  final DateTime expiryDate;
  final bool isVerified;

  const ContractorDocItem({
    required this.id,
    required this.contractorName,
    required this.docType,
    required this.docNumber,
    required this.expiryDate,
    required this.isVerified,
  });
}
