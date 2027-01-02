import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';

enum MachineryRequestStatus {
  draft('DRAFT', 'Draft'),
  submitted('SUBMITTED', 'Submitted'),
  underReview('UNDER_REVIEW', 'Under Review'),
  onHold('ON_HOLD', 'On Hold'),
  clarificationRequired('CLARIFICATION_REQUIRED', 'Clarification Needed'),
  alternativeProposed('ALTERNATIVE_PROPOSED', 'Alternative Proposed'),
  accepted('ACCEPTED', 'Accepted'),
  rejected('REJECTED', 'Rejected'),
  cancelled('CANCELLED', 'Cancelled');

  final String apiValue;
  final String label;

  const MachineryRequestStatus(this.apiValue, this.label);

  static MachineryRequestStatus fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineryRequestStatus.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineryRequestStatus.submitted,
    );
  }
}

enum MachineryRequestPriority {
  low('LOW', 'Low'),
  normal('NORMAL', 'Normal'),
  high('HIGH', 'High'),
  urgent('URGENT', 'Urgent');

  final String apiValue;
  final String label;

  const MachineryRequestPriority(this.apiValue, this.label);

  static MachineryRequestPriority fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineryRequestPriority.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineryRequestPriority.normal,
    );
  }
}

enum MachineryAllocationStatus {
  reserved('RESERVED', 'Reserved'),
  handedOver('HANDED_OVER', 'Handed Over'),
  inUse('IN_USE', 'In Use'),
  completed('COMPLETED', 'Completed'),
  released('RELEASED', 'Released'),
  noShow('NO_SHOW', 'No Show'),
  cancelled('CANCELLED', 'Cancelled');

  final String apiValue;
  final String label;

  const MachineryAllocationStatus(this.apiValue, this.label);

  static MachineryAllocationStatus fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return MachineryAllocationStatus.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => MachineryAllocationStatus.reserved,
    );
  }
}

class MachineryAllocationRecord extends Equatable {
  final String id;
  final String code;
  final String requestId;
  final String machineId;
  final String? siteId;
  final String? workTitle;
  final String? siteName;
  final String? requestingDepartmentName;
  final String? machineryDepartmentName;
  final String? responsibleEmployeeName;
  final String? responsibleEmployeeCode;
  final MachineryAllocationStatus status;
  final String? reservedStartAt;
  final String? reservedEndAt;
  final String? effectiveStartAt;
  final String? effectiveEndAt;
  final int? bufferBeforeMinutes;
  final int? bufferAfterMinutes;
  final String? operatorEmployeeId;
  final String? operatorName;
  final String? operatorCode;
  final String? operatorState;
  final bool operatorPending;
  final bool custodyOpen;
  final String? handoverAt;
  final String? handoverToEmployeeId;
  final String? workStartedAt;
  final String? workFinishedAt;
  final bool workFinishedPendingReturn;
  final String? returnedAt;
  final bool returnPendingConfirmation;
  final String? returnConfirmedAt;
  final String? actualReleaseAt;
  final String? requestedEndAtExtension;
  final String? expectedReleaseAt;
  final bool overdue;
  final bool workReportRequired;
  final String? completionReviewStatus;
  final String? workAcceptedAt;
  final bool awaitingRequesterReview;
  final bool preWorkReportSubmitted;
  final bool completionReportSubmitted;
  final int version;

  const MachineryAllocationRecord({
    required this.id,
    required this.code,
    required this.requestId,
    required this.machineId,
    this.siteId,
    this.workTitle,
    this.siteName,
    this.requestingDepartmentName,
    this.machineryDepartmentName,
    this.responsibleEmployeeName,
    this.responsibleEmployeeCode,
    required this.status,
    this.reservedStartAt,
    this.reservedEndAt,
    this.effectiveStartAt,
    this.effectiveEndAt,
    this.bufferBeforeMinutes,
    this.bufferAfterMinutes,
    this.operatorEmployeeId,
    this.operatorName,
    this.operatorCode,
    this.operatorState,
    this.operatorPending = false,
    this.custodyOpen = false,
    this.handoverAt,
    this.handoverToEmployeeId,
    this.workStartedAt,
    this.workFinishedAt,
    this.workFinishedPendingReturn = false,
    this.returnedAt,
    this.returnPendingConfirmation = false,
    this.returnConfirmedAt,
    this.actualReleaseAt,
    this.requestedEndAtExtension,
    this.expectedReleaseAt,
    this.overdue = false,
    this.workReportRequired = false,
    this.completionReviewStatus,
    this.workAcceptedAt,
    this.awaitingRequesterReview = false,
    this.preWorkReportSubmitted = false,
    this.completionReportSubmitted = false,
    this.version = 1,
  });

