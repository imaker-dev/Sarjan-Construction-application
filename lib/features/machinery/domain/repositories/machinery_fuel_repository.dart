import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';

abstract class MachineryFuelRepository {
  Future<Result<List<MachineOptionItem>>> listSites({String? q});

  Future<Result<List<MachineOptionItem>>> listRecipients({String? siteId});

  Future<Result<List<FuelStorage>>> listStorages({
    String? siteId,
    bool activeOnly = true,
  });

  Future<Result<FuelStorage>> createStorage(Map<String, dynamic> body);

  Future<Result<FuelStorage>> postOpeningBalance(
    String storageId,
    Map<String, dynamic> body,
  );

  Future<Result<FuelFillRecord>> postDirectIssue(
    DirectFuelIssuePayload payload,
  );

  Future<Result<List<FuelFillRecord>>> listStorageIssues(
    String storageId, {
    int limit = 50,
  });

  Future<Result<FuelFillRecord>> acknowledgeIssue(
    String issueId, {
    required String outcome,
    num? acknowledgedQuantityLitres,
    String? note,
    List<String>? evidenceDocumentIds,
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<Result<FuelFillRecord>> getIssue(String issueId);

  Future<Result<FuelVoucher>> getIssueVoucher(String issueId);

  Future<Result<FuelLedgerPage>> getStorageLedger(
    String storageId, {
    int limit = 200,
    String? cursor,
  });

  Future<Result<FuelLedgerEntry>> getLedgerEntry(String entryId);

  Future<Result<FuelStorageSummary>> getStorageSummary(
    String storageId, {
    required String from,
    required String to,
  });

  Future<Result<List<FuelRequestRecord>>> listRequests({
    String? siteId,
    String? storageId,
    int limit = 50,
  });

  Future<Result<FuelRequestRecord>> createRequest(Map<String, dynamic> body);

  Future<Result<FuelRequestRecord>> updateRequest(
    String requestId,
    Map<String, dynamic> body,
  );

  Future<Result<FuelRequestRecord>> decideRequest(
    String requestId,
    Map<String, dynamic> body,
  );

  Future<Result<FuelRequestRecord>> closeRequestRemainder(
    String requestId,
    Map<String, dynamic> body,
  );

  Future<Result<Map<String, dynamic>>> createReturn(Map<String, dynamic> body);

  Future<Result<List<FuelFillRecord>>> getMachineFills(
    String machineId, {
    String? from,
    String? to,
    int limit = 50,
  });

  Future<Result<List<FuelReceiptRecord>>> listReceipts(
    String storageId, {
    String? status,
    int limit = 50,
  });

  Future<Result<FuelReceiptRecord>> createReceipt(
    String storageId,
    Map<String, dynamic> body,
  );

  Future<Result<FuelReceiptRecord>> updateReceipt(
    String receiptId,
    Map<String, dynamic> body,
  );

  Future<Result<FuelReceiptRecord>> postReceipt(
    String receiptId, {
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<Result<void>> discardReceipt(
    String receiptId, {
    required int expectedVersion,
    String? reason,
  });

  Future<Result<Map<String, dynamic>>> createTransfer(
    Map<String, dynamic> body,
  );

  Future<Result<Map<String, dynamic>>> dispatchTransfer(
    String transferId, {
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<Result<Map<String, dynamic>>> receiveTransfer(
    String transferId,
    Map<String, dynamic> body,
  );

  Future<Result<Map<String, dynamic>>> closeTransfer(
    String transferId,
    Map<String, dynamic> body,
  );

  Future<Result<Map<String, dynamic>>> submitCount(
    String storageId,
    Map<String, dynamic> body,
  );

  Future<Result<Map<String, dynamic>>> reviewCount(
    String countId, {
    required String outcome,
    String? note,
  });

  Future<Result<Map<String, dynamic>>> createAdjustment(
    String storageId,
    Map<String, dynamic> body,
  );

  Future<Result<Map<String, dynamic>>> decideAdjustment(
    String adjustmentId, {
    required String outcome,
    required int expectedVersion,
    String? note,
  });
}
