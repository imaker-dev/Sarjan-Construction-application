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

  String get apiType =>
      this == IncidentType.nearMiss ? 'NEAR_MISS' : 'INCIDENT';

  static IncidentType fromApiString(String raw, {int injuredCount = 0}) {
    final normalized = raw.toUpperCase().trim();
    if (normalized == 'NEAR_MISS') return IncidentType.nearMiss;
    if (injuredCount > 0) return IncidentType.injury;
    return IncidentType.unsafeAct;
  }
}

enum IncidentSeverity {
  critical('Critical / Severe', AppPalette.danger),
  high('High', Colors.deepOrange),
  medium('Medium', AppPalette.warning),
  low('Low', Colors.blue);

  final String label;
  final Color color;
  const IncidentSeverity(this.label, this.color);

  String get apiSeverity => switch (this) {
        IncidentSeverity.critical => 'CRITICAL',
        IncidentSeverity.high => 'HIGH',
        IncidentSeverity.medium => 'MEDIUM',
        IncidentSeverity.low => 'LOW',
      };

  static IncidentSeverity fromApiString(String raw) {
    return switch (raw.toUpperCase().trim()) {
      'CRITICAL' => IncidentSeverity.critical,
      'HIGH' => IncidentSeverity.high,
      'LOW' => IncidentSeverity.low,
      _ => IncidentSeverity.medium,
    };
  }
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
  final String? code;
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
  final String apiStatus;
  final int version;
  final String? siteId;
  final String? projectId;
  final int injuredCount;
  final String? reviewNotes;
  final List<String> documentIds;
  final DateTime? occurredAt;

  const SafetyIncident({
    required this.id,
    this.code,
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
    this.apiStatus = 'REPORTED',
    this.version = 0,
    this.siteId,
    this.projectId,
    this.injuredCount = 0,
    this.reviewNotes,
    this.documentIds = const [],
    this.occurredAt,
  });

