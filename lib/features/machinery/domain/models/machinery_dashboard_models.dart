import 'package:equatable/equatable.dart';

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.toInt() ?? 0;
  return 0;
}

double _toDouble(dynamic v) {
  if (v is double) return v;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0.0;
  return 0.0;
}

double? _toDoubleOrNull(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

bool _toBool(dynamic v, [bool fallback = false]) {
  if (v is bool) return v;
  if (v is String) {
    if (v.toLowerCase() == 'true') return true;
    if (v.toLowerCase() == 'false') return false;
  }
  return fallback;
}

Map<String, int> _toIntMap(dynamic v) {
  if (v is! Map) return const {};
  final out = <String, int>{};
  v.forEach((k, val) {
    out[k.toString()] = _toInt(val);
  });
  return out;
}

Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return v.map((k, val) => MapEntry(k.toString(), val));
  return const {};
}

List<dynamic> _asList(dynamic v) {
  if (v is List) return v;
  return const [];
}

/// Shared query parameters for all `/api/v1/machinery/dashboard/*` endpoints.
class MachineryDashboardQuery extends Equatable {
  final String? siteId;
  final String? projectId;
  final String? machineryDepartmentId;
  final String? categoryId;
  final String? machineId;
  final String? ownershipType;
  final String? providerId;
  final DateTime? from;
  final DateTime? to;
  final String? operatorEmployeeId;
  final String? requestStatus;
  final String? availabilityNow;
  final String? flag;
  final String? inspectionStatus;
  final int? dueWithinDays;
  final String? cursor;
  final int? limit;

  const MachineryDashboardQuery({
    this.siteId,
    this.projectId,
    this.machineryDepartmentId,
    this.categoryId,
    this.machineId,
    this.ownershipType,
    this.providerId,
    this.from,
    this.to,
    this.operatorEmployeeId,
    this.requestStatus,
    this.availabilityNow,
    this.flag,
    this.inspectionStatus,
    this.dueWithinDays,
    this.cursor,
    this.limit,
  });

  MachineryDashboardQuery copyWith({
    String? siteId,
    bool clearSiteId = false,
    String? projectId,
    String? machineryDepartmentId,
    String? categoryId,
    String? machineId,
    String? ownershipType,
    String? providerId,
    DateTime? from,
    DateTime? to,
    String? operatorEmployeeId,
    String? requestStatus,
    String? availabilityNow,
    bool clearAvailabilityNow = false,
    String? flag,
    bool clearFlag = false,
    String? inspectionStatus,
    int? dueWithinDays,
    String? cursor,
    bool clearCursor = false,
    int? limit,
  }) {
    return MachineryDashboardQuery(
      siteId: clearSiteId ? null : (siteId ?? this.siteId),
      projectId: projectId ?? this.projectId,
      machineryDepartmentId:
          machineryDepartmentId ?? this.machineryDepartmentId,
      categoryId: categoryId ?? this.categoryId,
      machineId: machineId ?? this.machineId,
      ownershipType: ownershipType ?? this.ownershipType,
      providerId: providerId ?? this.providerId,
      from: from ?? this.from,
      to: to ?? this.to,
      operatorEmployeeId: operatorEmployeeId ?? this.operatorEmployeeId,
      requestStatus: requestStatus ?? this.requestStatus,
      availabilityNow: clearAvailabilityNow
          ? null
          : (availabilityNow ?? this.availabilityNow),
      flag: clearFlag ? null : (flag ?? this.flag),
      inspectionStatus: inspectionStatus ?? this.inspectionStatus,
      dueWithinDays: dueWithinDays ?? this.dueWithinDays,
      cursor: clearCursor ? null : (cursor ?? this.cursor),
      limit: limit ?? this.limit,
    );
  }

  void _put(Map<String, dynamic> map, String key, String? value) {
    final trimmed = value?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      map[key] = trimmed;
    }
  }

  Map<String, dynamic> toScopeParams() {
    final map = <String, dynamic>{};
    _put(map, 'siteId', siteId);
    _put(map, 'projectId', projectId);
    _put(map, 'machineryDepartmentId', machineryDepartmentId);
    _put(map, 'categoryId', categoryId);
    _put(map, 'machineId', machineId);
    _put(map, 'ownershipType', ownershipType);
    _put(map, 'providerId', providerId);
    return map;
  }

  Map<String, dynamic> toPeriodParams() {
    final map = toScopeParams();
    final effectiveTo = to ?? DateTime.now().toUtc();
    var effectiveFrom = from ?? effectiveTo.subtract(const Duration(days: 30));
    // API strictly bounds period window to 93 days.
    if (effectiveTo.difference(effectiveFrom).inDays > 93) {
      effectiveFrom = effectiveTo.subtract(const Duration(days: 92));
    }
    if (!effectiveFrom.isBefore(effectiveTo)) {
      effectiveFrom = effectiveTo.subtract(const Duration(days: 1));
    }
    map['from'] = effectiveFrom.toUtc().toIso8601String();
    map['to'] = effectiveTo.toUtc().toIso8601String();
    return map;
  }

  Map<String, dynamic> toFleetMachinesParams() {
    final map = toScopeParams();
    _put(map, 'availabilityNow', availabilityNow);
    _put(map, 'flag', flag);
    _put(map, 'cursor', cursor);
    if (limit != null) map['limit'] = limit;
    return map;
  }

  Map<String, dynamic> toBookingsParams() {
    final map = toPeriodParams();
    _put(map, 'operatorEmployeeId', operatorEmployeeId);
    _put(map, 'requestStatus', requestStatus);
    return map;
  }

  Map<String, dynamic> toOperatorsParams() {
    final map = toPeriodParams();
    _put(map, 'operatorEmployeeId', operatorEmployeeId);
    _put(map, 'cursor', cursor);
    if (limit != null) map['limit'] = limit;
    return map;
  }

  Map<String, dynamic> toInspectionsParams() {
    final map = toScopeParams();
    _put(map, 'inspectionStatus', inspectionStatus);
    if (dueWithinDays != null) map['dueWithinDays'] = dueWithinDays;
    return map;
  }

  Map<String, dynamic> toFuelParams() => toPeriodParams();

  Map<String, dynamic> toActionRequiredParams() {
    final map = <String, dynamic>{};
    _put(map, 'siteId', siteId);
    _put(map, 'projectId', projectId);
    _put(map, 'machineryDepartmentId', machineryDepartmentId);
    _put(map, 'categoryId', categoryId);
    _put(map, 'machineId', machineId);
    _put(map, 'cursor', cursor);
    if (limit != null) map['limit'] = limit;
    return map;
  }

  Map<String, dynamic> toActivityParams() {
    final map = <String, dynamic>{};
    _put(map, 'siteId', siteId);
    _put(map, 'projectId', projectId);
    _put(map, 'cursor', cursor);
    if (limit != null) map['limit'] = limit;
    return map;
  }

  @override
  List<Object?> get props => [
        siteId,
        projectId,
        machineryDepartmentId,
        categoryId,
        machineId,
        ownershipType,
        providerId,
        from,
        to,
        operatorEmployeeId,
        requestStatus,
        availabilityNow,
        flag,
        inspectionStatus,
        dueWithinDays,
        cursor,
        limit,
      ];
}

