import 'package:equatable/equatable.dart';

class SiteOption extends Equatable {
  final String id;
  final String name;
  final String? code;
  final String? projectId;

  const SiteOption({
    required this.id,
    required this.name,
    this.code,
    this.projectId,
  });

  factory SiteOption.fromJson(Map<String, dynamic> json) {
    return SiteOption(
      id: (json['id'] ?? json['siteId'])?.toString() ?? '',
      name: (json['name'] ?? json['siteName'] ?? json['code'] ?? 'Site')
          .toString(),
      code: (json['code'] ?? json['siteCode'])?.toString(),
      projectId: json['projectId']?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, name, code, projectId];
}

class AttendancePolicy extends Equatable {
  final String id;
  final String name;
  final String scope;
  final String breakMode; // FIXED | DYNAMIC
  final int fixedBreakMins;
  final int maxDynamicBreakMins;
  final int shiftDurationMins;
  final bool geofenceStrict;
  final bool allowMobilePunch;
  final bool requireTvtGate;
  final String tvtGateAction; // BLOCK | FLAG

  const AttendancePolicy({
    required this.id,
    required this.name,
    required this.scope,
    required this.breakMode,
    this.fixedBreakMins = 60,
    this.maxDynamicBreakMins = 90,
    this.shiftDurationMins = 480,
    this.geofenceStrict = true,
    this.allowMobilePunch = true,
    this.requireTvtGate = false,
    this.tvtGateAction = 'FLAG',
  });

  bool get isDynamicBreak => breakMode.toUpperCase() == 'DYNAMIC';

  factory AttendancePolicy.fromJson(Map<String, dynamic> json) {
    final source = json['policy'] is Map<String, dynamic>
        ? json['policy'] as Map<String, dynamic>
        : json;
    return AttendancePolicy(
      id: source['id']?.toString() ?? '',
      name: source['name']?.toString() ?? 'Default Policy',
      scope: source['scope']?.toString() ?? 'COMPANY',
      breakMode: source['breakMode']?.toString() ?? 'FIXED',
      fixedBreakMins: (source['fixedBreakMins'] as num?)?.toInt() ?? 60,
      maxDynamicBreakMins:
          (source['maxDynamicBreakMins'] as num?)?.toInt() ?? 90,
      shiftDurationMins: (source['shiftDurationMins'] as num?)?.toInt() ?? 480,
      geofenceStrict: source['geofenceStrict'] as bool? ?? true,
      allowMobilePunch: source['allowMobilePunch'] as bool? ?? true,
      requireTvtGate: source['requireTvtGate'] as bool? ?? false,
      tvtGateAction: source['tvtGateAction']?.toString() ?? 'FLAG',
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        scope,
        breakMode,
        fixedBreakMins,
        maxDynamicBreakMins,
        shiftDurationMins,
        geofenceStrict,
        allowMobilePunch,
        requireTvtGate,
        tvtGateAction,
      ];
}

class AttendanceBreak extends Equatable {
  final String id;
  final String sessionId;
  final String breakType;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int? durationMins;
  final String? remarks;

  const AttendanceBreak({
    required this.id,
    required this.sessionId,
    required this.breakType,
    this.startedAt,
    this.endedAt,
    this.durationMins,
    this.remarks,
  });

  bool get isOpen => endedAt == null;

