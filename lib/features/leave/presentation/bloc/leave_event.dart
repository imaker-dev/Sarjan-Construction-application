import 'package:equatable/equatable.dart';

abstract class LeaveEvent extends Equatable {
  const LeaveEvent();

  @override
  List<Object?> get props => [];
}

class LoadLeaveDataRequested extends LeaveEvent {
  final String? employeeId;
  final String? statusFilter;
  final int? year;

  const LoadLeaveDataRequested({
    this.employeeId,
    this.statusFilter,
    this.year,
  });

  @override
  List<Object?> get props => [employeeId, statusFilter, year];
}

class ApplyLeaveRequested extends LeaveEvent {
  final String leaveType;
  final String startDate;
  final String endDate;
  final String reason;
  final bool isHalfDay;
  final String? halfDayPortion;
  final String? documentId;

  const ApplyLeaveRequested({
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.isHalfDay = false,
    this.halfDayPortion,
    this.documentId,
  });

  @override
  List<Object?> get props => [
        leaveType,
        startDate,
        endDate,
        reason,
        isHalfDay,
        halfDayPortion,
        documentId,
      ];
}

class CancelLeaveRequested extends LeaveEvent {
  final String requestId;
  final String? reason;
  final int expectedVersion;

  const CancelLeaveRequested({
    required this.requestId,
    this.reason,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [requestId, reason, expectedVersion];
}

class ResubmitLeaveRequested extends LeaveEvent {
  final String requestId;
  final String? startDate;
  final String? endDate;
  final String? reason;
  final int expectedVersion;

  const ResubmitLeaveRequested({
    required this.requestId,
    this.startDate,
    this.endDate,
    this.reason,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props =>
      [requestId, startDate, endDate, reason, expectedVersion];
}
