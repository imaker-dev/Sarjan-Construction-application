import 'dart:convert';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';

abstract class MachineryBookingRemoteDataSource {
  Future<MachineryBookingInboxPage> getInbox({
    String? departmentId,
    String? siteId,
    String? projectId,
    String? status,
    String? priority,
    String? cursor,
    int limit = 50,
  });

  Future<MachineryBookingRequestItem> getRequestDetail(String requestId);

  Future<List<MachineryBookingHistoryEvent>> getRequestHistory(
    String requestId,
  );

  Future<MachineryBookingRequestItem> startReview(
    String requestId, {
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<MachineryBookingRequestItem> acceptRequest(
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

  Future<MachineryBookingRequestItem> rejectRequest(
    String requestId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  });

  Future<MachineryBookingRequestItem> holdRequest(
    String requestId, {
    required int expectedVersion,
    required String reason,
    required String reviewAt,
    required String idempotencyKey,
  });

  Future<MachineryBookingRequestItem> resumeRequest(
    String requestId, {
    required int expectedVersion,
    required String idempotencyKey,
  });

  Future<MachineryBookingRequestItem> askClarification(
    String requestId, {
    required int expectedVersion,
    required String question,
    required String idempotencyKey,
  });

  Future<MachineryBookingRequestItem> proposeAlternative(
    String requestId, {
    required int expectedVersion,
    required String proposedStartAt,
    required String proposedEndAt,
    required String note,
    required String idempotencyKey,
    String? machineId,
  });

  Future<MachineryAllocationRecord> handoverAllocation(
    String allocationId, {
    required int expectedVersion,
    required String handoverToEmployeeId,
    required String idempotencyKey,
    String? conditionObservations,
    String? notes,
    List<String>? photoDocumentIds,
  });

  Future<MachineryAllocationRecord> startAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? remarks,
  });

  Future<MachineryAllocationRecord> decideExtension(
    String allocationId, {
    required int expectedVersion,
    required String decision,
    required String idempotencyKey,
  });

  Future<MachineryAllocationRecord> finishAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? description,
    num? workQuantity,
    String? workQuantityUnit,
    String? remarks,
  });

  Future<MachineryAllocationRecord> confirmReturn(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? conditionObservations,
  });

  Future<MachineryAllocationRecord> releaseAllocation(
    String allocationId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  });

  Future<MachineryAllocationRecord> markNoShow(
    String allocationId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  });

  Future<List<MachineOptionItem>> listEmployees({String? siteId});
}

