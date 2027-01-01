import 'package:equatable/equatable.dart';

sealed class MachineryBookingEvent extends Equatable {
  const MachineryBookingEvent();

  @override
  List<Object?> get props => [];
}

final class LoadMachineryBookingInboxRequested extends MachineryBookingEvent {
  final String? departmentId;
  final String? siteId;
  final String? status;
  final String? priority;

  const LoadMachineryBookingInboxRequested({
    this.departmentId,
    this.siteId,
    this.status,
    this.priority,
  });

  @override
  List<Object?> get props => [departmentId, siteId, status, priority];
}

final class LoadMoreMachineryBookingInboxRequested
    extends MachineryBookingEvent {
  const LoadMoreMachineryBookingInboxRequested();
}

final class LoadMachineryBookingDetailRequested extends MachineryBookingEvent {
  final String requestId;

  const LoadMachineryBookingDetailRequested(this.requestId);

  @override
  List<Object?> get props => [requestId];
}

final class StartBookingReviewRequested extends MachineryBookingEvent {
  final String requestId;
  final int expectedVersion;

  const StartBookingReviewRequested({
    required this.requestId,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [requestId, expectedVersion];
}

final class AcceptBookingRequestRequested extends MachineryBookingEvent {
  final String requestId;
  final int expectedVersion;
  final String? machineId;
  final String? approvedStartAt;
  final String? approvedEndAt;
  final String? operatorEmployeeId;
  final int? bufferBeforeMinutes;
  final int? bufferAfterMinutes;
  final String? note;

  const AcceptBookingRequestRequested({
    required this.requestId,
    required this.expectedVersion,
    this.machineId,
    this.approvedStartAt,
    this.approvedEndAt,
    this.operatorEmployeeId,
    this.bufferBeforeMinutes,
    this.bufferAfterMinutes,
    this.note,
  });

  @override
  List<Object?> get props => [
        requestId,
        expectedVersion,
        machineId,
        approvedStartAt,
        approvedEndAt,
        operatorEmployeeId,
        bufferBeforeMinutes,
        bufferAfterMinutes,
        note,
      ];
}

final class RejectBookingRequestRequested extends MachineryBookingEvent {
  final String requestId;
  final int expectedVersion;
  final String reason;

  const RejectBookingRequestRequested({
    required this.requestId,
    required this.expectedVersion,
    required this.reason,
  });

  @override
  List<Object?> get props => [requestId, expectedVersion, reason];
}

final class HoldBookingRequestRequested extends MachineryBookingEvent {
  final String requestId;
  final int expectedVersion;
  final String reason;
  final String reviewAt;

  const HoldBookingRequestRequested({
    required this.requestId,
    required this.expectedVersion,
    required this.reason,
    required this.reviewAt,
  });

  @override
  List<Object?> get props => [requestId, expectedVersion, reason, reviewAt];
}

final class ResumeBookingRequestRequested extends MachineryBookingEvent {
  final String requestId;
  final int expectedVersion;

  const ResumeBookingRequestRequested({
    required this.requestId,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [requestId, expectedVersion];
}

final class AskBookingClarificationRequested extends MachineryBookingEvent {
  final String requestId;
  final int expectedVersion;
  final String question;

  const AskBookingClarificationRequested({
    required this.requestId,
    required this.expectedVersion,
    required this.question,
  });

  @override
  List<Object?> get props => [requestId, expectedVersion, question];
}

final class ProposeBookingAlternativeRequested extends MachineryBookingEvent {
  final String requestId;
  final int expectedVersion;
  final String proposedStartAt;
  final String proposedEndAt;
  final String note;
  final String? machineId;

  const ProposeBookingAlternativeRequested({
    required this.requestId,
    required this.expectedVersion,
    required this.proposedStartAt,
    required this.proposedEndAt,
    required this.note,
    this.machineId,
  });

  @override
  List<Object?> get props => [
        requestId,
        expectedVersion,
        proposedStartAt,
        proposedEndAt,
        note,
        machineId,
      ];
}

final class HandoverAllocationRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String handoverToEmployeeId;
  final String? conditionObservations;
  final String? notes;

  const HandoverAllocationRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    required this.handoverToEmployeeId,
    this.conditionObservations,
    this.notes,
  });

  @override
  List<Object?> get props => [
        allocationId,
        requestId,
        expectedVersion,
        handoverToEmployeeId,
        conditionObservations,
        notes,
      ];
}

final class StartAllocationWorkRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String? remarks;
  final String? operatorEmployeeId;

