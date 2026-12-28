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

  Future<Result<MachineryAllocationRecord>> startAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? remarks,
  });

  Future<Result<MachineryAllocationRecord>> decideExtension(
    String allocationId, {
    required int expectedVersion,
    required String decision,
    required String idempotencyKey,
  });

  Future<Result<MachineryAllocationRecord>> finishAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? description,
    num? workQuantity,
    String? workQuantityUnit,
    String? remarks,
  });

  Future<Result<MachineryAllocationRecord>> confirmReturn(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? conditionObservations,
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

  Future<Result<List<MachineOptionItem>>> listEmployees({String? siteId});
}
