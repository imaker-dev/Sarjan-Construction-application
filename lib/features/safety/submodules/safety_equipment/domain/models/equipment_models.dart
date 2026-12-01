class SafetyEquipmentItem {
  final String id;
  final String name;
  final String category;
  final String serialNumber;
  final String site;
  final String contractor;
  final String operatorName;
  final String safetyStatus;
  final String certStatus;
  final DateTime lastInspection;
  final DateTime nextInspection;

  const SafetyEquipmentItem({
    required this.id,
    required this.name,
    required this.category,
    required this.serialNumber,
    required this.site,
    required this.contractor,
    required this.operatorName,
    required this.safetyStatus,
    required this.certStatus,
    required this.lastInspection,
    required this.nextInspection,
  });

  SafetyEquipmentItem copyWith({
    String? id,
    String? name,
    String? category,
    String? serialNumber,
    String? site,
    String? contractor,
    String? operatorName,
    String? safetyStatus,
    String? certStatus,
    DateTime? lastInspection,
    DateTime? nextInspection,
  }) {
    return SafetyEquipmentItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      serialNumber: serialNumber ?? this.serialNumber,
      site: site ?? this.site,
      contractor: contractor ?? this.contractor,
      operatorName: operatorName ?? this.operatorName,
      safetyStatus: safetyStatus ?? this.safetyStatus,
      certStatus: certStatus ?? this.certStatus,
      lastInspection: lastInspection ?? this.lastInspection,
      nextInspection: nextInspection ?? this.nextInspection,
    );
  }
}
