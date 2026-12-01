import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_exception_models.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';

abstract class WorkforceEvent extends Equatable {
  const WorkforceEvent();

  @override
  List<Object?> get props => [];
}

class LoadWorkforceEvent extends WorkforceEvent {
  const LoadWorkforceEvent();
}

class SearchLabourEvent extends WorkforceEvent {
  final String query;
  const SearchLabourEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterLabourEvent extends WorkforceEvent {
  final String? contractor;
  final String? skill;
  final LabourCardStatus? status;

  const FilterLabourEvent({
    this.contractor,
    this.skill,
    this.status,
  });

  @override
  List<Object?> get props => [contractor, skill, status];
}

class RegisterNewLabourEvent extends WorkforceEvent {
  final Labour labour;
  const RegisterNewLabourEvent(this.labour);

  @override
  List<Object?> get props => [labour];
}

class RecordManualAttendanceEvent extends WorkforceEvent {
  final String labourId;
  final String eventType;
  final String reason;
  final String time;

  const RecordManualAttendanceEvent({
    required this.labourId,
    required this.eventType,
    required this.reason,
    required this.time,
  });

  @override
  List<Object?> get props => [labourId, eventType, reason, time];
}

class DeactivateLabourEvent extends WorkforceEvent {
  final String labourId;
  final String reason;

  const DeactivateLabourEvent({
    required this.labourId,
    required this.reason,
  });

  @override
  List<Object?> get props => [labourId, reason];
}

class ReonboardLabourEvent extends WorkforceEvent {
  final Labour labour;

  const ReonboardLabourEvent(this.labour);

  @override
  List<Object?> get props => [labour];
}

class VerifyQrEvent extends WorkforceEvent {
  final String qrToken;

  const VerifyQrEvent(this.qrToken);

  @override
  List<Object?> get props => [qrToken];
}

class ClearWorkforceMessagesEvent extends WorkforceEvent {
  const ClearWorkforceMessagesEvent();
}

class LoadAttendanceExceptionsEvent extends WorkforceEvent {
  const LoadAttendanceExceptionsEvent();
}

class RequestAttendanceCorrectionEvent extends WorkforceEvent {
  final AttendanceCorrectionRequest request;
  const RequestAttendanceCorrectionEvent(this.request);

  @override
  List<Object?> get props => [request];
}

class ReviewAttendanceCorrectionEvent extends WorkforceEvent {
  final String requestId;
  final bool isApproved;
  final String reviewerName;
  final String remarks;

  const ReviewAttendanceCorrectionEvent({
    required this.requestId,
    required this.isApproved,
    required this.reviewerName,
    required this.remarks,
  });

  @override
  List<Object?> get props => [requestId, isApproved, reviewerName, remarks];
}

class TriggerAutoCheckoutEvent extends WorkforceEvent {
  const TriggerAutoCheckoutEvent();
}

class RequestGeofenceExceptionEvent extends WorkforceEvent {
  final GeofenceExceptionRequest request;
  const RequestGeofenceExceptionEvent(this.request);

  @override
  List<Object?> get props => [request];
}

class ReviewGeofenceExceptionEvent extends WorkforceEvent {
  final String requestId;
  final bool isApproved;
  final String piName;
  final String remarks;

  const ReviewGeofenceExceptionEvent({
    required this.requestId,
    required this.isApproved,
    required this.piName,
    required this.remarks,
  });

  @override
  List<Object?> get props => [requestId, isApproved, piName, remarks];
}