/// Authorized filter options from `GET /api/v1/machinery/dashboard/filters`.
class MachineryFilterOption extends Equatable {
  final String id;
  final String code;
  final String name;
  final String? siteId;
  final String? projectId;
  final String? projectName;

  const MachineryFilterOption({
    required this.id,
    this.code = '',
    required this.name,
    this.siteId,
    this.projectId,
    this.projectName,
  });

  factory MachineryFilterOption.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['siteId'] ?? json['key'] ?? '').toString();
    final code = (json['code'] ?? json['key'] ?? '').toString();
    final name = (json['name'] ??
            json['displayName'] ??
            json['label'] ??
            code)
        .toString();
    final proj = _asMap(json['project']);
    return MachineryFilterOption(
      id: id,
      code: code,
      name: name.isNotEmpty ? name : id,
      siteId: json['siteId']?.toString(),
      projectId: (json['projectId'] ?? proj['id'])?.toString(),
      projectName: (json['projectName'] ?? proj['name'])?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, code, name, siteId, projectId];
}

class MachineryDashboardFilters extends Equatable {
  final List<MachineryFilterOption> sites;
  final List<MachineryFilterOption> projects;
  final List<MachineryFilterOption> departments;
  final List<MachineryFilterOption> categories;
  final List<MachineryFilterOption> machines;
  final List<MachineryFilterOption> providers;
  final List<String> ownershipTypes;
  final Map<String, dynamic> raw;

  const MachineryDashboardFilters({
    this.sites = const [],
    this.projects = const [],
    this.departments = const [],
    this.categories = const [],
    this.machines = const [],
    this.providers = const [],
    this.ownershipTypes = const [],
    this.raw = const {},
  });

  static List<MachineryFilterOption> _parseOptions(dynamic raw) {
    return _asList(raw)
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => MachineryFilterOption.fromJson(_asMap(e)))
        .where((e) => e.id.isNotEmpty)
        .toList();
  }

  factory MachineryDashboardFilters.fromJson(Map<String, dynamic> json) {
    return MachineryDashboardFilters(
      sites: _parseOptions(json['sites']),
      projects: _parseOptions(json['projects']),
      departments: _parseOptions(
        json['departments'] ?? json['machineryDepartments'],
      ),
      categories: _parseOptions(json['categories']),
      machines: _parseOptions(json['machines']),
      providers: _parseOptions(json['providers']),
      ownershipTypes: _asList(json['ownershipTypes'])
          .map((e) => e is Map ? (e['key'] ?? e['value'] ?? '').toString() : e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
      raw: json,
    );
  }

  @override
  List<Object?> get props =>
      [sites, projects, departments, categories, machines, providers, ownershipTypes];
}

/// `GET /api/v1/machinery/dashboard/overview`
class MachineryDashboardCoverage extends Equatable {
  final bool allSites;
  final int siteCount;
  final bool closedOut;

  const MachineryDashboardCoverage({
    this.allSites = false,
    this.siteCount = 0,
    this.closedOut = false,
  });

  factory MachineryDashboardCoverage.fromJson(Map<String, dynamic> json) {
    return MachineryDashboardCoverage(
      allSites: _toBool(json['allSites']),
      siteCount: _toInt(json['siteCount']),
      closedOut: _toBool(json['closedOut']),
    );
  }

  @override
  List<Object?> get props => [allSites, siteCount, closedOut];
}

class MachinerySectionAvailability extends Equatable {
  final bool available;
  final bool costsAuthorized;
  final String? reason;

  const MachinerySectionAvailability({
    this.available = false,
    this.costsAuthorized = false,
    this.reason,
  });

  factory MachinerySectionAvailability.fromJson(Map<String, dynamic> json) {
    return MachinerySectionAvailability(
      available: _toBool(json['available']),
      costsAuthorized: _toBool(json['costsAuthorized']),
      reason: json['reason']?.toString(),
    );
  }

  @override
  List<Object?> get props => [available, costsAuthorized, reason];
}

class MachineryOverviewCards extends Equatable {
  final int machinesTotal;
  final int availableNow;
  final int reservedNow;
  final int upcomingReserved;
  final int inUseNow;
  final int handedOver;
  final int awaitingReturnConfirm;
  final int awaitingRequesterReview;
  final int lateReturns;
  final int safetyHolds;
  final int maintenanceOrGarage;
  final int pendingRequestReviews;
  final int activeJobs;
  final int inspectionsOverdue;

  const MachineryOverviewCards({
    this.machinesTotal = 0,
    this.availableNow = 0,
    this.reservedNow = 0,
    this.upcomingReserved = 0,
    this.inUseNow = 0,
    this.handedOver = 0,
    this.awaitingReturnConfirm = 0,
    this.awaitingRequesterReview = 0,
    this.lateReturns = 0,
    this.safetyHolds = 0,
    this.maintenanceOrGarage = 0,
    this.pendingRequestReviews = 0,
    this.activeJobs = 0,
    this.inspectionsOverdue = 0,
  });