class MachineryBookingRemoteDataSourceImpl
    implements MachineryBookingRemoteDataSource {
  final ApiClient _apiClient;

  MachineryBookingRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  List<dynamic> _extractList(
    dynamic decoded, [
    List<String> keys = const ['items', 'data'],
  ]) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in keys) {
        final v = decoded[key];
        if (v is List) return v;
      }
    }
    return const [];
  }

  @override
  Future<MachineryBookingInboxPage> getInbox({
    String? departmentId,
    String? siteId,
    String? projectId,
    String? status,
    String? priority,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryRequestsInbox,
      queryParameters: {
        if (departmentId != null && departmentId.isNotEmpty)
          'departmentId': departmentId,
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (priority != null && priority.isNotEmpty) 'priority': priority,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    final rawList = _extractList(decoded, const ['items', 'requests', 'data']);
    final nextCursor = decoded is Map<String, dynamic>
        ? decoded['nextCursor']?.toString()
        : null;
    return MachineryBookingInboxPage(
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(MachineryBookingRequestItem.fromJson)
          .toList(),
      nextCursor: nextCursor,
    );
  }

  @override
  Future<MachineryBookingRequestItem> getRequestDetail(String requestId) async {
    final res =
        await _apiClient.get('${AppUrls.machineryRequests}/$requestId');
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineryBookingRequestItem.fromJson(decoded);
  }

  @override
  Future<List<MachineryBookingHistoryEvent>> getRequestHistory(
    String requestId,
  ) async {
    final res = await _apiClient
        .get('${AppUrls.machineryRequests}/$requestId/history');
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, const ['items', 'events', 'history', 'data'])
        .whereType<Map<String, dynamic>>()
        .map(MachineryBookingHistoryEvent.fromJson)
        .toList();
  }

  @override
  Future<MachineryBookingRequestItem> startReview(
    String requestId, {
    required int expectedVersion,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/review',
      body: {
        'expectedVersion': expectedVersion,
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryBookingRequestItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryBookingRequestItem> acceptRequest(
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
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/accept',
      body: {
        'expectedVersion': expectedVersion,
        'idempotencyKey': idempotencyKey,
        if (machineId != null && machineId.isNotEmpty) 'machineId': machineId,
        if (approvedStartAt != null && approvedStartAt.isNotEmpty)
          'approvedStartAt': approvedStartAt,
        if (approvedEndAt != null && approvedEndAt.isNotEmpty)
          'approvedEndAt': approvedEndAt,
        if (operatorEmployeeId != null && operatorEmployeeId.isNotEmpty)
          'operatorEmployeeId': operatorEmployeeId,
        if (bufferBeforeMinutes != null)
          'bufferBeforeMinutes': bufferBeforeMinutes,
        if (bufferAfterMinutes != null)
          'bufferAfterMinutes': bufferAfterMinutes,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
    return MachineryBookingRequestItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryBookingRequestItem> rejectRequest(
    String requestId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/reject',
      body: {
        'expectedVersion': expectedVersion,
        'reason': reason.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryBookingRequestItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryBookingRequestItem> holdRequest(
    String requestId, {
    required int expectedVersion,
    required String reason,
    required String reviewAt,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/hold',
      body: {
        'expectedVersion': expectedVersion,
        'reason': reason.trim(),
        'reviewAt': reviewAt,
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryBookingRequestItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryBookingRequestItem> resumeRequest(
    String requestId, {
    required int expectedVersion,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/resume',
      body: {
        'expectedVersion': expectedVersion,
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryBookingRequestItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryBookingRequestItem> askClarification(
    String requestId, {
    required int expectedVersion,
    required String question,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/clarification',
      body: {
        'expectedVersion': expectedVersion,
        'question': question.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryBookingRequestItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryBookingRequestItem> proposeAlternative(
    String requestId, {
    required int expectedVersion,
    required String proposedStartAt,
    required String proposedEndAt,
    required String note,
    required String idempotencyKey,
    String? machineId,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/alternative',
      body: {
        'expectedVersion': expectedVersion,
        if (machineId != null && machineId.isNotEmpty) 'machineId': machineId,
        'proposedStartAt': proposedStartAt,
        'proposedEndAt': proposedEndAt,
        'note': note.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryBookingRequestItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryAllocationRecord> handoverAllocation(
    String allocationId, {
    required int expectedVersion,
    required String handoverToEmployeeId,
    required String idempotencyKey,
    String? conditionObservations,
    String? notes,
    List<String>? photoDocumentIds,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/handover',
      body: {
        'expectedVersion': expectedVersion,
        'handoverToEmployeeId': handoverToEmployeeId,
        if (conditionObservations != null &&
            conditionObservations.trim().isNotEmpty)
          'conditionObservations': conditionObservations.trim(),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        if (photoDocumentIds != null && photoDocumentIds.isNotEmpty)
          'photoDocumentIds': photoDocumentIds,
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryAllocationRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryAllocationRecord> startAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/start',
      body: {
        'expectedVersion': expectedVersion,
        if (remarks != null && remarks.trim().isNotEmpty)
          'remarks': remarks.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryAllocationRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryAllocationRecord> decideExtension(
    String allocationId, {
    required int expectedVersion,
    required String decision,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/extension-decide',
      body: {
        'expectedVersion': expectedVersion,
        'decision': decision,
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryAllocationRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryAllocationRecord> finishAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? description,
    num? workQuantity,
    String? workQuantityUnit,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/work-finish',
      body: {
        'expectedVersion': expectedVersion,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        if (workQuantity != null) 'workQuantity': workQuantity,
        if (workQuantityUnit != null && workQuantityUnit.trim().isNotEmpty)
          'workQuantityUnit': workQuantityUnit.trim(),
        if (remarks != null && remarks.trim().isNotEmpty)
          'remarks': remarks.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryAllocationRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryAllocationRecord> confirmReturn(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? conditionObservations,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/return-confirm',
      body: {
        'expectedVersion': expectedVersion,
        if (conditionObservations != null &&
            conditionObservations.trim().isNotEmpty)
          'conditionObservations': conditionObservations.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryAllocationRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryAllocationRecord> releaseAllocation(
    String allocationId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/release',
      body: {
        'expectedVersion': expectedVersion,
        'reason': reason.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryAllocationRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryAllocationRecord> markNoShow(
    String allocationId, {
    required int expectedVersion,
    required String reason,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/no-show',
      body: {
        'expectedVersion': expectedVersion,
        'reason': reason.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryAllocationRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<MachineOptionItem>> listEmployees({String? siteId}) async {
    final res = await _apiClient.get(
      AppUrls.employees,
      queryParameters: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        'status': 'ACTIVE',
      },
    );
    final decoded = jsonDecode(res.body);
    final rawList = _extractList(decoded, const ['items', 'employees', 'data']);
    return rawList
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
}
