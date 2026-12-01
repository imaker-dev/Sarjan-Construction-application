enum EmergencySeverity {
  critical,
  high,
  medium,
}

enum EmergencyResponseStatus {
  active,
  acknowledged,
  responding,
  resolved,
}

class EmergencyAlertItem {
  final String id;
  final String alertType;
  final String site;
  final String location;
  final DateTime reportedAt;
  final String reportedBy;
  final String contactNumber;
  final EmergencySeverity severity;
  final EmergencyResponseStatus responseStatus;
  final String assignedResponseOwner;
  final String description;

  const EmergencyAlertItem({
    required this.id,
    required this.alertType,
    required this.site,
    required this.location,
    required this.reportedAt,
    required this.reportedBy,
    required this.contactNumber,
    required this.severity,
    required this.responseStatus,
    required this.assignedResponseOwner,
    required this.description,
  });

  EmergencyAlertItem copyWith({
    String? id,
    String? alertType,
    String? site,
    String? location,
    DateTime? reportedAt,
    String? reportedBy,
    String? contactNumber,
    EmergencySeverity? severity,
    EmergencyResponseStatus? responseStatus,
    String? assignedResponseOwner,
    String? description,
  }) {
    return EmergencyAlertItem(
      id: id ?? this.id,
      alertType: alertType ?? this.alertType,
      site: site ?? this.site,
      location: location ?? this.location,
      reportedAt: reportedAt ?? this.reportedAt,
      reportedBy: reportedBy ?? this.reportedBy,
      contactNumber: contactNumber ?? this.contactNumber,
      severity: severity ?? this.severity,
      responseStatus: responseStatus ?? this.responseStatus,
      assignedResponseOwner: assignedResponseOwner ?? this.assignedResponseOwner,
      description: description ?? this.description,
    );
  }
}

class EmergencyResponseLog {
  final String alertId;
  final String acknowledgedBy;
  final DateTime acknowledgementTime;
  final String responseOwner;
  final String actionsTaken;
  final String assistanceRequired;
  final String resolutionNotes;
  final DateTime? closureTime;

  const EmergencyResponseLog({
    required this.alertId,
    required this.acknowledgedBy,
    required this.acknowledgementTime,
    required this.responseOwner,
    required this.actionsTaken,
    required this.assistanceRequired,
    required this.resolutionNotes,
    this.closureTime,
  });
}