  factory AttendanceBreak.fromJson(Map<String, dynamic> json) {
    return AttendanceBreak(
      id: json['id']?.toString() ?? '',
      sessionId: json['sessionId']?.toString() ?? '',
      breakType: json['breakType']?.toString() ?? 'LUNCH',
      startedAt: json['startedAt'] != null
          ? DateTime.tryParse(json['startedAt'].toString())
          : null,
      endedAt: json['endedAt'] != null
          ? DateTime.tryParse(json['endedAt'].toString())
          : null,
      durationMins: (json['durationMins'] as num?)?.toInt(),
      remarks: json['remarks']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        sessionId,
        breakType,
        startedAt,
        endedAt,
        durationMins,
        remarks,
      ];
}

class AttendanceSession extends Equatable {
  final String id;
  final String employeeId;
  final String? siteId;
  final String? siteName;
  final String? siteCode;
  final String? headOfficeId;
  final String policyId;
  final String businessDate;
  final String status; // IN_PROGRESS | COMPLETED | AUTO_CLOSED | REJECTED
  final String source;
  final DateTime? punchInAt;
  final int? punchInDistanceM;
  final bool? punchInWithinGeofence;
  final DateTime? punchOutAt;
  final int? punchOutDistanceM;
  final bool? punchOutWithinGeofence;
  final int? grossDurationMins;
  final int? breakDurationMins;
  final int? netDurationMins;
  final double? presentUnits;
  final double? overtimePUnits;
  final double? totalPUnits;
  final double? overtimeHours;
  final bool isFlagged;
  final String? flagReason;
  final String? autoClosedBy;
  final List<AttendanceBreak> breaks;
  final int version;

  const AttendanceSession({
    required this.id,
    required this.employeeId,
    this.siteId,
    this.siteName,
    this.siteCode,
    this.headOfficeId,
    required this.policyId,
    required this.businessDate,
    required this.status,
    required this.source,
    this.punchInAt,
    this.punchInDistanceM,
    this.punchInWithinGeofence,
    this.punchOutAt,
    this.punchOutDistanceM,
    this.punchOutWithinGeofence,
    this.grossDurationMins,
    this.breakDurationMins,
    this.netDurationMins,
    this.presentUnits,
    this.overtimePUnits,
    this.totalPUnits,
    this.overtimeHours,
    this.isFlagged = false,
    this.flagReason,
    this.autoClosedBy,
    this.breaks = const [],
    this.version = 0,
  });

  bool get isInProgress => status == 'IN_PROGRESS';

  AttendanceBreak? get activeBreak {
    for (final b in breaks) {
      if (b.isOpen) return b;
    }
    return null;
  }

  Duration _closedBreaksDuration() {
    var total = Duration.zero;
    for (final b in breaks) {
      if (!b.isOpen && b.startedAt != null && b.endedAt != null) {
        final d = b.endedAt!.toUtc().difference(b.startedAt!.toUtc());
        if (!d.isNegative) total += d;
      } else if (!b.isOpen && b.durationMins != null && b.durationMins! > 0) {
        total += Duration(minutes: b.durationMins!);
      }
    }
    return total;
  }

  /// Elapsed net working time: pauses at [activeBreak.startedAt] while on break
  /// and resumes from that point once the break ends.
  Duration netWorkedDuration([DateTime? now]) {
    if (punchInAt == null) return Duration.zero;
    final currentBreak = activeBreak;
    final effectiveEnd =
        (currentBreak?.startedAt ?? now ?? DateTime.now()).toUtc();
    final gross = effectiveEnd.difference(punchInAt!.toUtc());
    final net = gross - _closedBreaksDuration();
    return net.isNegative ? Duration.zero : net;
  }