  factory SafetyIncident.fromApiJson(Map<String, dynamic> json) {
    final siteMap = json['site'] is Map<String, dynamic>
        ? json['site'] as Map<String, dynamic>
        : null;
    final projectMap = json['project'] is Map<String, dynamic>
        ? json['project'] as Map<String, dynamic>
        : null;
    final reportedByMap = json['reportedBy'] is Map<String, dynamic>
        ? json['reportedBy'] as Map<String, dynamic>
        : (json['createdBy'] is Map<String, dynamic>
            ? json['createdBy'] as Map<String, dynamic>
            : null);

    final statusRaw =
        (json['status'] ?? 'REPORTED').toString().toUpperCase().trim();
    final injured = (json['injuredCount'] as num?)?.toInt() ?? 0;
    final typeObj = IncidentType.fromApiString(
      (json['type'] ?? 'INCIDENT').toString(),
      injuredCount: injured,
    );
    final severityObj = IncidentSeverity.fromApiString(
      (json['severity'] ?? 'MEDIUM').toString(),
    );

    final invStatus = switch (statusRaw) {
      'INVESTIGATING' => InvestigationStatus.inProgress,
      'UNDER_REVIEW' => InvestigationStatus.completed,
      'CLOSED' => InvestigationStatus.completed,
      _ => InvestigationStatus.pending,
    };

    final clsStatus = switch (statusRaw) {
      'UNDER_REVIEW' => IncidentClosureStatus.underReview,
      'CLOSED' => IncidentClosureStatus.closed,
      _ => IncidentClosureStatus.open,
    };

    final parsedDocs = <String>[];
    final rawDocIds = json['documentIds'] ?? json['documents'];
    if (rawDocIds is List) {
      for (final d in rawDocIds) {
        if (d is String && d.isNotEmpty) {
          parsedDocs.add(d);
        } else if (d is Map<String, dynamic>) {
          final docId = (d['id'] ?? d['documentId'])?.toString();
          if (docId != null && docId.isNotEmpty) parsedDocs.add(docId);
        }
      }
    }

    final occurredAtStr =
        (json['occurredAt'] ?? json['createdAt'] ?? '').toString();
    final occurredAtVal = DateTime.tryParse(occurredAtStr);
    final formattedDate = occurredAtVal != null
        ? '${occurredAtVal.toLocal().year}-${occurredAtVal.toLocal().month.toString().padLeft(2, '0')}-${occurredAtVal.toLocal().day.toString().padLeft(2, '0')} ${occurredAtVal.toLocal().hour.toString().padLeft(2, '0')}:${occurredAtVal.toLocal().minute.toString().padLeft(2, '0')}'
        : occurredAtStr;

    final reporterName = (reportedByMap?['displayName'] ??
            reportedByMap?['name'] ??
            json['reportedByName'] ??
            (json['reportedBy'] is String ? json['reportedBy'] : null) ??
            'Safety Officer')
        .toString();
    final reporterRole = (reportedByMap?['roleName'] ??
            reportedByMap?['role'] ??
            json['reportedByRole'] ??
            'SAFETY')
        .toString();

    final immediateActionVal =
        (json['immediateAction'] ?? json['immediateActionsTaken'])?.toString();
    final rootCauseVal = json['rootCause']?.toString();
    final reviewNotesVal = json['reviewNotes']?.toString();
    final closureNotesVal =
        (json['closureNotes'] ?? json['closureRemarks'])?.toString();

    final trail = <String>[
      'Reported ($statusRaw) by $reporterName',
      if (rootCauseVal != null && rootCauseVal.isNotEmpty)
        'Investigated: $rootCauseVal',
      if (reviewNotesVal != null && reviewNotesVal.isNotEmpty)
        'Reviewed: $reviewNotesVal',
      if (closureNotesVal != null && closureNotesVal.isNotEmpty)
        'Closed: $closureNotesVal',
    ];

    return SafetyIncident(
      id: json['id']?.toString() ?? '',
      type: typeObj,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      severity: severityObj,
      siteId: (json['siteId'] ?? siteMap?['id'])?.toString(),
      projectId: (json['projectId'] ?? projectMap?['id'])?.toString(),
      site: (json['siteName'] ?? siteMap?['name'] ?? json['siteId'] ?? 'Site')
          .toString(),
      workArea:
          (json['workArea'] ?? json['location'] ?? 'General Area').toString(),
      exactLocation: (json['location'] ?? json['exactLocation'] ?? '').toString(),
      dateTime: formattedDate,
      reportedBy: reporterName,
      reportedByRole: reporterRole,
      isInjuryInvolved: injured > 0,
      injuredCount: injured,
      immediateActionsTaken: immediateActionVal,
      evidenceAttachments: parsedDocs,
      documentIds: parsedDocs,
      investigationStatus: invStatus,
      investigationOwner: json['investigatedBy']?.toString(),
      rootCause: rootCauseVal,
      contributingFactors: json['contributingFactors']?.toString(),
      correctiveActionReference: json['correctiveActionReference']?.toString(),
      closureStatus: clsStatus,
      closedBy: json['closedBy']?.toString(),
      closedAt: json['closedAt']?.toString(),
      closureRemarks: closureNotesVal,
      reviewNotes: reviewNotesVal,
      auditTrail: trail,
      apiStatus: statusRaw,
      code: json['code']?.toString(),
      version: (json['version'] as num?)?.toInt() ?? 0,
      occurredAt: occurredAtVal,
    );
  }

  SafetyIncident copyWith({
    String? id,
    String? code,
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
    String? apiStatus,
    int? version,
    String? siteId,
    String? projectId,
    int? injuredCount,
    String? reviewNotes,
    List<String>? documentIds,
    DateTime? occurredAt,
  }) {
    return SafetyIncident(
      id: id ?? this.id,
      code: code ?? this.code,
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
      apiStatus: apiStatus ?? this.apiStatus,
      version: version ?? this.version,
      siteId: siteId ?? this.siteId,
      projectId: projectId ?? this.projectId,
      injuredCount: injuredCount ?? this.injuredCount,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      documentIds: documentIds ?? this.documentIds,
      occurredAt: occurredAt ?? this.occurredAt,
    );
  }

  String get displayCode =>
      (code != null && code!.trim().isNotEmpty) ? code! : id;

  bool get hasInjury => isInjuryInvolved;
  String get location => exactLocation;

  @override
  List<Object?> get props => [
        id,
        code,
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
        apiStatus,
        version,
        siteId,
        projectId,
        injuredCount,
        reviewNotes,
        documentIds,
        occurredAt,
      ];
}
