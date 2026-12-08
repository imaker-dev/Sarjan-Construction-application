import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_exception_models.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';

abstract class WorkforceEvent extends Equatable {
  const WorkforceEvent();

  @override
  List<Object?> get props => [];
}

class LoadWorkforceEvent extends WorkforceEvent {
  final bool includeDirectory;
  const LoadWorkforceEvent({this.includeDirectory = true});

  @override
  List<Object?> get props => [includeDirectory];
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

class LoadOnboardingDependenciesEvent extends WorkforceEvent {
  const LoadOnboardingDependenciesEvent();
}

class LoadSiteEligibleDepartmentsEvent extends WorkforceEvent {
  final String siteId;
  const LoadSiteEligibleDepartmentsEvent(this.siteId);

  @override
  List<Object?> get props => [siteId];
}

class LookupDuplicateLaboursEvent extends WorkforceEvent {
  final String? displayName;
  final String? contactPhone;

  const LookupDuplicateLaboursEvent({
    this.displayName,
    this.contactPhone,
  });

  @override
  List<Object?> get props => [displayName, contactPhone];
}

class SubmitRegisterLabourEvent extends WorkforceEvent {
  final RegisterLabourRequest request;
  final String? photoFilePath;
  const SubmitRegisterLabourEvent(this.request, {this.photoFilePath});

  @override
  List<Object?> get props => [request, photoFilePath];
}

class UploadLabourPhotoApiEvent extends WorkforceEvent {
  final String employeeId;
  final String filePath;
  const UploadLabourPhotoApiEvent(this.employeeId, this.filePath);

  @override
  List<Object?> get props => [employeeId, filePath];
}

class CreateLabourContractorEvent extends WorkforceEvent {
  final CreateContractorRequest request;
  const CreateLabourContractorEvent(this.request);

  @override
  List<Object?> get props => [request];
}

class UpdateLabourContractorEvent extends WorkforceEvent {
  final String contractorId;
  final Map<String, dynamic> payload;
  const UpdateLabourContractorEvent(this.contractorId, this.payload);

  @override
  List<Object?> get props => [contractorId, payload];
}

class LoadLabourDetailApiEvent extends WorkforceEvent {
  final String labourId;
  const LoadLabourDetailApiEvent(this.labourId);

  @override
  List<Object?> get props => [labourId];
}

class UpdateLabourProfileApiEvent extends WorkforceEvent {
  final String labourId;
  final Map<String, dynamic> payload;
  const UpdateLabourProfileApiEvent(this.labourId, this.payload);

  @override
  List<Object?> get props => [labourId, payload];
}

class AssignLabourEngagementEvent extends WorkforceEvent {
  final String labourId;
  final CreateEngagementRequest request;
  const AssignLabourEngagementEvent(this.labourId, this.request);

  @override
  List<Object?> get props => [labourId, request];
}

class EndLabourEngagementEvent extends WorkforceEvent {
  final String labourId;
  final String engagementId;
  final String note;
  final int expectedVersion;

  const EndLabourEngagementEvent({
    required this.labourId,
    required this.engagementId,
    required this.note,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [labourId, engagementId, note, expectedVersion];
}

class IssueLabourCardApiEvent extends WorkforceEvent {
  final String labourId;
  final String reason;
  const IssueLabourCardApiEvent({required this.labourId, required this.reason});

  @override
  List<Object?> get props => [labourId, reason];
}

class RevokeLabourCardApiEvent extends WorkforceEvent {
  final String labourId;
  final String reason;
  final int expectedVersion;

  const RevokeLabourCardApiEvent({
    required this.labourId,
    required this.reason,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [labourId, reason, expectedVersion];
}

class DownloadLabourCardPdfApiEvent extends WorkforceEvent {
  final String labourId;
  final bool includeContact;
  final bool includeAddress;

  const DownloadLabourCardPdfApiEvent({
    required this.labourId,
    this.includeContact = false,
    this.includeAddress = false,
  });

  @override
  List<Object?> get props => [labourId, includeContact, includeAddress];
}
