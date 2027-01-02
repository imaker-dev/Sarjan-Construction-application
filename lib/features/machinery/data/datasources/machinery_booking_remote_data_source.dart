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

  Future<MachineryAllocationRecord> assignAllocationOperator(
    String allocationId, {
    required int expectedVersion,
    required String action,
    required String operatorEmployeeId,
    required String idempotencyKey,
    String? reason,
  });

  Future<MachineryAllocationRecord> startAllocationWork(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? remarks,
  });

  Future<MachineryBookingRequestItem> decideAlternative(
    String requestId, {
    required int expectedVersion,
    required String alternativeId,
    required String decision,
    required String idempotencyKey,
    String? note,
  });

  Future<MachineryAllocationRecord> getAllocationDetail(String allocationId);

  Future<List<MachineryAllocationRecord>> listAllocations({
    String? machineId,
    String? siteId,
    String? status,
    int limit = 50,
  });

  Future<List<MachineryBookingHistoryEvent>> getAllocationHistory(
    String allocationId,
  );

  Future<MachineryAllocationRecord> rescheduleAllocation(
    String allocationId, {
    required int expectedVersion,
    required String newStartAt,
    required String newEndAt,
    required String reason,
    required String idempotencyKey,
  });

  Future<MachineryAllocationRecord> requestAllocationExtension(
    String allocationId, {
    required int expectedVersion,
    required String requestedEndAt,
    required String reason,
    required String idempotencyKey,
  });

  Future<MachineryAllocationRecord> decideExtension(
    String allocationId, {
    required int expectedVersion,
    required String decision,
    required String idempotencyKey,
    String? approvedEndAt,
    String? reason,
  });

  Future<MachineryAllocationRecord> finishAllocationWork(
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

  Future<MachineryAllocationRecord> submitAllocationReturn(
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

  Future<MachineryAllocationRecord> confirmReturn(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? conditionObservations,
    Map<String, dynamic>? damage,
    List<String>? photoDocumentIds,
    String? remarks,
  });

  Future<List<CompletionReviewInboxItem>> listCompletionReviews({
    String? cursor,
    int limit = 25,
  });

  Future<CompletionReviewSummary> getCompletionReview(String allocationId);

  Future<Map<String, dynamic>> submitCompletionReview(
    String allocationId, {
    required String reportId,
    required int revision,
    required String contentHash,
    required String decision,
    required String idempotencyKey,
    String? remarks,
  });

  Future<Map<String, dynamic>> resolveCompletionDispute(
    String allocationId, {
    required String decision,
    required String remarks,
    required String idempotencyKey,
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

  Future<Map<String, dynamic>> getEvidenceReport(
    String allocationId, {
    required String reportKind,
  });

  Future<Map<String, dynamic>> saveEvidenceReportDraft(
    String allocationId, {
    required String reportKind,
    required Map<String, dynamic> payload,
  });

  Future<Map<String, dynamic>> submitEvidenceReport(
    String allocationId, {
    required String reportKind,
    required Map<String, dynamic> payload,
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
  Future<MachineryAllocationRecord> assignAllocationOperator(
    String allocationId, {
    required int expectedVersion,
    required String action,
    required String operatorEmployeeId,
    required String idempotencyKey,
    String? reason,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/operator',
      body: {
        'expectedVersion': expectedVersion,
        'action': action,
        'operatorEmployeeId': operatorEmployeeId,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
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
  Future<MachineryBookingRequestItem> decideAlternative(
    String requestId, {
    required int expectedVersion,
    required String alternativeId,
    required String decision,
    required String idempotencyKey,
    String? note,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/alternative/decide',
      body: {
        'expectedVersion': expectedVersion,
        'alternativeId': alternativeId,
        'decision': decision,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryBookingRequestItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryAllocationRecord> getAllocationDetail(
    String allocationId,
  ) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryAllocations}/$allocationId',
    );
    return MachineryAllocationRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<MachineryAllocationRecord>> listAllocations({
    String? machineId,
    String? siteId,
    String? status,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryAllocations,
      queryParameters: {
        if (machineId != null && machineId.isNotEmpty) 'machineId': machineId,
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (status != null && status.isNotEmpty) 'status': status,
        'limit': limit.clamp(1, 100).toString(),
      },
    );
    final decoded = jsonDecode(res.body);
    final raw = _extractList(decoded, const ['items', 'allocations', 'data']);
    return raw
        .whereType<Map<String, dynamic>>()
        .map(MachineryAllocationRecord.fromJson)
        .toList();
  }

  @override
  Future<List<MachineryBookingHistoryEvent>> getAllocationHistory(
    String allocationId,
  ) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryAllocations}/$allocationId/history',
    );
    final decoded = jsonDecode(res.body);
    final raw = _extractList(decoded, const ['events', 'items', 'data']);
    return raw
        .whereType<Map<String, dynamic>>()
        .map(MachineryBookingHistoryEvent.fromJson)
        .toList();
  }

  @override
  Future<MachineryAllocationRecord> rescheduleAllocation(
    String allocationId, {
    required int expectedVersion,
    required String newStartAt,
    required String newEndAt,
    required String reason,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/reschedule',
      body: {
        'expectedVersion': expectedVersion,
        'newStartAt': newStartAt,
        'newEndAt': newEndAt,
        'reason': reason.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return MachineryAllocationRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryAllocationRecord> requestAllocationExtension(
    String allocationId, {
    required int expectedVersion,
    required String requestedEndAt,
    required String reason,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/extension-request',
      body: {
        'expectedVersion': expectedVersion,
        'requestedEndAt': requestedEndAt,
        'reason': reason.trim(),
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
    String? approvedEndAt,
    String? reason,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/extension-decide',
      body: {
        'expectedVersion': expectedVersion,
        'decision': decision,
        if (approvedEndAt != null && approvedEndAt.trim().isNotEmpty)
          'approvedEndAt': approvedEndAt.trim(),
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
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
    String? workFinishedAt,
    String? description,
    num? workQuantity,
    String? workQuantityUnit,
    List<String>? photoDocumentIds,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/work-finish',
      body: {
        'expectedVersion': expectedVersion,
        if (workFinishedAt != null && workFinishedAt.trim().isNotEmpty)
          'workFinishedAt': workFinishedAt.trim(),
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        if (workQuantity != null) 'workQuantity': workQuantity,
        if (workQuantityUnit != null && workQuantityUnit.trim().isNotEmpty)
          'workQuantityUnit': workQuantityUnit.trim(),
        if (photoDocumentIds != null && photoDocumentIds.isNotEmpty)
          'photoDocumentIds': photoDocumentIds,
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
  Future<MachineryAllocationRecord> submitAllocationReturn(
    String allocationId, {
    required int expectedVersion,
    required String idempotencyKey,
    String? returnedAt,
    Map<String, dynamic>? returnLocation,
    String? conditionObservations,
    Map<String, dynamic>? damage,
    List<String>? photoDocumentIds,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/return',
      body: {
        'expectedVersion': expectedVersion,
        if (returnedAt != null && returnedAt.trim().isNotEmpty)
          'returnedAt': returnedAt.trim(),
        if (returnLocation != null && returnLocation.isNotEmpty)
          'returnLocation': returnLocation,
        if (conditionObservations != null &&
            conditionObservations.trim().isNotEmpty)
          'conditionObservations': conditionObservations.trim(),
        if (damage != null && damage.isNotEmpty) 'damage': damage,
        if (photoDocumentIds != null && photoDocumentIds.isNotEmpty)
          'photoDocumentIds': photoDocumentIds,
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
    Map<String, dynamic>? damage,
    List<String>? photoDocumentIds,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/return-confirm',
      body: {
        'expectedVersion': expectedVersion,
        if (conditionObservations != null &&
            conditionObservations.trim().isNotEmpty)
          'conditionObservations': conditionObservations.trim(),
        if (damage != null && damage.isNotEmpty) 'damage': damage,
        if (photoDocumentIds != null && photoDocumentIds.isNotEmpty)
          'photoDocumentIds': photoDocumentIds,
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
  Future<List<CompletionReviewInboxItem>> listCompletionReviews({
    String? cursor,
    int limit = 25,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryCompletionReviews,
      queryParameters: {
        'limit': '$limit',
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body);
    final raw = _extractList(decoded, const ['items', 'data']);
    return raw
        .whereType<Map<String, dynamic>>()
        .map(CompletionReviewInboxItem.fromJson)
        .toList();
  }

  @override
  Future<CompletionReviewSummary> getCompletionReview(
    String allocationId,
  ) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryAllocations}/$allocationId/completion-review',
    );
    return CompletionReviewSummary.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<Map<String, dynamic>> submitCompletionReview(
    String allocationId, {
    required String reportId,
    required int revision,
    required String contentHash,
    required String decision,
    required String idempotencyKey,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/completion-review',
      body: {
        'reportId': reportId,
        'revision': revision,
        'contentHash': contentHash,
        'decision': decision,
        if (remarks != null && remarks.trim().isNotEmpty)
          'remarks': remarks.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> resolveCompletionDispute(
    String allocationId, {
    required String decision,
    required String remarks,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/completion-review/dispute-resolve',
      body: {
        'decision': decision,
        'remarks': remarks.trim(),
        'idempotencyKey': idempotencyKey,
      },
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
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
  Future<Map<String, dynamic>> getEvidenceReport(
    String allocationId, {
    required String reportKind,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryAllocations}/$allocationId/$reportKind',
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> saveEvidenceReportDraft(
    String allocationId, {
    required String reportKind,
    required Map<String, dynamic> payload,
  }) async {
    final res = await _apiClient.put(
      '${AppUrls.machineryAllocations}/$allocationId/$reportKind',
      body: payload,
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> submitEvidenceReport(
    String allocationId, {
    required String reportKind,
    required Map<String, dynamic> payload,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryAllocations}/$allocationId/$reportKind/submit',
      body: payload,
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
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
