import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';

enum IncidentType {
  nearMiss('Near Miss', Icons.near_me_outlined, Colors.amber),
  injury('Injury / Medical Treatment', Icons.personal_injury_outlined, AppPalette.danger),
  propertyDamage('Property Damage', Icons.home_repair_service_outlined, Colors.deepOrange),
  equipmentIncident('Equipment Incident', Icons.construction_outlined, Colors.purple),
  environmental('Environmental Impact', Icons.eco_outlined, Colors.green),
  unsafeAct('Unsafe Act / Violation', Icons.warning_amber_rounded, Colors.blueGrey);

  final String label;
  final IconData icon;
  final Color color;
  const IncidentType(this.label, this.icon, this.color);
}

enum IncidentSeverity {
  critical('Critical / Severe', AppPalette.danger),
  high('High', Colors.deepOrange),
  medium('Medium', AppPalette.warning),
  low('Low', Colors.blue);

  final String label;
  final Color color;
  const IncidentSeverity(this.label, this.color);
}

enum InvestigationStatus {
  pending('Investigation Pending', Colors.amber),
  inProgress('Under Investigation', Colors.blue),
  completed('Investigation Completed', AppPalette.success);

  final String label;
  final Color color;
  const InvestigationStatus(this.label, this.color);
}

enum IncidentClosureStatus {
  open('Open', AppPalette.danger),
  underReview('Under Final Review', Colors.amber),
  closed('Closed & Approved', AppPalette.success);

  final String label;
  final Color color;
  const IncidentClosureStatus(this.label, this.color);
}

class SafetyIncident extends Equatable {
  final String id;
  final IncidentType type;
  final String title;
  final String description;
  final IncidentSeverity severity;
  final String site;
  final String workArea;
  final String exactLocation;
  final String dateTime;
  final String reportedBy;
  final String reportedByRole;
  final bool isInjuryInvolved;
  final List<String> personsInvolved;
  final List<String> witnesses;
  final String? immediateActionsTaken;
  final bool emergencyServicesContacted;
  final List<String> evidenceAttachments;
  final InvestigationStatus investigationStatus;
  final String? investigationOwner;
  final String? rootCause;
  final String? contributingFactors;
  final String? correctiveActionReference;
  final IncidentClosureStatus closureStatus;
  final String? closedBy;
  final String? closedAt;
  final String? closureRemarks;
  final List<String> auditTrail;

  const SafetyIncident({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.severity,
    required this.site,
    required this.workArea,
    required this.exactLocation,
    required this.dateTime,
    required this.reportedBy,
    required this.reportedByRole,
    this.isInjuryInvolved = false,
    this.personsInvolved = const [],
    this.witnesses = const [],
    this.immediateActionsTaken,
    this.emergencyServicesContacted = false,
    this.evidenceAttachments = const [],
    this.investigationStatus = InvestigationStatus.pending,
    this.investigationOwner,
    this.rootCause,
    this.contributingFactors,
    this.correctiveActionReference,
    this.closureStatus = IncidentClosureStatus.open,
    this.closedBy,
    this.closedAt,
    this.closureRemarks,
    this.auditTrail = const [],
  });

  SafetyIncident copyWith({
    String? id,
    IncidentType? type,
    String? title,
    String? description,
    IncidentSeverity? severity,
    String? site,
    String? workArea,
    String? exactLocation,
    String? dateTime,
    String? reportedBy,
    String? reportedByRole,
    bool? isInjuryInvolved,
    List<String>? personsInvolved,
    List<String>? witnesses,
    String? immediateActionsTaken,
    bool? emergencyServicesContacted,
    List<String>? evidenceAttachments,
    InvestigationStatus? investigationStatus,
    String? investigationOwner,
    String? rootCause,
    String? contributingFactors,
    String? correctiveActionReference,
    IncidentClosureStatus? closureStatus,
    String? closedBy,
    String? closedAt,
    String? closureRemarks,
    List<String>? auditTrail,
  }) {
    return SafetyIncident(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      site: site ?? this.site,
      workArea: workArea ?? this.workArea,
      exactLocation: exactLocation ?? this.exactLocation,
      dateTime: dateTime ?? this.dateTime,
      reportedBy: reportedBy ?? this.reportedBy,
      reportedByRole: reportedByRole ?? this.reportedByRole,
      isInjuryInvolved: isInjuryInvolved ?? this.isInjuryInvolved,
      personsInvolved: personsInvolved ?? this.personsInvolved,
      witnesses: witnesses ?? this.witnesses,
      immediateActionsTaken: immediateActionsTaken ?? this.immediateActionsTaken,
      emergencyServicesContacted:
          emergencyServicesContacted ?? this.emergencyServicesContacted,
      evidenceAttachments: evidenceAttachments ?? this.evidenceAttachments,
      investigationStatus: investigationStatus ?? this.investigationStatus,
      investigationOwner: investigationOwner ?? this.investigationOwner,
      rootCause: rootCause ?? this.rootCause,
      contributingFactors: contributingFactors ?? this.contributingFactors,
      correctiveActionReference:
          correctiveActionReference ?? this.correctiveActionReference,
      closureStatus: closureStatus ?? this.closureStatus,
      closedBy: closedBy ?? this.closedBy,
      closedAt: closedAt ?? this.closedAt,
      closureRemarks: closureRemarks ?? this.closureRemarks,
      auditTrail: auditTrail ?? this.auditTrail,
    );
  }

  bool get hasInjury => isInjuryInvolved;
  String get location => exactLocation;

  @override
  List<Object?> get props => [
        id,
        type,
        title,
        description,
        severity,
        site,
        workArea,
        exactLocation,
        dateTime,
        reportedBy,
        reportedByRole,
        isInjuryInvolved,
        personsInvolved,
        witnesses,
        immediateActionsTaken,
        emergencyServicesContacted,
        evidenceAttachments,
        investigationStatus,
        investigationOwner,
        rootCause,
        contributingFactors,
        correctiveActionReference,
        closureStatus,
        closedBy,
        closedAt,
        closureRemarks,
        auditTrail,
      ];
}
