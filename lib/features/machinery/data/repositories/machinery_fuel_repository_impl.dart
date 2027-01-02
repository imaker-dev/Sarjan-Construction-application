import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/errors/failures.dart';
import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_fuel_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_fuel_repository.dart';

class MachineryFuelRepositoryImpl implements MachineryFuelRepository {
  final MachineryFuelRemoteDataSource _remoteDataSource;

  MachineryFuelRepositoryImpl({
    required MachineryFuelRemoteDataSource remoteDataSource,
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
  Future<Result<List<MachineOptionItem>>> listSites({String? q}) =>
      _guard(() => _remoteDataSource.listSites(q: q));

  @override
  Future<Result<List<MachineOptionItem>>> listRecipients({String? siteId}) =>
      _guard(() => _remoteDataSource.listRecipients(siteId: siteId));

  @override
  Future<Result<List<FuelStorage>>> listStorages({
    String? siteId,
    bool activeOnly = true,
  }) =>
      _guard(
        () => _remoteDataSource.listStorages(
          siteId: siteId,
          activeOnly: activeOnly,
        ),
      );

  @override
  Future<Result<FuelStorage>> createStorage(Map<String, dynamic> body) =>
      _guard(() => _remoteDataSource.createStorage(body));

  @override
  Future<Result<FuelStorage>> postOpeningBalance(
    String storageId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.postOpeningBalance(storageId, body));

  @override
  Future<Result<FuelFillRecord>> postDirectIssue(
    DirectFuelIssuePayload payload,
  ) =>
      _guard(() => _remoteDataSource.postDirectIssue(payload));

  @override
  Future<Result<List<FuelFillRecord>>> listStorageIssues(
    String storageId, {
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.listStorageIssues(storageId, limit: limit),
      );

  @override
  Future<Result<FuelFillRecord>> acknowledgeIssue(
    String issueId, {
    required String outcome,
    num? acknowledgedQuantityLitres,
    String? note,
    List<String>? evidenceDocumentIds,
    required int expectedVersion,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.acknowledgeIssue(
          issueId,
          outcome: outcome,
          acknowledgedQuantityLitres: acknowledgedQuantityLitres,
          note: note,
          evidenceDocumentIds: evidenceDocumentIds,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<FuelVoucher>> getIssueVoucher(String issueId) =>
      _guard(() => _remoteDataSource.getIssueVoucher(issueId));

  @override
  Future<Result<FuelLedgerPage>> getStorageLedger(
    String storageId, {
    int limit = 200,
    String? cursor,
  }) =>
      _guard(
        () => _remoteDataSource.getStorageLedger(
          storageId,
          limit: limit,
          cursor: cursor,
        ),
      );

  @override
  Future<Result<FuelLedgerEntry>> getLedgerEntry(String entryId) =>
      _guard(() => _remoteDataSource.getLedgerEntry(entryId));

  @override
  Future<Result<FuelStorageSummary>> getStorageSummary(
    String storageId, {
    required String from,
    required String to,
  }) =>
      _guard(
        () => _remoteDataSource.getStorageSummary(
          storageId,
          from: from,
          to: to,
        ),
      );

  @override
  Future<Result<List<FuelFillRecord>>> getMachineFills(
    String machineId, {
    String? from,
    String? to,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.getMachineFills(
          machineId,
          from: from,
          to: to,
          limit: limit,
        ),
      );

  @override
  Future<Result<List<FuelReceiptRecord>>> listReceipts(
    String storageId, {
    String? status,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.listReceipts(
          storageId,
          status: status,
          limit: limit,
        ),
      );

  @override
  Future<Result<FuelReceiptRecord>> createReceipt(
    String storageId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.createReceipt(storageId, body));

  @override
  Future<Result<FuelReceiptRecord>> updateReceipt(
    String receiptId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.updateReceipt(receiptId, body));

  @override
  Future<Result<FuelReceiptRecord>> postReceipt(
    String receiptId, {
    required int expectedVersion,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.postReceipt(
          receiptId,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<void>> discardReceipt(
    String receiptId, {
    required int expectedVersion,
    String? reason,
  }) =>
      _guard(
        () => _remoteDataSource.discardReceipt(
          receiptId,
          expectedVersion: expectedVersion,
          reason: reason,
        ),
      );

  @override
  Future<Result<Map<String, dynamic>>> createTransfer(
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.createTransfer(body));

  @override
  Future<Result<Map<String, dynamic>>> dispatchTransfer(
    String transferId, {
    required int expectedVersion,
    required String idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.dispatchTransfer(
          transferId,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<Map<String, dynamic>>> receiveTransfer(
    String transferId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.receiveTransfer(transferId, body));

  @override
  Future<Result<Map<String, dynamic>>> closeTransfer(
    String transferId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.closeTransfer(transferId, body));

  @override
  Future<Result<Map<String, dynamic>>> submitCount(
    String storageId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.submitCount(storageId, body));

  @override
  Future<Result<Map<String, dynamic>>> reviewCount(
    String countId, {
    required String outcome,
    String? note,
  }) =>
      _guard(
        () => _remoteDataSource.reviewCount(countId, outcome: outcome, note: note),
      );

  @override
  Future<Result<Map<String, dynamic>>> createAdjustment(
    String storageId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.createAdjustment(storageId, body));

  @override
  Future<Result<Map<String, dynamic>>> decideAdjustment(
    String adjustmentId, {
    required String outcome,
    required int expectedVersion,
    String? note,
  }) =>
      _guard(
        () => _remoteDataSource.decideAdjustment(
          adjustmentId,
          outcome: outcome,
          expectedVersion: expectedVersion,
          note: note,
        ),
      );

  @override
  Future<Result<FuelFillRecord>> getIssue(String issueId) =>
      _guard(() => _remoteDataSource.getIssue(issueId));

  @override
  Future<Result<List<FuelRequestRecord>>> listRequests({
    String? siteId,
    String? storageId,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.listRequests(
          siteId: siteId,
          storageId: storageId,
          limit: limit,
        ),
      );

  @override
  Future<Result<FuelRequestRecord>> createRequest(Map<String, dynamic> body) =>
      _guard(() => _remoteDataSource.createRequest(body));

  @override
  Future<Result<FuelRequestRecord>> updateRequest(
    String requestId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.updateRequest(requestId, body));

  @override
  Future<Result<FuelRequestRecord>> decideRequest(
    String requestId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.decideRequest(requestId, body));

  @override
  Future<Result<FuelRequestRecord>> closeRequestRemainder(
    String requestId,
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.closeRequestRemainder(requestId, body));

  @override
  Future<Result<Map<String, dynamic>>> createReturn(
    Map<String, dynamic> body,
  ) =>
      _guard(() => _remoteDataSource.createReturn(body));
}