  factory MachineryOverviewCards.fromJson(Map<String, dynamic> json) {
    return MachineryOverviewCards(
      machinesTotal: _toInt(json['machinesTotal']),
      availableNow: _toInt(json['availableNow']),
      reservedNow: _toInt(json['reservedNow']),
      upcomingReserved: _toInt(json['upcomingReserved']),
      inUseNow: _toInt(json['inUseNow']),
      handedOver: _toInt(json['handedOver']),
      awaitingReturnConfirm: _toInt(json['awaitingReturnConfirm']),
      awaitingRequesterReview: _toInt(json['awaitingRequesterReview']),
      lateReturns: _toInt(json['lateReturns']),
      safetyHolds: _toInt(json['safetyHolds']),
      maintenanceOrGarage: _toInt(json['maintenanceOrGarage']),
      pendingRequestReviews: _toInt(json['pendingRequestReviews']),
      activeJobs: _toInt(json['activeJobs']),
      inspectionsOverdue: _toInt(json['inspectionsOverdue']),
    );
  }

  @override
  List<Object?> get props => [
        machinesTotal,
        availableNow,
        reservedNow,
        upcomingReserved,
        inUseNow,
        handedOver,
        awaitingReturnConfirm,
        awaitingRequesterReview,
        lateReturns,
        safetyHolds,
        maintenanceOrGarage,
        pendingRequestReviews,
        activeJobs,
        inspectionsOverdue,
      ];
}

class MachineryDashboardOverview extends Equatable {
  final String generatedAt;
  final String snapshot;
  final MachineryDashboardCoverage coverage;
  final MachineryOverviewCards cards;
  final Map<String, MachinerySectionAvailability> sections;

  const MachineryDashboardOverview({
    this.generatedAt = '',
    this.snapshot = 'LIVE',
    this.coverage = const MachineryDashboardCoverage(),
    this.cards = const MachineryOverviewCards(),
    this.sections = const {},
  });

  bool sectionAvailable(String key) => sections[key]?.available ?? true;

  factory MachineryDashboardOverview.fromJson(Map<String, dynamic> json) {
    final rawSections = _asMap(json['sections']);
    final parsedSections = <String, MachinerySectionAvailability>{};
    rawSections.forEach((k, v) {
      parsedSections[k] = MachinerySectionAvailability.fromJson(_asMap(v));
    });
    return MachineryDashboardOverview(
      generatedAt: (json['generatedAt'] ?? '').toString(),
      snapshot: (json['snapshot'] ?? 'LIVE').toString(),
      coverage: MachineryDashboardCoverage.fromJson(_asMap(json['coverage'])),
      cards: MachineryOverviewCards.fromJson(_asMap(json['cards'])),
      sections: parsedSections,
    );
  }

  @override
  List<Object?> get props => [generatedAt, snapshot, coverage, cards, sections];
}

/// `GET /api/v1/machinery/dashboard/fleet`
class MachineryReadinessSummary extends Equatable {
  final int ready;
  final int readyWithAdvisory;
  final int notReady;
  final int unknownConfiguration;

  const MachineryReadinessSummary({
    this.ready = 0,
    this.readyWithAdvisory = 0,
    this.notReady = 0,
    this.unknownConfiguration = 0,
  });

  factory MachineryReadinessSummary.fromJson(Map<String, dynamic> json) {
    return MachineryReadinessSummary(
      ready: _toInt(json['ready']),
      readyWithAdvisory: _toInt(json['readyWithAdvisory']),
      notReady: _toInt(json['notReady']),
      unknownConfiguration: _toInt(json['unknownConfiguration']),
    );
  }

  @override
  List<Object?> get props =>
      [ready, readyWithAdvisory, notReady, unknownConfiguration];
}

class MachineryFleetSummary extends Equatable {
  final String snapshot;
  final Map<String, int> byPrimaryStatus;
  final Map<String, int> byFlag;
  final Map<String, int> byOwnership;
  final Map<String, int> bySite;
  final MachineryReadinessSummary readiness;
  final int total;

  const MachineryFleetSummary({
    this.snapshot = 'LIVE',
    this.byPrimaryStatus = const {},
    this.byFlag = const {},
    this.byOwnership = const {},
    this.bySite = const {},
    this.readiness = const MachineryReadinessSummary(),
    this.total = 0,
  });

  factory MachineryFleetSummary.fromJson(Map<String, dynamic> json) {
    return MachineryFleetSummary(
      snapshot: (json['snapshot'] ?? 'LIVE').toString(),
      byPrimaryStatus: _toIntMap(json['byPrimaryStatus']),
      byFlag: _toIntMap(json['byFlag']),
      byOwnership: _toIntMap(json['byOwnership']),
      bySite: _toIntMap(json['bySite']),
      readiness: MachineryReadinessSummary.fromJson(_asMap(json['readiness'])),
      total: _toInt(json['total']),
    );
  }

  @override
  List<Object?> get props =>
      [snapshot, byPrimaryStatus, byFlag, byOwnership, bySite, readiness, total];
}

/// `GET /api/v1/machinery/dashboard/fleet/machines`
class MachineryFleetMachineItem extends Equatable {
  final String machineId;
  final String code;
  final String name;
  final String? siteId;
  final String? categoryId;
  final String? ownershipType;
  final String availabilityNow;
  final List<String> flags;
  final String readinessState;
  final int activeHoldCount;
  final int openCriticalDefects;
  final String? custodyAllocationId;
  final String? custodyCode;
  final String? custodyEffectiveEndAt;
  final String? estimatedNextAvailableAt;

  const MachineryFleetMachineItem({
    required this.machineId,
    this.code = '',
    this.name = '',
    this.siteId,
    this.categoryId,
    this.ownershipType,
    this.availabilityNow = 'UNKNOWN_CONFIGURATION',
    this.flags = const [],
    this.readinessState = '',
    this.activeHoldCount = 0,
    this.openCriticalDefects = 0,
    this.custodyAllocationId,
    this.custodyCode,
    this.custodyEffectiveEndAt,
    this.estimatedNextAvailableAt,
  });

