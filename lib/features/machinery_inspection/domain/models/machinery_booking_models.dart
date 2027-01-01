import 'package:equatable/equatable.dart';

String formatApiLabel(String? value) {
  if (value == null) return '';
  return value.replaceAll('_', ' ').trim();
}

DateTime? _parseDate(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s);
}

double? _parseDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().trim());
}

int? _parseInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString().trim());
}

List<String> _parseStringList(dynamic v) {
  if (v is! List) return const [];
  return v.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
}

Map<String, dynamic>? _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  return null;
}

class NamedEntityRef extends Equatable {
  final String id;
  final String? code;
  final String name;
  final List<String> capacityUnits;
  final List<String> powerUnits;

  const NamedEntityRef({
    required this.id,
    this.code,
    required this.name,
    this.capacityUnits = const [],
    this.powerUnits = const [],
  });

  factory NamedEntityRef.fromJson(Map<String, dynamic> json) {
    final descriptor = json['descriptor'] as Map<String, dynamic>?;
    final units = descriptor?['units'] as Map<String, dynamic>?;
    final rawCap = units?['capacityUnits'] as List<dynamic>? ?? const [];
    final rawPow = units?['powerUnits'] as List<dynamic>? ?? const [];
    return NamedEntityRef(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? json['employeeCode'] ?? json['key'])?.toString(),
      name: (json['name'] ?? json['displayName'] ?? '').toString(),
      capacityUnits: rawCap
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      powerUnits: rawPow
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, code, name, capacityUnits, powerUnits];
}

class MachineReadinessSummary extends Equatable {
  final String state;
  final List<String> blockerCodes;
  final List<String> advisoryCodes;
  final List<String> configurationGapCodes;
  final int activeHoldCount;
  final int openCriticalDefects;

  const MachineReadinessSummary({
    required this.state,
    this.blockerCodes = const [],
    this.advisoryCodes = const [],
    this.configurationGapCodes = const [],
    this.activeHoldCount = 0,
    this.openCriticalDefects = 0,
  });

  factory MachineReadinessSummary.fromJson(Map<String, dynamic> json) {
    return MachineReadinessSummary(
      state: (json['state'] ?? 'UNKNOWN').toString(),
      blockerCodes: _parseStringList(json['blockerCodes']),
      advisoryCodes: _parseStringList(json['advisoryCodes']),
      configurationGapCodes: _parseStringList(json['configurationGapCodes']),
      activeHoldCount: _parseInt(json['activeHoldCount']) ?? 0,
      openCriticalDefects: _parseInt(json['openCriticalDefects']) ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    state,
    blockerCodes,
    advisoryCodes,
    configurationGapCodes,
    activeHoldCount,
    openCriticalDefects,
  ];
}

class RequestedSlotConflict extends Equatable {
  final String code;
  final DateTime? from;
  final DateTime? to;

  const RequestedSlotConflict({required this.code, this.from, this.to});

  factory RequestedSlotConflict.fromJson(Map<String, dynamic> json) {
    return RequestedSlotConflict(
      code: (json['code'] ?? '').toString(),
      from: _parseDate(json['from']),
      to: _parseDate(json['to']),
    );
  }

  @override
  List<Object?> get props => [code, from, to];
}

class RequestedSlotInfo extends Equatable {
  final DateTime? from;
  final DateTime? to;
  final bool available;
  final List<RequestedSlotConflict> conflicts;

  const RequestedSlotInfo({
    this.from,
    this.to,
    required this.available,
    this.conflicts = const [],
  });

  factory RequestedSlotInfo.fromJson(Map<String, dynamic> json) {
    final rawConflicts = json['conflicts'];
    final conflicts = <RequestedSlotConflict>[];
    if (rawConflicts is List) {
      for (final c in rawConflicts) {
        final m = _asMap(c);
        if (m != null) conflicts.add(RequestedSlotConflict.fromJson(m));
      }
    }
    return RequestedSlotInfo(
      from: _parseDate(json['from']),
      to: _parseDate(json['to']),
      available: json['available'] as bool? ?? false,
      conflicts: conflicts,
    );
  }

  @override
  List<Object?> get props => [from, to, available, conflicts];
}

class AvailableMachineRef extends Equatable {
  final String id;
  final String code;
  final String name;
  final String? subcategory;
  final String? siteId;
  final String? categoryId;
  final String? categoryKey;
  final String? categoryName;
  final String? photoDocumentId;
  final String? ownershipType;
  final String? registerState;
  final String? registrationStatus;
  final String? condition;
  final int? version;
  final double? capacityValue;
  final String? capacityUnit;

