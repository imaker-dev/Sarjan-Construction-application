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
  final int? lateMins;
  final int? earlyLeaveMins;
  final bool isLate;
  final bool isEarlyLeave;
  final DateTime? scheduledStartAt;
  final DateTime? scheduledEndAt;
  final int? graceInMins;
  final int? graceOutMins;
  final double? punchInLatitude;
  final double? punchInLongitude;
  final double? punchOutLatitude;
  final double? punchOutLongitude;
  final bool? isDelayedClockIn;
  final int? targetWorkDurationMins;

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
    this.lateMins,
    this.earlyLeaveMins,
    this.isLate = false,
    this.isEarlyLeave = false,
    this.scheduledStartAt,
    this.scheduledEndAt,
    this.graceInMins,
    this.graceOutMins,
    this.punchInLatitude,
    this.punchInLongitude,
    this.punchOutLatitude,
    this.punchOutLongitude,
    this.isDelayedClockIn,
    this.targetWorkDurationMins,
  });

  bool get hasLateOrEarlyIndicator {
    if ((lateMins ?? 0) > 0 || isLate) return true;
    if ((earlyLeaveMins ?? 0) > 0 || isEarlyLeave) return true;
    if (punchInAt != null && scheduledStartAt != null) {
      final cutoff =
          scheduledStartAt!.toUtc().add(Duration(minutes: graceInMins ?? 0));
      if (punchInAt!.toUtc().isAfter(cutoff)) return true;
    }
    if (punchOutAt != null && scheduledEndAt != null) {
      final cutoff = scheduledEndAt!
          .toUtc()
          .subtract(Duration(minutes: graceOutMins ?? 0));
      if (punchOutAt!.toUtc().isBefore(cutoff)) return true;
    }
    return false;
  }

  bool get hasOvertimeIndicator =>
      (overtimePUnits ?? 0) > 0 || (overtimeHours ?? 0) > 0;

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
      lateMins: (json['lateMins'] as num?)?.toInt(),
      earlyLeaveMins: (json['earlyLeaveMins'] as num?)?.toInt(),
      isLate: json['isLate'] as bool? ?? false,
      isEarlyLeave: json['isEarlyLeave'] as bool? ?? false,
      scheduledStartAt: json['scheduledStartAt'] != null
          ? DateTime.tryParse(json['scheduledStartAt'].toString())
          : null,
      scheduledEndAt: json['scheduledEndAt'] != null
          ? DateTime.tryParse(json['scheduledEndAt'].toString())
          : null,
      graceInMins: (json['graceInMins'] as num?)?.toInt(),
      graceOutMins: (json['graceOutMins'] as num?)?.toInt(),
      punchInLatitude: _toDouble(json['punchInLat'] ?? json['punchInLatitude']),
      punchInLongitude:
          _toDouble(json['punchInLng'] ?? json['punchInLongitude']),
      punchOutLatitude:
          _toDouble(json['punchOutLat'] ?? json['punchOutLatitude']),
      punchOutLongitude:
          _toDouble(json['punchOutLng'] ?? json['punchOutLongitude']),
      isDelayedClockIn: json['isDelayedClockIn'] as bool?,
      targetWorkDurationMins: (json['targetWorkDurationMins'] as num?)?.toInt(),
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

class AttendanceActivityItem extends Equatable {
  final String id;
  final String type; // clock_in | clock_out | break_start | break_end
  final DateTime? at;
  final String? siteName;
  final int? distanceM;
  final bool? withinGeofence;
  final String? remarks;
  final int? durationMins;

  const AttendanceActivityItem({
    required this.id,
    required this.type,
    this.at,
    this.siteName,
    this.distanceM,
    this.withinGeofence,
    this.remarks,
    this.durationMins,
  });

  static String _normalizeType(String raw) {
    return switch (raw.toUpperCase().trim()) {
      'CHECK_IN' || 'CLOCK_IN' => 'clock_in',
      'CHECK_OUT' || 'CLOCK_OUT' => 'clock_out',
      'BREAK_START' => 'break_start',
      'BREAK_END' => 'break_end',
      _ => raw.toLowerCase().trim(),
    };
  }