  factory MachineryFleetMachineItem.fromJson(Map<String, dynamic> json) {
    final machine = _asMap(json['machine']);
    final readiness = _asMap(json['readiness']);
    final custody = json['custody'] is Map ? _asMap(json['custody']) : null;
    return MachineryFleetMachineItem(
      machineId: (machine['id'] ?? json['machineId'] ?? json['id'] ?? '').toString(),
      code: (machine['code'] ?? '').toString(),
      name: (machine['name'] ?? '').toString(),
      siteId: machine['siteId']?.toString(),
      categoryId: machine['categoryId']?.toString(),
      ownershipType: machine['ownershipType']?.toString(),
      availabilityNow: (json['availabilityNow'] ?? 'UNAVAILABLE').toString(),
      flags: _asList(json['flags']).map((e) => e.toString()).toList(),
      readinessState: (readiness['state'] ?? '').toString(),
      activeHoldCount: _toInt(readiness['activeHoldCount']),
      openCriticalDefects: _toInt(readiness['openCriticalDefects']),
      custodyAllocationId: custody?['allocationId']?.toString(),
      custodyCode: custody?['code']?.toString(),
      custodyEffectiveEndAt: custody?['effectiveEndAt']?.toString(),
      estimatedNextAvailableAt: json['estimatedNextAvailableAt']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        machineId,
        code,
        name,
        availabilityNow,
        flags,
        readinessState,
        activeHoldCount,
        openCriticalDefects,
      ];
}

class MachineryFleetMachinePage extends Equatable {
  final List<MachineryFleetMachineItem> items;
  final String? nextCursor;

  const MachineryFleetMachinePage({
    this.items = const [],
    this.nextCursor,
  });

  factory MachineryFleetMachinePage.fromJson(Map<String, dynamic> json) {
    return MachineryFleetMachinePage(
      items: _asList(json['items'])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => MachineryFleetMachineItem.fromJson(_asMap(e)))
          .toList(),
      nextCursor: json['nextCursor']?.toString(),
    );
  }

  @override
  List<Object?> get props => [items, nextCursor];
}

/// `GET /api/v1/machinery/dashboard/bookings`
class MachineryCompletedAllocationItem extends Equatable {
  final String allocationId;
  final String code;
  final String? machineId;
  final String? actualReleaseAt;
  final String? completionReportId;
  final String? completionReportStatus;

  const MachineryCompletedAllocationItem({
    required this.allocationId,
    this.code = '',
    this.machineId,
    this.actualReleaseAt,
    this.completionReportId,
    this.completionReportStatus,
  });

  factory MachineryCompletedAllocationItem.fromJson(Map<String, dynamic> json) {
    final report = json['completionReport'] is Map
        ? _asMap(json['completionReport'])
        : null;
    return MachineryCompletedAllocationItem(
      allocationId: (json['allocationId'] ?? json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      machineId: json['machineId']?.toString(),
      actualReleaseAt: json['actualReleaseAt']?.toString(),
      completionReportId: report?['id']?.toString(),
      completionReportStatus: report?['status']?.toString(),
    );
  }

  @override
  List<Object?> get props => [allocationId, code, actualReleaseAt];
}

class MachineryBookingsSummary extends Equatable {
  final String? periodFrom;
  final String? periodTo;
  final String periodBasis;

  final int submittedInPeriod;
  final Map<String, int> submittedByCurrentStatus;
  final int decidedAccepted;
  final int decidedRejected;
  final int decidedCancelled;
  final int decidedExpired;
  final int queuePendingReview;
  final int queueOnHold;
  final int queueClarificationRequired;
  final int queueAlternativeProposed;

  final int upcomingReserved;
  final int activeJobs;
  final int overdueCustody;
  final int pendingExtensionDecisions;
  final int missingPreWorkReports;
  final int completionPendingSubmission;
  final int awaitingRequesterReview;
  final int completionReturnedOrDisputed;

  final int bookedMinutes;
  final int recordedWorkMinutes;
  final int provisionalWorkMinutes;
  final double engineHours;
  final int engineHoursAllocations;

  final bool utilizationAvailable;
  final String? utilizationReason;
  final String? utilizationDetail;

  final List<MachineryCompletedAllocationItem> recentCompleted;

  const MachineryBookingsSummary({
    this.periodFrom,
    this.periodTo,
    this.periodBasis = 'POSTED',
    this.submittedInPeriod = 0,
    this.submittedByCurrentStatus = const {},
    this.decidedAccepted = 0,
    this.decidedRejected = 0,
    this.decidedCancelled = 0,
    this.decidedExpired = 0,
    this.queuePendingReview = 0,
    this.queueOnHold = 0,
    this.queueClarificationRequired = 0,
    this.queueAlternativeProposed = 0,
    this.upcomingReserved = 0,
    this.activeJobs = 0,
    this.overdueCustody = 0,
    this.pendingExtensionDecisions = 0,
    this.missingPreWorkReports = 0,
    this.completionPendingSubmission = 0,
    this.awaitingRequesterReview = 0,
    this.completionReturnedOrDisputed = 0,
    this.bookedMinutes = 0,
    this.recordedWorkMinutes = 0,
    this.provisionalWorkMinutes = 0,
    this.engineHours = 0,
    this.engineHoursAllocations = 0,
    this.utilizationAvailable = false,
    this.utilizationReason,
    this.utilizationDetail,
    this.recentCompleted = const [],
  });