  factory MachineryAllocationRecord.fromJson(Map<String, dynamic> json) {
    final map = json['allocation'] is Map<String, dynamic>
        ? json['allocation'] as Map<String, dynamic>
        : json;
    final reqMap = map['request'] is Map ? map['request'] as Map : null;
    final siteMap = map['site'] is Map
        ? map['site'] as Map
        : (reqMap?['site'] is Map ? reqMap!['site'] as Map : null);
    final reqDeptMap = map['requestingDepartment'] is Map
        ? map['requestingDepartment'] as Map
        : (reqMap?['requestingDepartment'] is Map
            ? reqMap!['requestingDepartment'] as Map
            : null);
    final machDeptMap = map['machineryDepartment'] is Map
        ? map['machineryDepartment'] as Map
        : (reqMap?['machineryDepartment'] is Map
            ? reqMap!['machineryDepartment'] as Map
            : null);
    final respEmpMap = map['responsibleEmployee'] is Map
        ? map['responsibleEmployee'] as Map
        : (reqMap?['responsibleEmployee'] is Map
            ? reqMap!['responsibleEmployee'] as Map
            : null);
    return MachineryAllocationRecord(
      id: (map['id'] ?? '').toString(),
      code: (map['code'] ?? '').toString(),
      requestId: (map['requestId'] ?? reqMap?['id'] ?? '').toString(),
      machineId: (map['machineId'] ?? '').toString(),
      siteId: map['siteId']?.toString() ?? siteMap?['id']?.toString(),
      workTitle: (map['workTitle'] ?? reqMap?['workTitle'])?.toString(),
      siteName: (map['siteName'] ?? siteMap?['name'])?.toString(),
      requestingDepartmentName:
          (map['requestingDepartmentName'] ?? reqDeptMap?['name'])?.toString(),
      machineryDepartmentName:
          (map['machineryDepartmentName'] ?? machDeptMap?['name'])?.toString(),
      responsibleEmployeeName:
          (map['responsibleEmployeeName'] ?? respEmpMap?['displayName'])
              ?.toString(),
      responsibleEmployeeCode:
          (map['responsibleEmployeeCode'] ?? respEmpMap?['employeeCode'])
              ?.toString(),
      status: MachineryAllocationStatus.fromApi(map['status']?.toString()),
      reservedStartAt: map['reservedStartAt']?.toString(),
      reservedEndAt: map['reservedEndAt']?.toString(),
      effectiveStartAt: map['effectiveStartAt']?.toString(),
      effectiveEndAt: map['effectiveEndAt']?.toString(),
      bufferBeforeMinutes: (map['bufferBeforeMinutes'] as num?)?.toInt(),
      bufferAfterMinutes: (map['bufferAfterMinutes'] as num?)?.toInt(),
      operatorEmployeeId:
          map['operatorEmployeeId']?.toString() ??
          (map['operator'] is Map
              ? (map['operator'] as Map)['id']?.toString()
              : null),
      operatorName: map['operator'] is Map
          ? (map['operator'] as Map)['displayName']?.toString()
          : null,
      operatorCode: map['operator'] is Map
          ? (map['operator'] as Map)['employeeCode']?.toString()
          : null,
      operatorState: map['operatorState']?.toString(),
      operatorPending: map['operatorPending'] as bool? ?? false,
      custodyOpen: map['custodyOpen'] as bool? ?? false,
      handoverAt: map['handoverAt']?.toString(),
      handoverToEmployeeId: map['handoverToEmployeeId']?.toString(),
      workStartedAt: map['workStartedAt']?.toString(),
      workFinishedAt: map['workFinishedAt']?.toString(),
      workFinishedPendingReturn:
          map['workFinishedPendingReturn'] as bool? ?? false,
      returnedAt: map['returnedAt']?.toString(),
      returnPendingConfirmation:
          map['returnPendingConfirmation'] as bool? ?? false,
      returnConfirmedAt: map['returnConfirmedAt']?.toString(),
      actualReleaseAt: map['actualReleaseAt']?.toString(),
      requestedEndAtExtension: map['requestedEndAtExtension']?.toString(),
      expectedReleaseAt: map['expectedReleaseAt']?.toString(),
      overdue: map['overdue'] as bool? ?? false,
      workReportRequired: map['workReportRequired'] as bool? ?? false,
      completionReviewStatus: map['completionReviewStatus']?.toString(),
      workAcceptedAt: map['workAcceptedAt']?.toString(),
      awaitingRequesterReview:
          map['awaitingRequesterReview'] as bool? ?? false,
      preWorkReportSubmitted:
          map['preWorkReportSubmitted'] as bool? ??
          map['preWorkReportId'] != null ||
          map['preWorkReport'] != null,
      completionReportSubmitted:
          map['completionReportSubmitted'] as bool? ??
          map['completionReportId'] != null ||
          map['completionReport'] != null,
      version: (map['version'] as num?)?.toInt() ?? 1,
    );
  }