  const StartAllocationWorkRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    this.remarks,
    this.operatorEmployeeId,
  });

  @override
  List<Object?> get props => [
        allocationId,
        requestId,
        expectedVersion,
        remarks,
        operatorEmployeeId,
      ];
}

final class RescheduleAllocationRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String newStartAt;
  final String newEndAt;
  final String reason;

  const RescheduleAllocationRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    required this.newStartAt,
    required this.newEndAt,
    required this.reason,
  });

  @override
  List<Object?> get props => [
        allocationId,
        requestId,
        expectedVersion,
        newStartAt,
        newEndAt,
        reason,
      ];
}

final class DecideAllocationExtensionRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String decision;
  final String? approvedEndAt;
  final String? reason;

  const DecideAllocationExtensionRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    required this.decision,
    this.approvedEndAt,
    this.reason,
  });

  @override
  List<Object?> get props => [
        allocationId,
        requestId,
        expectedVersion,
        decision,
        approvedEndAt,
        reason,
      ];
}

final class FinishAllocationWorkRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String? workFinishedAt;
  final String? description;
  final num? workQuantity;
  final String? workQuantityUnit;
  final List<String>? photoDocumentIds;
  final String? remarks;

  const FinishAllocationWorkRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    this.workFinishedAt,
    this.description,
    this.workQuantity,
    this.workQuantityUnit,
    this.photoDocumentIds,
    this.remarks,
  });

  @override
  List<Object?> get props => [
        allocationId,
        requestId,
        expectedVersion,
        workFinishedAt,
        description,
        workQuantity,
        workQuantityUnit,
        photoDocumentIds,
        remarks,
      ];
}

final class SubmitAllocationReturnRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String? returnedAt;
  final Map<String, dynamic>? returnLocation;
  final String? conditionObservations;
  final Map<String, dynamic>? damage;
  final List<String>? photoDocumentIds;
  final String? remarks;

  const SubmitAllocationReturnRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    this.returnedAt,
    this.returnLocation,
    this.conditionObservations,
    this.damage,
    this.photoDocumentIds,
    this.remarks,
  });

  @override
  List<Object?> get props => [
        allocationId,
        requestId,
        expectedVersion,
        returnedAt,
        returnLocation,
        conditionObservations,
        damage,
        photoDocumentIds,
        remarks,
      ];
}

final class ConfirmAllocationReturnRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String? conditionObservations;
  final Map<String, dynamic>? damage;
  final List<String>? photoDocumentIds;
  final String? remarks;

  const ConfirmAllocationReturnRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    this.conditionObservations,
    this.damage,
    this.photoDocumentIds,
    this.remarks,
  });

  @override
  List<Object?> get props => [
        allocationId,
        requestId,
        expectedVersion,
        conditionObservations,
        damage,
        photoDocumentIds,
        remarks,
      ];
}

final class ResolveCompletionDisputeRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final String decision;
  final String remarks;

  const ResolveCompletionDisputeRequested({
    required this.allocationId,
    required this.requestId,
    required this.decision,
    required this.remarks,
  });

  @override
  List<Object?> get props => [allocationId, requestId, decision, remarks];
}

final class ReleaseAllocationRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String reason;

  const ReleaseAllocationRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    required this.reason,
  });

  @override
  List<Object?> get props => [allocationId, requestId, expectedVersion, reason];
}

final class MarkAllocationNoShowRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String reason;

  const MarkAllocationNoShowRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    required this.reason,
  });

  @override
  List<Object?> get props => [allocationId, requestId, expectedVersion, reason];
}

final class ClearMachineryBookingMessages extends MachineryBookingEvent {
  const ClearMachineryBookingMessages();
}
