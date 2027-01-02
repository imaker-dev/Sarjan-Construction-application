import 'package:equatable/equatable.dart';

enum HazardSeverity {
  critical('Critical', 4),
  high('High', 3),
  medium('Medium', 2),
  low('Low', 1);

  final String label;
  final int level;
  const HazardSeverity(this.label, this.level);

  String get apiValue => name.toUpperCase();

  static HazardSeverity fromString(String val) {
    return HazardSeverity.values.firstWhere(
      (s) =>
          s.name.toLowerCase() == val.toLowerCase() ||
          s.label.toLowerCase() == val.toLowerCase(),
      orElse: () => HazardSeverity.medium,
    );
  }
}

enum HazardPriority {
  p1Immediate('P1 - Immediate', 1),
  p2High('P2 - High', 2),
  p3Normal('P3 - Normal', 3),
  p4Low('P4 - Low', 4);

  final String label;
  final int order;
  const HazardPriority(this.label, this.order);

  static HazardPriority fromString(String val) {
    return HazardPriority.values.firstWhere(
      (p) =>
          p.name.toLowerCase() == val.toLowerCase() ||
          p.label.toLowerCase() == val.toLowerCase(),
      orElse: () => HazardPriority.p3Normal,
    );
  }
}

enum HazardCategory {
  excavationTrenching('Excavation', 'EXCAVATION'),
  workingAtHeight('Fall Protection', 'FALL_PROTECTION'),
  scaffoldingDefect('Scaffolding', 'SCAFFOLDING'),
  electricalSafety('Electrical', 'ELECTRICAL'),
  ppeViolation('PPE', 'PPE'),
  housekeeping('Housekeeping', 'HOUSEKEEPING'),
  heavyMachinery('Machinery', 'MACHINERY'),
  fireHazard('Fire', 'FIRE'),
  confinedSpace('Confined Space', 'CONFINED_SPACE'),
  other('Other', 'OTHER');

  final String label;
  final String apiCode;
  const HazardCategory(this.label, this.apiCode);

  static HazardCategory fromString(String val) {
    final norm = val.toLowerCase().trim();
    if (norm == 'working_at_height' || norm == 'working at height') {
      return HazardCategory.workingAtHeight;
    }
    return HazardCategory.values.firstWhere(
      (c) =>
          c.name.toLowerCase() == norm ||
          c.label.toLowerCase() == norm ||
          c.apiCode.toLowerCase() == norm ||
          (norm.isNotEmpty && c.apiCode.toLowerCase().contains(norm)),
      orElse: () => HazardCategory.other,
    );
  }
}

enum HazardWorkflowStatus {
  draft('Draft'),
  reported('Reported'),
  assigned('Assigned'),
  resolutionSubmitted('Resolution Submitted'),
  underVerification('Safety Verification'),
  correctionRequired('Correction Required'),
  escalated('Escalated'),
  closed('Closed');

  final String label;
  const HazardWorkflowStatus(this.label);

  String get apiValue {
    return switch (this) {
      HazardWorkflowStatus.assigned => 'IN_PROGRESS',
      HazardWorkflowStatus.underVerification => 'UNDER_REVIEW',
      HazardWorkflowStatus.resolutionSubmitted => 'MITIGATED',
      HazardWorkflowStatus.correctionRequired => 'RETURNED',
      HazardWorkflowStatus.closed => 'CLOSED',
      _ => 'OPEN',
    };
  }

  static HazardWorkflowStatus fromApiStatus(String status) {
    switch (status.toUpperCase().trim()) {
      case 'OPEN':
        return HazardWorkflowStatus.reported;
      case 'ACCEPTED':
      case 'IN_PROGRESS':
        return HazardWorkflowStatus.assigned;
      case 'RESOLUTION_SUBMITTED':
      case 'MITIGATED':
        return HazardWorkflowStatus.resolutionSubmitted;
      case 'RETURNED':
        return HazardWorkflowStatus.correctionRequired;
      case 'UNDER_REVIEW':
        return HazardWorkflowStatus.underVerification;
      case 'CLOSED':
        return HazardWorkflowStatus.closed;
      default:
        return fromString(status);
    }
  }

  static HazardWorkflowStatus fromString(String val) {
    return HazardWorkflowStatus.values.firstWhere(
      (s) =>
          s.name.toLowerCase() == val.toLowerCase() ||
          s.label.toLowerCase() == val.toLowerCase(),
      orElse: () => HazardWorkflowStatus.reported,
    );
  }
}

enum ResolutionStatus {
  pendingAssignment('Pending Assignment'),
  assigned('Assigned to Engineer'),
  workInProgress('In Progress'),
  submitted('Resolution Submitted'),
  returnedForCorrection('Returned for Correction'),
  completed('Resolved & Closed');

  final String label;
  const ResolutionStatus(this.label);

  static ResolutionStatus fromString(String val) {
    return ResolutionStatus.values.firstWhere(
      (r) =>
          r.name.toLowerCase() == val.toLowerCase() ||
          r.label.toLowerCase() == val.toLowerCase(),
      orElse: () => ResolutionStatus.pendingAssignment,
    );
  }
}

