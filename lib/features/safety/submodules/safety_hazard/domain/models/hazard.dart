import 'package:equatable/equatable.dart';

enum HazardSeverity {
  critical('Critical', 4),
  high('High', 3),
  medium('Medium', 2),
  low('Low', 1);

  final String label;
  final int level;
  const HazardSeverity(this.label, this.level);

  static HazardSeverity fromString(String val) {
    return HazardSeverity.values.firstWhere(
      (s) => s.name.toLowerCase() == val.toLowerCase() || s.label.toLowerCase() == val.toLowerCase(),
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
      (p) => p.name.toLowerCase() == val.toLowerCase() || p.label.toLowerCase() == val.toLowerCase(),
      orElse: () => HazardPriority.p3Normal,
    );
  }
}

enum HazardCategory {
  workingAtHeight('Working at Height'),
  electricalSafety('Electrical Safety'),
  scaffoldingDefect('Scaffolding Defect'),
  excavationTrenching('Excavation & Trenching'),
  heavyMachinery('Heavy Machinery & Plant'),
  fireHazard('Fire & Explosion'),
  ppeViolation('PPE Non-Compliance'),
  chemicalHazard('Chemical & Hazardous Substances'),
  materialHandling('Material Handling & Rigging'),
  housekeeping('Housekeeping & Slip/Trip');

  final String label;
  const HazardCategory(this.label);

  static HazardCategory fromString(String val) {
    return HazardCategory.values.firstWhere(
      (c) => c.name.toLowerCase() == val.toLowerCase() || c.label.toLowerCase() == val.toLowerCase(),
      orElse: () => HazardCategory.workingAtHeight,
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

  static HazardWorkflowStatus fromString(String val) {
    return HazardWorkflowStatus.values.firstWhere(
      (s) => s.name.toLowerCase() == val.toLowerCase() || s.label.toLowerCase() == val.toLowerCase(),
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
      (r) => r.name.toLowerCase() == val.toLowerCase() || r.label.toLowerCase() == val.toLowerCase(),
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
      (v) => v.name.toLowerCase() == val.toLowerCase() || v.label.toLowerCase() == val.toLowerCase(),
      orElse: () => VerificationStatus.notStarted,
    );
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
      };

  factory HazardTimelineEvent.fromJson(Map<String, dynamic> json) =>
      HazardTimelineEvent(
        id: json['id'] as String? ?? '',
        eventType: json['eventType'] as String? ?? 'info',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        actorName: json['actorName'] as String? ?? '',
        actorRole: json['actorRole'] as String? ?? '',
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now(),
        notes: json['notes'] as String?,
        attachments: (json['attachments'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
      );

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
        beforePhotos: (json['beforePhotos'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        afterPhotos: (json['afterPhotos'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        completionDate: json['completionDate'] != null
            ? DateTime.parse(json['completionDate'] as String)
            : DateTime.now(),
        submittedBy: json['submittedBy'] as String? ?? '',
        submittedByRole: json['submittedByRole'] as String? ?? '',
        supportingDocuments: (json['supportingDocuments'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        returnToWorkRequested:
            json['returnToWorkRequested'] as bool? ?? false,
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
        checklistItems: (json['checklistItems'] as Map<String, dynamic>?)?.map(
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
  final String title;
  final HazardCategory category;
  final String site;
  final String workArea;
  final String exactLocation;
  final String description;
  final HazardSeverity severity;
  final HazardPriority priority;
  final List<String> immediateRisks;
  final String? workActivity;
  final String reportedBy;
  final String reportedByRole;
  final DateTime reportedAt;
  final List<String> attachments;
  final String immediateControls;
  final bool workStoppageRequired;
  final String? assignedSiteEngineer;
  final String? assignedEngineerId;
  final DateTime? assignmentDate;
  final DateTime targetResolutionDate;
  final String? additionalRemarks;
  final HazardWorkflowStatus workflowStatus;
  final ResolutionStatus resolutionStatus;
  final VerificationStatus verificationStatus;
  final HazardResolution? resolution;
  final HazardVerification? verification;
  final List<HazardTimelineEvent> timeline;
  final bool isDraft;

  const Hazard({
    required this.id,
    required this.title,
    required this.category,
    required this.site,
    required this.workArea,
    required this.exactLocation,
    required this.description,
    required this.severity,
    required this.priority,
    this.immediateRisks = const [],
    this.workActivity,
    required this.reportedBy,
    required this.reportedByRole,
    required this.reportedAt,
    this.attachments = const [],
    required this.immediateControls,
    this.workStoppageRequired = false,
    this.assignedSiteEngineer,
    this.assignedEngineerId,
    this.assignmentDate,
    required this.targetResolutionDate,
    this.additionalRemarks,
    this.workflowStatus = HazardWorkflowStatus.reported,
    this.resolutionStatus = ResolutionStatus.pendingAssignment,
    this.verificationStatus = VerificationStatus.notStarted,
    this.resolution,
    this.verification,
    this.timeline = const [],
    this.isDraft = false,
  });

  bool get isOverdue {
    if (workflowStatus == HazardWorkflowStatus.closed) return false;
    return DateTime.now().isAfter(targetResolutionDate);
  }

  bool get isResolved =>
      workflowStatus == HazardWorkflowStatus.resolutionSubmitted ||
      workflowStatus == HazardWorkflowStatus.underVerification ||
      workflowStatus == HazardWorkflowStatus.closed;

  bool get isClosed => workflowStatus == HazardWorkflowStatus.closed;

  Hazard copyWith({
    String? id,
    String? title,
    HazardCategory? category,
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
    String? immediateControls,
    bool? workStoppageRequired,
    String? assignedSiteEngineer,
    String? assignedEngineerId,
    DateTime? assignmentDate,
    DateTime? targetResolutionDate,
    String? additionalRemarks,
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
      title: title ?? this.title,
      category: category ?? this.category,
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
        title,
        category,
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
        immediateControls,
        workStoppageRequired,
        assignedSiteEngineer,
        assignedEngineerId,
        assignmentDate,
        targetResolutionDate,
        additionalRemarks,
        workflowStatus,
        resolutionStatus,
        verificationStatus,
        resolution,
        verification,
        timeline,
        isDraft,
      ];
}
