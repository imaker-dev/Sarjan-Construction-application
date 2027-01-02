import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/errors/failures.dart';
import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_booking_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';

class MachineryBookingRepositoryImpl implements MachineryBookingRepository {
  final MachineryBookingRemoteDataSource _remoteDataSource;

  MachineryBookingRepositoryImpl({
    required MachineryBookingRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on UnauthorizedException catch (e) {
      return Err(AuthFailure(e.message));
    } on ForbiddenException catch (e) {
      return Err(ServerFailure(e.message, statusCode: 403));
    } on RateLimitException catch (e) {
      return Err(ServerFailure(e.message, statusCode: 429));
    } on NetworkException catch (e) {
      return Err(ServerFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<MachineryBookingInboxPage>> getInbox({
    String? departmentId,
    String? siteId,
    String? projectId,
    String? status,
    String? priority,
    String? cursor,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.getInbox(
          departmentId: departmentId,
          siteId: siteId,
          projectId: projectId,
          status: status,
          priority: priority,
          cursor: cursor,
          limit: limit,
        ),
      );

  @override
  Future<Result<MachineryBookingRequestItem>> getRequestDetail(
    String requestId,
  ) =>
      _guard(() => _remoteDataSource.getRequestDetail(requestId));

  @override
  Future<Result<List<MachineryBookingHistoryEvent>>> getRequestHistory(
    String requestId,
  ) =>
      _guard(() => _remoteDataSource.getRequestHistory(requestId));

  @override
  Future<Result<MachineryBookingRequestItem>> startReview(
    String requestId, {
    required int expectedVersion,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.startReview(
          requestId,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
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
  }) =>
      _guard(
        () => _remoteDataSource.acceptRequest(
          requestId,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
          machineId: machineId,
          approvedStartAt: approvedStartAt,
          approvedEndAt: approvedEndAt,
          operatorEmployeeId: operatorEmployeeId,
          bufferBeforeMinutes: bufferBeforeMinutes,
          bufferAfterMinutes: bufferAfterMinutes,
          note: note,
        ),
      );

  @override
  Future<Result<MachineryBookingRequestItem>> rejectRequest(
    String requestId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.rejectRequest(
          requestId,
          expectedVersion: expectedVersion,
          reason: reason,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<MachineryBookingRequestItem>> holdRequest(
    String requestId, {
    required int expectedVersion,
    required String reason,
    required String reviewAt,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.holdRequest(
          requestId,
          expectedVersion: expectedVersion,
          reason: reason,
          reviewAt: reviewAt,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<MachineryBookingRequestItem>> resumeRequest(
    String requestId, {
    required int expectedVersion,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.resumeRequest(
          requestId,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<MachineryBookingRequestItem>> askClarification(
    String requestId, {
    required int expectedVersion,
    required String question,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.askClarification(
          requestId,
          expectedVersion: expectedVersion,
          question: question,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<MachineryBookingRequestItem>> proposeAlternative(
    String requestId, {
    required int expectedVersion,
    required String proposedStartAt,
    required String proposedEndAt,
    required String note,
    required String idempotencyKey,
    String? machineId,
  }) =>
      _guard(
        () => _remoteDataSource.proposeAlternative(
          requestId,
          expectedVersion: expectedVersion,
          proposedStartAt: proposedStartAt,
          proposedEndAt: proposedEndAt,
          note: note,
          idempotencyKey: idempotencyKey,
          machineId: machineId,
        ),
      );

  @override
  Future<Result<MachineryAllocationRecord>> handoverAllocation(
    String allocationId, {
    required int expectedVersion,
    required String handoverToEmployeeId,
    required String idempotencyKey,
    String? conditionObservations,
    String? notes,
    List<String>? photoDocumentIds,
  }) =>
      _guard(
        () => _remoteDataSource.handoverAllocation(
          allocationId,
          expectedVersion: expectedVersion,
          handoverToEmployeeId: handoverToEmployeeId,
          idempotencyKey: idempotencyKey,
          conditionObservations: conditionObservations,
          notes: notes,
          photoDocumentIds: photoDocumentIds,
        ),
      );

  @override
  Future<Result<MachineryAllocationRecord>> assignAllocationOperator(
    String allocationId, {
    required int expectedVersion,
    required String action,
    required String operatorEmployeeId,
    required String idempotencyKey,
    String? reason,
  }) =>
      _guard(
        () => _remoteDataSource.assignAllocationOperator(
          allocationId,
          expectedVersion: expectedVersion,
          action: action,
          operatorEmployeeId: operatorEmployeeId,
          idempotencyKey: idempotencyKey,
          reason: reason,
        ),
      );

  @override
  Future<Result<MachineryAllocationRecord>> startAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? remarks,
  }) =>
      _guard(
        () => _remoteDataSource.startAllocationWork(
          allocationId,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
          remarks: remarks,
        ),
      );

  @override
  Future<Result<MachineryBookingRequestItem>> decideAlternative(
    String requestId, {
    required int expectedVersion,
    required String alternativeId,
    required String decision,
    required String idempotencyKey,
    String? note,
  }) =>
      _guard(
        () => _remoteDataSource.decideAlternative(
          requestId,
          expectedVersion: expectedVersion,
          alternativeId: alternativeId,
          decision: decision,
          idempotencyKey: idempotencyKey,
          note: note,
        ),
      );

  @override
  Future<Result<MachineryAllocationRecord>> getAllocationDetail(
    String allocationId,
  ) =>
      _guard(() => _remoteDataSource.getAllocationDetail(allocationId));

  @override
  Future<Result<List<MachineryAllocationRecord>>> listAllocations({
    String? machineId,
    String? siteId,
    String? status,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.listAllocations(
          machineId: machineId,
          siteId: siteId,
          status: status,
          limit: limit,
        ),
      );

  @override
  Future<Result<List<MachineryBookingHistoryEvent>>> getAllocationHistory(
    String allocationId,
  ) =>
      _guard(() => _remoteDataSource.getAllocationHistory(allocationId));

  @override
  Future<Result<MachineryAllocationRecord>> rescheduleAllocation(
    String allocationId, {
    required int expectedVersion,
    required String newStartAt,
    required String newEndAt,
    required String reason,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.rescheduleAllocation(
          allocationId,
          expectedVersion: expectedVersion,
          newStartAt: newStartAt,
          newEndAt: newEndAt,
          reason: reason,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<MachineryAllocationRecord>> requestAllocationExtension(
    String allocationId, {
    required int expectedVersion,
    required String requestedEndAt,
    required String reason,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.requestAllocationExtension(
          allocationId,
          expectedVersion: expectedVersion,
          requestedEndAt: requestedEndAt,
          reason: reason,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<MachineryAllocationRecord>> decideExtension(
    String allocationId, {
    required int expectedVersion,
    required String decision,
    required String idempotencyKey,
    String? approvedEndAt,
    String? reason,
  }) =>
      _guard(
        () => _remoteDataSource.decideExtension(
          allocationId,
          expectedVersion: expectedVersion,
          decision: decision,
          idempotencyKey: idempotencyKey,
          approvedEndAt: approvedEndAt,
          reason: reason,
        ),
      );

  @override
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
  }) =>
      _guard(
        () => _remoteDataSource.finishAllocationWork(
          allocationId,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
          workFinishedAt: workFinishedAt,
          description: description,
          workQuantity: workQuantity,
          workQuantityUnit: workQuantityUnit,
          photoDocumentIds: photoDocumentIds,
          remarks: remarks,
        ),
      );

  @override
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
  }) =>
      _guard(
        () => _remoteDataSource.submitAllocationReturn(
          allocationId,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
          returnedAt: returnedAt,
          returnLocation: returnLocation,
          conditionObservations: conditionObservations,
          damage: damage,
          photoDocumentIds: photoDocumentIds,
          remarks: remarks,
        ),
      );

  @override
  Future<Result<MachineryAllocationRecord>> confirmReturn(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? conditionObservations,
    Map<String, dynamic>? damage,
    List<String>? photoDocumentIds,
    String? remarks,
  }) =>
      _guard(
        () => _remoteDataSource.confirmReturn(
          allocationId,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
          conditionObservations: conditionObservations,
          damage: damage,
          photoDocumentIds: photoDocumentIds,
          remarks: remarks,
        ),
      );

  @override
  Future<Result<List<CompletionReviewInboxItem>>> listCompletionReviews({
    String? cursor,
    int limit = 25,
  }) =>
      _guard(
        () => _remoteDataSource.listCompletionReviews(
          cursor: cursor,
          limit: limit,
        ),
      );

  @override
  Future<Result<CompletionReviewSummary>> getCompletionReview(
    String allocationId,
  ) =>
      _guard(() => _remoteDataSource.getCompletionReview(allocationId));

  @override
  Future<Result<Map<String, dynamic>>> submitCompletionReview(
    String allocationId, {
    required String reportId,
    required int revision,
    required String contentHash,
    required String decision,
    required String idempotencyKey,
    String? remarks,
  }) =>
      _guard(
        () => _remoteDataSource.submitCompletionReview(
          allocationId,
          reportId: reportId,
          revision: revision,
          contentHash: contentHash,
          decision: decision,
          idempotencyKey: idempotencyKey,
          remarks: remarks,
        ),
      );

  @override
  Future<Result<Map<String, dynamic>>> resolveCompletionDispute(
    String allocationId, {
    required String decision,
    required String remarks,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.resolveCompletionDispute(
          allocationId,
          decision: decision,
          remarks: remarks,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<MachineryAllocationRecord>> releaseAllocation(
    String allocationId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.releaseAllocation(
          allocationId,
          expectedVersion: expectedVersion,
          reason: reason,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<MachineryAllocationRecord>> markNoShow(
    String allocationId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.markNoShow(
          allocationId,
          expectedVersion: expectedVersion,
          reason: reason,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<Map<String, dynamic>>> getEvidenceReport(
    String allocationId, {
    required String reportKind,
  }) =>
      _guard(
        () => _remoteDataSource.getEvidenceReport(
          allocationId,
          reportKind: reportKind,
        ),
      );

  @override
  Future<Result<Map<String, dynamic>>> saveEvidenceReportDraft(
    String allocationId, {
    required String reportKind,
    required Map<String, dynamic> payload,
  }) =>
      _guard(
        () => _remoteDataSource.saveEvidenceReportDraft(
          allocationId,
          reportKind: reportKind,
          payload: payload,
        ),
      );

  @override
  Future<Result<Map<String, dynamic>>> submitEvidenceReport(
    String allocationId, {
    required String reportKind,
    required Map<String, dynamic> payload,
  }) =>
      _guard(
        () => _remoteDataSource.submitEvidenceReport(
          allocationId,
          reportKind: reportKind,
          payload: payload,
        ),
      );

  @override
  Future<Result<List<MachineOptionItem>>> listEmployees({String? siteId}) =>
      _guard(() => _remoteDataSource.listEmployees(siteId: siteId));
}
