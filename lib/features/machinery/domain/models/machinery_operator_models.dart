import 'package:equatable/equatable.dart';

enum OperatorEligibilityStatus {
  active('ACTIVE', 'Active'),
  inactive('INACTIVE', 'Inactive');

  final String apiValue;
  final String label;

  const OperatorEligibilityStatus(this.apiValue, this.label);

  static OperatorEligibilityStatus fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return OperatorEligibilityStatus.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => OperatorEligibilityStatus.active,
    );
  }
}

enum OperatorEngagementType {
  directEmployee('DIRECT_EMPLOYEE', 'Direct Employee'),
  contractorWorker('CONTRACTOR_WORKER', 'Contractor Worker'),
  dailyWage('DAILY_WAGE', 'Daily Wage'),
  apprentice('APPRENTICE', 'Apprentice'),
  consultant('CONSULTANT', 'Consultant'),
  other('OTHER', 'Other');

  final String apiValue;
  final String label;

  const OperatorEngagementType(this.apiValue, this.label);

  static OperatorEngagementType fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return OperatorEngagementType.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => OperatorEngagementType.dailyWage,
    );
  }
}

enum OperatorSourceKind {
  companyEmployed('COMPANY_EMPLOYED', 'Company Employed'),
  independentHire('INDEPENDENT_HIRE', 'Independent Hire'),
  contractorSupplied('CONTRACTOR_SUPPLIED', 'Contractor Supplied'),
  machineSupplied('MACHINE_SUPPLIED', 'Machine Supplied');

  final String apiValue;
  final String label;

  const OperatorSourceKind(this.apiValue, this.label);

  static OperatorSourceKind fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return OperatorSourceKind.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => OperatorSourceKind.independentHire,
    );
  }
}

class OperatorEngagementRecord extends Equatable {
  final String id;
  final String sourceKind;
  final String status;
  final String? contractorId;
  final String? contractorCode;
  final String? contractorName;
  final String? providerId;
  final String? providerCode;
  final String? machineId;
  final String? machineCode;
  final String? managingDepartmentId;
  final String? managingDepartmentName;
  final String? siteId;
  final String? siteCode;
  final String? siteName;
  final String? engagementStartDate;
  final String? engagementEndDate;
  final String? remarks;
  final String? closedAt;
  final String? closeReason;

  const OperatorEngagementRecord({
    required this.id,
    required this.sourceKind,
    this.status = 'OPEN',
    this.contractorId,
    this.contractorCode,
    this.contractorName,
    this.providerId,
    this.providerCode,
    this.machineId,
    this.machineCode,
    this.managingDepartmentId,
    this.managingDepartmentName,
    this.siteId,
    this.siteCode,
    this.siteName,
    this.engagementStartDate,
    this.engagementEndDate,
    this.remarks,
    this.closedAt,
    this.closeReason,
  });

  factory OperatorEngagementRecord.fromJson(Map<String, dynamic> json) {
    return OperatorEngagementRecord(
      id: (json['id'] ?? '').toString(),
      sourceKind: (json['sourceKind'] ?? '').toString(),
      status: (json['status'] ?? 'OPEN').toString(),
      contractorId: json['contractorId']?.toString(),
      contractorCode: json['contractorCode']?.toString(),
      contractorName: json['contractorName']?.toString(),
      providerId: json['providerId']?.toString(),
      providerCode: json['providerCode']?.toString(),
      machineId: json['machineId']?.toString(),
      machineCode: json['machineCode']?.toString(),
      managingDepartmentId: json['managingDepartmentId']?.toString(),
      managingDepartmentName: json['managingDepartmentName']?.toString(),
      siteId: json['siteId']?.toString(),
      siteCode: json['siteCode']?.toString(),
      siteName: json['siteName']?.toString(),
      engagementStartDate: json['engagementStartDate']?.toString(),
      engagementEndDate: json['engagementEndDate']?.toString(),
      remarks: json['remarks']?.toString(),
      closedAt: json['closedAt']?.toString(),
      closeReason: json['closeReason']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        sourceKind,
        status,
        contractorId,
        contractorCode,
        machineId,
        machineCode,
        siteId,
        siteCode,
        engagementStartDate,
        engagementEndDate,
        closedAt,
      ];
}

class OperatorSiteSuspension extends Equatable {
  final String id;
  final String? siteId;
  final String? siteName;
  final String? reason;
  final String? liftReason;
  final String? suspendedAt;
  final String? liftedAt;
  final bool isActive;