  factory MachineryBookingsSummary.fromJson(Map<String, dynamic> json) {
    final period = _asMap(json['period']);
    final requests = _asMap(json['requests']);
    final decided = _asMap(requests['decidedInPeriod']);
    final queues = _asMap(requests['currentQueues']);
    final allocations = _asMap(json['allocations']);
    final hours = _asMap(json['hours']);
    final utilization = _asMap(json['utilization']);

    return MachineryBookingsSummary(
      periodFrom: period['from']?.toString(),
      periodTo: period['to']?.toString(),
      periodBasis: (period['basis'] ?? 'POSTED').toString(),
      submittedInPeriod: _toInt(requests['submittedInPeriod']),
      submittedByCurrentStatus: _toIntMap(requests['submittedByCurrentStatus']),
      decidedAccepted: _toInt(decided['accepted']),
      decidedRejected: _toInt(decided['rejected']),
      decidedCancelled: _toInt(decided['cancelled']),
      decidedExpired: _toInt(decided['expired']),
      queuePendingReview: _toInt(queues['pendingReview']),
      queueOnHold: _toInt(queues['onHold']),
      queueClarificationRequired: _toInt(queues['clarificationRequired']),
      queueAlternativeProposed: _toInt(queues['alternativeProposed']),
      upcomingReserved: _toInt(allocations['upcomingReserved']),
      activeJobs: _toInt(allocations['activeJobs']),
      overdueCustody: _toInt(allocations['overdueCustody']),
      pendingExtensionDecisions: _toInt(allocations['pendingExtensionDecisions']),
      missingPreWorkReports: _toInt(allocations['missingPreWorkReports']),
      completionPendingSubmission:
          _toInt(allocations['completionPendingSubmission']),
      awaitingRequesterReview: _toInt(allocations['awaitingRequesterReview']),
      completionReturnedOrDisputed:
          _toInt(allocations['completionReturnedOrDisputed']),
      bookedMinutes: _toInt(hours['bookedMinutes']),
      recordedWorkMinutes: _toInt(hours['recordedWorkMinutes']),
      provisionalWorkMinutes: _toInt(hours['provisionalWorkMinutes']),
      engineHours: _toDouble(hours['engineHours']),
      engineHoursAllocations: _toInt(hours['engineHoursAllocations']),
      utilizationAvailable: _toBool(utilization['available']),
      utilizationReason: utilization['reason']?.toString(),
      utilizationDetail: utilization['detail']?.toString(),
      recentCompleted: _asList(json['recentCompleted'])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => MachineryCompletedAllocationItem.fromJson(_asMap(e)))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        submittedInPeriod,
        queuePendingReview,
        activeJobs,
        overdueCustody,
        bookedMinutes,
        recordedWorkMinutes,
        engineHours,
        recentCompleted,
      ];
}

/// `GET /api/v1/machinery/dashboard/operators`
class MachineryOperatorDashboardItem extends Equatable {
  final String employeeId;
  final String displayName;
  final String employeeCode;
  final String? designation;
  final String? eligibility;
  final bool siteSuspended;
  final String? engagementSourceKind;
  final String? engagementSiteName;
  final int recordedWorkMinutes;
  final int provisionalWorkMinutes;
  final int allocationCount;
  final bool evidenceIncomplete;

  const MachineryOperatorDashboardItem({
    required this.employeeId,
    this.displayName = '',
    this.employeeCode = '',
    this.designation,
    this.eligibility,
    this.siteSuspended = false,
    this.engagementSourceKind,
    this.engagementSiteName,
    this.recordedWorkMinutes = 0,
    this.provisionalWorkMinutes = 0,
    this.allocationCount = 0,
    this.evidenceIncomplete = false,
  });

  factory MachineryOperatorDashboardItem.fromJson(Map<String, dynamic> json) {
    final emp = _asMap(json['employee']);
    final eng = json['engagement'] is Map ? _asMap(json['engagement']) : null;
    final engSite = eng != null && eng['site'] is Map ? _asMap(eng['site']) : null;
    return MachineryOperatorDashboardItem(
      employeeId: (json['employeeId'] ?? emp['id'] ?? '').toString(),
      displayName: (emp['displayName'] ?? emp['name'] ?? json['displayName'] ?? '').toString(),
      employeeCode: (emp['employeeCode'] ?? emp['code'] ?? '').toString(),
      designation: emp['designation']?.toString(),
      eligibility: json['eligibility']?.toString(),
      siteSuspended: _toBool(json['siteSuspended']),
      engagementSourceKind: eng?['sourceKind']?.toString(),
      engagementSiteName: engSite?['name']?.toString(),
      recordedWorkMinutes: _toInt(json['recordedWorkMinutes']),
      provisionalWorkMinutes: _toInt(json['provisionalWorkMinutes']),
      allocationCount: _toInt(json['allocationCount']),
      evidenceIncomplete: _toBool(json['evidenceIncomplete']),
    );
  }

  @override
  List<Object?> get props => [
        employeeId,
        displayName,
        eligibility,
        siteSuspended,
        recordedWorkMinutes,
        allocationCount,
      ];
}

class MachineryOperatorsSummary extends Equatable {
  final bool available;
  final String? reason;
  final String periodBasis;
  final int operatorsInScope;
  final int eligible;
  final int siteSuspended;
  final int workingInPeriod;
  final int assignedInPeriod;
  final int competencyPendingReview;
  final int competencyExpiringSoon;
  final List<MachineryOperatorDashboardItem> items;
  final String? nextCursor;

  const MachineryOperatorsSummary({
    this.available = true,
    this.reason,
    this.periodBasis = 'RECORDED_WORK_WINDOW',
    this.operatorsInScope = 0,
    this.eligible = 0,
    this.siteSuspended = 0,
    this.workingInPeriod = 0,
    this.assignedInPeriod = 0,
    this.competencyPendingReview = 0,
    this.competencyExpiringSoon = 0,
    this.items = const [],
    this.nextCursor,
  });