  const AvailableMachineRef({
    required this.id,
    required this.code,
    required this.name,
    this.subcategory,
    this.siteId,
    this.categoryId,
    this.categoryKey,
    this.categoryName,
    this.photoDocumentId,
    this.ownershipType,
    this.registerState,
    this.registrationStatus,
    this.condition,
    this.version,
    this.capacityValue,
    this.capacityUnit,
  });

  factory AvailableMachineRef.fromJson(
    Map<String, dynamic> json, {
    String? fallbackSiteId,
  }) {
    final categoryMap = _asMap(json['category']);
    return AvailableMachineRef(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      subcategory: json['subcategory']?.toString(),
      siteId: json['siteId']?.toString() ?? fallbackSiteId,
      categoryId:
          json['categoryId']?.toString() ?? categoryMap?['id']?.toString(),
      categoryKey: categoryMap?['key']?.toString(),
      categoryName:
          json['categoryName']?.toString() ?? categoryMap?['name']?.toString(),
      photoDocumentId: json['photoDocumentId']?.toString(),
      ownershipType: json['ownershipType']?.toString(),
      registerState: json['registerState']?.toString(),
      registrationStatus: json['registrationStatus']?.toString(),
      condition: json['condition']?.toString(),
      version: _parseInt(json['version']),
      capacityValue: _parseDouble(json['capacityValue']),
      capacityUnit: json['capacityUnit']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    subcategory,
    siteId,
    categoryId,
    categoryKey,
    categoryName,
    photoDocumentId,
    ownershipType,
    registerState,
    registrationStatus,
    condition,
    version,
    capacityValue,
    capacityUnit,
  ];
}

class MachineAvailabilityItem extends Equatable {
  final AvailableMachineRef machine;
  final NamedEntityRef? site;
  final String? projectId;
  final MachineReadinessSummary? readiness;
  final Map<String, dynamic>? placement;
  final int openMaintenanceEpisodes;
  final Map<String, dynamic>? currentAllocation;
  final Map<String, dynamic>? nextReservation;
  final String availabilityNow;
  final List<String> flags;
  final RequestedSlotInfo? requestedSlot;
  final DateTime? expectedReleaseAt;
  final DateTime? evaluatedAt;

  const MachineAvailabilityItem({
    required this.machine,
    this.site,
    this.projectId,
    this.readiness,
    this.placement,
    this.openMaintenanceEpisodes = 0,
    this.currentAllocation,
    this.nextReservation,
    required this.availabilityNow,
    this.flags = const [],
    this.requestedSlot,
    this.expectedReleaseAt,
    this.evaluatedAt,
  });

  factory MachineAvailabilityItem.fromJson(Map<String, dynamic> json) {
    final siteMap = _asMap(json['site']);
    final site = siteMap != null ? NamedEntityRef.fromJson(siteMap) : null;
    final machineMap = _asMap(json['machine']) ?? json;
    final readinessMap = _asMap(json['readiness']);
    final slotMap = _asMap(json['requestedSlot']);
    return MachineAvailabilityItem(
      machine: AvailableMachineRef.fromJson(
        machineMap,
        fallbackSiteId: site?.id,
      ),
      site: site,
      projectId: json['projectId']?.toString(),
      readiness: readinessMap != null
          ? MachineReadinessSummary.fromJson(readinessMap)
          : null,
      placement: _asMap(json['placement']),
      openMaintenanceEpisodes: _parseInt(json['openMaintenanceEpisodes']) ?? 0,
      currentAllocation: _asMap(json['currentAllocation']),
      nextReservation: _asMap(json['nextReservation']),
      availabilityNow: (json['availabilityNow'] ?? 'UNKNOWN').toString(),
      flags: _parseStringList(json['flags']),
      requestedSlot: slotMap != null
          ? RequestedSlotInfo.fromJson(slotMap)
          : null,
      expectedReleaseAt: _parseDate(
        json['estimatedNextAvailableAt'] ?? json['expectedReleaseAt'],
      ),
      evaluatedAt: _parseDate(json['evaluatedAt']),
    );
  }

  @override
  List<Object?> get props => [
    machine,
    site,
    projectId,
    readiness,
    openMaintenanceEpisodes,
    availabilityNow,
    flags,
    requestedSlot,
    expectedReleaseAt,
    evaluatedAt,
  ];
}

class MachineAvailabilityWindow extends Equatable {
  final DateTime? from;
  final DateTime? to;
  final String kind;
  final String label;

  const MachineAvailabilityWindow({
    this.from,
    this.to,
    required this.kind,
    required this.label,
  });