  const OperatorSiteSuspension({
    required this.id,
    this.siteId,
    this.siteName,
    this.reason,
    this.liftReason,
    this.suspendedAt,
    this.liftedAt,
    this.isActive = true,
  });

  factory OperatorSiteSuspension.fromJson(Map<String, dynamic> json) {
    final site = json['site'] as Map<String, dynamic>?;
    final status = (json['status'] ?? '').toString().toUpperCase();
    final liftedAt = json['liftedAt']?.toString();
    return OperatorSiteSuspension(
      id: (json['id'] ?? json['suspensionId'] ?? '').toString(),
      siteId: (json['siteId'] ?? site?['id'])?.toString(),
      siteName: (json['siteName'] ?? site?['name'])?.toString(),
      reason: json['reason']?.toString(),
      liftReason: json['liftReason']?.toString(),
      suspendedAt: json['suspendedAt']?.toString(),
      liftedAt: liftedAt,
      isActive: json['isActive'] as bool? ??
          (status.isNotEmpty ? status == 'OPEN' : liftedAt == null),
    );
  }

  @override
  List<Object?> get props => [
        id,
        siteId,
        siteName,
        reason,
        liftReason,
        suspendedAt,
        liftedAt,
        isActive,
      ];
}

class OperatorDocumentItem extends Equatable {
  final String id;
  final String documentId;
  final String documentType;
  final String? title;
  final String? documentNumber;
  final String? issuingAuthority;
  final String? issueDate;
  final String? expiryDate;
  final String? verificationStatus;
  final String? url;
  final String? originalFileName;
  final String? contentType;
  final int? sizeBytes;
  final String? createdAt;

  const OperatorDocumentItem({
    required this.id,
    required this.documentId,
    required this.documentType,
    this.title,
    this.documentNumber,
    this.issuingAuthority,
    this.issueDate,
    this.expiryDate,
    this.verificationStatus,
    this.url,
    this.originalFileName,
    this.contentType,
    this.sizeBytes,
    this.createdAt,
  });

