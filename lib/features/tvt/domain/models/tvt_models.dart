import 'package:equatable/equatable.dart';

class ScheduledTvtSession extends Equatable {
  final String id;
  final String? companyId;
  final String? siteId;
  final String? projectId;
  final String? scheduleId;
  final String title;
  final String? topic;
  final String? description;
  final String? trainerName;
  final String? meetingPoint;
  final String? localDate;
  final String? startTime;
  final String? endTime;
  final String? scheduledStartAt;
  final String? scheduledEndAt;
  final String? startedAt;
  final String? startedBy;
  final String? closedAt;
  final String? closedBy;
  final String? cancelledAt;
  final String? cancelledBy;
  final String status;
  final String startMode;
  final String attendanceMethod;
  final int expectedCount;
  final int? presentCount;
  final int? absentCount;
  final int? pendingCount;
  final int version;
  final List<int> reminderOffsetsMin;

  const ScheduledTvtSession({
    required this.id,
    this.companyId,
    this.siteId,
    this.projectId,
    this.scheduleId,
    required this.title,
    this.topic,
    this.description,
    this.trainerName,
    this.meetingPoint,
    this.localDate,
    this.startTime,
    this.endTime,
    this.scheduledStartAt,
    this.scheduledEndAt,
    this.startedAt,
    this.startedBy,
    this.closedAt,
    this.closedBy,
    this.cancelledAt,
    this.cancelledBy,
    this.status = 'SCHEDULED',
    this.startMode = 'AUTOMATIC',
    this.attendanceMethod = 'BOTH',
    this.expectedCount = 0,
    this.presentCount,
    this.absentCount,
    this.pendingCount,
    this.version = 0,
    this.reminderOffsetsMin = const [],
  });

  bool get isScheduled => status.toUpperCase() == 'SCHEDULED';
  bool get isOpen => status.toUpperCase() == 'OPEN';
  bool get isClosed => status.toUpperCase() == 'CLOSED';
  bool get isCancelled => status.toUpperCase() == 'CANCELLED';

  bool get allowsQr {
    final m = attendanceMethod.toUpperCase();
    return m == 'QR' || m == 'BOTH';
  }

  bool get allowsManual {
    final m = attendanceMethod.toUpperCase();
    return m == 'MANUAL' || m == 'BOTH';
  }

  factory ScheduledTvtSession.fromJson(Map<String, dynamic> json) {
    final rawOffsets = json['reminderOffsetsMin'];
    final offsets = rawOffsets is List
        ? rawOffsets.whereType<num>().map((e) => e.toInt()).toList()
        : const <int>[];
    final scheduledStartAt = json['scheduledStartAt']?.toString();
    final scheduledEndAt = json['scheduledEndAt']?.toString();
    final startMinutes = (json['startMinutes'] as num?)?.toInt();
    final endMinutes = (json['endMinutes'] as num?)?.toInt();
    final rawLocalDate =
        (json['localDate'] ?? json['businessDate'])?.toString();
    final resolvedLocalDate = (rawLocalDate != null && rawLocalDate.isNotEmpty)
        ? rawLocalDate
        : _extractDateFromIso(scheduledStartAt);
    final rawStartTime = json['startTime']?.toString();
    final rawEndTime = json['endTime']?.toString();
    final resolvedStartTime = (rawStartTime != null && rawStartTime.isNotEmpty)
        ? rawStartTime
        : (_formatMinutesOfDay(startMinutes) ??
            _formatTimeFromIso(scheduledStartAt));
    final resolvedEndTime = (rawEndTime != null && rawEndTime.isNotEmpty)
        ? rawEndTime
        : (_formatMinutesOfDay(endMinutes) ??
            _formatTimeFromIso(scheduledEndAt));

    return ScheduledTvtSession(
      id: (json['id'] ?? '').toString(),
      companyId: json['companyId']?.toString(),
      siteId: json['siteId']?.toString(),
      projectId: json['projectId']?.toString(),
      scheduleId: json['scheduleId']?.toString(),
      title: (json['title'] ?? json['topic'] ?? 'Toolbox Talk').toString(),
      topic: json['topic']?.toString(),
      description: json['description']?.toString(),
      trainerName: json['trainerName']?.toString(),
      meetingPoint: json['meetingPoint']?.toString(),
      localDate: resolvedLocalDate,
      startTime: resolvedStartTime,
      endTime: resolvedEndTime,
      scheduledStartAt: scheduledStartAt,
      scheduledEndAt: scheduledEndAt,
      startedAt: json['startedAt']?.toString(),
      startedBy: json['startedBy']?.toString(),
      closedAt: json['closedAt']?.toString(),
      closedBy: json['closedBy']?.toString(),
      cancelledAt: json['cancelledAt']?.toString(),
      cancelledBy: json['cancelledBy']?.toString(),
      status: (json['status'] ?? 'SCHEDULED').toString(),
      startMode: (json['startMode'] ?? 'AUTOMATIC').toString(),
      attendanceMethod: (json['attendanceMethod'] ?? 'BOTH').toString(),
      expectedCount: (json['expectedCount'] as num?)?.toInt() ?? 0,
      presentCount: (json['presentCount'] as num?)?.toInt(),
      absentCount: (json['absentCount'] as num?)?.toInt(),
      pendingCount: (json['pendingCount'] as num?)?.toInt(),
      version: (json['version'] as num?)?.toInt() ?? 0,
      reminderOffsetsMin: offsets,
    );
  }

