import 'package:equatable/equatable.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

class AttendanceInitialized extends AttendanceEvent {
  final String? siteId;
  final String? headOfficeId;
  final List<String> projectIds;
  final bool requiresSite;
  final bool force;

  const AttendanceInitialized({
    this.siteId,
    this.headOfficeId,
    this.projectIds = const [],
    this.requiresSite = false,
    this.force = false,
  });

  @override
  List<Object?> get props =>
      [siteId, headOfficeId, projectIds, requiresSite, force];
}

class AttendanceAnchorChanged extends AttendanceEvent {
  final String? siteId;
  final String? headOfficeId;

  const AttendanceAnchorChanged({this.siteId, this.headOfficeId});

  @override
  List<Object?> get props => [siteId, headOfficeId];
}

class PunchInRequested extends AttendanceEvent {
  final String? remarks;

  const PunchInRequested({this.remarks});

  @override
  List<Object?> get props => [remarks];
}

class PunchOutRequested extends AttendanceEvent {
  final String? remarks;

  const PunchOutRequested({this.remarks});

  @override
  List<Object?> get props => [remarks];
}

class StartBreakRequested extends AttendanceEvent {
  final String breakType;
  final String? remarks;

  const StartBreakRequested({this.breakType = 'LUNCH', this.remarks});

  @override
  List<Object?> get props => [breakType, remarks];
}

class EndBreakRequested extends AttendanceEvent {
  final String? remarks;

  const EndBreakRequested({this.remarks});

  @override
  List<Object?> get props => [remarks];
}

class LoadMoreSessionsRequested extends AttendanceEvent {
  const LoadMoreSessionsRequested();
}

class LoadDailySummaryRequested extends AttendanceEvent {
  final String siteId;
  final String businessDate;

  const LoadDailySummaryRequested({
    required this.siteId,
    required this.businessDate,
  });

  @override
  List<Object?> get props => [siteId, businessDate];
}

class RegularizeSessionRequested extends AttendanceEvent {
  final String sessionId;
  final DateTime? punchInAt;
  final DateTime? punchOutAt;
  final String remarks;

  const RegularizeSessionRequested({
    required this.sessionId,
    this.punchInAt,
    this.punchOutAt,
    required this.remarks,
  });

  @override
  List<Object?> get props => [sessionId, punchInAt, punchOutAt, remarks];
}

class LoadTvtSessionsRequested extends AttendanceEvent {
  final String siteId;
  final String businessDate;

  const LoadTvtSessionsRequested({
    required this.siteId,
    required this.businessDate,
  });

  @override
  List<Object?> get props => [siteId, businessDate];
}

class CreateTvtRequested extends AttendanceEvent {
  final String siteId;
  final String topic;
  final String? remarks;

  const CreateTvtRequested({
    required this.siteId,
    required this.topic,
    this.remarks,
  });

  @override
  List<Object?> get props => [siteId, topic, remarks];
}

class RefreshActiveSessionRequested extends AttendanceEvent {
  const RefreshActiveSessionRequested();
}

class LoadMusterRollRequested extends AttendanceEvent {
  final String employeeId;
  final int year;
  final int month;

  const LoadMusterRollRequested({
    required this.employeeId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [employeeId, year, month];
}

class LoadSessionDetailRequested extends AttendanceEvent {
  final String? sessionId;
  final String? employeeId;
  final String? businessDate;

  const LoadSessionDetailRequested({
    this.sessionId,
    this.employeeId,
    this.businessDate,
  });

  @override
  List<Object?> get props => [sessionId, employeeId, businessDate];
}
