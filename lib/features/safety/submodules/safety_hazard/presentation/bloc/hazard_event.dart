import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard_filter.dart';

abstract class HazardEvent extends Equatable {
  const HazardEvent();

  @override
  List<Object?> get props => [];
}

class LoadHazards extends HazardEvent {
  const LoadHazards();
}

class RefreshHazards extends HazardEvent {
  const RefreshHazards();
}

class SearchHazards extends HazardEvent {
  final String query;
  const SearchHazards(this.query);

  @override
  List<Object?> get props => [query];
}

class ApplyHazardFilter extends HazardEvent {
  final HazardFilter filter;
  const ApplyHazardFilter(this.filter);

  @override
  List<Object?> get props => [filter];
}

class ResetHazardFilter extends HazardEvent {
  const ResetHazardFilter();
}

class SelectHazard extends HazardEvent {
  final String hazardId;
  const SelectHazard(this.hazardId);

  @override
  List<Object?> get props => [hazardId];
}

class ReportHazardEvent extends HazardEvent {
  final Hazard hazard;
  const ReportHazardEvent(this.hazard);

  @override
  List<Object?> get props => [hazard];
}

class SaveDraftEvent extends HazardEvent {
  final Hazard hazard;
  const SaveDraftEvent(this.hazard);

  @override
  List<Object?> get props => [hazard];
}

class AssignEngineerEvent extends HazardEvent {
  final String hazardId;
  final String engineerName;
  final String engineerId;
  final String assignedBy;
  final String assignedByRole;

  const AssignEngineerEvent({
    required this.hazardId,
    required this.engineerName,
    required this.engineerId,
    required this.assignedBy,
    required this.assignedByRole,
  });

  @override
  List<Object?> get props => [
        hazardId,
        engineerName,
        engineerId,
        assignedBy,
        assignedByRole,
      ];
}

class SubmitResolutionEvent extends HazardEvent {
  final HazardResolution resolution;
  const SubmitResolutionEvent(this.resolution);

  @override
  List<Object?> get props => [resolution];
}

class VerifyResolutionEvent extends HazardEvent {
  final HazardVerification verification;
  const VerifyResolutionEvent(this.verification);

  @override
  List<Object?> get props => [verification];
}

class EscalateHazardEvent extends HazardEvent {
  final String hazardId;
  final String reason;
  final String escalatedBy;
  final String escalatedByRole;

  const EscalateHazardEvent({
    required this.hazardId,
    required this.reason,
    required this.escalatedBy,
    required this.escalatedByRole,
  });

  @override
  List<Object?> get props => [
        hazardId,
        reason,
        escalatedBy,
        escalatedByRole,
      ];
}

class RequestMoreInfoEvent extends HazardEvent {
  final String hazardId;
  final String query;
  final String requestedBy;
  final String requestedByRole;

  const RequestMoreInfoEvent({
    required this.hazardId,
    required this.query,
    required this.requestedBy,
    required this.requestedByRole,
  });

  @override
  List<Object?> get props => [
        hazardId,
        query,
        requestedBy,
        requestedByRole,
      ];
}

class ReturnToWorkEvent extends HazardEvent {
  final String hazardId;
  final String authorizedBy;
  final String authorizedByRole;

  const ReturnToWorkEvent({
    required this.hazardId,
    required this.authorizedBy,
    required this.authorizedByRole,
  });

  @override
  List<Object?> get props => [
        hazardId,
        authorizedBy,
        authorizedByRole,
      ];
}

class ClearHazardMessages extends HazardEvent {
  const ClearHazardMessages();
}