  factory MachineryOperatorsSummary.fromJson(Map<String, dynamic> json) {
    if (json['available'] == false) {
      return MachineryOperatorsSummary(
        available: false,
        reason: json['reason']?.toString(),
      );
    }
    final period = _asMap(json['period']);
    final summary = _asMap(json['summary']);
    final gaps = _asMap(summary['competencyEvidenceGaps']);
    return MachineryOperatorsSummary(
      available: true,
      periodBasis: (period['basis'] ?? 'RECORDED_WORK_WINDOW').toString(),
      operatorsInScope: _toInt(summary['operatorsInScope']),
      eligible: _toInt(summary['eligible']),
      siteSuspended: _toInt(summary['siteSuspended']),
      workingInPeriod: _toInt(summary['workingInPeriod']),
      assignedInPeriod: _toInt(summary['assignedInPeriod']),
      competencyPendingReview: _toInt(gaps['pendingReview']),
      competencyExpiringSoon: _toInt(gaps['expiringSoon']),
      items: _asList(json['items'])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => MachineryOperatorDashboardItem.fromJson(_asMap(e)))
          .toList(),
      nextCursor: json['nextCursor']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        available,
        reason,
        operatorsInScope,
        eligible,
        workingInPeriod,
        items,
        nextCursor,
      ];
}

/// `GET /api/v1/machinery/dashboard/inspections`
class MachineryInspectionsSummary extends Equatable {
  final String snapshot;
  final int dueWithinDays;

  final int tasksOpen;
  final Map<String, int> tasksByStatus;
  final int tasksOverdue;
  final int tasksDepartmentPool;
  final int tasksEscalatedUnassigned;
  final int tasksConfigurationGaps;

  final int reportsInProgress;
  final int reportsSubmittedAwaitingReview;
  final int reportsReturnedForCorrection;

  final int defectsOpen;
  final Map<String, int> defectsBySeverity;

  final int holdsActive;
  final int holdsProvisional;
  final int holdsPendingRelease;

  final int externalExamsDueSoon;
  final int externalExamsExpired;

  final int maintenanceOpenEpisodes;
  final Map<String, int> maintenanceByStatus;
  final int maintenancePendingReturnToService;

  final int documentsExpired;
  final int documentsExpiringSoon;

  const MachineryInspectionsSummary({
    this.snapshot = 'LIVE',
    this.dueWithinDays = 30,
    this.tasksOpen = 0,
    this.tasksByStatus = const {},
    this.tasksOverdue = 0,
    this.tasksDepartmentPool = 0,
    this.tasksEscalatedUnassigned = 0,
    this.tasksConfigurationGaps = 0,
    this.reportsInProgress = 0,
    this.reportsSubmittedAwaitingReview = 0,
    this.reportsReturnedForCorrection = 0,
    this.defectsOpen = 0,
    this.defectsBySeverity = const {},
    this.holdsActive = 0,
    this.holdsProvisional = 0,
    this.holdsPendingRelease = 0,
    this.externalExamsDueSoon = 0,
    this.externalExamsExpired = 0,
    this.maintenanceOpenEpisodes = 0,
    this.maintenanceByStatus = const {},
    this.maintenancePendingReturnToService = 0,
    this.documentsExpired = 0,
    this.documentsExpiringSoon = 0,
  });

  factory MachineryInspectionsSummary.fromJson(Map<String, dynamic> json) {
    final tasks = _asMap(json['tasks']);
    final reports = _asMap(json['reports']);
    final defects = _asMap(json['defects']);
    final holds = _asMap(json['safetyHolds']);
    final exams = _asMap(json['externalExaminations']);
    final maint = _asMap(json['maintenance']);
    final docs = _asMap(json['documents']);

    return MachineryInspectionsSummary(
      snapshot: (json['snapshot'] ?? 'LIVE').toString(),
      dueWithinDays: _toInt(json['dueWithinDays']) == 0
          ? 30
          : _toInt(json['dueWithinDays']),
      tasksOpen: _toInt(tasks['open']),
      tasksByStatus: _toIntMap(tasks['byStatus']),
      tasksOverdue: _toInt(tasks['overdue']),
      tasksDepartmentPool: _toInt(tasks['departmentPool']),
      tasksEscalatedUnassigned: _toInt(tasks['escalatedUnassigned']),
      tasksConfigurationGaps: _toInt(tasks['configurationGaps']),
      reportsInProgress: _toInt(reports['inProgress']),
      reportsSubmittedAwaitingReview: _toInt(reports['submittedAwaitingReview']),
      reportsReturnedForCorrection: _toInt(reports['returnedForCorrection']),
      defectsOpen: _toInt(defects['open']),
      defectsBySeverity: _toIntMap(defects['bySeverity']),
      holdsActive: _toInt(holds['active']),
      holdsProvisional: _toInt(holds['provisional']),
      holdsPendingRelease: _toInt(holds['pendingRelease']),
      externalExamsDueSoon: _toInt(exams['dueSoon']),
      externalExamsExpired: _toInt(exams['expired']),
      maintenanceOpenEpisodes: _toInt(maint['openEpisodes']),
      maintenanceByStatus: _toIntMap(maint['byStatus']),
      maintenancePendingReturnToService:
          _toInt(maint['pendingReturnToService']),
      documentsExpired: _toInt(docs['expired']),
      documentsExpiringSoon: _toInt(docs['expiringSoon']),
    );
  }

  @override
  List<Object?> get props => [
        tasksOpen,
        tasksOverdue,
        defectsOpen,
        holdsActive,
        maintenanceOpenEpisodes,
        documentsExpired,
      ];
}

/// `GET /api/v1/machinery/dashboard/fuel`
class MachineryFuelStorageSnapshot extends Equatable {
  final String id;
  final String code;
  final String name;
  final String? siteId;
  final String? departmentId;
  final double postedBalanceLitres;
  final double lowStockThresholdLitres;
  final double? openingLitres;
  final double? closingLitres;
  final bool isLow;
  final bool initialized;

  const MachineryFuelStorageSnapshot({
    required this.id,
    this.code = '',
    this.name = '',
    this.siteId,
    this.departmentId,
    this.postedBalanceLitres = 0,
    this.lowStockThresholdLitres = 0,
    this.openingLitres,
    this.closingLitres,
    this.isLow = false,
    this.initialized = true,
  });