  factory OperatorDocumentItem.fromJson(Map<String, dynamic> json) {
    return OperatorDocumentItem(
      id: (json['id'] ?? '').toString(),
      documentId: (json['documentId'] ?? '').toString(),
      documentType: (json['documentType'] ?? 'OTHER').toString(),
      title: json['title']?.toString(),
      documentNumber: json['documentNumber']?.toString(),
      issuingAuthority: json['issuingAuthority']?.toString(),
      issueDate: json['issueDate']?.toString(),
      expiryDate: json['expiryDate']?.toString(),
      verificationStatus: json['verificationStatus']?.toString(),
      url: json['url']?.toString(),
      originalFileName: json['originalFileName']?.toString(),
      contentType: json['contentType']?.toString(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
      createdAt: json['createdAt']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        documentId,
        documentType,
        title,
        documentNumber,
        verificationStatus,
        url,
      ];
}

class MachineryOperatorRecord extends Equatable {
  final String employeeId;
  final String? employeeCode;
  final String displayName;
  final String? designation;
  final String? tradeCategory;
  final String? engagementType;
  final String? workerClass;
  final bool managedWorker;
  final bool loginCapable;
  final String? tier;
  final String? sourceKind;
  final String? joiningDate;
  final String? contactPhone;
  final String? contactEmail;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? dateOfBirth;
  final String? currentAddress;
  final String? permanentAddress;
  final String? profilePhotoDocumentId;
  final String? profilePhotoUrl;
  final String? experienceStartDate;
  final String? qualificationStatus;
  final int? pendingCount;
  final String? notes;
  final OperatorEligibilityStatus eligibility;
  final int version;
  final List<String> suspendedSiteIds;
  final OperatorEngagementRecord? currentEngagement;
  final List<OperatorSiteSuspension> suspensions;
  final List<OperatorDocumentItem> documents;

  const MachineryOperatorRecord({
    required this.employeeId,
    this.employeeCode,
    required this.displayName,
    this.designation,
    this.tradeCategory,
    this.engagementType,
    this.workerClass,
    this.managedWorker = false,
    this.loginCapable = false,
    this.tier,
    this.sourceKind,
    this.joiningDate,
    this.contactPhone,
    this.contactEmail,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.dateOfBirth,
    this.currentAddress,
    this.permanentAddress,
    this.profilePhotoDocumentId,
    this.profilePhotoUrl,
    this.experienceStartDate,
    this.qualificationStatus,
    this.pendingCount,
    this.notes,
    this.eligibility = OperatorEligibilityStatus.active,
    this.version = 0,
    this.suspendedSiteIds = const [],
    this.currentEngagement,
    this.suspensions = const [],
    this.documents = const [],
  });

  factory MachineryOperatorRecord.fromJson(Map<String, dynamic> json) {
    final emp = json['employee'] as Map<String, dynamic>?;
    final profile = json['profile'] as Map<String, dynamic>?;
    final engagement = json['engagement'] as Map<String, dynamic>?;
    final map = json['operator'] is Map<String, dynamic>
        ? json['operator'] as Map<String, dynamic>
        : (profile ?? json);

    final rawSuspensions = map['suspensions'] as List? ?? json['suspensions'] as List?;
    final suspensions = (rawSuspensions ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(OperatorSiteSuspension.fromJson)
        .toList();

    final rawSuspendedSiteIds =
        map['suspendedSiteIds'] as List? ?? json['suspendedSiteIds'] as List?;
    final suspendedSiteIds = (rawSuspendedSiteIds ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();

    final rawEngagement =
        map['currentEngagement'] ?? json['currentEngagement'] ?? engagement;
    final parsedEngagement = rawEngagement is Map<String, dynamic>
        ? OperatorEngagementRecord.fromJson(rawEngagement)
        : null;

    final rawDocs = map['documents'] as List? ?? json['documents'] as List?;
    final documents = (rawDocs ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(OperatorDocumentItem.fromJson)
        .toList();

    final empId = (map['employeeId'] ??
            emp?['id'] ??
            json['employeeId'] ??
            map['id'] ??
            '')
        .toString();
    final name = (map['displayName'] ??
            emp?['displayName'] ??
            map['name'] ??
            emp?['name'] ??
            map['employeeCode'] ??
            emp?['employeeCode'] ??
            empId)
        .toString();

    return MachineryOperatorRecord(
      employeeId: empId,
      employeeCode:
          (map['employeeCode'] ?? emp?['employeeCode'])?.toString(),
      displayName: name,
      designation: (map['designation'] ?? emp?['designation'])?.toString(),
      tradeCategory:
          (map['tradeCategory'] ?? emp?['tradeCategory'])?.toString(),
      engagementType:
          (map['engagementType'] ?? emp?['engagementType'])?.toString(),
      workerClass: (map['workerClass'] ?? emp?['workerClass'])?.toString(),
      managedWorker: map['managedWorker'] as bool? ??
          (map['workerClass']?.toString() == 'MANAGED_WORKER' ||
              emp?['workerClass']?.toString() == 'MANAGED_WORKER'),
      loginCapable:
          map['loginCapable'] as bool? ?? emp?['loginCapable'] as bool? ?? false,
      tier: map['tier']?.toString(),
      sourceKind:
          (map['sourceKind'] ?? parsedEngagement?.sourceKind)?.toString(),
      joiningDate: (map['joiningDate'] ?? emp?['joiningDate'])?.toString(),
      contactPhone: (map['contactPhone'] ?? emp?['contactPhone'])?.toString(),
      contactEmail: (map['contactEmail'] ?? emp?['contactEmail'])?.toString(),
      emergencyContactName: map['emergencyContactName']?.toString(),
      emergencyContactPhone: map['emergencyContactPhone']?.toString(),
      dateOfBirth: map['dateOfBirth']?.toString(),
      currentAddress: map['currentAddress']?.toString(),
      permanentAddress: map['permanentAddress']?.toString(),
      profilePhotoDocumentId: map['profilePhotoDocumentId']?.toString(),
      profilePhotoUrl: (map['profilePhotoUrl'] ?? map['photoUrl'])?.toString(),
      experienceStartDate: map['experienceStartDate']?.toString(),
      qualificationStatus: (map['qualificationStatus'] ??
              json['qualificationStatus'])
          ?.toString(),
      pendingCount: ((map['pendingCount'] ?? json['pendingCount']) as num?)
          ?.toInt(),
      notes: map['notes']?.toString(),
      eligibility: OperatorEligibilityStatus.fromApi(
        (map['eligibility'] ?? json['eligibility'])?.toString(),
      ),
      version: (map['version'] as num?)?.toInt() ?? 0,
      suspendedSiteIds: suspendedSiteIds,
      currentEngagement: parsedEngagement,
      suspensions: suspensions,
      documents: documents,
    );
  }

  @override
  List<Object?> get props => [
        employeeId,
        employeeCode,
        displayName,
        designation,
        engagementType,
        workerClass,
        managedWorker,
        sourceKind,
        qualificationStatus,
        pendingCount,
        eligibility,
        version,
        suspendedSiteIds,
        currentEngagement,
        suspensions,
        documents,
      ];
}

class MachineryOperatorPage extends Equatable {
  final List<MachineryOperatorRecord> items;
  final String? nextCursor;

  const MachineryOperatorPage({
    required this.items,
    this.nextCursor,
  });

  @override
  List<Object?> get props => [items, nextCursor];
}

class MachineryOperatorHistoryEvent extends Equatable {
  final String id;
  final String eventType;
  final String? allocationCode;
  final String? machineCode;
  final String? machineName;
  final String? status;
  final String? reservedStartAt;
  final String? reservedEndAt;
  final String? workStartedAt;
  final String? workFinishedAt;
  final String? returnedAt;
  final String? returnConfirmedAt;
  final String? message;
  final String? actorName;
  final String? actorEmployeeCode;
  final String createdAt;

  const MachineryOperatorHistoryEvent({
    required this.id,
    required this.eventType,
    this.allocationCode,
    this.machineCode,
    this.machineName,
    this.status,
    this.reservedStartAt,
    this.reservedEndAt,
    this.workStartedAt,
    this.workFinishedAt,
    this.returnedAt,
    this.returnConfirmedAt,
    this.message,
    this.actorName,
    this.actorEmployeeCode,
    required this.createdAt,
  });

  factory MachineryOperatorHistoryEvent.fromJson(Map<String, dynamic> json) {
    final actor = json['actor'] as Map<String, dynamic>?;
    final payload = json['payload'] as Map<String, dynamic>?;
    final allocCode = json['allocationCode']?.toString();
    final mCode = json['machineCode']?.toString();
    final mName = json['machineName']?.toString();
    final status = json['status']?.toString();

    final eventType = (json['eventType'] ??
            json['type'] ??
            json['action'] ??
            (allocCode != null ? 'ALLOCATION $allocCode' : 'EVENT'))
        .toString();

    return MachineryOperatorHistoryEvent(
      id: (json['id'] ?? json['allocationId'] ?? '').toString(),
      eventType: eventType,
      allocationCode: allocCode,
      machineCode: mCode,
      machineName: mName,
      status: status,
      reservedStartAt: json['reservedStartAt']?.toString(),
      reservedEndAt: json['reservedEndAt']?.toString(),
      workStartedAt: json['workStartedAt']?.toString(),
      workFinishedAt: json['workFinishedAt']?.toString(),
      returnedAt: json['returnedAt']?.toString(),
      returnConfirmedAt: json['returnConfirmedAt']?.toString(),
      message: (json['message'] ??
              json['reason'] ??
              json['note'] ??
              payload?['reason'] ??
              payload?['eligibility'] ??
              (mCode != null
                  ? '$mCode${mName != null ? ' • $mName' : ''}${status != null ? ' ($status)' : ''}'
                  : null))
          ?.toString(),
      actorName: (json['actorName'] ?? actor?['displayName'])?.toString(),
      actorEmployeeCode: actor?['employeeCode']?.toString(),
      createdAt: (json['createdAt'] ??
              json['occurredAt'] ??
              json['workStartedAt'] ??
              json['reservedStartAt'] ??
              '')
          .toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        eventType,
        allocationCode,
        machineCode,
        status,
        message,
        createdAt,
      ];
}

class OperatorWorkSegment extends Equatable {
  final String start;
  final String? end;
  final bool provisional;
  final bool evidenceIncomplete;
  final int minutes;

  const OperatorWorkSegment({
    required this.start,
    this.end,
    this.provisional = false,
    this.evidenceIncomplete = false,
    this.minutes = 0,
  });

  factory OperatorWorkSegment.fromJson(Map<String, dynamic> json) {
    return OperatorWorkSegment(
      start: (json['start'] ?? '').toString(),
      end: json['end']?.toString(),
      provisional: json['provisional'] as bool? ?? false,
      evidenceIncomplete: json['evidenceIncomplete'] as bool? ?? false,
      minutes: (json['minutes'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [start, end, provisional, evidenceIncomplete, minutes];
}

class OperatorWorkHistoryItem extends Equatable {
  final String allocationId;
  final String allocationCode;
  final String allocationStatus;
  final String? machineCode;
  final String? machineName;
  final String? siteCode;
  final String? workStartedAt;
  final String? workFinishedAt;
  final int recordedMinutes;
  final int provisionalMinutes;
  final int plannedMinutes;
  final String? engineHoursPreWork;
  final String? engineHoursCompletion;
  final num? engineHoursDelta;
  final List<OperatorWorkSegment> workSegments;
  final List<String> conflicts;

  const OperatorWorkHistoryItem({
    required this.allocationId,
    required this.allocationCode,
    required this.allocationStatus,
    this.machineCode,
    this.machineName,
    this.siteCode,
    this.workStartedAt,
    this.workFinishedAt,
    this.recordedMinutes = 0,
    this.provisionalMinutes = 0,
    this.plannedMinutes = 0,
    this.engineHoursPreWork,
    this.engineHoursCompletion,
    this.engineHoursDelta,
    this.workSegments = const [],
    this.conflicts = const [],
  });

  factory OperatorWorkHistoryItem.fromJson(Map<String, dynamic> json) {
    final meter = json['engineHourMeter'] as Map<String, dynamic>?;
    final rawSegments = json['workSegments'] as List? ?? const [];
    final rawConflicts = json['conflicts'] as List? ?? const [];
    return OperatorWorkHistoryItem(
      allocationId: (json['allocationId'] ?? '').toString(),
      allocationCode: (json['allocationCode'] ?? '').toString(),
      allocationStatus: (json['allocationStatus'] ?? '').toString(),
      machineCode: json['machineCode']?.toString(),
      machineName: json['machineName']?.toString(),
      siteCode: json['siteCode']?.toString(),
      workStartedAt: json['workStartedAt']?.toString(),
      workFinishedAt: json['workFinishedAt']?.toString(),
      recordedMinutes: (json['recordedMinutes'] as num?)?.toInt() ?? 0,
      provisionalMinutes: (json['provisionalMinutes'] as num?)?.toInt() ?? 0,
      plannedMinutes: (json['plannedMinutes'] as num?)?.toInt() ?? 0,
      engineHoursPreWork: meter?['preWork']?.toString(),
      engineHoursCompletion: meter?['completion']?.toString(),
      engineHoursDelta: meter?['engineHours'] as num?,
      workSegments: rawSegments
          .whereType<Map<String, dynamic>>()
          .map(OperatorWorkSegment.fromJson)
          .toList(),
      conflicts: rawConflicts
          .map((e) => e is Map<String, dynamic>
              ? (e['type'] ?? e['code'] ?? e['message'] ?? e.toString())
                  .toString()
              : e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        allocationId,
        allocationCode,
        allocationStatus,
        recordedMinutes,
        provisionalMinutes,
        plannedMinutes,
        workSegments,
        conflicts,
      ];
}

class OperatorWorkSummaryDay extends Equatable {
  final String date;
  final String? siteId;
  final String? siteCode;
  final int recordedMinutes;
  final int provisionalMinutes;
  final String status;
  final bool evidenceIncomplete;

  const OperatorWorkSummaryDay({
    required this.date,
    this.siteId,
    this.siteCode,
    this.recordedMinutes = 0,
    this.provisionalMinutes = 0,
    this.status = 'WORKED',
    this.evidenceIncomplete = false,
  });

  factory OperatorWorkSummaryDay.fromJson(Map<String, dynamic> json) {
    return OperatorWorkSummaryDay(
      date: (json['date'] ?? '').toString(),
      siteId: json['siteId']?.toString(),
      siteCode: json['siteCode']?.toString(),
      recordedMinutes: (json['recordedMinutes'] as num?)?.toInt() ?? 0,
      provisionalMinutes: (json['provisionalMinutes'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? 'NO_RECORDED_WORK').toString(),
      evidenceIncomplete: json['evidenceIncomplete'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [date, siteId, recordedMinutes, status];
}

class OperatorWorkSummary extends Equatable {
  final String operatorEmployeeId;
  final String from;
  final String to;
  final List<OperatorWorkSummaryDay> items;
  final int totalRecordedMinutes;
  final int totalProvisionalMinutes;
  final int daysWorked;
  final int daysNoRecordedWork;
  final int allocationCount;
  final String? notAttendanceNote;
  final String? basis;
  final List<String> conflicts;

  const OperatorWorkSummary({
    required this.operatorEmployeeId,
    required this.from,
    required this.to,
    this.items = const [],
    this.totalRecordedMinutes = 0,
    this.totalProvisionalMinutes = 0,
    this.daysWorked = 0,
    this.daysNoRecordedWork = 0,
    this.allocationCount = 0,
    this.notAttendanceNote,
    this.basis,
    this.conflicts = const [],
  });

  factory OperatorWorkSummary.fromJson(Map<String, dynamic> json) {
    final totals = json['totals'] as Map<String, dynamic>? ?? const {};
    final rawItems = json['items'] as List? ?? const [];
    final rawConflicts = json['conflicts'] as List? ?? const [];
    return OperatorWorkSummary(
      operatorEmployeeId: (json['operatorEmployeeId'] ?? '').toString(),
      from: (json['from'] ?? '').toString(),
      to: (json['to'] ?? '').toString(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OperatorWorkSummaryDay.fromJson)
          .toList(),
      totalRecordedMinutes: (totals['recordedMinutes'] as num?)?.toInt() ?? 0,
      totalProvisionalMinutes:
          (totals['provisionalMinutes'] as num?)?.toInt() ?? 0,
      daysWorked: (totals['daysWorked'] as num?)?.toInt() ?? 0,
      daysNoRecordedWork:
          (totals['daysNoRecordedWork'] as num?)?.toInt() ?? 0,
      allocationCount: (totals['allocationCount'] as num?)?.toInt() ?? 0,
      notAttendanceNote: json['notAttendanceNote']?.toString(),
      basis: json['basis']?.toString(),
      conflicts: rawConflicts
          .map((e) => e is Map<String, dynamic>
              ? (e['type'] ?? e['code'] ?? e['message'] ?? e.toString())
                  .toString()
              : e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        operatorEmployeeId,
        from,
        to,
        items,
        totalRecordedMinutes,
        daysWorked,
      ];
}