  factory MachineAvailabilityWindow.fromJson(Map<String, dynamic> json) {
    return MachineAvailabilityWindow(
      from: _parseDate(json['from'] ?? json['startAt']),
      to: _parseDate(json['to'] ?? json['endAt']),
      kind: (json['kind'] ?? json['type'] ?? '').toString(),
      label: (json['label'] ?? json['title'] ?? json['kind'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [from, to, kind, label];
}

class MachineAvailabilityDetail extends Equatable {
  final AvailableMachineRef machine;
  final NamedEntityRef? site;
  final String? projectId;
  final MachineReadinessSummary? readiness;
  final Map<String, dynamic>? placement;
  final int openMaintenanceEpisodes;
  final Map<String, dynamic>? currentAllocation;
  final Map<String, dynamic>? nextReservation;
  final String availabilityNow;
  final List<MachineAvailabilityWindow> windows;
  final List<String> flags;
  final RequestedSlotInfo? requestedSlot;
  final DateTime? expectedReleaseAt;
  final DateTime? evaluatedAt;

  const MachineAvailabilityDetail({
    required this.machine,
    this.site,
    this.projectId,
    this.readiness,
    this.placement,
    this.openMaintenanceEpisodes = 0,
    this.currentAllocation,
    this.nextReservation,
    required this.availabilityNow,
    this.windows = const [],
    this.flags = const [],
    this.requestedSlot,
    this.expectedReleaseAt,
    this.evaluatedAt,
  });

  factory MachineAvailabilityDetail.fromJson(Map<String, dynamic> json) {
    final item = _asMap(json['item']) ?? json;
    final siteMap = _asMap(item['site']);
    final site = siteMap != null ? NamedEntityRef.fromJson(siteMap) : null;
    final machineMap = _asMap(item['machine']) ?? const <String, dynamic>{};
    final readinessMap = _asMap(item['readiness']);
    final slotMap = _asMap(item['requestedSlot']);

    final rawWindows = item['windows'];
    final windows = <MachineAvailabilityWindow>[];
    if (rawWindows is List) {
      for (final w in rawWindows) {
        final m = _asMap(w);
        if (m != null) windows.add(MachineAvailabilityWindow.fromJson(m));
      }
    }
    return MachineAvailabilityDetail(
      machine: AvailableMachineRef.fromJson(
        machineMap,
        fallbackSiteId: site?.id,
      ),
      site: site,
      projectId: item['projectId']?.toString(),
      readiness: readinessMap != null
          ? MachineReadinessSummary.fromJson(readinessMap)
          : null,
      placement: _asMap(item['placement']),
      openMaintenanceEpisodes: _parseInt(item['openMaintenanceEpisodes']) ?? 0,
      currentAllocation: _asMap(item['currentAllocation']),
      nextReservation: _asMap(item['nextReservation']),
      availabilityNow: (item['availabilityNow'] ?? 'UNKNOWN').toString(),
      windows: windows,
      flags: _parseStringList(item['flags']),
      requestedSlot: slotMap != null
          ? RequestedSlotInfo.fromJson(slotMap)
          : null,
      expectedReleaseAt: _parseDate(
        item['estimatedNextAvailableAt'] ?? item['expectedReleaseAt'],
      ),
      evaluatedAt: _parseDate(item['evaluatedAt'] ?? json['evaluatedAt']),
    );
  }

  @override
  List<Object?> get props => [
    machine,
    site,
    projectId,
    readiness,
    openMaintenanceEpisodes,
    availabilityNow,
    windows,
    flags,
    requestedSlot,
    expectedReleaseAt,
    evaluatedAt,
  ];
}

class MachineScheduleEntry extends Equatable {
  final String id;
  final String kind;
  final String title;
  final String? code;
  final String? status;
  final DateTime? from;
  final DateTime? to;
  final String? subtitle;
  final Map<String, dynamic> raw;

  const MachineScheduleEntry({
    required this.id,
    required this.kind,
    required this.title,
    this.code,
    this.status,
    this.from,
    this.to,
    this.subtitle,
    this.raw = const {},
  });

  factory MachineScheduleEntry.fromJson(Map<String, dynamic> json) {
    final from = _parseDate(
      json['from'] ??
          json['effectiveStartAt'] ??
          json['startAt'] ??
          json['reservedStartAt'] ??
          json['dueAt'] ??
          json['scheduledAt'],
    );
    final to = _parseDate(
      json['to'] ??
          json['effectiveEndAt'] ??
          json['endAt'] ??
          json['reservedEndAt'] ??
          json['deadlineAt'],
    );
    final kind = (json['kind'] ?? json['entryType'] ?? json['type'] ?? 'EVENT')
        .toString();
    final title =
        (json['title'] ??
                json['label'] ??
                json['workTitle'] ??
                json['summary'] ??
                json['purpose'] ??
                kind)
            .toString();
    return MachineScheduleEntry(
      id: (json['id'] ?? '').toString(),
      kind: kind,
      title: title,
      code: json['code']?.toString(),
      status: json['status']?.toString(),
      from: from,
      to: to,
      subtitle: (json['description'] ?? json['notes'] ?? json['reason'])
          ?.toString(),
      raw: json,
    );
  }

  @override
  List<Object?> get props => [
    id,
    kind,
    title,
    code,
    status,
    from,
    to,
    subtitle,
  ];
}

class MachineScheduleResponse extends Equatable {
  final List<MachineScheduleEntry> timeline;
  final List<Map<String, dynamic>> openPlacements;
  final List<Map<String, dynamic>> openMaintenanceEpisodes;
  final List<Map<String, dynamic>> activeHolds;
  final String? nextCursor;
  final DateTime? evaluatedAt;

  const MachineScheduleResponse({
    this.timeline = const [],
    this.openPlacements = const [],
    this.openMaintenanceEpisodes = const [],
    this.activeHolds = const [],
    this.nextCursor,
    this.evaluatedAt,
  });

  @override
  List<Object?> get props => [
    timeline,
    openPlacements,
    openMaintenanceEpisodes,
    activeHolds,
    nextCursor,
    evaluatedAt,
  ];
}

class MachineryCapacityRequirement extends Equatable {
  final double capacityValue;
  final String capacityUnit;

  const MachineryCapacityRequirement({
    required this.capacityValue,
    required this.capacityUnit,
  });

  factory MachineryCapacityRequirement.fromJson(Map<String, dynamic> json) {
    return MachineryCapacityRequirement(
      capacityValue: _parseDouble(json['capacityValue']) ?? 0,
      capacityUnit: (json['capacityUnit'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'capacityValue': capacityValue,
    'capacityUnit': capacityUnit,
  };

  @override
  List<Object?> get props => [capacityValue, capacityUnit];
}

class MachineryRequestItem extends Equatable {
  final String id;
  final String code;
  final String status;
  final int version;
  final String siteId;
  final String requestingDepartmentId;
  final String? machineryDepartmentId;
  final String selectionMode;
  final String? machineId;
  final String? categoryId;
  final String workTitle;
  final String? workDescription;
  final String purpose;
  final String? purposeDetails;
  final DateTime? requestedStartAt;
  final DateTime? requestedEndAt;
  final int? estimatedProductiveMinutes;
  final String? workZone;
  final String? workBlock;
  final String? workFloor;
  final String? workLandmark;
  final double? gpsLat;
  final double? gpsLng;
  final double? gpsAccuracyM;
  final double? workQuantity;
  final String? workQuantityUnit;
  final MachineryCapacityRequirement? capacityRequirement;
  final dynamic attachmentRequirement;
  final bool operatorRequired;
  final String? responsibleEmployeeId;
  final String? supervisorEmployeeId;
  final String priority;
  final String? justification;
  final String? remarks;
  final List<String> attachmentDocumentIds;
  final DateTime? submittedAt;
  final String? decidedMachineId;
  final DateTime? decidedStartAt;
  final DateTime? decidedEndAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool replayed;
  final NamedEntityRef? site;
  final NamedEntityRef? requestingDepartment;
  final NamedEntityRef? machineryDepartment;
  final NamedEntityRef? machine;
  final NamedEntityRef? category;
  final NamedEntityRef? requester;
  final NamedEntityRef? responsibleEmployee;
  final NamedEntityRef? supervisorEmployee;
  final Map<String, dynamic>? allocation;
  final Map<String, dynamic>? activeAlternative;

  const MachineryRequestItem({
    required this.id,
    required this.code,
    required this.status,
    required this.version,
    required this.siteId,
    required this.requestingDepartmentId,
    this.machineryDepartmentId,
    required this.selectionMode,
    this.machineId,
    this.categoryId,
    required this.workTitle,
    this.workDescription,
    required this.purpose,
    this.purposeDetails,
    this.requestedStartAt,
    this.requestedEndAt,
    this.estimatedProductiveMinutes,
    this.workZone,
    this.workBlock,
    this.workFloor,
    this.workLandmark,
    this.gpsLat,
    this.gpsLng,
    this.gpsAccuracyM,
    this.workQuantity,
    this.workQuantityUnit,
    this.capacityRequirement,
    this.attachmentRequirement,
    this.operatorRequired = true,
    this.responsibleEmployeeId,
    this.supervisorEmployeeId,
    this.priority = 'NORMAL',
    this.justification,
    this.remarks,
    this.attachmentDocumentIds = const [],
    this.submittedAt,
    this.decidedMachineId,
    this.decidedStartAt,
    this.decidedEndAt,
    this.createdAt,
    this.updatedAt,
    this.replayed = false,
    this.site,
    this.requestingDepartment,
    this.machineryDepartment,
    this.machine,
    this.category,
    this.requester,
    this.responsibleEmployee,
    this.supervisorEmployee,
    this.allocation,
    this.activeAlternative,
  });

  bool get isDraft => status == 'DRAFT';

  factory MachineryRequestItem.fromJson(Map<String, dynamic> json) {
    final capMap = _asMap(json['capacityRequirement']);
    final siteMap = _asMap(json['site']);
    final reqDeptMap = _asMap(json['requestingDepartment']);
    final machDeptMap = _asMap(json['machineryDepartment']);
    final machineMap = _asMap(json['machine']);
    final catMap = _asMap(json['category']);
    final requesterMap = _asMap(json['requester']);
    final respEmpMap = _asMap(json['responsibleEmployee']);
    final supEmpMap = _asMap(json['supervisorEmployee']);

    return MachineryRequestItem(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      status: (json['status'] ?? 'DRAFT').toString(),
      version: _parseInt(json['version']) ?? 0,
      siteId: (json['siteId'] ?? '').toString(),
      requestingDepartmentId: (json['requestingDepartmentId'] ?? '').toString(),
      machineryDepartmentId: json['machineryDepartmentId']?.toString(),
      selectionMode: (json['selectionMode'] ?? 'MACHINE').toString(),
      machineId: json['machineId']?.toString(),
      categoryId: json['categoryId']?.toString(),
      workTitle: (json['workTitle'] ?? '').toString(),
      workDescription: json['workDescription']?.toString(),
      purpose: (json['purpose'] ?? 'OTHER').toString(),
      purposeDetails: json['purposeDetails']?.toString(),
      requestedStartAt: _parseDate(json['requestedStartAt']),
      requestedEndAt: _parseDate(json['requestedEndAt']),
      estimatedProductiveMinutes: _parseInt(json['estimatedProductiveMinutes']),
      workZone: (_asMap(json['workLocation'])?['zone'] ?? json['workZone'])
          ?.toString(),
      workBlock: (_asMap(json['workLocation'])?['block'] ?? json['workBlock'])
          ?.toString(),
      workFloor: (_asMap(json['workLocation'])?['floor'] ?? json['workFloor'])
          ?.toString(),
      workLandmark:
          (_asMap(json['workLocation'])?['landmark'] ?? json['workLandmark'])
              ?.toString(),
      gpsLat: _parseDouble(
        _asMap(json['workLocation'])?['gpsLat'] ?? json['gpsLat'],
      ),
      gpsLng: _parseDouble(
        _asMap(json['workLocation'])?['gpsLng'] ?? json['gpsLng'],
      ),
      gpsAccuracyM: _parseDouble(
        _asMap(json['workLocation'])?['gpsAccuracyM'] ?? json['gpsAccuracyM'],
      ),
      workQuantity: _parseDouble(json['workQuantity']),
      workQuantityUnit: json['workQuantityUnit']?.toString(),
      capacityRequirement: capMap != null
          ? MachineryCapacityRequirement.fromJson(capMap)
          : null,
      attachmentRequirement: json['attachmentRequirement'],
      operatorRequired: json['operatorRequired'] as bool? ?? true,
      responsibleEmployeeId: json['responsibleEmployeeId']?.toString(),
      supervisorEmployeeId: json['supervisorEmployeeId']?.toString(),
      priority: (json['priority'] ?? 'NORMAL').toString(),
      justification: json['justification']?.toString(),
      remarks: json['remarks']?.toString(),
      attachmentDocumentIds: _parseStringList(json['attachmentDocumentIds']),
      submittedAt: _parseDate(json['submittedAt']),
      decidedMachineId: json['decidedMachineId']?.toString(),
      decidedStartAt: _parseDate(json['decidedStartAt']),
      decidedEndAt: _parseDate(json['decidedEndAt']),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      replayed: json['replayed'] as bool? ?? false,
      site: siteMap != null ? NamedEntityRef.fromJson(siteMap) : null,
      requestingDepartment: reqDeptMap != null
          ? NamedEntityRef.fromJson(reqDeptMap)
          : null,
      machineryDepartment: machDeptMap != null
          ? NamedEntityRef.fromJson(machDeptMap)
          : null,
      machine: machineMap != null ? NamedEntityRef.fromJson(machineMap) : null,
      category: catMap != null ? NamedEntityRef.fromJson(catMap) : null,
      requester: requesterMap != null
          ? NamedEntityRef.fromJson(requesterMap)
          : null,
      responsibleEmployee: respEmpMap != null
          ? NamedEntityRef.fromJson(respEmpMap)
          : null,
      supervisorEmployee: supEmpMap != null
          ? NamedEntityRef.fromJson(supEmpMap)
          : null,
      allocation: _asMap(json['allocation']),
      activeAlternative: _asMap(json['activeAlternative']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    status,
    version,
    siteId,
    requestingDepartmentId,
    machineryDepartmentId,
    selectionMode,
    machineId,
    categoryId,
    workTitle,
    purpose,
    requestedStartAt,
    requestedEndAt,
    priority,
    submittedAt,
    updatedAt,
  ];
}

class MachineryRequestHistoryEvent extends Equatable {
  final String id;
  final String eventType;
  final String? fromStatus;
  final String? toStatus;
  final String? actorName;
  final String? actorEmployeeCode;
  final String? note;
  final DateTime? createdAt;
  final Map<String, dynamic> raw;

  const MachineryRequestHistoryEvent({
    required this.id,
    required this.eventType,
    this.fromStatus,
    this.toStatus,
    this.actorName,
    this.actorEmployeeCode,
    this.note,
    this.createdAt,
    this.raw = const {},
  });

  factory MachineryRequestHistoryEvent.fromJson(Map<String, dynamic> json) {
    final actorMap = _asMap(json['actor']) ?? _asMap(json['actorEmployee']);
    final payload = _asMap(json['payload']);
    return MachineryRequestHistoryEvent(
      id: (json['id'] ?? '').toString(),
      eventType:
          (json['eventType'] ?? json['type'] ?? json['action'] ?? 'EVENT')
              .toString(),
      fromStatus: json['fromStatus']?.toString(),
      toStatus: json['toStatus']?.toString(),
      actorName:
          actorMap?['displayName']?.toString() ??
          actorMap?['name']?.toString() ??
          json['actorName']?.toString(),
      actorEmployeeCode: actorMap?['employeeCode']?.toString(),
      note: (json['note'] ??
              json['reason'] ??
              json['message'] ??
              payload?['question'] ??
              payload?['answer'] ??
              payload?['reason'] ??
              payload?['note'])
          ?.toString(),
      createdAt: _parseDate(json['createdAt'] ?? json['occurredAt']),
      raw: json,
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
    note,
    createdAt,
  ];
}

class ScheduleSearchConflict extends Equatable {
  final String state;
  final DateTime? startUtc;
  final DateTime? endUtc;

  const ScheduleSearchConflict({
    required this.state,
    this.startUtc,
    this.endUtc,
  });

  factory ScheduleSearchConflict.fromJson(Map<String, dynamic> json) {
    return ScheduleSearchConflict(
      state: (json['state'] ?? json['code'] ?? '').toString(),
      startUtc: _parseDate(json['startUtc'] ?? json['from']),
      endUtc: _parseDate(json['endUtc'] ?? json['to']),
    );
  }

  @override
  List<Object?> get props => [state, startUtc, endUtc];
}

class ScheduleSearchSlot extends Equatable {
  final DateTime? from;
  final DateTime? to;
  final bool available;
  final List<ScheduleSearchConflict> conflicts;

  const ScheduleSearchSlot({
    this.from,
    this.to,
    required this.available,
    this.conflicts = const [],
  });

  factory ScheduleSearchSlot.fromJson(Map<String, dynamic> json) {
    final raw = json['conflicts'];
    final conflicts = <ScheduleSearchConflict>[];
    if (raw is List) {
      for (final c in raw) {
        final m = _asMap(c);
        if (m != null) conflicts.add(ScheduleSearchConflict.fromJson(m));
      }
    }
    return ScheduleSearchSlot(
      from: _parseDate(json['from']),
      to: _parseDate(json['to']),
      available: json['available'] as bool? ?? false,
      conflicts: conflicts,
    );
  }

  @override
  List<Object?> get props => [from, to, available, conflicts];
}

class ScheduleSearchCandidate extends Equatable {
  final AvailableMachineRef machine;
  final String availabilityNow;
  final List<String> flags;
  final String? readinessState;
  final ScheduleSearchSlot slot;

  const ScheduleSearchCandidate({
    required this.machine,
    required this.availabilityNow,
    this.flags = const [],
    this.readinessState,
    required this.slot,
  });

  factory ScheduleSearchCandidate.fromJson(Map<String, dynamic> json) {
    final machineMap = _asMap(json['machine']) ?? const <String, dynamic>{};
    final slotMap = _asMap(json['slot']) ?? const <String, dynamic>{};
    return ScheduleSearchCandidate(
      machine: AvailableMachineRef.fromJson(machineMap),
      availabilityNow: (json['availabilityNow'] ?? 'UNKNOWN').toString(),
      flags: _parseStringList(json['flags']),
      readinessState: json['readinessState']?.toString(),
      slot: ScheduleSearchSlot.fromJson(slotMap),
    );
  }

  @override
  List<Object?> get props => [
    machine,
    availabilityNow,
    flags,
    readinessState,
    slot,
  ];
}

class ScheduleSearchResponse extends Equatable {
  final String siteId;
  final DateTime? from;
  final DateTime? to;
  final List<ScheduleSearchCandidate> candidates;
  final int candidateCount;
  final bool truncated;
  final DateTime? evaluatedAt;

  const ScheduleSearchResponse({
    required this.siteId,
    this.from,
    this.to,
    this.candidates = const [],
    this.candidateCount = 0,
    this.truncated = false,
    this.evaluatedAt,
  });

  factory ScheduleSearchResponse.fromJson(Map<String, dynamic> json) {
    final slotMap = _asMap(json['slot']);
    final rawCandidates = json['candidates'];
    final candidates = <ScheduleSearchCandidate>[];
    if (rawCandidates is List) {
      for (final c in rawCandidates) {
        final m = _asMap(c);
        if (m != null) candidates.add(ScheduleSearchCandidate.fromJson(m));
      }
    }
    return ScheduleSearchResponse(
      siteId: (json['siteId'] ?? '').toString(),
      from: _parseDate(slotMap?['from']),
      to: _parseDate(slotMap?['to']),
      candidates: candidates,
      candidateCount: _parseInt(json['candidateCount']) ?? candidates.length,
      truncated: json['truncated'] as bool? ?? false,
      evaluatedAt: _parseDate(json['evaluatedAt']),
    );
  }

  @override
  List<Object?> get props => [
    siteId,
    from,
    to,
    candidates,
    candidateCount,
    truncated,
    evaluatedAt,
  ];
}

class WeekWindowCell extends Equatable {
  final int hour;
  final DateTime? startUtc;
  final DateTime? endUtc;

  const WeekWindowCell({required this.hour, this.startUtc, this.endUtc});

  factory WeekWindowCell.fromJson(Map<String, dynamic> json) {
    return WeekWindowCell(
      hour: _parseInt(json['hour']) ?? 0,
      startUtc: _parseDate(json['startUtc']),
      endUtc: _parseDate(json['endUtc']),
    );
  }

  @override
  List<Object?> get props => [hour, startUtc, endUtc];
}

class WeekWindowDay extends Equatable {
  final String date;
  final List<int> skippedHours;
  final List<WeekWindowCell> cells;

  const WeekWindowDay({
    required this.date,
    this.skippedHours = const [],
    this.cells = const [],
  });

  factory WeekWindowDay.fromJson(Map<String, dynamic> json) {
    final rawSkipped = json['skippedHours'];
    final skipped = <int>[];
    if (rawSkipped is List) {
      for (final s in rawSkipped) {
        final v = _parseInt(s);
        if (v != null) skipped.add(v);
      }
    }
    final rawCells = json['cells'];
    final cells = <WeekWindowCell>[];
    if (rawCells is List) {
      for (final c in rawCells) {
        final m = _asMap(c);
        if (m != null) cells.add(WeekWindowCell.fromJson(m));
      }
    }
    return WeekWindowDay(
      date: (json['date'] ?? '').toString(),
      skippedHours: skipped,
      cells: cells,
    );
  }

  @override
  List<Object?> get props => [date, skippedHours, cells];
}

class WeekMachineCell extends Equatable {
  final String date;
  final int hour;
  final DateTime? startUtc;
  final DateTime? endUtc;
  final String state;
  final List<String> states;
  final bool partial;

  const WeekMachineCell({
    required this.date,
    required this.hour,
    this.startUtc,
    this.endUtc,
    required this.state,
    this.states = const [],
    this.partial = false,
  });

  bool get isAvailable => state.toLowerCase() == 'available' && !partial;

  factory WeekMachineCell.fromJson(Map<String, dynamic> json) {
    return WeekMachineCell(
      date: (json['date'] ?? '').toString(),
      hour: _parseInt(json['hour']) ?? 0,
      startUtc: _parseDate(json['startUtc']),
      endUtc: _parseDate(json['endUtc']),
      state: (json['state'] ?? 'unavailable').toString(),
      states: _parseStringList(json['states']),
      partial: json['partial'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    date,
    hour,
    startUtc,
    endUtc,
    state,
    states,
    partial,
  ];
}

class WeekMachineInterval extends Equatable {
  final String kind;
  final String state;
  final DateTime? startUtc;
  final DateTime? endUtc;
  final bool openEnded;

  const WeekMachineInterval({
    required this.kind,
    required this.state,
    this.startUtc,
    this.endUtc,
    this.openEnded = false,
  });

  factory WeekMachineInterval.fromJson(Map<String, dynamic> json) {
    return WeekMachineInterval(
      kind: (json['kind'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      startUtc: _parseDate(json['startUtc']),
      endUtc: _parseDate(json['endUtc']),
      openEnded: json['openEnded'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [kind, state, startUtc, endUtc, openEnded];
}

class WeekMachineSchedule extends Equatable {
  final AvailableMachineRef machine;
  final String tier;
  final String availabilityNow;
  final List<WeekMachineCell> cells;
  final List<WeekMachineInterval> intervals;

  const WeekMachineSchedule({
    required this.machine,
    required this.tier,
    required this.availabilityNow,
    this.cells = const [],
    this.intervals = const [],
  });

  factory WeekMachineSchedule.fromJson(Map<String, dynamic> json) {
    final machineMap = _asMap(json['machine']) ?? const <String, dynamic>{};
    final rawCells = json['cells'];
    final cells = <WeekMachineCell>[];
    if (rawCells is List) {
      for (final c in rawCells) {
        final m = _asMap(c);
        if (m != null) cells.add(WeekMachineCell.fromJson(m));
      }
    }
    final rawIntervals = json['intervals'];
    final intervals = <WeekMachineInterval>[];
    if (rawIntervals is List) {
      for (final i in rawIntervals) {
        final m = _asMap(i);
        if (m != null) intervals.add(WeekMachineInterval.fromJson(m));
      }
    }
    return WeekMachineSchedule(
      machine: AvailableMachineRef.fromJson(machineMap),
      tier: (json['tier'] ?? 'busy').toString(),
      availabilityNow: (json['availabilityNow'] ?? 'UNKNOWN').toString(),
      cells: cells,
      intervals: intervals,
    );
  }

  @override
  List<Object?> get props => [machine, tier, availabilityNow, cells, intervals];
}

class MachineryScheduleWeekResponse extends Equatable {
  final String timeZone;
  final String? timeZoneSource;
  final List<WeekWindowDay> days;
  final List<WeekMachineSchedule> machines;
  final int machineCount;
  final bool truncated;
  final DateTime? evaluatedAt;

  const MachineryScheduleWeekResponse({
    required this.timeZone,
    this.timeZoneSource,
    this.days = const [],
    this.machines = const [],
    this.machineCount = 0,
    this.truncated = false,
    this.evaluatedAt,
  });

  factory MachineryScheduleWeekResponse.fromJson(Map<String, dynamic> json) {
    final windowMap = _asMap(json['window']) ?? const <String, dynamic>{};
    final rawDays = windowMap['days'];
    final days = <WeekWindowDay>[];
    if (rawDays is List) {
      for (final d in rawDays) {
        final m = _asMap(d);
        if (m != null) days.add(WeekWindowDay.fromJson(m));
      }
    }
    final rawMachines = json['machines'];
    final machines = <WeekMachineSchedule>[];
    if (rawMachines is List) {
      for (final m in rawMachines) {
        final map = _asMap(m);
        if (map != null) machines.add(WeekMachineSchedule.fromJson(map));
      }
    }
    return MachineryScheduleWeekResponse(
      timeZone: (windowMap['timeZone'] ?? 'Asia/Kolkata').toString(),
      timeZoneSource: windowMap['timeZoneSource']?.toString(),
      days: days,
      machines: machines,
      machineCount: _parseInt(json['machineCount']) ?? machines.length,
      truncated: json['truncated'] as bool? ?? false,
      evaluatedAt: _parseDate(json['evaluatedAt']),
    );
  }

  @override
  List<Object?> get props => [
    timeZone,
    timeZoneSource,
    days,
    machines,
    machineCount,
    truncated,
    evaluatedAt,
  ];
}