  factory MachineryFuelStorageSnapshot.fromJson(Map<String, dynamic> json) {
    return MachineryFuelStorageSnapshot(
      id: (json['storageId'] ?? json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      siteId: json['siteId']?.toString(),
      departmentId: json['departmentId']?.toString(),
      postedBalanceLitres: _toDouble(json['postedBalanceLitres']),
      lowStockThresholdLitres: _toDouble(json['lowStockThresholdLitres']),
      openingLitres: _toDoubleOrNull(json['openingLitres']),
      closingLitres: _toDoubleOrNull(json['closingLitres']),
      isLow: _toBool(json['lowStock'] ?? json['isLow']),
      initialized: _toBool(json['initialized'], true),
    );
  }

  @override
  List<Object?> get props => [id, code, postedBalanceLitres, isLow, initialized];
}

class MachineryFuelEntryTypeFlow extends Equatable {
  final double inLitres;
  final double outLitres;
  final int entries;

  const MachineryFuelEntryTypeFlow({
    this.inLitres = 0,
    this.outLitres = 0,
    this.entries = 0,
  });

  factory MachineryFuelEntryTypeFlow.fromDynamic(dynamic raw) {
    if (raw is Map) {
      final m = _asMap(raw);
      return MachineryFuelEntryTypeFlow(
        inLitres: _toDouble(m['inLitres']),
        outLitres: _toDouble(m['outLitres']),
        entries: _toInt(m['entries']),
      );
    }
    return MachineryFuelEntryTypeFlow(entries: _toInt(raw));
  }

  @override
  List<Object?> get props => [inLitres, outLitres, entries];
}

class MachineryFuelMachineIssue extends Equatable {
  final String machineId;
  final String machineCode;
  final double litres;

  const MachineryFuelMachineIssue({
    required this.machineId,
    this.machineCode = '',
    required this.litres,
  });

  factory MachineryFuelMachineIssue.fromJson(Map<String, dynamic> json) {
    return MachineryFuelMachineIssue(
      machineId: (json['machineId'] ?? '').toString(),
      machineCode: (json['machineCode'] ?? '').toString(),
      litres: _toDouble(json['litres']),
    );
  }

  @override
  List<Object?> get props => [machineId, machineCode, litres];
}

class MachineryFuelSummary extends Equatable {
  final bool available;
  final String? reason;
  final bool costsAuthorized;
  final double? receiptsInr;
  final int receiptsMissingPrice;
  final String periodBasis;

  final int stockStorages;
  final double stockPostedLitres;
  final int stockLowCount;
  final int stockUninitializedCount;
  final List<MachineryFuelStorageSnapshot> storages;

  final double openingLitres;
  final double inflowsLitres;
  final double outflowsLitres;
  final double closingLitres;
  final Map<String, MachineryFuelEntryTypeFlow> byEntryType;

  final int inTransitTransfers;
  final double inTransitLitres;
  final int inTransitDisputed;

  final int requestsPendingApproval;
  final double requestsApprovedUnissuedLitres;

  final int issuesUnacknowledged;
  final int issuesDisputed;

  final int reconciliationOpenCases;
  final int reconciliationRetrying;
  final Map<String, int> reconciliationByStatus;

  final List<MachineryFuelMachineIssue> machineWiseIssuedLitres;

  final int consumptionCycles;
  final int unknownCycles;
  final double qualifyingLitres;
  final double qualifyingHours;
  final double? litresPerHour;
  final Map<String, int> consumptionMethodMix;
  final int pendingRecompute;
  final int deadRecomputeJobs;

  const MachineryFuelSummary({
    this.available = true,
    this.reason,
    this.costsAuthorized = false,
    this.receiptsInr,
    this.receiptsMissingPrice = 0,
    this.periodBasis = 'POSTED',
    this.stockStorages = 0,
    this.stockPostedLitres = 0,
    this.stockLowCount = 0,
    this.stockUninitializedCount = 0,
    this.storages = const [],
    this.openingLitres = 0,
    this.inflowsLitres = 0,
    this.outflowsLitres = 0,
    this.closingLitres = 0,
    this.byEntryType = const {},
    this.inTransitTransfers = 0,
    this.inTransitLitres = 0,
    this.inTransitDisputed = 0,
    this.requestsPendingApproval = 0,
    this.requestsApprovedUnissuedLitres = 0,
    this.issuesUnacknowledged = 0,
    this.issuesDisputed = 0,
    this.reconciliationOpenCases = 0,
    this.reconciliationRetrying = 0,
    this.reconciliationByStatus = const {},
    this.machineWiseIssuedLitres = const [],
    this.consumptionCycles = 0,
    this.unknownCycles = 0,
    this.qualifyingLitres = 0,
    this.qualifyingHours = 0,
    this.litresPerHour,
    this.consumptionMethodMix = const {},
    this.pendingRecompute = 0,
    this.deadRecomputeJobs = 0,
  });