  /// Elapsed duration of the currently active break, or [Duration.zero].
  Duration activeBreakDuration([DateTime? now]) {
    final currentBreak = activeBreak;
    if (currentBreak?.startedAt == null) return Duration.zero;
    final d = (now ?? DateTime.now())
        .toUtc()
        .difference(currentBreak!.startedAt!.toUtc());
    return d.isNegative ? Duration.zero : d;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  factory AttendanceSession.fromJson(Map<String, dynamic> json) {
    final siteMap = json['site'] as Map<String, dynamic>?;
    return AttendanceSession(
      id: json['id']?.toString() ?? '',
      employeeId: json['employeeId']?.toString() ?? '',
      siteId: json['siteId']?.toString() ?? siteMap?['id']?.toString(),
      siteName: siteMap?['name']?.toString(),
      siteCode: siteMap?['code']?.toString(),
      headOfficeId: json['headOfficeId']?.toString(),
      policyId: json['policyId']?.toString() ?? '',
      businessDate: json['businessDate']?.toString() ?? '',
      status: json['status']?.toString() ?? 'IN_PROGRESS',
      source: json['source']?.toString() ?? 'MOBILE_SELF',
      punchInAt: json['punchInAt'] != null
          ? DateTime.tryParse(json['punchInAt'].toString())
          : null,
      punchInDistanceM: (json['punchInDistanceM'] as num?)?.toInt(),
      punchInWithinGeofence: json['punchInWithinGeofence'] as bool?,
      punchOutAt: json['punchOutAt'] != null
          ? DateTime.tryParse(json['punchOutAt'].toString())
          : null,
      punchOutDistanceM: (json['punchOutDistanceM'] as num?)?.toInt(),
      punchOutWithinGeofence: json['punchOutWithinGeofence'] as bool?,
      grossDurationMins: (json['grossDurationMins'] as num?)?.toInt(),
      breakDurationMins: (json['breakDurationMins'] as num?)?.toInt(),
      netDurationMins: (json['netDurationMins'] as num?)?.toInt(),
      presentUnits: _toDouble(json['presentUnits']),
      overtimePUnits: _toDouble(json['overtimePUnits']),
      totalPUnits: _toDouble(json['totalPUnits']),
      overtimeHours: _toDouble(json['overtimeHours']),
      isFlagged: json['isFlagged'] as bool? ?? false,
      flagReason: json['flagReason']?.toString(),
      autoClosedBy: json['autoClosedBy']?.toString(),
      breaks: (json['breaks'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(AttendanceBreak.fromJson)
              .toList() ??
          const [],
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeId,
        siteId,
        siteName,
        siteCode,
        businessDate,
        status,
        punchInAt,
        punchOutAt,
        netDurationMins,
        totalPUnits,
        isFlagged,
        breaks,
        version,
      ];
}

class DailySummary extends Equatable {
  final String siteId;
  final String businessDate;
  final int totalWorkers;
  final int totalSessions;
  final int completedSessions;
  final int inProgressSessions;
  final int autoClosedSessions;
  final int totalApprovedLeaves;
  final double totalPresentUnits;
  final double totalOvertimePUnits;
  final double totalTotalPUnits;
  final double totalOvertimeHours;
  final List<AttendanceSession> sessions;

  const DailySummary({
    required this.siteId,
    required this.businessDate,
    this.totalWorkers = 0,
    this.totalSessions = 0,
    this.completedSessions = 0,
    this.inProgressSessions = 0,
    this.autoClosedSessions = 0,
    this.totalApprovedLeaves = 0,
    this.totalPresentUnits = 0,
    this.totalOvertimePUnits = 0,
    this.totalTotalPUnits = 0,
    this.totalOvertimeHours = 0,
    this.sessions = const [],
  });

  factory DailySummary.fromJson(Map<String, dynamic> json) {
    return DailySummary(
      siteId: json['siteId']?.toString() ?? '',
      businessDate: json['businessDate']?.toString() ?? '',
      totalWorkers: (json['totalWorkers'] as num?)?.toInt() ?? 0,
      totalSessions: (json['totalSessions'] as num?)?.toInt() ?? 0,
      completedSessions: (json['completedSessions'] as num?)?.toInt() ?? 0,
      inProgressSessions: (json['inProgressSessions'] as num?)?.toInt() ?? 0,
      autoClosedSessions: (json['autoClosedSessions'] as num?)?.toInt() ?? 0,
      totalApprovedLeaves: (json['totalApprovedLeaves'] as num?)?.toInt() ?? 0,
      totalPresentUnits: (json['totalPresentUnits'] as num?)?.toDouble() ?? 0,
      totalOvertimePUnits:
          (json['totalOvertimePUnits'] as num?)?.toDouble() ?? 0,
      totalTotalPUnits: (json['totalTotalPUnits'] as num?)?.toDouble() ?? 0,
      totalOvertimeHours:
          (json['totalOvertimeHours'] as num?)?.toDouble() ?? 0,
      sessions: (json['sessions'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(AttendanceSession.fromJson)
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [
        siteId,
        businessDate,
        totalWorkers,
        totalSessions,
        completedSessions,
        inProgressSessions,
        totalPresentUnits,
        totalOvertimeHours,
        sessions,
      ];
}

class TvtSession extends Equatable {
  final String id;
  final String siteId;
  final String businessDate;
  final String topic;
  final DateTime? conductedAt;
  final String? remarks;
  final String status;
  final int attendeeCount;

  const TvtSession({
    required this.id,
    required this.siteId,
    required this.businessDate,
    required this.topic,
    this.conductedAt,
    this.remarks,
    this.status = 'ACTIVE',
    this.attendeeCount = 0,
  });

  factory TvtSession.fromJson(Map<String, dynamic> json) {
    final attendees = json['attendees'] as List<dynamic>? ?? const [];
    return TvtSession(
      id: json['id']?.toString() ?? '',
      siteId: json['siteId']?.toString() ?? '',
      businessDate: json['businessDate']?.toString() ?? '',
      topic: json['topic']?.toString() ?? '',
      conductedAt: json['conductedAt'] != null
          ? DateTime.tryParse(json['conductedAt'].toString())
          : null,
      remarks: json['remarks']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
      attendeeCount: (json['attendeeCount'] as num?)?.toInt() ?? attendees.length,
    );
  }

  @override
  List<Object?> get props =>
      [id, siteId, businessDate, topic, conductedAt, status, attendeeCount];
}

class DailySiteReport extends Equatable {
  final String id;
  final String siteId;
  final String businessDate;
  final String status; // DRAFT | SUBMITTED | APPROVED | REJECTED | LOCKED
  final int totalWorkersHeadcount;
  final double totalPresentUnits;
  final double totalOvertimeHours;
  final int totalFlaggedSessions;
  final int catAStaffCount;
  final int catBDirectCount;
  final int catCSubconCount;
  final String? weather;
  final String? workProgressNotes;
  final String? siteObstaclesRemarks;
  final String? rejectionReason;
  final int version;

  const DailySiteReport({
    required this.id,
    required this.siteId,
    required this.businessDate,
    required this.status,
    this.totalWorkersHeadcount = 0,
    this.totalPresentUnits = 0,
    this.totalOvertimeHours = 0,
    this.totalFlaggedSessions = 0,
    this.catAStaffCount = 0,
    this.catBDirectCount = 0,
    this.catCSubconCount = 0,
    this.weather,
    this.workProgressNotes,
    this.siteObstaclesRemarks,
    this.rejectionReason,
    this.version = 0,
  });

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  factory DailySiteReport.fromJson(Map<String, dynamic> json) {
    return DailySiteReport(
      id: json['id']?.toString() ?? '',
      siteId: json['siteId']?.toString() ?? '',
      businessDate: json['businessDate']?.toString() ?? '',
      status: json['status']?.toString() ?? 'DRAFT',
      totalWorkersHeadcount:
          (json['totalWorkersHeadcount'] as num?)?.toInt() ?? 0,
      totalPresentUnits: _toDouble(json['totalPresentUnits']),
      totalOvertimeHours: _toDouble(json['totalOvertimeHours']),
      totalFlaggedSessions:
          (json['totalFlaggedSessions'] as num?)?.toInt() ?? 0,
      catAStaffCount: (json['catAStaffCount'] as num?)?.toInt() ?? 0,
      catBDirectCount: (json['catBDirectCount'] as num?)?.toInt() ?? 0,
      catCSubconCount: (json['catCSubconCount'] as num?)?.toInt() ?? 0,
      weather: json['weather']?.toString(),
      workProgressNotes: json['workProgressNotes']?.toString(),
      siteObstaclesRemarks: json['siteObstaclesRemarks']?.toString(),
      rejectionReason: json['rejectionReason']?.toString(),
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        siteId,
        businessDate,
        status,
        totalWorkersHeadcount,
        totalPresentUnits,
        totalOvertimeHours,
        totalFlaggedSessions,
        weather,
        workProgressNotes,
        version,
      ];
}