enum VerificationStatus {
  notStarted('Pending Resolution'),
  underVerification('Safety Verification Started'),
  approved('Verified & Approved'),
  rejected('Verification Rejected');

  final String label;
  const VerificationStatus(this.label);

  static VerificationStatus fromString(String val) {
    return VerificationStatus.values.firstWhere(
      (v) =>
          v.name.toLowerCase() == val.toLowerCase() ||
          v.label.toLowerCase() == val.toLowerCase(),
      orElse: () => VerificationStatus.notStarted,
    );
  }
}

enum HazardLifecycleEventType {
  reported('REPORTED', 'Reported'),
  updated('UPDATED', 'Updated'),
  reviewed('REVIEWED', 'Reviewed'),
  closed('CLOSED', 'Closed'),
  accepted('ACCEPTED', 'Accepted'),
  assigned('ASSIGNED', 'Assigned'),
  progress('PROGRESS', 'Progress'),
  resolutionSubmitted('RESOLUTION_SUBMITTED', 'Resolution Submitted'),
  returned('RETURNED', 'Returned'),
  reopened('REOPENED', 'Reopened');

  final String apiValue;
  final String label;
  const HazardLifecycleEventType(this.apiValue, this.label);

  static HazardLifecycleEventType? fromApi(String? raw) {
    final upper = (raw ?? '').trim().toUpperCase();
    for (final v in HazardLifecycleEventType.values) {
      if (v.apiValue == upper) return v;
    }
    return null;
  }
}

class HazardTimelineEvent extends Equatable {
  final String id;
  final String eventType;
  final String title;
  final String description;
  final String actorName;
  final String actorRole;
  final DateTime timestamp;
  final String? notes;
  final List<String> attachments;
  final String? hazardId;
  final String? hazardCode;
  final String? hazardTitle;
  final String? siteId;
  final String? siteName;