  factory MachineryFuelSummary.fromJson(Map<String, dynamic> json) {
    if (json['available'] == false) {
      return MachineryFuelSummary(
        available: false,
        reason: json['reason']?.toString(),
      );
    }
    final period = _asMap(json['period']);
    final stock = _asMap(json['stock']);
    final flows = _asMap(json['flows']);
    final rawByEntry = _asMap(flows['byEntryType']);
    final parsedByEntry = <String, MachineryFuelEntryTypeFlow>{};
    rawByEntry.forEach((k, v) {
      parsedByEntry[k] = MachineryFuelEntryTypeFlow.fromDynamic(v);
    });
    final inTransit = _asMap(json['inTransit']);
    final requests = _asMap(json['requests']);
    final issues = _asMap(json['issues']);
    final recon = _asMap(json['reconciliation']);
    final cons = _asMap(json['consumption']);
    final recompute = _asMap(json['recompute']);
    final costs = _asMap(json['costs']);

    return MachineryFuelSummary(
      available: true,
      costsAuthorized:
          _toBool(costs['available'] ?? json['costsAuthorized']),
      receiptsInr: _toDoubleOrNull(costs['receiptsInr']),
      receiptsMissingPrice: _toInt(costs['receiptsMissingPrice']),
      periodBasis: (period['basis'] ?? 'POSTED').toString(),
      stockStorages: _toInt(stock['storages']),
      stockPostedLitres: _toDouble(stock['postedLitres']),
      stockLowCount: _toInt(stock['lowStock']),
      stockUninitializedCount: _toInt(stock['uninitialized']),
      storages: _asList(json['storages'])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => MachineryFuelStorageSnapshot.fromJson(_asMap(e)))
          .toList(),
      openingLitres: _toDouble(flows['openingLitres']),
      inflowsLitres: _toDouble(flows['inflowsLitres']),
      outflowsLitres: _toDouble(flows['outflowsLitres']),
      closingLitres: _toDouble(flows['closingLitres']),
      byEntryType: parsedByEntry,
      inTransitTransfers: _toInt(inTransit['transfers']),
      inTransitLitres: _toDouble(inTransit['litres']),
      inTransitDisputed: _toInt(inTransit['disputed']),
      requestsPendingApproval: _toInt(requests['pendingApproval']),
      requestsApprovedUnissuedLitres:
          _toDouble(requests['approvedUnissuedLitres']),
      issuesUnacknowledged: _toInt(issues['unacknowledged']),
      issuesDisputed: _toInt(issues['disputed']),
      reconciliationOpenCases: _toInt(recon['open'] ?? recon['openCases']),
      reconciliationRetrying: _toInt(recon['retrying']),
      reconciliationByStatus: _toIntMap(recon['byStatus']),
      machineWiseIssuedLitres: _asList(json['machineWiseIssuedLitres'])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => MachineryFuelMachineIssue.fromJson(_asMap(e)))
          .toList(),
      consumptionCycles: _toInt(cons['cycles']),
      unknownCycles: _toInt(cons['unknownCycles']),
      qualifyingLitres: _toDouble(cons['qualifyingLitres']),
      qualifyingHours: _toDouble(cons['qualifyingHours']),
      litresPerHour: _toDoubleOrNull(cons['litresPerHour']),
      consumptionMethodMix: _toIntMap(cons['methodMix'] ?? cons['byMethod']),
      pendingRecompute: _toInt(recompute['pending'] ?? cons['pendingRecompute']),
      deadRecomputeJobs: _toInt(recompute['dead'] ?? cons['deadRecomputeJobs']),
    );
  }

  @override
  List<Object?> get props => [
        available,
        reason,
        stockPostedLitres,
        stockLowCount,
        openingLitres,
        closingLitres,
        inTransitLitres,
        litresPerHour,
      ];
}

/// `GET /api/v1/machinery/dashboard/action-required`
class MachineryActionRequiredItem extends Equatable {
  final String kind;
  final String id;
  final String severity; // HIGH | MEDIUM | LOW
  final String? dueAt;
  final String label;
  final String? siteId;
  final String? hintEndpoint;

  const MachineryActionRequiredItem({
    required this.kind,
    required this.id,
    this.severity = 'MEDIUM',
    this.dueAt,
    this.label = '',
    this.siteId,
    this.hintEndpoint,
  });

  factory MachineryActionRequiredItem.fromJson(Map<String, dynamic> json) {
    final hint = _asMap(json['hint']);
    return MachineryActionRequiredItem(
      kind: (json['kind'] ?? '').toString(),
      id: (json['id'] ?? '').toString(),
      severity: (json['severity'] ?? 'MEDIUM').toString().toUpperCase(),
      dueAt: json['dueAt']?.toString(),
      label: (json['label'] ?? '').toString(),
      siteId: json['siteId']?.toString(),
      hintEndpoint: hint['endpoint']?.toString(),
    );
  }

  @override
  List<Object?> get props => [kind, id, severity, dueAt, label, hintEndpoint];
}

class MachineryActionRequiredPage extends Equatable {
  final List<MachineryActionRequiredItem> items;
  final String? nextCursor;

  const MachineryActionRequiredPage({
    this.items = const [],
    this.nextCursor,
  });

  factory MachineryActionRequiredPage.fromJson(Map<String, dynamic> json) {
    return MachineryActionRequiredPage(
      items: _asList(json['items'])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => MachineryActionRequiredItem.fromJson(_asMap(e)))
          .toList(),
      nextCursor: json['nextCursor']?.toString(),
    );
  }

  @override
  List<Object?> get props => [items, nextCursor];
}

/// `GET /api/v1/machinery/dashboard/activity`
class MachineryActivityItem extends Equatable {
  final String kind;
  final String action;
  final String label;
  final String? siteId;
  final String? machineId;
  final String? allocationId;
  final String? taskId;
  final String? actorPrincipalId;
  final String occurredAt;

  const MachineryActivityItem({
    required this.kind,
    this.action = '',
    this.label = '',
    this.siteId,
    this.machineId,
    this.allocationId,
    this.taskId,
    this.actorPrincipalId,
    this.occurredAt = '',
  });

  factory MachineryActivityItem.fromJson(Map<String, dynamic> json) {
    final ref = _asMap(json['ref']);
    return MachineryActivityItem(
      kind: (json['kind'] ?? '').toString(),
      action: (json['action'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      siteId: json['siteId']?.toString(),
      machineId: ref['machineId']?.toString(),
      allocationId: ref['allocationId']?.toString(),
      taskId: ref['taskId']?.toString(),
      actorPrincipalId: json['actorPrincipalId']?.toString(),
      occurredAt: (json['occurredAt'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [
        kind,
        action,
        label,
        machineId,
        allocationId,
        taskId,
        occurredAt,
      ];
}

class MachineryActivityPage extends Equatable {
  final List<MachineryActivityItem> items;
  final String? nextCursor;

  const MachineryActivityPage({
    this.items = const [],
    this.nextCursor,
  });

  factory MachineryActivityPage.fromJson(Map<String, dynamic> json) {
    return MachineryActivityPage(
      items: _asList(json['items'])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => MachineryActivityItem.fromJson(_asMap(e)))
          .toList(),
      nextCursor: json['nextCursor']?.toString(),
    );
  }

  @override
  List<Object?> get props => [items, nextCursor];
}
