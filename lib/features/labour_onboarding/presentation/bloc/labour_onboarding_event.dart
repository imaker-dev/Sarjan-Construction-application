part of 'labour_onboarding_bloc.dart';

sealed class LabourOnboardingEvent extends Equatable {
  const LabourOnboardingEvent();

  @override
  List<Object?> get props => [];
}

class LoadLabourDirectoryRequested extends LabourOnboardingEvent {
  const LoadLabourDirectoryRequested({
    this.query,
    this.status = 'ACTIVE',
    this.skillCategory,
    this.contractorId,
  });

  final String? query;
  final String? status;
  final String? skillCategory;
  final String? contractorId;

  @override
  List<Object?> get props => [query, status, skillCategory, contractorId];
}

class LoadMoreLaboursRequested extends LabourOnboardingEvent {
  const LoadMoreLaboursRequested();
}

class LoadOnboardingFormDependenciesRequested extends LabourOnboardingEvent {
  const LoadOnboardingFormDependenciesRequested();
}

class LoadEligibleDepartmentsRequested extends LabourOnboardingEvent {
  const LoadEligibleDepartmentsRequested(this.siteId);

  final String siteId;

  @override
  List<Object?> get props => [siteId];
}

class LookupLabourDuplicatesRequested extends LabourOnboardingEvent {
  const LookupLabourDuplicatesRequested({
    this.displayName,
    this.contactPhone,
  });

  final String? displayName;
  final String? contactPhone;

  @override
  List<Object?> get props => [displayName, contactPhone];
}

class RegisterLabourRequested extends LabourOnboardingEvent {
  const RegisterLabourRequested(this.request);

  final RegisterLabourRequest request;

  @override
  List<Object?> get props => [request];
}

class CreateContractorRequested extends LabourOnboardingEvent {
  const CreateContractorRequested(this.request);

  final CreateContractorRequest request;

  @override
  List<Object?> get props => [request];
}

class LoadLabourDetailRequested extends LabourOnboardingEvent {
  const LoadLabourDetailRequested(this.labourId);

  final String labourId;

  @override
  List<Object?> get props => [labourId];
}

class UpdateLabourProfileRequested extends LabourOnboardingEvent {
  const UpdateLabourProfileRequested(this.labourId, this.payload);

  final String labourId;
  final Map<String, dynamic> payload;

  @override
  List<Object?> get props => [labourId, payload];
}

class CreateEngagementRequested extends LabourOnboardingEvent {
  const CreateEngagementRequested(this.labourId, this.request);

  final String labourId;
  final CreateEngagementRequest request;

  @override
  List<Object?> get props => [labourId, request];
}

class EndEngagementRequested extends LabourOnboardingEvent {
  const EndEngagementRequested({
    required this.labourId,
    required this.engagementId,
    required this.note,
    required this.expectedVersion,
  });

  final String labourId;
  final String engagementId;
  final String note;
  final int expectedVersion;

  @override
  List<Object?> get props => [labourId, engagementId, note, expectedVersion];
}

class IssueLabourCardRequested extends LabourOnboardingEvent {
  const IssueLabourCardRequested({
    required this.labourId,
    required this.reason,
  });

  final String labourId;
  final String reason;

  @override
  List<Object?> get props => [labourId, reason];
}

class RevokeLabourCardRequested extends LabourOnboardingEvent {
  const RevokeLabourCardRequested({
    required this.labourId,
    required this.reason,
    required this.expectedVersion,
  });

  final String labourId;
  final String reason;
  final int expectedVersion;

  @override
  List<Object?> get props => [labourId, reason, expectedVersion];
}

class DownloadLabourCardPdfRequested extends LabourOnboardingEvent {
  const DownloadLabourCardPdfRequested({
    required this.labourId,
    this.includeContact = false,
    this.includeAddress = false,
  });

  final String labourId;
  final bool includeContact;
  final bool includeAddress;

  @override
  List<Object?> get props => [labourId, includeContact, includeAddress];
}

class ScanLabourQrRequested extends LabourOnboardingEvent {
  const ScanLabourQrRequested(this.qrValue);

  final String qrValue;

  @override
  List<Object?> get props => [qrValue];
}

class ClearLabourFeedbackRequested extends LabourOnboardingEvent {
  const ClearLabourFeedbackRequested();
}