  bool get isWorkAccepted =>
      completionReviewStatus?.toUpperCase() == 'ACCEPTED' ||
      (workAcceptedAt != null && workAcceptedAt!.isNotEmpty);

  bool get isClosureComplete =>
      workAcceptedAt != null &&
      workAcceptedAt!.isNotEmpty &&
      returnConfirmedAt != null &&
      returnConfirmedAt!.isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        code,
        requestId,
        machineId,
        status,
        reservedStartAt,
        reservedEndAt,
        operatorEmployeeId,
        operatorName,
        operatorCode,
        operatorState,
        operatorPending,
        custodyOpen,
        handoverAt,
        workStartedAt,
        workFinishedAt,
        workFinishedPendingReturn,
        returnedAt,
        returnPendingConfirmation,
        returnConfirmedAt,
        actualReleaseAt,
        requestedEndAtExtension,
        expectedReleaseAt,
        overdue,
        workReportRequired,
        completionReviewStatus,
        workAcceptedAt,
        awaitingRequesterReview,
        version,
      ];
}

class MachineryBookingRequestItem extends Equatable {
  final String id;
  final String code;
  final MachineryRequestStatus status;
  final MachineryRequestPriority priority;
  final String selectionMode;
  final String workTitle;
  final String? workDescription;
  final String? purpose;
  final String? purposeDetails;
  final String? machineId;
  final String? machineCode;
  final String? machineName;
  final String? categoryId;
  final String? categoryName;
  final String siteId;
  final String? siteName;
  final String requestingDepartmentId;
  final String? requestingDepartmentName;
  final String? machineryDepartmentId;
  final String? requesterName;
  final String? requesterEmployeeCode;
  final String? responsibleEmployeeId;
  final String? responsibleEmployeeName;
  final String? responsibleEmployeeCode;
  final String? supervisorEmployeeId;
  final String? supervisorEmployeeName;
  final String? supervisorEmployeeCode;
  final bool operatorRequired;
  final String? requestedStartAt;
  final String? requestedEndAt;
  final String? decidedMachineId;
  final String? decidedStartAt;
  final String? decidedEndAt;
  final String? submittedAt;
  final String? workZone;
  final String? workBlock;
  final String? workFloor;
  final String? workLandmark;
  final num? workGpsLat;
  final num? workGpsLng;
  final num? workQuantity;
  final String? workQuantityUnit;
  final num? capacityRequiredValue;
  final String? capacityRequiredUnit;
  final List<String> attachmentRequirements;
  final List<String> attachmentDocumentIds;
  final int? estimatedProductiveMinutes;
  final String? justification;
  final String? remarks;
  final int version;
  final bool preWorkAccepted;
  final MachineRecord? machine;
  final MachineryAllocationRecord? allocation;