  static String? _formatMinutesOfDay(int? minutes) {
    if (minutes == null || minutes < 0) return null;
    final wrapped = minutes % (24 * 60);
    final h24 = wrapped ~/ 60;
    final m = wrapped % 60;
    final period = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $period';
  }

  static String? _formatTimeFromIso(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return null;
    return _formatMinutesOfDay(dt.hour * 60 + dt.minute);
  }

  static String? _extractDateFromIso(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return null;
    return '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        siteId,
        projectId,
        scheduleId,
        title,
        topic,
        description,
        trainerName,
        meetingPoint,
        localDate,
        startTime,
        endTime,
        scheduledStartAt,
        scheduledEndAt,
        startedAt,
        startedBy,
        closedAt,
        closedBy,
        cancelledAt,
        cancelledBy,
        status,
        startMode,
        attendanceMethod,
        expectedCount,
        presentCount,
        absentCount,
        pendingCount,
        version,
        reminderOffsetsMin,
      ];
}

class TvtRosterItem extends Equatable {
  final String id;
  final String employeeId;
  final String? labourId;
  final String displayName;
  final String? employeeCode;
  final String status; // PENDING | PRESENT | ABSENT
  final String? markedBy;
  final String? markedAt;
  final String? markMethod; // QR | MANUAL
  final bool expected;

  const TvtRosterItem({
    required this.id,
    required this.employeeId,
    this.labourId,
    required this.displayName,
    this.employeeCode,
    this.status = 'PENDING',
    this.markedBy,
    this.markedAt,
    this.markMethod,
    this.expected = true,
  });

  bool get isPresent => status.toUpperCase() == 'PRESENT';
  bool get isAbsent => status.toUpperCase() == 'ABSENT';
  bool get isPending => status.toUpperCase() == 'PENDING';

  /// Spec display mapping: PRESENT = P, ABSENT = A, PENDING = blank.
  String get displayCode {
    switch (status.toUpperCase()) {
      case 'PRESENT':
        return 'P';
      case 'ABSENT':
        return 'A';
      default:
        return '';
    }
  }

  factory TvtRosterItem.fromJson(Map<String, dynamic> json) {
    final emp = json['employee'] as Map<String, dynamic>?;
    return TvtRosterItem(
      id: (json['id'] ?? '').toString(),
      employeeId: (json['employeeId'] ?? emp?['id'] ?? '').toString(),
      labourId: json['labourId']?.toString(),
      displayName:
          (json['displayName'] ?? emp?['displayName'] ?? 'Worker').toString(),
      employeeCode:
          (json['employeeCode'] ?? emp?['employeeCode'])?.toString(),
      status: (json['status'] ?? 'PENDING').toString(),
      markedBy: json['markedBy']?.toString(),
      markedAt: json['markedAt']?.toString(),
      markMethod: json['markMethod']?.toString(),
      expected: json['expected'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeId,
        labourId,
        displayName,
        employeeCode,
        status,
        markedBy,
        markedAt,
        markMethod,
        expected,
      ];
}

class TvtManualAttendanceResult extends Equatable {
  final String employeeId;
  final String status;
  final bool expected;
  final bool walkIn;

  const TvtManualAttendanceResult({
    required this.employeeId,
    required this.status,
    this.expected = true,
    this.walkIn = false,
  });

  factory TvtManualAttendanceResult.fromJson(Map<String, dynamic> json) {
    return TvtManualAttendanceResult(
      employeeId: (json['employeeId'] ?? '').toString(),
      status: (json['status'] ?? 'PRESENT').toString(),
      expected: json['expected'] as bool? ?? true,
      walkIn: json['walkIn'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [employeeId, status, expected, walkIn];
}

class TvtQrScanOutcome extends Equatable {
  final String outcome; // MARKED | ALREADY_MARKED | WALK_IN_MARKED
  final String? employeeId;
  final String? displayName;
  final String? employeeCode;
  final String? labourId;
  final String? markedAt;
  final bool expected;

  const TvtQrScanOutcome({
    required this.outcome,
    this.employeeId,
    this.displayName,
    this.employeeCode,
    this.labourId,
    this.markedAt,
    this.expected = true,
  });

  factory TvtQrScanOutcome.fromJson(Map<String, dynamic> json) {
    return TvtQrScanOutcome(
      outcome: (json['outcome'] ?? 'MARKED').toString(),
      employeeId: json['employeeId']?.toString(),
      displayName: json['displayName']?.toString(),
      employeeCode: json['employeeCode']?.toString(),
      labourId: json['labourId']?.toString(),
      markedAt: json['markedAt']?.toString(),
      expected: json['expected'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        outcome,
        employeeId,
        displayName,
        employeeCode,
        labourId,
        markedAt,
        expected,
      ];
}