  factory AttendanceActivityItem.fromJson(Map<String, dynamic> json) {
    final rawAt = json['at'] ?? json['timestamp'];
    final rawId = json['id'] ??
        '${json['sessionId'] ?? ''}_${json['breakId'] ?? ''}_${rawAt ?? ''}';
    return AttendanceActivityItem(
      id: rawId.toString(),
      type: _normalizeType((json['type'] ?? 'clock_in').toString()),
      at: rawAt != null ? DateTime.tryParse(rawAt.toString()) : null,
      siteName: json['siteName']?.toString(),
      distanceM: (json['distanceM'] as num?)?.toInt(),
      withinGeofence: json['withinGeofence'] as bool?,
      remarks: json['remarks']?.toString(),
      durationMins: (json['durationMins'] as num?)?.toInt(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        at,
        siteName,
        distanceM,
        withinGeofence,
        remarks,
        durationMins,
      ];
}

class WeeklyProgress extends Equatable {
  final String weekStartDate;
  final String weekEndDate;
  final double targetWeeklyHours;
  final double completedWeeklyHours;
  final double priorDaysCompletedWeeklyHours;
  final double todayCompletedHours;
  final int remainingWorkDaysInWeek;
  final bool isLastWorkingDay;
  final String status;

  const WeeklyProgress({
    required this.weekStartDate,
    required this.weekEndDate,
    this.targetWeeklyHours = 0,
    this.completedWeeklyHours = 0,
    this.priorDaysCompletedWeeklyHours = 0,
    this.todayCompletedHours = 0,
    this.remainingWorkDaysInWeek = 0,
    this.isLastWorkingDay = false,
    this.status = 'ON_TRACK',
  });

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  factory WeeklyProgress.fromJson(Map<String, dynamic> json) {
    return WeeklyProgress(
      weekStartDate: json['weekStartDate']?.toString() ?? '',
      weekEndDate: json['weekEndDate']?.toString() ?? '',
      targetWeeklyHours: _toDouble(json['targetWeeklyHours']),
      completedWeeklyHours: _toDouble(json['completedWeeklyHours']),
      priorDaysCompletedWeeklyHours:
          _toDouble(json['priorDaysCompletedWeeklyHours']),
      todayCompletedHours: _toDouble(json['todayCompletedHours']),
      remainingWorkDaysInWeek:
          (json['remainingWorkDaysInWeek'] as num?)?.toInt() ?? 0,
      isLastWorkingDay: json['isLastWorkingDay'] as bool? ?? false,
      status: json['status']?.toString() ?? 'ON_TRACK',
    );
  }

  @override
  List<Object?> get props => [
        weekStartDate,
        weekEndDate,
        targetWeeklyHours,
        completedWeeklyHours,
        priorDaysCompletedWeeklyHours,
        todayCompletedHours,
        remainingWorkDaysInWeek,
        isLastWorkingDay,
        status,
      ];
}

class ActiveSessionPayload extends Equatable {
  final AttendanceSession? session;
  final List<AttendanceActivityItem> activityLog;
  final WeeklyProgress? weeklyProgress;
  final bool isDelayedClockIn;
  final DateTime? scheduledClockInAt;
  final int? targetWorkDurationMins;

  const ActiveSessionPayload({
    this.session,
    this.activityLog = const [],
    this.weeklyProgress,
    this.isDelayedClockIn = false,
    this.scheduledClockInAt,
    this.targetWorkDurationMins,
  });

  factory ActiveSessionPayload.fromJson(Map<String, dynamic> json) {
    final sessionMap = json['session'] is Map<String, dynamic>
        ? json['session'] as Map<String, dynamic>
        : null;
    final parsedSession =
        sessionMap != null ? AttendanceSession.fromJson(sessionMap) : null;

    final rawLog = (json['activityLog'] ?? sessionMap?['activityLog'])
            as List<dynamic>? ??
        const [];
    final parsedLog = rawLog
        .whereType<Map<String, dynamic>>()
        .map(AttendanceActivityItem.fromJson)
        .toList();

    final weeklyMap = json['weeklyProgress'] ?? sessionMap?['weeklyProgress'];
    final parsedWeekly = weeklyMap is Map<String, dynamic>
        ? WeeklyProgress.fromJson(weeklyMap)
        : null;

    final rawScheduled =
        json['scheduledClockInAt'] ?? sessionMap?['scheduledClockInAt'];

    return ActiveSessionPayload(
      session: parsedSession,
      activityLog: parsedLog,
      weeklyProgress: parsedWeekly,
      isDelayedClockIn: json['isDelayedClockIn'] as bool? ??
          parsedSession?.isDelayedClockIn ??
          false,
      scheduledClockInAt: rawScheduled != null
          ? DateTime.tryParse(rawScheduled.toString())
          : null,
      targetWorkDurationMins:
          (json['targetWorkDurationMins'] as num?)?.toInt() ??
              parsedSession?.targetWorkDurationMins,
    );
  }

  @override
  List<Object?> get props => [
        session,
        activityLog,
        weeklyProgress,
        isDelayedClockIn,
        scheduledClockInAt,
        targetWorkDurationMins,
      ];
}

class MusterRollDay extends Equatable {
  final String businessDate;
  final String status; // PRESENT | ABSENT | LEAVE | HOLIDAY | REST_DAY | WEEKLY_OFF
  final String? sessionId;
  final String? leaveCode;
  final String? leaveName;
  final bool isLate;
  final bool isEarlyLeave;
  final double overtimePUnits;

  const MusterRollDay({
    required this.businessDate,
    required this.status,
    this.sessionId,
    this.leaveCode,
    this.leaveName,
    this.isLate = false,
    this.isEarlyLeave = false,
    this.overtimePUnits = 0,
  });

  factory MusterRollDay.fromJson(Map<String, dynamic> json) {
    return MusterRollDay(
      businessDate: json['businessDate']?.toString() ?? '',
      status: (json['status'] ?? 'ABSENT').toString().toUpperCase().trim(),
      sessionId: json['sessionId']?.toString(),
      leaveCode: json['leaveCode']?.toString(),
      leaveName: json['leaveName']?.toString(),
      isLate: json['isLate'] as bool? ?? false,
      isEarlyLeave: json['isEarlyLeave'] as bool? ?? false,
      overtimePUnits:
          (json['overtimePUnits'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        businessDate,
        status,
        sessionId,
        leaveCode,
        leaveName,
        isLate,
        isEarlyLeave,
        overtimePUnits,
      ];
}

class MusterHoliday extends Equatable {
  final String date;
  final String name;
  final String? calendarName;
  final String? categoryName;

  const MusterHoliday({
    required this.date,
    required this.name,
    this.calendarName,
    this.categoryName,
  });

  factory MusterHoliday.fromJson(Map<String, dynamic> json) {
    final calMap = json['calendar'] as Map<String, dynamic>?;
    final catMap = json['category'] as Map<String, dynamic>?;
    final rawDate = (json['date'] ?? json['holidayDate'] ?? '').toString();
    final normalizedDate =
        rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;
    return MusterHoliday(
      date: normalizedDate,
      name: json['name']?.toString() ?? 'Holiday',
      calendarName: calMap?['name']?.toString(),
      categoryName: catMap?['name']?.toString(),
    );
  }

  @override
  List<Object?> get props => [date, name, calendarName, categoryName];
}

class LeaveRequestItem extends Equatable {
  final String id;
  final String status;
  final String startDate;
  final String endDate;
  final String? leaveCode;
  final String? leaveType;
  final String? reason;

  const LeaveRequestItem({
    required this.id,
    required this.status,
    required this.startDate,
    required this.endDate,
    this.leaveCode,
    this.leaveType,
    this.reason,
  });

  factory LeaveRequestItem.fromJson(Map<String, dynamic> json) {
    final leaveTypeMap = json['leaveType'] is Map<String, dynamic>
        ? json['leaveType'] as Map<String, dynamic>
        : null;
    final typeDefMap = json['typeDef'] is Map<String, dynamic>
        ? json['typeDef'] as Map<String, dynamic>
        : null;
    final code = (leaveTypeMap?['code'] ??
            typeDefMap?['code'] ??
            json['leaveCode'] ??
            'L')
        .toString();
    final name = (leaveTypeMap?['name'] ??
            typeDefMap?['name'] ??
            json['leaveName'] ??
            (json['leaveType'] is String ? json['leaveType'] : null) ??
            'Leave')
        .toString();

    return LeaveRequestItem(
      id: json['id']?.toString() ?? '',
      status: (json['status'] ?? 'APPROVED').toString().toUpperCase().trim(),
      startDate: (json['startDate'] ?? json['fromDate'] ?? '').toString(),
      endDate: (json['endDate'] ?? json['toDate'] ?? '').toString(),
      leaveCode: code,
      leaveType: name,
      reason: json['reason']?.toString(),
    );
  }

  bool coversDate(String yyyyMmDd) {
    if (startDate.isEmpty || endDate.isEmpty) return false;
    final start = startDate.length >= 10 ? startDate.substring(0, 10) : startDate;
    final end = endDate.length >= 10 ? endDate.substring(0, 10) : endDate;
    return yyyyMmDd.compareTo(start) >= 0 && yyyyMmDd.compareTo(end) <= 0;
  }

  @override
  List<Object?> get props =>
      [id, status, startDate, endDate, leaveCode, leaveType, reason];
}

class MusterRollResponse extends Equatable {
  final List<int> weeklyOffDays;
  final List<MusterRollDay> days;
  final List<AttendanceSession> sessions;
  final List<MusterHoliday> holidays;
  final List<LeaveRequestItem> leaves;

  const MusterRollResponse({
    this.weeklyOffDays = const [],
    this.days = const [],
    this.sessions = const [],
    this.holidays = const [],
    this.leaves = const [],
  });

  factory MusterRollResponse.fromJson(Map<String, dynamic> json) {
    final source = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return MusterRollResponse(
      weeklyOffDays: (source['weeklyOffDays'] as List<dynamic>?)
              ?.whereType<num>()
              .map((n) => n.toInt())
              .toList() ??
          const [],
      days: (source['days'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(MusterRollDay.fromJson)
              .toList() ??
          const [],
      sessions: (source['sessions'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(AttendanceSession.fromJson)
              .toList() ??
          const [],
      holidays: (source['holidays'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(MusterHoliday.fromJson)
              .toList() ??
          const [],
      leaves: (source['leaves'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(LeaveRequestItem.fromJson)
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props =>
      [weeklyOffDays, days, sessions, holidays, leaves];
}