  const MachineryBookingRequestItem({
    required this.id,
    required this.code,
    required this.status,
    required this.priority,
    this.selectionMode = 'MACHINE',
    required this.workTitle,
    this.workDescription,
    this.purpose,
    this.purposeDetails,
    this.machineId,
    this.machineCode,
    this.machineName,
    this.categoryId,
    this.categoryName,
    required this.siteId,
    this.siteName,
    required this.requestingDepartmentId,
    this.requestingDepartmentName,
    this.machineryDepartmentId,
    this.requesterName,
    this.requesterEmployeeCode,
    this.responsibleEmployeeId,
    this.responsibleEmployeeName,
    this.responsibleEmployeeCode,
    this.supervisorEmployeeId,
    this.supervisorEmployeeName,
    this.supervisorEmployeeCode,
    this.operatorRequired = false,
    this.requestedStartAt,
    this.requestedEndAt,
    this.decidedMachineId,
    this.decidedStartAt,
    this.decidedEndAt,
    this.submittedAt,
    this.workZone,
    this.workBlock,
    this.workFloor,
    this.workLandmark,
    this.workGpsLat,
    this.workGpsLng,
    this.workQuantity,
    this.workQuantityUnit,
    this.capacityRequiredValue,
    this.capacityRequiredUnit,
    this.attachmentRequirements = const [],
    this.attachmentDocumentIds = const [],
    this.estimatedProductiveMinutes,
    this.justification,
    this.remarks,
    this.version = 1,
    this.preWorkAccepted = false,
    this.machine,
    this.allocation,
  });

