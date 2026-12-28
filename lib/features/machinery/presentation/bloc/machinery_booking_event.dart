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

  const StartAllocationWorkRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    this.remarks,
  });

  @override
  List<Object?> get props => [allocationId, requestId, expectedVersion, remarks];
}

final class DecideAllocationExtensionRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String decision;

  const DecideAllocationExtensionRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    required this.decision,
  });

  @override
  List<Object?> get props => [allocationId, requestId, expectedVersion, decision];
}

final class FinishAllocationWorkRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String? description;
  final num? workQuantity;
  final String? workQuantityUnit;
  final String? remarks;

  const FinishAllocationWorkRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    this.description,
    this.workQuantity,
    this.workQuantityUnit,
    this.remarks,
  });

  @override
  List<Object?> get props => [
        allocationId,
        requestId,
        expectedVersion,
        description,
        workQuantity,
        workQuantityUnit,
        remarks,
      ];
}

final class ConfirmAllocationReturnRequested extends MachineryBookingEvent {
  final String allocationId;
  final String requestId;
  final int expectedVersion;
  final String? conditionObservations;

  const ConfirmAllocationReturnRequested({
    required this.allocationId,
    required this.requestId,
    required this.expectedVersion,
    this.conditionObservations,
  });

  @override
  List<Object?> get props => [
        allocationId,
        requestId,
        expectedVersion,
        conditionObservations,
      ];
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
