import 'dart:convert';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';

abstract class MachineryFuelRemoteDataSource {
  Future<List<MachineOptionItem>> listSites({String? q});

  Future<List<MachineOptionItem>> listRecipients({String? siteId});

  Future<List<FuelStorage>> listStorages({
    String? siteId,
    bool activeOnly = true,
  });

  Future<FuelStorage> createStorage(Map<String, dynamic> body);

  Future<FuelStorage> postOpeningBalance(
    String storageId,
    Map<String, dynamic> body,
  );

  Future<FuelFillRecord> postDirectIssue(DirectFuelIssuePayload payload);

  Future<List<FuelFillRecord>> listStorageIssues(
    String storageId, {
    int limit = 50,
  });

  Future<FuelFillRecord> acknowledgeIssue(
    String issueId, {
    required String outcome,
    num? acknowledgedQuantityLitres,
    String? note,
    List<String>? evidenceDocumentIds,
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<FuelFillRecord> getIssue(String issueId);

  Future<FuelVoucher> getIssueVoucher(String issueId);

  Future<FuelLedgerPage> getStorageLedger(
    String storageId, {
    int limit = 200,
    String? cursor,
  });

  Future<FuelLedgerEntry> getLedgerEntry(String entryId);

  Future<FuelStorageSummary> getStorageSummary(
    String storageId, {
    required String from,
    required String to,
  });

  Future<List<FuelRequestRecord>> listRequests({
    String? siteId,
    String? storageId,
    int limit = 50,
  });

  Future<FuelRequestRecord> createRequest(Map<String, dynamic> body);

  Future<FuelRequestRecord> updateRequest(
    String requestId,
    Map<String, dynamic> body,
  );

  Future<FuelRequestRecord> decideRequest(
    String requestId,
    Map<String, dynamic> body,
  );

  Future<FuelRequestRecord> closeRequestRemainder(
    String requestId,
    Map<String, dynamic> body,
  );

  Future<Map<String, dynamic>> createReturn(Map<String, dynamic> body);

  Future<List<FuelFillRecord>> getMachineFills(
    String machineId, {
    String? from,
    String? to,
    int limit = 50,
  });

  Future<List<FuelReceiptRecord>> listReceipts(
    String storageId, {
    String? status,
    int limit = 50,
  });

  Future<FuelReceiptRecord> createReceipt(
    String storageId,
    Map<String, dynamic> body,
  );

  Future<FuelReceiptRecord> updateReceipt(
    String receiptId,
    Map<String, dynamic> body,
  );

  Future<FuelReceiptRecord> postReceipt(
    String receiptId, {
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<void> discardReceipt(
    String receiptId, {
    required int expectedVersion,
    String? reason,
  });

  Future<Map<String, dynamic>> createTransfer(Map<String, dynamic> body);

  Future<Map<String, dynamic>> dispatchTransfer(
    String transferId, {
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<Map<String, dynamic>> receiveTransfer(
    String transferId,
    Map<String, dynamic> body,
  );

  Future<Map<String, dynamic>> closeTransfer(
    String transferId,
    Map<String, dynamic> body,
  );

  Future<Map<String, dynamic>> submitCount(
    String storageId,
    Map<String, dynamic> body,
  );

  Future<Map<String, dynamic>> reviewCount(
    String countId, {
    required String outcome,
    String? note,
  });

  Future<Map<String, dynamic>> createAdjustment(
    String storageId,
    Map<String, dynamic> body,
  );

  Future<Map<String, dynamic>> decideAdjustment(
    String adjustmentId, {
    required String outcome,
    required int expectedVersion,
    String? note,
  });
}

class MachineryFuelRemoteDataSourceImpl
    implements MachineryFuelRemoteDataSource {
  final ApiClient _apiClient;

  MachineryFuelRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  List<dynamic> _extractList(dynamic decoded, List<String> keys) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in keys) {
        if (decoded[key] is List) return decoded[key] as List;
      }
    }
    return const [];
  }

  @override
  Future<List<MachineOptionItem>> listSites({String? q}) async {
    final trimmed = q?.trim();
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/sites',
      queryParameters: {
        if (trimmed != null && trimmed.isNotEmpty)
          'q': trimmed.length > 120 ? trimmed.substring(0, 120) : trimmed,
      },
    );
    final raw = _extractList(
      jsonDecode(res.body),
      const ['items', 'sites', 'data'],
    );
    return raw
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final id = (item['id'] ?? item['siteId'] ?? '').toString();
          final name =
              (item['name'] ?? item['displayName'] ?? item['code'] ?? id)
                  .toString();
          final code = item['code']?.toString();
          return MachineOptionItem(id: id, name: name, code: code);
        })
        .where((e) => e.id.isNotEmpty)
        .toList();
  }