  factory MachineryBookingRequestItem.fromJson(Map<String, dynamic> json) {
    final map = json['request'] is Map<String, dynamic>
        ? json['request'] as Map<String, dynamic>
        : json;
    final site = map['site'] as Map<String, dynamic>?;
    final reqDept = map['requestingDepartment'] as Map<String, dynamic>?;
    final machine = map['machine'] as Map<String, dynamic>?;
    final category = map['category'] as Map<String, dynamic>?;
    final requester = map['requester'] as Map<String, dynamic>?;
    final responsible = map['responsibleEmployee'] as Map<String, dynamic>?;
    final supervisor = map['supervisorEmployee'] as Map<String, dynamic>?;
    final workLoc = map['workLocation'] as Map<String, dynamic>?;
    final capReq = map['capacityRequirement'] as Map<String, dynamic>?;
    final attachReq = map['attachmentRequirement'] as Map<String, dynamic>?;
    final rawAttachItems = attachReq?['items'] as List?;
    final attachReqLabels = (rawAttachItems ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((e) {
          final key = (e['attachmentTypeKey'] ?? '').toString().trim();
          final count = e['count'];
          if (key.isEmpty) return '';
          return count != null ? '$key (x$count)' : key;
        })
        .where((e) => e.isNotEmpty)
        .toList();
    final rawAttachDocIds = map['attachmentDocumentIds'] as List?;
    final attachDocIds = (rawAttachDocIds ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final rawAllocation = map['allocation'] ?? json['allocation'];

    return MachineryBookingRequestItem(
      id: (map['id'] ?? '').toString(),
      code: (map['code'] ?? '').toString(),
      status: MachineryRequestStatus.fromApi(map['status']?.toString()),
      priority: MachineryRequestPriority.fromApi(map['priority']?.toString()),
      selectionMode: (map['selectionMode'] ?? 'MACHINE').toString(),
      workTitle: (map['workTitle'] ?? '').toString(),
      workDescription: map['workDescription']?.toString(),
      purpose: map['purpose']?.toString(),
      purposeDetails: map['purposeDetails']?.toString(),
      machineId: (map['machineId'] ?? machine?['id'])?.toString(),
      machineCode: (map['machineCode'] ?? machine?['code'])?.toString(),
      machineName: (map['machineName'] ?? machine?['name'])?.toString(),
      categoryId: (map['categoryId'] ?? category?['id'])?.toString(),
      categoryName: (map['categoryName'] ?? category?['name'])?.toString(),
      siteId: (map['siteId'] ?? site?['id'] ?? '').toString(),
      siteName: (map['siteName'] ?? site?['name'])?.toString(),
      requestingDepartmentId:
          (map['requestingDepartmentId'] ?? reqDept?['id'] ?? '').toString(),
      requestingDepartmentName:
          (map['requestingDepartmentName'] ?? reqDept?['name'])?.toString(),
      machineryDepartmentId: map['machineryDepartmentId']?.toString(),
      requesterName:
          (map['requesterName'] ?? requester?['displayName'])?.toString(),
      requesterEmployeeCode: requester?['employeeCode']?.toString(),
      responsibleEmployeeId:
          (map['responsibleEmployeeId'] ?? responsible?['id'])?.toString(),
      responsibleEmployeeName: responsible?['displayName']?.toString(),
      responsibleEmployeeCode: responsible?['employeeCode']?.toString(),
      supervisorEmployeeId:
          (map['supervisorEmployeeId'] ?? supervisor?['id'])?.toString(),
      supervisorEmployeeName: supervisor?['displayName']?.toString(),
      supervisorEmployeeCode: supervisor?['employeeCode']?.toString(),
      operatorRequired: map['operatorRequired'] as bool? ?? false,
      requestedStartAt: map['requestedStartAt']?.toString(),
      requestedEndAt: map['requestedEndAt']?.toString(),
      decidedMachineId: map['decidedMachineId']?.toString(),
      decidedStartAt: map['decidedStartAt']?.toString(),
      decidedEndAt: map['decidedEndAt']?.toString(),
      submittedAt: map['submittedAt']?.toString(),
      workZone: (map['workZone'] ?? workLoc?['zone'])?.toString(),
      workBlock: (map['workBlock'] ?? workLoc?['block'])?.toString(),
      workFloor: (map['workFloor'] ?? workLoc?['floor'])?.toString(),
      workLandmark: (map['workLandmark'] ?? workLoc?['landmark'])?.toString(),
      workGpsLat: workLoc?['gpsLat'] as num?,
      workGpsLng: workLoc?['gpsLng'] as num?,
      workQuantity: map['workQuantity'] as num?,
      workQuantityUnit: map['workQuantityUnit']?.toString(),
      capacityRequiredValue: capReq?['capacityValue'] as num?,
      capacityRequiredUnit: capReq?['capacityUnit']?.toString(),
      attachmentRequirements: attachReqLabels,
      attachmentDocumentIds: attachDocIds,
      estimatedProductiveMinutes:
          (map['estimatedProductiveMinutes'] as num?)?.toInt(),
      justification: map['justification']?.toString(),
      remarks: map['remarks']?.toString(),
      version: (map['version'] as num?)?.toInt() ?? 1,
      preWorkAccepted:
          (map['pre_work_accepted'] ??
                  json['pre_work_accepted'] ??
                  map['preWorkAccepted'] ??
                  json['preWorkAccepted'])
              as bool? ??
          false,
      machine: machine != null ? MachineRecord.fromJson(machine) : null,
      allocation: rawAllocation is Map<String, dynamic>
          ? MachineryAllocationRecord.fromJson(rawAllocation)
          : null,
    );
  }

  MachineryBookingRequestItem copyWithAllocation(
    MachineryAllocationRecord newAllocation,
  ) {
    return MachineryBookingRequestItem(
      id: id,
      code: code,
      status: status,
      priority: priority,
      selectionMode: selectionMode,
      workTitle: workTitle,
      workDescription: workDescription,
      purpose: purpose,
      purposeDetails: purposeDetails,
      machineId: machineId,
      machineCode: machineCode,
      machineName: machineName,
      categoryId: categoryId,
      categoryName: categoryName,
      siteId: siteId,
      siteName: siteName,
      requestingDepartmentId: requestingDepartmentId,
      requestingDepartmentName: requestingDepartmentName,
      machineryDepartmentId: machineryDepartmentId,
      requesterName: requesterName,
      requesterEmployeeCode: requesterEmployeeCode,
      responsibleEmployeeId: responsibleEmployeeId,
      responsibleEmployeeName: responsibleEmployeeName,
      responsibleEmployeeCode: responsibleEmployeeCode,
      supervisorEmployeeId: supervisorEmployeeId,
      supervisorEmployeeName: supervisorEmployeeName,
      supervisorEmployeeCode: supervisorEmployeeCode,
      operatorRequired: operatorRequired,
      requestedStartAt: requestedStartAt,
      requestedEndAt: requestedEndAt,
      decidedMachineId: decidedMachineId,
      decidedStartAt: decidedStartAt,
      decidedEndAt: decidedEndAt,
      submittedAt: submittedAt,
      workZone: workZone,
      workBlock: workBlock,
      workFloor: workFloor,
      workLandmark: workLandmark,
      workGpsLat: workGpsLat,
      workGpsLng: workGpsLng,
      workQuantity: workQuantity,
      workQuantityUnit: workQuantityUnit,
      capacityRequiredValue: capacityRequiredValue,
      capacityRequiredUnit: capacityRequiredUnit,
      attachmentRequirements: attachmentRequirements,
      attachmentDocumentIds: attachmentDocumentIds,
      estimatedProductiveMinutes: estimatedProductiveMinutes,
      justification: justification,
      remarks: remarks,
      version: version,
      preWorkAccepted: preWorkAccepted,
      machine: machine,
      allocation: newAllocation,
    );
  }

  @override
  List<Object?> get props => [
        id,
        code,
        status,
        priority,
        selectionMode,
        workTitle,
        machineId,
        categoryId,
        siteId,
        requestingDepartmentId,
        machineryDepartmentId,
        operatorRequired,
        requestedStartAt,
        requestedEndAt,
        submittedAt,
        version,
        preWorkAccepted,
        allocation,
      ];
}

class MachineryBookingInboxPage extends Equatable {
  final List<MachineryBookingRequestItem> items;
  final String? nextCursor;

  const MachineryBookingInboxPage({
    required this.items,
    this.nextCursor,
  });

  @override
  List<Object?> get props => [items, nextCursor];
}

class MachineryBookingHistoryEvent extends Equatable {
  final String id;
  final String eventType;
  final String? fromStatus;
  final String? toStatus;
  final String? actorName;
  final String? actorEmployeeCode;
  final String? message;
  final String createdAt;

  const MachineryBookingHistoryEvent({
    required this.id,
    required this.eventType,
    this.fromStatus,
    this.toStatus,
    this.actorName,
    this.actorEmployeeCode,
    this.message,
    required this.createdAt,
  });

  factory MachineryBookingHistoryEvent.fromJson(Map<String, dynamic> json) {
    final actor = json['actor'] as Map<String, dynamic>?;
    final payload = json['payload'] as Map<String, dynamic>?;
    return MachineryBookingHistoryEvent(
      id: (json['id'] ?? '').toString(),
      eventType:
          (json['eventType'] ?? json['type'] ?? json['action'] ?? '').toString(),
      fromStatus: json['fromStatus']?.toString(),
      toStatus: json['toStatus']?.toString(),
      actorName: (json['actorName'] ?? actor?['displayName'])?.toString(),
      actorEmployeeCode: actor?['employeeCode']?.toString(),
      message: (json['message'] ??
              json['reason'] ??
              json['note'] ??
              json['remarks'] ??
              payload?['question'] ??
              payload?['answer'] ??
              payload?['reason'] ??
              payload?['note'])
          ?.toString(),
      createdAt: (json['createdAt'] ?? json['occurredAt'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        eventType,
        fromStatus,
        toStatus,
        actorName,
        actorEmployeeCode,
        message,
        createdAt,
      ];
}

class CompletionReviewInboxItem extends Equatable {
  final String allocationId;
  final String allocationCode;
  final String machineId;
  final String? machineCode;
  final String? machineName;
  final String siteId;
  final String completionReviewStatus;
  final String? reviewerBasis;
  final String? reservedStartAt;
  final String? reservedEndAt;
  final String? workFinishedAt;
  final String? returnConfirmedAt;

  const CompletionReviewInboxItem({
    required this.allocationId,
    required this.allocationCode,
    required this.machineId,
    this.machineCode,
    this.machineName,
    required this.siteId,
    required this.completionReviewStatus,
    this.reviewerBasis,
    this.reservedStartAt,
    this.reservedEndAt,
    this.workFinishedAt,
    this.returnConfirmedAt,
  });

  factory CompletionReviewInboxItem.fromJson(Map<String, dynamic> json) {
    return CompletionReviewInboxItem(
      allocationId: (json['allocationId'] ?? json['id'] ?? '').toString(),
      allocationCode: (json['allocationCode'] ?? json['code'] ?? '').toString(),
      machineId: (json['machineId'] ?? '').toString(),
      machineCode: json['machineCode']?.toString(),
      machineName: json['machineName']?.toString(),
      siteId: (json['siteId'] ?? '').toString(),
      completionReviewStatus:
          (json['completionReviewStatus'] ?? 'NONE').toString(),
      reviewerBasis: json['reviewerBasis']?.toString(),
      reservedStartAt: json['reservedStartAt']?.toString(),
      reservedEndAt: json['reservedEndAt']?.toString(),
      workFinishedAt: json['workFinishedAt']?.toString(),
      returnConfirmedAt: json['returnConfirmedAt']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        allocationId,
        allocationCode,
        machineId,
        siteId,
        completionReviewStatus,
        workFinishedAt,
        returnConfirmedAt,
      ];
}

class CompletionReviewEntry extends Equatable {
  final String id;
  final int revision;
  final String decision;
  final String? remarks;
  final String? reviewerBasis;
  final String? reviewerEmployeeId;
  final String? createdAt;

  const CompletionReviewEntry({
    required this.id,
    required this.revision,
    required this.decision,
    this.remarks,
    this.reviewerBasis,
    this.reviewerEmployeeId,
    this.createdAt,
  });

  factory CompletionReviewEntry.fromJson(Map<String, dynamic> json) {
    return CompletionReviewEntry(
      id: (json['id'] ?? '').toString(),
      revision: (json['revision'] as num?)?.toInt() ?? 1,
      decision: (json['decision'] ?? '').toString(),
      remarks: json['remarks']?.toString(),
      reviewerBasis: json['reviewerBasis']?.toString(),
      reviewerEmployeeId: json['reviewerEmployeeId']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        revision,
        decision,
        remarks,
        reviewerBasis,
        createdAt,
      ];
}

class CompletionReviewSummary extends Equatable {
  final String allocationId;
  final bool workReportRequired;
  final String completionReviewStatus;
  final String? workAcceptedAt;
  final String? returnConfirmedAt;
  final bool closureComplete;
  final bool rebookingBlocked;
  final List<CompletionReviewEntry> reviews;

  const CompletionReviewSummary({
    required this.allocationId,
    this.workReportRequired = false,
    required this.completionReviewStatus,
    this.workAcceptedAt,
    this.returnConfirmedAt,
    this.closureComplete = false,
    this.rebookingBlocked = false,
    this.reviews = const [],
  });

  factory CompletionReviewSummary.fromJson(Map<String, dynamic> json) {
    final rawReviews = json['reviews'] as List? ?? const [];
    return CompletionReviewSummary(
      allocationId: (json['allocationId'] ?? '').toString(),
      workReportRequired: json['workReportRequired'] as bool? ?? false,
      completionReviewStatus:
          (json['completionReviewStatus'] ?? 'NONE').toString(),
      workAcceptedAt: json['workAcceptedAt']?.toString(),
      returnConfirmedAt: json['returnConfirmedAt']?.toString(),
      closureComplete: json['closureComplete'] as bool? ?? false,
      rebookingBlocked: json['rebookingBlocked'] as bool? ?? false,
      reviews: rawReviews
          .whereType<Map<String, dynamic>>()
          .map(CompletionReviewEntry.fromJson)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        allocationId,
        workReportRequired,
        completionReviewStatus,
        workAcceptedAt,
        returnConfirmedAt,
        closureComplete,
        rebookingBlocked,
        reviews,
      ];
}
