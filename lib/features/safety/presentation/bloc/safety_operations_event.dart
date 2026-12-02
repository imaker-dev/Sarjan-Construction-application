import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety/domain/models/ppe_and_permit_models.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_incident.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_inspection.dart';

abstract class SafetyOperationsEvent extends Equatable {
  const SafetyOperationsEvent();
  @override
  List<Object?> get props => [];
}

class LoadSafetyOperationsEvent extends SafetyOperationsEvent {
  const LoadSafetyOperationsEvent();
}

class ReportIncidentEvent extends SafetyOperationsEvent {
  final SafetyIncident incident;
  const ReportIncidentEvent(this.incident);
  @override
  List<Object?> get props => [incident];
}

class UpdateInvestigationEvent extends SafetyOperationsEvent {
  final String incidentId;
  final String owner;
  final String rootCause;
  final String contributingFactors;
  final String correctiveActions;

  const UpdateInvestigationEvent({
    required this.incidentId,
    required this.owner,
    required this.rootCause,
    required this.contributingFactors,
    required this.correctiveActions,
  });

  @override
  List<Object?> get props => [
        incidentId,
        owner,
        rootCause,
        contributingFactors,
        correctiveActions,
      ];
}

class CloseIncidentEvent extends SafetyOperationsEvent {
  final String incidentId;
  final String closedBy;
  final String remarks;

  const CloseIncidentEvent({
    required this.incidentId,
    required this.closedBy,
    required this.remarks,
  });

  @override
  List<Object?> get props => [incidentId, closedBy, remarks];
}

class SubmitInspectionEvent extends SafetyOperationsEvent {
  final SafetyInspection inspection;
  const SubmitInspectionEvent(this.inspection);

  @override
  List<Object?> get props => [inspection];
}

class IssuePpeEvent extends SafetyOperationsEvent {
  final PpeIssuanceRecord record;
  const IssuePpeEvent(this.record);

  @override
  List<Object?> get props => [record];
}

class CreatePermitEvent extends SafetyOperationsEvent {
  final PermitToWork permit;
  const CreatePermitEvent(this.permit);

  @override
  List<Object?> get props => [permit];
}

class ReviewPermitEvent extends SafetyOperationsEvent {
  final String permitId;
  final bool isApproved;
  final String reviewerName;
  final String remarks;

  const ReviewPermitEvent({
    required this.permitId,
    required this.isApproved,
    required this.reviewerName,
    required this.remarks,
  });

  @override
  List<Object?> get props => [permitId, isApproved, reviewerName, remarks];
}

class ClearSafetyMessagesEvent extends SafetyOperationsEvent {
  const ClearSafetyMessagesEvent();
}