  const HazardTimelineEvent({
    required this.id,
    required this.eventType,
    required this.title,
    required this.description,
    required this.actorName,
    required this.actorRole,
    required this.timestamp,
    this.notes,
    this.attachments = const [],
    this.hazardId,
    this.hazardCode,
    this.hazardTitle,
    this.siteId,
    this.siteName,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'eventType': eventType,
    'title': title,
    'description': description,
    'actorName': actorName,
    'actorRole': actorRole,
    'timestamp': timestamp.toIso8601String(),
    'notes': notes,
    'attachments': attachments,
    if (hazardId != null) 'hazardId': hazardId,
    if (hazardCode != null) 'hazardCode': hazardCode,
    if (hazardTitle != null) 'hazardTitle': hazardTitle,
    if (siteId != null) 'siteId': siteId,
    if (siteName != null) 'siteName': siteName,
  };

  factory HazardTimelineEvent.fromJson(Map<String, dynamic> json) {
    final type = (json['eventType'] ?? json['type'] ?? 'info').toString();
    final upperType = type.toUpperCase().trim();
    final payload = json['payload'] is Map<String, dynamic>
        ? json['payload'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final hazardMap = json['hazard'] is Map<String, dynamic>
        ? json['hazard'] as Map<String, dynamic>
        : null;
    final siteMap = json['site'] is Map<String, dynamic>
        ? json['site'] as Map<String, dynamic>
        : (hazardMap?['site'] is Map<String, dynamic>
              ? hazardMap!['site'] as Map<String, dynamic>
              : null);
    final actorMap = json['actor'] is Map<String, dynamic>
        ? json['actor'] as Map<String, dynamic>
        : (json['actorEmployee'] is Map<String, dynamic>
              ? json['actorEmployee'] as Map<String, dynamic>
              : null);
    final note =
        (json['notes'] ??
                json['note'] ??
                json['reason'] ??
                payload['note'] ??
                payload['notes'] ??
                payload['reason'] ??
                payload['closureNotes'] ??
                payload['reviewNotes'])
            ?.toString();

    String defaultTitle() {
      switch (upperType) {
        case 'REPORTED':
          return 'Hazard Reported';
        case 'ACCEPTED':
          return 'Accepted / Claimed';
        case 'ASSIGNED':
          return 'Assigned';
        case 'REVIEWED':
          return 'Hazard Reviewed';
        case 'PROGRESS':
          return 'Progress Update';
        case 'RESOLUTION_SUBMITTED':
          return 'Resolution Submitted';
        case 'RETURNED':
          return 'Returned for Correction';
        case 'CLOSED':
          return 'Hazard Closed';
        case 'REOPENED':
          return 'Hazard Reopened';
        case 'UPDATED':
          return 'Hazard Updated';
        default:
          return type.replaceAll('_', ' ');
      }
    }

    String defaultDescription() {
      if (note != null && note.trim().isNotEmpty) return note.trim();
      switch (upperType) {
        case 'REPORTED':
          final sev = payload['severity']?.toString();
          final aud = payload['audienceMode']?.toString();
          final parts = <String>[
            if (sev != null && sev.isNotEmpty) 'Severity: $sev',
            if (aud != null && aud.isNotEmpty) 'Audience: $aud',
          ];
          return parts.isNotEmpty
              ? parts.join(' • ')
              : 'Hazard reported on site.';
        case 'ACCEPTED':
          final via = payload['via']?.toString();
          return via != null && via.isNotEmpty
              ? 'Claimed via $via'
              : 'Accepted by assigned engineer.';
        case 'RESOLUTION_SUBMITTED':
          final docs = payload['documentIds'];
          final count = docs is List ? docs.length : 0;
          return count > 0
              ? 'Submitted resolution with $count document(s).'
              : 'Submitted resolution for verification.';
        case 'UPDATED':
          final fields = payload['fields'];
          if (fields is List && fields.isNotEmpty) {
            return 'Updated: ${fields.join(', ')}';
          }
          return 'Hazard details updated.';
        default:
          return '';
      }
    }

    final tsRaw = (json['timestamp'] ?? json['createdAt'] ?? '').toString();
    final rawAttachments =
        (json['attachments'] ?? payload['documentIds']) as List<dynamic>?;
    return HazardTimelineEvent(
      id: (json['id'] ?? '').toString(),
      eventType: type,
      title: (json['title'] ?? defaultTitle()).toString(),
      description: (json['description'] ?? defaultDescription()).toString(),
      actorName:
          (json['actorName'] ??
                  json['actorDisplayName'] ??
                  actorMap?['displayName'] ??
                  actorMap?['name'] ??
                  json['actorPrincipalId'] ??
                  '')
              .toString(),
      actorRole: (json['actorRole'] ?? actorMap?['role'] ?? '').toString(),
      timestamp: DateTime.tryParse(tsRaw) ?? DateTime.now(),
      notes: note,
      attachments:
          rawAttachments?.map((e) => e.toString()).toList() ?? const [],
      hazardId: (json['hazardId'] ?? hazardMap?['id'])?.toString(),
      hazardCode: (json['hazardCode'] ?? hazardMap?['code'])?.toString(),
      hazardTitle: (json['hazardTitle'] ?? hazardMap?['title'])?.toString(),
      siteId: (json['siteId'] ?? siteMap?['id'])?.toString(),
      siteName: (json['siteName'] ?? siteMap?['name'])?.toString(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    eventType,
    title,
    description,
    actorName,
    actorRole,
    timestamp,
    notes,
    attachments,
    hazardId,
    hazardCode,
    hazardTitle,
    siteId,
    siteName,
  ];
}

class HazardResolution extends Equatable {
  final String hazardId;
  final String requiredCorrectiveAction;
  final String workCompleted;
  final String? rootCause;
  final String resolutionNotes;
  final List<String> beforePhotos;
  final List<String> afterPhotos;
  final DateTime completionDate;
  final String submittedBy;
  final String submittedByRole;
  final List<String> supportingDocuments;
  final bool returnToWorkRequested;

  const HazardResolution({
    required this.hazardId,
    required this.requiredCorrectiveAction,
    required this.workCompleted,
    this.rootCause,
    required this.resolutionNotes,
    this.beforePhotos = const [],
    this.afterPhotos = const [],
    required this.completionDate,
    required this.submittedBy,
    required this.submittedByRole,
    this.supportingDocuments = const [],
    this.returnToWorkRequested = false,
  });

  HazardResolution copyWith({
    String? hazardId,
    String? requiredCorrectiveAction,
    String? workCompleted,
    String? rootCause,
    String? resolutionNotes,
    List<String>? beforePhotos,
    List<String>? afterPhotos,
    DateTime? completionDate,
    String? submittedBy,
    String? submittedByRole,
    List<String>? supportingDocuments,
    bool? returnToWorkRequested,
  }) {
    return HazardResolution(
      hazardId: hazardId ?? this.hazardId,
      requiredCorrectiveAction:
          requiredCorrectiveAction ?? this.requiredCorrectiveAction,
      workCompleted: workCompleted ?? this.workCompleted,
      rootCause: rootCause ?? this.rootCause,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      beforePhotos: beforePhotos ?? this.beforePhotos,
      afterPhotos: afterPhotos ?? this.afterPhotos,
      completionDate: completionDate ?? this.completionDate,
      submittedBy: submittedBy ?? this.submittedBy,
      submittedByRole: submittedByRole ?? this.submittedByRole,
      supportingDocuments: supportingDocuments ?? this.supportingDocuments,
      returnToWorkRequested:
          returnToWorkRequested ?? this.returnToWorkRequested,
    );
  }

  Map<String, dynamic> toJson() => {
    'hazardId': hazardId,
    'requiredCorrectiveAction': requiredCorrectiveAction,
    'workCompleted': workCompleted,
    'rootCause': rootCause,
    'resolutionNotes': resolutionNotes,
    'beforePhotos': beforePhotos,
    'afterPhotos': afterPhotos,
    'completionDate': completionDate.toIso8601String(),
    'submittedBy': submittedBy,
    'submittedByRole': submittedByRole,
    'supportingDocuments': supportingDocuments,
    'returnToWorkRequested': returnToWorkRequested,
  };

  factory HazardResolution.fromJson(Map<String, dynamic> json) =>
      HazardResolution(
        hazardId: json['hazardId'] as String? ?? '',
        requiredCorrectiveAction:
            json['requiredCorrectiveAction'] as String? ?? '',
        workCompleted: json['workCompleted'] as String? ?? '',
        rootCause: json['rootCause'] as String?,
        resolutionNotes: json['resolutionNotes'] as String? ?? '',
        beforePhotos:
            (json['beforePhotos'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        afterPhotos:
            (json['afterPhotos'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        completionDate: json['completionDate'] != null
            ? DateTime.parse(json['completionDate'] as String)
            : DateTime.now(),
        submittedBy: json['submittedBy'] as String? ?? '',
        submittedByRole: json['submittedByRole'] as String? ?? '',
        supportingDocuments:
            (json['supportingDocuments'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        returnToWorkRequested: json['returnToWorkRequested'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [
    hazardId,
    requiredCorrectiveAction,
    workCompleted,
    rootCause,
    resolutionNotes,
    beforePhotos,
    afterPhotos,
    completionDate,
    submittedBy,
    submittedByRole,
    supportingDocuments,
    returnToWorkRequested,
  ];
}

class HazardVerification extends Equatable {
  final String hazardId;
  final Map<String, bool> checklistItems;
  final bool evidenceReviewed;
  final bool isApproved;
  final String verificationNotes;
  final String verifiedBy;
  final String verifiedByRole;
  final DateTime verificationTimestamp;

  const HazardVerification({
    required this.hazardId,
    this.checklistItems = const {},
    this.evidenceReviewed = true,
    required this.isApproved,
    required this.verificationNotes,
    required this.verifiedBy,
    required this.verifiedByRole,
    required this.verificationTimestamp,
  });

  HazardVerification copyWith({
    String? hazardId,
    Map<String, bool>? checklistItems,
    bool? evidenceReviewed,
    bool? isApproved,
    String? verificationNotes,
    String? verifiedBy,
    String? verifiedByRole,
    DateTime? verificationTimestamp,
  }) {
    return HazardVerification(
      hazardId: hazardId ?? this.hazardId,
      checklistItems: checklistItems ?? this.checklistItems,
      evidenceReviewed: evidenceReviewed ?? this.evidenceReviewed,
      isApproved: isApproved ?? this.isApproved,
      verificationNotes: verificationNotes ?? this.verificationNotes,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedByRole: verifiedByRole ?? this.verifiedByRole,
      verificationTimestamp:
          verificationTimestamp ?? this.verificationTimestamp,
    );
  }

  Map<String, dynamic> toJson() => {
    'hazardId': hazardId,
    'checklistItems': checklistItems,
    'evidenceReviewed': evidenceReviewed,
    'isApproved': isApproved,
    'verificationNotes': verificationNotes,
    'verifiedBy': verifiedBy,
    'verifiedByRole': verifiedByRole,
    'verificationTimestamp': verificationTimestamp.toIso8601String(),
  };

  factory HazardVerification.fromJson(Map<String, dynamic> json) =>
      HazardVerification(
        hazardId: json['hazardId'] as String? ?? '',
        checklistItems:
            (json['checklistItems'] as Map<String, dynamic>?)?.map(
              (key, value) => MapEntry(key, value as bool),
            ) ??
            const {},
        evidenceReviewed: json['evidenceReviewed'] as bool? ?? true,
        isApproved: json['isApproved'] as bool? ?? false,
        verificationNotes: json['verificationNotes'] as String? ?? '',
        verifiedBy: json['verifiedBy'] as String? ?? '',
        verifiedByRole: json['verifiedByRole'] as String? ?? '',
        verificationTimestamp: json['verificationTimestamp'] != null
            ? DateTime.parse(json['verificationTimestamp'] as String)
            : DateTime.now(),
      );

  @override
  List<Object?> get props => [
    hazardId,
    checklistItems,
    evidenceReviewed,
    isApproved,
    verificationNotes,
    verifiedBy,
    verifiedByRole,
    verificationTimestamp,
  ];
}

class Hazard extends Equatable {
  final String id;
  final String? code;
  final String title;
  final HazardCategory category;
  final String? siteId;
  final String? projectId;
  final String? projectName;
  final String site;
  final String workArea;
  final String exactLocation;
  final String description;
  final HazardSeverity severity;
  final HazardPriority priority;
  final List<String> immediateRisks;
  final String? workActivity;
  final String reportedBy;
  final String? reportedByEmployeeId;
  final String? reportedByPrincipalId;
  final String reportedByRole;
  final DateTime reportedAt;
  final List<String> attachments;
  final List<String> documentIds;
  final List<String> resolutionDocumentIds;
  final List<String> resolutionDocumentUrls;
  final DateTime? resolutionSubmittedAt;
  final DateTime? reviewedAt;
  final DateTime? closedAt;
  final String immediateControls;
  final bool workStoppageRequired;
  final String? assignedSiteEngineer;
  final String? assignedEngineerId;
  final DateTime? assignmentDate;
  final DateTime targetResolutionDate;
  final String? additionalRemarks;
  final String? resolutionNotes;
  final String? returnReason;
  final int returnCount;
  final String? reopenReason;
  final String? reportingDepartmentId;
  final String? reportingDepartmentName;
  final String? linkedEquipment;
  final String? floor;
  final String? zone;
  final double? gpsLat;
  final double? gpsLng;
  final DateTime? observedAt;
  final String? observedTimezone;
  final String audienceMode;
  final String? audienceDepartmentId;
  final String? audienceDepartmentName;
  final List<String> audienceEmployeeIds;
  final List<String> audienceEmployeeNames;
  final String? reviewNotes;
  final String? closureNotes;
  final String apiStatus;
  final int version;
  final HazardWorkflowStatus workflowStatus;
  final ResolutionStatus resolutionStatus;
  final VerificationStatus verificationStatus;
  final HazardResolution? resolution;
  final HazardVerification? verification;
  final List<HazardTimelineEvent> timeline;
  final bool isDraft;

  const Hazard({
    required this.id,
    this.code,
    required this.title,
    required this.category,
    this.siteId,
    this.projectId,
    this.projectName,
    required this.site,
    required this.workArea,
    required this.exactLocation,
    required this.description,
    required this.severity,
    required this.priority,
    this.immediateRisks = const [],
    this.workActivity,
    required this.reportedBy,
    this.reportedByEmployeeId,
    this.reportedByPrincipalId,
    required this.reportedByRole,
    required this.reportedAt,
    this.attachments = const [],
    this.documentIds = const [],
    this.resolutionDocumentIds = const [],
    this.resolutionDocumentUrls = const [],
    this.resolutionSubmittedAt,
    this.reviewedAt,
    this.closedAt,
    required this.immediateControls,
    this.workStoppageRequired = false,
    this.assignedSiteEngineer,
    this.assignedEngineerId,
    this.assignmentDate,
    required this.targetResolutionDate,
    this.additionalRemarks,
    this.resolutionNotes,
    this.returnReason,
    this.returnCount = 0,
    this.reopenReason,
    this.reportingDepartmentId,
    this.reportingDepartmentName,
    this.linkedEquipment,
    this.floor,
    this.zone,
    this.gpsLat,
    this.gpsLng,
    this.observedAt,
    this.observedTimezone,
    this.audienceMode = 'SITE',
    this.audienceDepartmentId,
    this.audienceDepartmentName,
    this.audienceEmployeeIds = const [],
    this.audienceEmployeeNames = const [],
    this.reviewNotes,
    this.closureNotes,
    this.apiStatus = 'OPEN',
    this.version = 0,
    this.workflowStatus = HazardWorkflowStatus.reported,
    this.resolutionStatus = ResolutionStatus.pendingAssignment,
    this.verificationStatus = VerificationStatus.notStarted,
    this.resolution,
    this.verification,
    this.timeline = const [],
    this.isDraft = false,
  });

  factory Hazard.fromApiJson(Map<String, dynamic> json) {
    final siteMap = json['site'] is Map<String, dynamic>
        ? json['site'] as Map<String, dynamic>
        : null;
    final projectMap = json['project'] is Map<String, dynamic>
        ? json['project'] as Map<String, dynamic>
        : null;
    final reportedByMap = json['reportedByEmployee'] is Map<String, dynamic>
        ? json['reportedByEmployee'] as Map<String, dynamic>
        : (json['reportedBy'] is Map<String, dynamic>
              ? json['reportedBy'] as Map<String, dynamic>
              : (json['createdBy'] is Map<String, dynamic>
                    ? json['createdBy'] as Map<String, dynamic>
                    : null));
    final assignedToMap = json['assignedToEmployee'] is Map<String, dynamic>
        ? json['assignedToEmployee'] as Map<String, dynamic>
        : null;
    final reportingDeptMap = json['reportingDepartment'] is Map<String, dynamic>
        ? json['reportingDepartment'] as Map<String, dynamic>
        : null;
    final audienceDeptMap = json['audienceDepartment'] is Map<String, dynamic>
        ? json['audienceDepartment'] as Map<String, dynamic>
        : null;
    final rawAudienceEmployees = json['audienceEmployees'] is List
        ? json['audienceEmployees'] as List<dynamic>
        : const <dynamic>[];
    final parsedAudienceEmployeeNames = rawAudienceEmployees
        .whereType<Map<String, dynamic>>()
        .map((e) => (e['displayName'] ?? e['name'] ?? '').toString().trim())
        .where((name) => name.isNotEmpty)
        .toList();
    final fallbackAudienceEmpIds = rawAudienceEmployees
        .whereType<Map<String, dynamic>>()
        .map((e) => (e['id'] ?? e['employeeId'] ?? '').toString().trim())
        .where((id) => id.isNotEmpty)
        .toList();

    final statusRaw = (json['status'] ?? 'OPEN')
        .toString()
        .toUpperCase()
        .trim();
    final workflow = HazardWorkflowStatus.fromApiStatus(statusRaw);
    final severityObj = HazardSeverity.fromString(
      (json['severity'] ?? 'MEDIUM').toString(),
    );
    final priorityObj = json['priority'] != null
        ? HazardPriority.fromString(json['priority'].toString())
        : switch (severityObj) {
            HazardSeverity.critical => HazardPriority.p1Immediate,
            HazardSeverity.high => HazardPriority.p2High,
            HazardSeverity.medium => HazardPriority.p3Normal,
            HazardSeverity.low => HazardPriority.p4Low,
          };

    final reportedAtVal =
        DateTime.tryParse(
          (json['reportedAt'] ?? json['createdAt'] ?? '').toString(),
        ) ??
        DateTime.now();

    final parsedDocs = <String>[];
    final parsedUrls = <String>[];
    final rawDocIds = json['documentIds'] ?? json['documents'];
    if (rawDocIds is List) {
      for (final d in rawDocIds) {
        if (d is String && d.isNotEmpty) {
          parsedDocs.add(d);
        } else if (d is Map<String, dynamic>) {
          final id = (d['id'] ?? d['documentId'])?.toString();
          if (id != null && id.isNotEmpty) parsedDocs.add(id);
          final url = (d['url'] ?? d['downloadUrl'])?.toString();
          if (url != null && url.isNotEmpty) parsedUrls.add(url);
        }
      }
    }
    final rawDocUrls = json['documentUrls'];
    if (rawDocUrls is List) {
      for (final u in rawDocUrls) {
        if (u is String && u.isNotEmpty) parsedUrls.add(u);
      }
    }

    final resolutionDocs = <String>[];
    final rawResDocs = json['resolutionDocumentIds'];
    if (rawResDocs is List) {
      for (final d in rawResDocs) {
        if (d is String && d.isNotEmpty) {
          resolutionDocs.add(d);
        }
      }
    }
    final resolutionDocUrls = <String>[];
    final rawResDocUrls = json['resolutionDocumentUrls'];
    if (rawResDocUrls is List) {
      for (final u in rawResDocUrls) {
        if (u is String && u.isNotEmpty) {
          resolutionDocUrls.add(u);
        }
      }
    }

    final reviewNotesVal = (json['reviewNotes'] ?? json['notes'])?.toString();
    final closureNotesVal = json['closureNotes']?.toString();
    final reporterName =
        (reportedByMap?['displayName'] ??
                reportedByMap?['name'] ??
                json['reportedByName'] ??
                (json['reportedBy'] is String ? json['reportedBy'] : null) ??
                'Safety Officer')
            .toString();
    final reporterRole =
        (reportedByMap?['roleName'] ??
                reportedByMap?['role'] ??
                json['reportedByRole'] ??
                'SAFETY')
            .toString();

    final parsedTimeline =
        (json['timeline'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(HazardTimelineEvent.fromJson)
            .toList() ??
        <HazardTimelineEvent>[
          HazardTimelineEvent(
            id: 'evt_reported',
            eventType: 'reported',
            title: 'Hazard Reported',
            description: (json['description'] ?? '').toString(),
            actorName: reporterName,
            actorRole: reporterRole,
            timestamp: reportedAtVal,
          ),
          if (reviewNotesVal != null && reviewNotesVal.isNotEmpty)
            HazardTimelineEvent(
              id: 'evt_reviewed',
              eventType: 'reviewed',
              title: statusRaw == 'MITIGATED'
                  ? 'Hazard Mitigated'
                  : 'Hazard Under Review',
              description: reviewNotesVal,
              actorName: 'Safety Reviewer',
              actorRole: 'SAFETY',
              timestamp:
                  DateTime.tryParse(
                    (json['reviewedAt'] ?? json['updatedAt'] ?? '').toString(),
                  ) ??
                  reportedAtVal,
              notes: reviewNotesVal,
            ),
          if (closureNotesVal != null && closureNotesVal.isNotEmpty)
            HazardTimelineEvent(
              id: 'evt_closed',
              eventType: 'verifiedApproved',
              title: 'Hazard Closed',
              description: closureNotesVal,
              actorName: 'Safety Reviewer',
              actorRole: 'SAFETY',
              timestamp:
                  DateTime.tryParse(
                    (json['closedAt'] ?? json['updatedAt'] ?? '').toString(),
                  ) ??
                  reportedAtVal,
              notes: closureNotesVal,
            ),
        ];

    final resolutionSt = switch (statusRaw) {
      'ACCEPTED' => ResolutionStatus.assigned,
      'IN_PROGRESS' => ResolutionStatus.workInProgress,
      'RESOLUTION_SUBMITTED' => ResolutionStatus.submitted,
      'RETURNED' => ResolutionStatus.returnedForCorrection,
      'MITIGATED' => ResolutionStatus.submitted,
      'CLOSED' => ResolutionStatus.completed,
      'UNDER_REVIEW' => ResolutionStatus.workInProgress,
      _ => ResolutionStatus.pendingAssignment,
    };

    final verificationSt = switch (statusRaw) {
      'RESOLUTION_SUBMITTED' => VerificationStatus.underVerification,
      'UNDER_REVIEW' => VerificationStatus.underVerification,
      'MITIGATED' => VerificationStatus.underVerification,
      'RETURNED' => VerificationStatus.rejected,
      'CLOSED' => VerificationStatus.approved,
      _ => VerificationStatus.notStarted,
    };

    return Hazard(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString(),
      title: json['title']?.toString() ?? '',
      category: HazardCategory.fromString((json['category'] ?? '').toString()),
      siteId: (json['siteId'] ?? siteMap?['id'])?.toString(),
      projectId: (json['projectId'] ?? projectMap?['id'])?.toString(),
      projectName: (json['projectName'] ?? projectMap?['name'])?.toString(),
      site: (json['siteName'] ?? siteMap?['name'] ?? json['siteId'] ?? 'Site')
          .toString(),
      workArea: (json['workArea'] ?? json['location'] ?? 'General Area')
          .toString(),
      exactLocation: (json['location'] ?? json['exactLocation'] ?? '')
          .toString(),
      description: json['description']?.toString() ?? '',
      severity: severityObj,
      priority: priorityObj,
      reportedBy: reporterName,
      reportedByEmployeeId:
          (json['reportedByEmployeeId'] ?? reportedByMap?['id'])?.toString(),
      reportedByPrincipalId: json['reportedByPrincipalId']?.toString(),
      reportedByRole: reporterRole,
      reportedAt: reportedAtVal,
      attachments: parsedUrls.isNotEmpty ? parsedUrls : parsedDocs,
      documentIds: parsedDocs,
      resolutionDocumentIds: resolutionDocs,
      resolutionDocumentUrls: resolutionDocUrls,
      resolutionSubmittedAt: json['resolutionSubmittedAt'] != null
          ? DateTime.tryParse(json['resolutionSubmittedAt'].toString())
          : null,
      reviewedAt: json['reviewedAt'] != null
          ? DateTime.tryParse(json['reviewedAt'].toString())
          : null,
      closedAt: json['closedAt'] != null
          ? DateTime.tryParse(json['closedAt'].toString())
          : null,
      immediateControls:
          (json['immediateControls'] ??
                  json['immediateAction'] ??
                  reviewNotesVal ??
                  'Reported on site')
              .toString(),
      assignedEngineerId: (json['assignedToEmployeeId'] ?? assignedToMap?['id'])
          ?.toString(),
      assignedSiteEngineer:
          (assignedToMap?['displayName'] ??
                  assignedToMap?['name'] ??
                  json['assignedToName'] ??
                  json['assignedToEmployeeId'])
              ?.toString(),
      assignmentDate: json['assignedAt'] != null
          ? DateTime.tryParse(json['assignedAt'].toString())
          : null,
      targetResolutionDate:
          DateTime.tryParse((json['targetResolutionDate'] ?? '').toString()) ??
          reportedAtVal.add(const Duration(days: 2)),
      additionalRemarks: json['additionalRemarks']?.toString(),
      resolutionNotes: json['resolutionNotes']?.toString(),
      returnReason: json['returnReason']?.toString(),
      returnCount: (json['returnCount'] as num?)?.toInt() ?? 0,
      reopenReason: json['reopenReason']?.toString(),
      reportingDepartmentId:
          (json['reportingDepartmentId'] ?? reportingDeptMap?['id'])
              ?.toString(),
      reportingDepartmentName: reportingDeptMap?['name']?.toString(),
      linkedEquipment: json['linkedEquipment']?.toString(),
      workActivity: json['workActivity']?.toString(),
      floor: json['floor']?.toString(),
      zone: json['zone']?.toString(),
      gpsLat: double.tryParse((json['gpsLat'] ?? '').toString()),
      gpsLng: double.tryParse((json['gpsLng'] ?? '').toString()),
      observedTimezone: json['observedTimezone']?.toString(),
      audienceMode:
          (json['audienceMode'] ??
                  (json['audience'] is Map
                      ? (json['audience'] as Map)['mode']
                      : null) ??
                  'SITE')
              .toString(),
      audienceDepartmentId:
          (json['audienceDepartmentId'] ??
                  audienceDeptMap?['id'] ??
                  (json['audience'] is Map
                      ? (json['audience'] as Map)['departmentId']
                      : null))
              ?.toString(),
      audienceDepartmentName: audienceDeptMap?['name']?.toString(),
      audienceEmployeeIds: (() {
        final rawIds =
            (json['audienceEmployeeIds'] ??
                    (json['audience'] is Map
                        ? (json['audience'] as Map)['employeeIds']
                        : null))
                as List<dynamic>?;
        final parsed =
            rawIds
                ?.map((e) => e.toString())
                .where((e) => e.isNotEmpty)
                .toList() ??
            const <String>[];
        return parsed.isNotEmpty ? parsed : fallbackAudienceEmpIds;
      })(),
      audienceEmployeeNames: parsedAudienceEmployeeNames,
      reviewNotes: reviewNotesVal,
      closureNotes: closureNotesVal,
      apiStatus: statusRaw,
      version: (json['version'] as num?)?.toInt() ?? 0,
      workflowStatus: workflow,
      resolutionStatus: resolutionSt,
      verificationStatus: verificationSt,
      timeline: parsedTimeline,
    );
  }

  bool get isOverdue {
    if (workflowStatus == HazardWorkflowStatus.closed) return false;
    return DateTime.now().isAfter(targetResolutionDate);
  }

  bool get isResolved =>
      workflowStatus == HazardWorkflowStatus.resolutionSubmitted ||
      workflowStatus == HazardWorkflowStatus.underVerification ||
      workflowStatus == HazardWorkflowStatus.closed;

  String get displayCode =>
      (code != null && code!.trim().isNotEmpty) ? code! : id;

  String get displayStatusLabel {
    switch (apiStatus.toUpperCase().trim()) {
      case 'OPEN':
        return 'Open';
      case 'ACCEPTED':
        return 'Accepted';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'RESOLUTION_SUBMITTED':
        return 'Resolution Submitted';
      case 'RETURNED':
        return 'Returned';
      case 'CLOSED':
        return 'Closed';
      case 'UNDER_REVIEW':
        return 'Under Review';
      case 'MITIGATED':
        return 'Mitigated';
      default:
        return workflowStatus.label;
    }
  }

  bool get isClosed => workflowStatus == HazardWorkflowStatus.closed;

  bool isCreatedBy({String? employeeId, String? principalId}) {
    final empId = (employeeId ?? '').trim();
    final userId = (principalId ?? '').trim();
    return (empId.isNotEmpty && (reportedByEmployeeId ?? '').trim() == empId) ||
        (userId.isNotEmpty && (reportedByPrincipalId ?? '').trim() == userId);
  }

  Hazard copyWith({
    String? id,
    String? code,
    String? title,
    HazardCategory? category,
    String? siteId,
    String? projectId,
    String? site,
    String? workArea,
    String? exactLocation,
    String? description,
    HazardSeverity? severity,
    HazardPriority? priority,
    List<String>? immediateRisks,
    String? workActivity,
    String? reportedBy,
    String? reportedByRole,
    DateTime? reportedAt,
    List<String>? attachments,
    List<String>? documentIds,
    List<String>? resolutionDocumentIds,
    String? immediateControls,
    bool? workStoppageRequired,
    String? assignedSiteEngineer,
    String? assignedEngineerId,
    DateTime? assignmentDate,
    DateTime? targetResolutionDate,
    String? additionalRemarks,
    String? resolutionNotes,
    String? returnReason,
    int? returnCount,
    String? reopenReason,
    String? reviewNotes,
    String? closureNotes,
    String? apiStatus,
    int? version,
    HazardWorkflowStatus? workflowStatus,
    ResolutionStatus? resolutionStatus,
    VerificationStatus? verificationStatus,
    HazardResolution? resolution,
    HazardVerification? verification,
    List<HazardTimelineEvent>? timeline,
    bool? isDraft,
    bool clearAssignedEngineer = false,
  }) {
    return Hazard(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      category: category ?? this.category,
      siteId: siteId ?? this.siteId,
      projectId: projectId ?? this.projectId,
      site: site ?? this.site,
      workArea: workArea ?? this.workArea,
      exactLocation: exactLocation ?? this.exactLocation,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      priority: priority ?? this.priority,
      immediateRisks: immediateRisks ?? this.immediateRisks,
      workActivity: workActivity ?? this.workActivity,
      reportedBy: reportedBy ?? this.reportedBy,
      reportedByRole: reportedByRole ?? this.reportedByRole,
      reportedAt: reportedAt ?? this.reportedAt,
      attachments: attachments ?? this.attachments,
      documentIds: documentIds ?? this.documentIds,
      resolutionDocumentIds:
          resolutionDocumentIds ?? this.resolutionDocumentIds,
      immediateControls: immediateControls ?? this.immediateControls,
      workStoppageRequired: workStoppageRequired ?? this.workStoppageRequired,
      assignedSiteEngineer: clearAssignedEngineer
          ? null
          : (assignedSiteEngineer ?? this.assignedSiteEngineer),
      assignedEngineerId: clearAssignedEngineer
          ? null
          : (assignedEngineerId ?? this.assignedEngineerId),
      assignmentDate: assignmentDate ?? this.assignmentDate,
      targetResolutionDate: targetResolutionDate ?? this.targetResolutionDate,
      additionalRemarks: additionalRemarks ?? this.additionalRemarks,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      returnReason: returnReason ?? this.returnReason,
      returnCount: returnCount ?? this.returnCount,
      reopenReason: reopenReason ?? this.reopenReason,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      closureNotes: closureNotes ?? this.closureNotes,
      apiStatus: apiStatus ?? this.apiStatus,
      version: version ?? this.version,
      workflowStatus: workflowStatus ?? this.workflowStatus,
      resolutionStatus: resolutionStatus ?? this.resolutionStatus,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      resolution: resolution ?? this.resolution,
      verification: verification ?? this.verification,
      timeline: timeline ?? this.timeline,
      isDraft: isDraft ?? this.isDraft,
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    title,
    category,
    siteId,
    projectId,
    site,
    workArea,
    exactLocation,
    description,
    severity,
    priority,
    immediateRisks,
    workActivity,
    reportedBy,
    reportedByRole,
    reportedAt,
    attachments,
    documentIds,
    resolutionDocumentIds,
    immediateControls,
    workStoppageRequired,
    assignedSiteEngineer,
    assignedEngineerId,
    assignmentDate,
    targetResolutionDate,
    additionalRemarks,
    resolutionNotes,
    returnReason,
    returnCount,
    reopenReason,
    reviewNotes,
    closureNotes,
    apiStatus,
    version,
    workflowStatus,
    resolutionStatus,
    verificationStatus,
    resolution,
    verification,
    timeline,
    isDraft,
  ];
}
