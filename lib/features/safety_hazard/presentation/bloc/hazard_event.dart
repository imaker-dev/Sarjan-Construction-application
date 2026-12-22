import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard_filter.dart';

abstract class HazardEvent extends Equatable {
  const HazardEvent();

  @override
  List<Object?> get props => [];
}

class LoadHazards extends HazardEvent {
  final String? siteId;
  final String? projectId;

  const LoadHazards({this.siteId, this.projectId});

  @override
  List<Object?> get props => [siteId, projectId];
}

class LoadMoreHazards extends HazardEvent {
  const LoadMoreHazards();
}

class RefreshHazards extends HazardEvent {
  final String? siteId;
  final String? projectId;

  const RefreshHazards({this.siteId, this.projectId});

  @override
  List<Object?> get props => [siteId, projectId];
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
  final String? idempotencyKey;

  const ReportHazardEvent(this.hazard, {this.idempotencyKey});

  @override
  List<Object?> get props => [hazard, idempotencyKey];
}

class ReviewHazardEvent extends HazardEvent {
  final String hazardId;
  final String status;
  final String notes;
  final int expectedVersion;

  const ReviewHazardEvent({
    required this.hazardId,
    required this.status,
    required this.notes,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [hazardId, status, notes, expectedVersion];
}

class CloseHazardEvent extends HazardEvent {
  final String hazardId;
  final String closureNotes;
  final int expectedVersion;

  const CloseHazardEvent({
    required this.hazardId,
    required this.closureNotes,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [hazardId, closureNotes, expectedVersion];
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

class AcceptHazardEvent extends HazardEvent {
  final String hazardId;
  final int expectedVersion;

  const AcceptHazardEvent({
    required this.hazardId,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [hazardId, expectedVersion];
}

class StartHazardProgressEvent extends HazardEvent {
  final String hazardId;
  final String note;
  final int expectedVersion;

  const StartHazardProgressEvent({
    required this.hazardId,
    required this.note,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [hazardId, note, expectedVersion];
}

class SubmitHazardResolutionApiEvent extends HazardEvent {
  final String hazardId;
  final String notes;
  final List<String> documentIds;
  final int expectedVersion;

  const SubmitHazardResolutionApiEvent({
    required this.hazardId,
    required this.notes,
    required this.documentIds,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [hazardId, notes, documentIds, expectedVersion];
}

class VerifyHazardApiEvent extends HazardEvent {
  final String hazardId;
  final String decision; // RETURN | CLOSE
  final String? reason;
  final String? notes;
  final int expectedVersion;

  const VerifyHazardApiEvent({
    required this.hazardId,
    required this.decision,
    this.reason,
    this.notes,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [hazardId, decision, reason, notes, expectedVersion];
}

class ReopenHazardEvent extends HazardEvent {
  final String hazardId;
  final String reason;
  final int expectedVersion;

  const ReopenHazardEvent({
    required this.hazardId,
    required this.reason,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [hazardId, reason, expectedVersion];
}

class UpdateHazardEvent extends HazardEvent {
  final String hazardId;
  final Map<String, dynamic> payload;

  const UpdateHazardEvent({
    required this.hazardId,
    required this.payload,
  });

  @override
  List<Object?> get props => [hazardId, payload];
}

class LoadHazardsLifecycle extends HazardEvent {
  final String? siteId;
  final String? projectId;
  final String? hazardId;
  final String? eventType;
  final DateTime? from;
  final DateTime? to;
  final bool clearEventType;
  final bool clearDateRange;

  const LoadHazardsLifecycle({
    this.siteId,
    this.projectId,
    this.hazardId,
    this.eventType,
    this.from,
    this.to,
    this.clearEventType = false,
    this.clearDateRange = false,
  });

  @override
  List<Object?> get props => [
        siteId,
        projectId,
        hazardId,
        eventType,
        from,
        to,
        clearEventType,
        clearDateRange,
      ];
}

class LoadMoreHazardsLifecycle extends HazardEvent {
  const LoadMoreHazardsLifecycle();
}

class LoadDetailHazardLifecycle extends HazardEvent {
  final String hazardId;
  final String? eventType;
  final DateTime? from;
  final DateTime? to;
  final bool clearEventType;
  final bool clearDateRange;

  const LoadDetailHazardLifecycle(
    this.hazardId, {
    this.eventType,
    this.from,
    this.to,
    this.clearEventType = false,
    this.clearDateRange = false,
  });

  @override
  List<Object?> get props => [
        hazardId,
        eventType,
        from,
        to,
        clearEventType,
        clearDateRange,
      ];
}

class LoadMoreDetailHazardLifecycle extends HazardEvent {
  final String hazardId;

  const LoadMoreDetailHazardLifecycle(this.hazardId);

  @override
  List<Object?> get props => [hazardId];
}
