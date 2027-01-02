import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';

abstract class MachineryBookingRepository {
  Future<Result<MachineryBookingInboxPage>> getInbox({
    String? departmentId,
    String? siteId,
    String? projectId,
    String? status,
    String? priority,
    String? cursor,
    int limit = 50,
  });

  Future<Result<MachineryBookingRequestItem>> getRequestDetail(
    String requestId,
  );

  Future<Result<List<MachineryBookingHistoryEvent>>> getRequestHistory(
    String requestId,
  );

  Future<Result<MachineryBookingRequestItem>> startReview(
    String requestId, {
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<Result<MachineryBookingRequestItem>> acceptRequest(
    String requestId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? machineId,
    String? approvedStartAt,
    String? approvedEndAt,
    String? operatorEmployeeId,
    int? bufferBeforeMinutes,
    int? bufferAfterMinutes,
    String? note,
  });

  Future<Result<MachineryBookingRequestItem>> rejectRequest(
    String requestId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  });

  Future<Result<MachineryBookingRequestItem>> holdRequest(
    String requestId, {
    required int expectedVersion,
    required String reason,
    required String reviewAt,
    required String idempotencyKey,
  });

  Future<Result<MachineryBookingRequestItem>> resumeRequest(
    String requestId, {
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<Result<MachineryBookingRequestItem>> askClarification(
    String requestId, {
    required int expectedVersion,
    required String question,
    required String idempotencyKey,
  });

  Future<Result<MachineryBookingRequestItem>> proposeAlternative(
    String requestId, {
    required int expectedVersion,
    required String proposedStartAt,
    required String proposedEndAt,
    required String note,
    required String idempotencyKey,
    String? machineId,
  });

  Future<Result<MachineryAllocationRecord>> handoverAllocation(
    String allocationId, {
    required int expectedVersion,
    required String handoverToEmployeeId,
    required String idempotencyKey,
    String? conditionObservations,
    String? notes,
    List<String>? photoDocumentIds,
  });

  Future<Result<MachineryAllocationRecord>> assignAllocationOperator(
    String allocationId, {
    required int expectedVersion,
    required String action,
    required String operatorEmployeeId,
    required String idempotencyKey,
    String? reason,
  });

  Future<Result<MachineryAllocationRecord>> startAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? remarks,
  });

  Future<Result<MachineryBookingRequestItem>> decideAlternative(
    String requestId, {
    required int expectedVersion,
    required String alternativeId,
    required String decision,
    required String idempotencyKey,
    String? note,
  });

  Future<Result<MachineryAllocationRecord>> getAllocationDetail(
    String allocationId,
  );

  Future<Result<List<MachineryAllocationRecord>>> listAllocations({
    String? machineId,
    String? siteId,
    String? status,
    int limit = 50,
  });

  Future<Result<List<MachineryBookingHistoryEvent>>> getAllocationHistory(
    String allocationId,
  );

  Future<Result<MachineryAllocationRecord>> rescheduleAllocation(
    String allocationId, {
    required int expectedVersion,
    required String newStartAt,
    required String newEndAt,
    required String reason,
    required String idempotencyKey,
  });

  Future<Result<MachineryAllocationRecord>> requestAllocationExtension(
    String allocationId, {
    required int expectedVersion,
    required String requestedEndAt,
    required String reason,
    required String idempotencyKey,
  });

  Future<Result<MachineryAllocationRecord>> decideExtension(
    String allocationId, {
    required int expectedVersion,
    required String decision,
    required String idempotencyKey,
    String? approvedEndAt,
    String? reason,
  });

  Future<Result<MachineryAllocationRecord>> finishAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? workFinishedAt,
    String? description,
    num? workQuantity,
    String? workQuantityUnit,
    List<String>? photoDocumentIds,
    String? remarks,
  });

  Future<Result<MachineryAllocationRecord>> submitAllocationReturn(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? returnedAt,
    Map<String, dynamic>? returnLocation,
    String? conditionObservations,
    Map<String, dynamic>? damage,
    List<String>? photoDocumentIds,
    String? remarks,
  });

  Future<Result<MachineryAllocationRecord>> confirmReturn(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? conditionObservations,
    Map<String, dynamic>? damage,
    List<String>? photoDocumentIds,
    String? remarks,
  });

  Future<Result<List<CompletionReviewInboxItem>>> listCompletionReviews({
    String? cursor,
    int limit = 25,
  });

  Future<Result<CompletionReviewSummary>> getCompletionReview(
    String allocationId,
  );

  Future<Result<Map<String, dynamic>>> submitCompletionReview(
    String allocationId, {
    required String reportId,
    required int revision,
    required String contentHash,
    required String decision,
    required String idempotencyKey,
    String? remarks,
  });

  Future<Result<Map<String, dynamic>>> resolveCompletionDispute(
    String allocationId, {
    required String decision,
    required String remarks,
    required String idempotencyKey,
  });

  Future<Result<MachineryAllocationRecord>> releaseAllocation(
    String allocationId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  });

  Future<Result<MachineryAllocationRecord>> markNoShow(
    String allocationId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  });

  Future<Result<Map<String, dynamic>>> getEvidenceReport(
    String allocationId, {
    required String reportKind,
  });

  Future<Result<Map<String, dynamic>>> saveEvidenceReportDraft(
    String allocationId, {
    required String reportKind,
    required Map<String, dynamic> payload,
  });

  Future<Result<Map<String, dynamic>>> submitEvidenceReport(
    String allocationId, {
    required String reportKind,
    required Map<String, dynamic> payload,
  });

  Future<Result<List<MachineOptionItem>>> listEmployees({String? siteId});
}