  @override
  Future<List<MachineOptionItem>> listRecipients({String? siteId}) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/recipients',
      queryParameters: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
      },
    );
    final raw = _extractList(
      jsonDecode(res.body),
      const ['items', 'recipients', 'employees', 'data'],
    );
    return raw
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final id = (item['id'] ?? item['employeeId'] ?? '').toString();
          final name = (item['displayName'] ??
                  item['name'] ??
                  item['employeeCode'] ??
                  id)
              .toString();
          final code = (item['employeeCode'] ??
                  item['designation'] ??
                  item['roleName'])
              ?.toString();
          return MachineOptionItem(id: id, name: name, code: code);
        })
        .where((e) => e.id.isNotEmpty)
        .toList();
  }

  @override
  Future<List<FuelStorage>> listStorages({
    String? siteId,
    bool activeOnly = true,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/storages',
      queryParameters: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (activeOnly) 'active': 'true',
      },
    );
    final raw = _extractList(jsonDecode(res.body), const ['items', 'storages', 'data']);
    return raw
        .whereType<Map<String, dynamic>>()
        .map(FuelStorage.fromJson)
        .toList();
  }

  @override
  Future<FuelStorage> createStorage(Map<String, dynamic> body) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/storages',
      body: body,
    );
    return FuelStorage.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<FuelStorage> postOpeningBalance(
    String storageId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/storages/$storageId/opening-balance',
      body: body,
    );
    return FuelStorage.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<FuelFillRecord> postDirectIssue(DirectFuelIssuePayload payload) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/issues',
      body: payload.toJson(),
    );
    return FuelFillRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<FuelFillRecord>> listStorageIssues(
    String storageId, {
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/storages/$storageId/issues',
      queryParameters: {'limit': limit.clamp(1, 100)},
    );
    final raw = _extractList(
      jsonDecode(res.body),
      const ['items', 'issues', 'data'],
    );
    return raw
        .whereType<Map<String, dynamic>>()
        .map(FuelFillRecord.fromJson)
        .toList();
  }

  @override
  Future<FuelFillRecord> acknowledgeIssue(
    String issueId, {
    required String outcome,
    num? acknowledgedQuantityLitres,
    String? note,
    List<String>? evidenceDocumentIds,
    required int expectedVersion,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/issues/$issueId/acknowledge',
      body: {
        'outcome': outcome,
        if (acknowledgedQuantityLitres != null)
          'acknowledgedQuantityLitres': acknowledgedQuantityLitres,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        if (evidenceDocumentIds != null && evidenceDocumentIds.isNotEmpty)
          'evidenceDocumentIds': evidenceDocumentIds,
        'expectedVersion': expectedVersion,
        'idempotencyKey': idempotencyKey,
      },
    );
    return FuelFillRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<FuelVoucher> getIssueVoucher(String issueId) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/issues/$issueId/voucher',
    );
    return FuelVoucher.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<FuelLedgerPage> getStorageLedger(
    String storageId, {
    int limit = 200,
    String? cursor,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/storages/$storageId/ledger',
      queryParameters: {
        'limit': limit.clamp(1, 200),
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body);
    final rawList = _extractList(decoded, const ['items', 'entries', 'data']);
    final nextCursor = decoded is Map<String, dynamic>
        ? decoded['nextCursor']?.toString()
        : null;
    return FuelLedgerPage(
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(FuelLedgerEntry.fromJson)
          .toList(),
      nextCursor:
          (nextCursor != null && nextCursor.isNotEmpty) ? nextCursor : null,
    );
  }

  @override
  Future<FuelLedgerEntry> getLedgerEntry(String entryId) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/ledger-entries/$entryId',
    );
    return FuelLedgerEntry.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<FuelStorageSummary> getStorageSummary(
    String storageId, {
    required String from,
    required String to,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/storages/$storageId/summary',
      queryParameters: {
        'from': from,
        'to': to,
      },
    );
    return FuelStorageSummary.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<FuelFillRecord>> getMachineFills(
    String machineId, {
    String? from,
    String? to,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/machines/$machineId/fills',
      queryParameters: {
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
        'limit': limit.clamp(1, 100),
      },
    );
    final raw = _extractList(
      jsonDecode(res.body),
      const ['items', 'fills', 'issues', 'data'],
    );
    return raw
        .whereType<Map<String, dynamic>>()
        .map(FuelFillRecord.fromJson)
        .toList();
  }

  @override
  Future<List<FuelReceiptRecord>> listReceipts(
    String storageId, {
    String? status,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/storages/$storageId/receipts',
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
        'limit': limit.clamp(1, 100),
      },
    );
    final raw = _extractList(
      jsonDecode(res.body),
      const ['items', 'receipts', 'data'],
    );
    return raw
        .whereType<Map<String, dynamic>>()
        .map(FuelReceiptRecord.fromJson)
        .toList();
  }

  @override
  Future<FuelReceiptRecord> createReceipt(
    String storageId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/storages/$storageId/receipts',
      body: body,
    );
    return FuelReceiptRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<FuelReceiptRecord> updateReceipt(
    String receiptId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.patch(
      '${AppUrls.machineryFuel}/receipts/$receiptId',
      body: body,
    );
    return FuelReceiptRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<FuelReceiptRecord> postReceipt(
    String receiptId, {
    required int expectedVersion,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/receipts/$receiptId/post',
      body: {
        'expectedVersion': expectedVersion,
        'idempotencyKey': idempotencyKey,
      },
    );
    return FuelReceiptRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> discardReceipt(
    String receiptId, {
    required int expectedVersion,
    String? reason,
  }) async {
    await _apiClient.post(
      '${AppUrls.machineryFuel}/receipts/$receiptId/discard',
      body: {
        'expectedVersion': expectedVersion,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
  }

  @override
  Future<Map<String, dynamic>> createTransfer(Map<String, dynamic> body) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/transfers',
      body: body,
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> dispatchTransfer(
    String transferId, {
    required int expectedVersion,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/transfers/$transferId/dispatch',
      body: {
        'expectedVersion': expectedVersion,
        'idempotencyKey': idempotencyKey,
      },
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> receiveTransfer(
    String transferId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/transfers/$transferId/receive',
      body: body,
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> closeTransfer(
    String transferId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/transfers/$transferId/close',
      body: body,
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> submitCount(
    String storageId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/storages/$storageId/counts',
      body: body,
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> reviewCount(
    String countId, {
    required String outcome,
    String? note,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/counts/$countId/review',
      body: {
        'outcome': outcome,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> createAdjustment(
    String storageId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/storages/$storageId/adjustments',
      body: body,
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> decideAdjustment(
    String adjustmentId, {
    required String outcome,
    required int expectedVersion,
    String? note,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/adjustments/$adjustmentId/decide',
      body: {
        'outcome': outcome,
        'expectedVersion': expectedVersion,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<FuelFillRecord> getIssue(String issueId) async {
    final res = await _apiClient.get('${AppUrls.machineryFuel}/issues/$issueId');
    return FuelFillRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<FuelRequestRecord>> listRequests({
    String? siteId,
    String? storageId,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryFuel}/requests',
      queryParameters: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (storageId != null && storageId.isNotEmpty) 'storageId': storageId,
        'limit': limit.clamp(1, 100),
      },
    );
    final raw = _extractList(
      jsonDecode(res.body),
      const ['items', 'requests', 'data'],
    );
    return raw
        .whereType<Map<String, dynamic>>()
        .map(FuelRequestRecord.fromJson)
        .toList();
  }

  @override
  Future<FuelRequestRecord> createRequest(Map<String, dynamic> body) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/requests',
      body: body,
    );
    return FuelRequestRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<FuelRequestRecord> updateRequest(
    String requestId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.patch(
      '${AppUrls.machineryFuel}/requests/$requestId',
      body: body,
    );
    return FuelRequestRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<FuelRequestRecord> decideRequest(
    String requestId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/requests/$requestId/decide',
      body: body,
    );
    return FuelRequestRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<FuelRequestRecord> closeRequestRemainder(
    String requestId,
    Map<String, dynamic> body,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/requests/$requestId/close-remainder',
      body: body,
    );
    return FuelRequestRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<Map<String, dynamic>> createReturn(Map<String, dynamic> body) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryFuel}/returns',
      body: body,
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
