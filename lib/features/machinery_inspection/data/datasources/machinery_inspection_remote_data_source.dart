import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';

abstract class MachineryInspectionRemoteDataSource {
  Future<({List<InspectionTaskItem> items, String? nextCursor})>
  getDepartmentInbox({String? cursor, int limit = 50});

  Future<({List<InspectionTaskItem> items, String? nextCursor})> getMyTasks({
    String view = 'active',
    String? status,
    String? cursor,
    int limit = 50,
  });

  Future<InspectionTaskItem> getTaskDetail(String taskId);
  Future<List<Map<String, dynamic>>> getTaskHistory(String taskId);
  Future<List<Map<String, dynamic>>> getTaskReminders(String taskId);

  Future<InspectionTaskItem> claimTask(
    String taskId, {
    required int expectedVersion,
  });

  Future<
    ({
      InspectionTaskItem task,
      InspectionReportDetail report,
      bool alreadyStarted,
    })
  >
  startTask(String taskId, {required int expectedVersion});

  Future<InspectionReportDetail> saveReportDraft(
    String reportId,
    Map<String, dynamic> payload,
  );

  Future<Map<String, dynamic>> submitReport(
    String reportId, {
    required int expectedVersion,
    required String declarationText,
    String? observedAt,
  });

  Future<InspectionReportDetail> getReportDetail(String reportId);

  Future<({List<InspectionMachineSummary> items, String? nextCursor})>
  listMachines({
    String? siteId,
    String? status,
    String? q,
    String? cursor,
    int limit = 50,
  });

  Future<List<InspectionMachineSummary>> lookupMachines({
    String? serial,
    String? manufacturer,
    String? model,
    String? q,
    int limit = 50,
  });

  Future<Map<String, dynamic>> scanMachineQr(String qrValue);

  Future<Map<String, dynamic>> getMachineDetail(String machineId);

  Future<({List<Map<String, dynamic>> reports, String? nextCursor})>
  getMachineHealthReports(
    String machineId, {
    String? purpose,
    String? status,
    String? cursor,
    int limit = 50,
  });

  Future<List<Map<String, dynamic>>> getMachineInspectionHistory(
    String machineId,
  );

  Future<List<Map<String, dynamic>>> getMachineHealthHistory(
    String machineId, {
    List<String> kinds = const ['INSPECTION', 'HOLD'],
  });

  Future<Map<String, dynamic>> getMachineReadiness(String machineId);

  Future<Map<String, dynamic>> getMachineReadinessPreview(String machineId);

  Future<Map<String, dynamic>> createExternalExamination(
    String machineId,
    Map<String, dynamic> payload,
  );

  Future<List<Map<String, dynamic>>> listExternalExaminations(
    String machineId,
  );

  Future<MachineDamageReportItem> reportMachineDamage(
    String machineId,
    Map<String, dynamic> payload,
  );

  Future<({List<MachineDamageReportItem> items, String? nextCursor})>
  listMachineDamageReports(
    String machineId, {
    String? status,
    String? cursor,
    int limit = 50,
  });

  Future<MachineSafetyHoldItem> applyMachineHold(
    String machineId, {
    required String reason,
    required String idempotencyKey,
  });

  Future<List<MachineSafetyHoldItem>> listMachineHolds(
    String machineId, {
    int? limit,
  });

  Future<UploadedMediaFile> uploadPhoto({
    required String filePath,
    String? siteId,
  });

  // ── Machine Availability & Booking (Stage 0 + Stage 1 Steps 1–3) ──
  Future<({List<MachineAvailabilityItem> items, String? nextCursor})>
  listMachinesAvailability({
    String? siteId,
    String? projectId,
    String? categoryId,
    String? ownership,
    String? condition,
    bool? availableOnly,
    DateTime? from,
    DateTime? to,
    String? q,
    String? cursor,
    int limit = 50,
  });

  Future<MachineAvailabilityDetail> getMachineAvailability(
    String machineId, {
    DateTime? from,
    DateTime? to,
  });

  Future<MachineScheduleResponse> getMachineSchedule(
    String machineId, {
    DateTime? from,
    DateTime? to,
    String? cursor,
    int limit = 50,
  });

  Future<ScheduleSearchResponse> searchMachinerySchedule({
    required String siteId,
    String? categoryId,
    String? q,
    required DateTime from,
    required DateTime to,
    int limit = 50,
  });

  Future<MachineryScheduleWeekResponse> getMachineryScheduleWeek({
    String? machineId,
    String? categoryId,
    String? siteId,
    required DateTime from,
  });

  Future<({List<MachineryRequestItem> items, String? nextCursor})>
  listMachineryRequests({
    String? status,
    String? siteId,
    String? departmentId,
    String? cursor,
    int limit = 50,
  });

  Future<MachineryRequestItem> getMachineryRequestDetail(String requestId);

  Future<List<MachineryRequestHistoryEvent>> getMachineryRequestHistory(
    String requestId,
  );

  Future<MachineryRequestItem> createMachineryRequest(
    Map<String, dynamic> payload,
  );

  Future<MachineryRequestItem> updateMachineryRequest(
    String requestId,
    Map<String, dynamic> payload,
  );

  Future<MachineryRequestItem> submitMachineryRequest(
    String requestId, {
    required int expectedVersion,
  });

  Future<MachineryRequestItem> respondClarification(
    String requestId, {
    required int expectedVersion,
    required String answer,
    required String idempotencyKey,
    List<String>? attachmentDocumentIds,
  });

  Future<List<NamedEntityRef>> listMachineCategories();
  Future<List<NamedEntityRef>> listSiteDepartments(String siteId);
  Future<List<NamedEntityRef>> listSiteTeam(String siteId);
}

class MachineryInspectionRemoteDataSourceImpl
    implements MachineryInspectionRemoteDataSource {
  final ApiClient _apiClient;
  late final MediaUploadService _mediaUploadService = MediaUploadService(
    apiClient: _apiClient,
  );

  MachineryInspectionRemoteDataSourceImpl({required ApiClient apiClient})
    : _apiClient = apiClient;

  List<Map<String, dynamic>> _extractList(dynamic decoded, [String? key]) {
    if (decoded is List<dynamic>) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    if (decoded is Map<String, dynamic>) {
      final raw =
          (key != null ? decoded[key] : null) ??
          decoded['items'] ??
          decoded['tasks'] ??
          decoded['reports'] ??
          decoded['events'] ??
          decoded['holds'] ??
          decoded['data'];
      if (raw is List<dynamic>) {
        return raw.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const [];
  }

  @override
  Future<({List<InspectionTaskItem> items, String? nextCursor})>
  getDepartmentInbox({String? cursor, int limit = 50}) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/department-inbox',
      queryParameters: {
        'limit': limit.clamp(1, 100).toString(),
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final items = _extractList(
      decoded,
      'items',
    ).map(InspectionTaskItem.fromJson).toList();
    return (items: items, nextCursor: decoded['nextCursor']?.toString());
  }

  @override
  Future<({List<InspectionTaskItem> items, String? nextCursor})> getMyTasks({
    String view = 'active',
    String? status,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/my-tasks',
      queryParameters: {
        'view': view,
        'limit': limit.clamp(1, 100).toString(),
        if (status != null && status.isNotEmpty) 'status': status,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final items = _extractList(
      decoded,
      'items',
    ).map(InspectionTaskItem.fromJson).toList();
    return (items: items, nextCursor: decoded['nextCursor']?.toString());
  }

  @override
  Future<InspectionTaskItem> getTaskDetail(String taskId) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/tasks/$taskId',
    );
    debugPrint(
      '[Inspection][TaskDetail] Response (${res.statusCode}): ${res.body}',
    );
    return InspectionTaskItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getTaskHistory(String taskId) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/tasks/$taskId/history',
    );
    return _extractList(jsonDecode(res.body));
  }

  @override
  Future<List<Map<String, dynamic>>> getTaskReminders(String taskId) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/tasks/$taskId/reminders',
    );
    return _extractList(jsonDecode(res.body), 'reminders');
  }

  @override
  Future<InspectionTaskItem> claimTask(
    String taskId, {
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryInspection}/tasks/$taskId/claim',
      body: {'expectedVersion': expectedVersion},
    );
    return InspectionTaskItem.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<
    ({
      InspectionTaskItem task,
      InspectionReportDetail report,
      bool alreadyStarted,
    })
  >
  startTask(String taskId, {required int expectedVersion}) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryInspection}/tasks/$taskId/start',
      body: {'expectedVersion': expectedVersion},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final pretty = const JsonEncoder.withIndent('  ').convert(decoded);
    debugPrint('========== [Inspection][StartTask] START ($taskId) ==========');
    final lines = pretty.split('\n');
    final buffer = StringBuffer();
    for (final line in lines) {
      if (buffer.length + line.length + 1 > 700 && buffer.isNotEmpty) {
        debugPrint(buffer.toString());
        buffer.clear();
      }
      if (buffer.isNotEmpty) buffer.write('\n');
      buffer.write(line);
    }
    if (buffer.isNotEmpty) {
      debugPrint(buffer.toString());
    }
    debugPrint('========== [Inspection][StartTask] END ($taskId) ==========');
    final rawTaskMap = decoded['task'] is Map<String, dynamic>
        ? decoded['task'] as Map<String, dynamic>
        : decoded;
    final taskMap =
        (rawTaskMap['machine'] == null &&
            decoded['machine'] is Map<String, dynamic>)
        ? <String, dynamic>{...rawTaskMap, 'machine': decoded['machine']}
        : rawTaskMap;
    return (
      task: InspectionTaskItem.fromJson(taskMap),
      report: InspectionReportDetail.fromJson(decoded),
      alreadyStarted: decoded['alreadyStarted'] == true,
    );
  }

  @override
  Future<InspectionReportDetail> saveReportDraft(
    String reportId,
    Map<String, dynamic> payload,
  ) async {
    debugPrint(
      '[Inspection][SaveDraft] Request ($reportId): ${jsonEncode(payload)}',
    );
    final res = await _apiClient.put(
      '${AppUrls.machineryInspection}/reports/$reportId/draft',
      body: payload,
    );
    debugPrint(
      '[Inspection][SaveDraft] Response (${res.statusCode}): ${res.body}',
    );
    return InspectionReportDetail.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<Map<String, dynamic>> submitReport(
    String reportId, {
    required int expectedVersion,
    required String declarationText,
    String? observedAt,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryInspection}/reports/$reportId/submit',
      body: {
        'expectedVersion': expectedVersion,
        'declarationText': declarationText,
        if (observedAt != null && observedAt.isNotEmpty)
          'observedAt': observedAt,
      },
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<InspectionReportDetail> getReportDetail(String reportId) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/reports/$reportId',
    );
    debugPrint(
      '[Inspection][ReportDetail] Response (${res.statusCode}): ${res.body}',
    );
    return InspectionReportDetail.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<({List<InspectionMachineSummary> items, String? nextCursor})>
  listMachines({
    String? siteId,
    String? status,
    String? q,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machines,
      queryParameters: {
        'limit': limit.clamp(1, 200).toString(),
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (q != null && q.isNotEmpty) 'q': q,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final items = _extractList(
      decoded,
      'items',
    ).map(InspectionMachineSummary.fromJson).toList();
    return (items: items, nextCursor: decoded['nextCursor']?.toString());
  }

  @override
  Future<List<InspectionMachineSummary>> lookupMachines({
    String? serial,
    String? manufacturer,
    String? model,
    String? q,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machinesLookup,
      queryParameters: {
        'limit': limit.clamp(1, 100).toString(),
        if (serial != null && serial.isNotEmpty) 'serial': serial,
        if (manufacturer != null && manufacturer.isNotEmpty)
          'manufacturer': manufacturer,
        if (model != null && model.isNotEmpty) 'model': model,
        if (q != null && q.isNotEmpty) 'q': q,
      },
    );
    return _extractList(
      jsonDecode(res.body),
      'items',
    ).map(InspectionMachineSummary.fromJson).toList();
  }

  @override
  Future<Map<String, dynamic>> scanMachineQr(String qrValue) async {
    final res = await _apiClient.post(
      AppUrls.machinesScan,
      body: {'qrValue': qrValue},
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> getMachineDetail(String machineId) async {
    final res = await _apiClient.get('${AppUrls.machines}/$machineId');
    debugPrint(
      '[Inspection][MachineDetail] Response (${res.statusCode}): ${res.body}',
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<({List<Map<String, dynamic>> reports, String? nextCursor})>
  getMachineHealthReports(
    String machineId, {
    String? purpose,
    String? status,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/machines/$machineId/health-reports',
      queryParameters: {
        'limit': limit.clamp(1, 100).toString(),
        if (purpose != null && purpose.isNotEmpty) 'purpose': purpose,
        if (status != null && status.isNotEmpty) 'status': status,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return (
      reports: _extractList(decoded, 'reports'),
      nextCursor: decoded['nextCursor']?.toString(),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getMachineInspectionHistory(
    String machineId,
  ) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/machines/$machineId/health-history',
    );
    return _extractList(jsonDecode(res.body));
  }

  @override
  Future<List<Map<String, dynamic>>> getMachineHealthHistory(
    String machineId, {
    List<String> kinds = const ['INSPECTION', 'HOLD'],
  }) async {
    final query = kinds.map((k) => 'kinds=$k').join('&');
    final path = query.isNotEmpty
        ? '${AppUrls.machines}/$machineId/health-history?$query'
        : '${AppUrls.machines}/$machineId/health-history';
    final res = await _apiClient.get(path);
    return _extractList(jsonDecode(res.body));
  }

  @override
  Future<Map<String, dynamic>> getMachineReadiness(String machineId) async {
    final res = await _apiClient.get(
      '${AppUrls.machines}/$machineId/readiness',
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> getMachineReadinessPreview(
    String machineId,
  ) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/machines/$machineId/readiness-preview',
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>> createExternalExamination(
    String machineId,
    Map<String, dynamic> payload,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machines}/$machineId/external-examinations',
      body: payload,
    );
    final decoded = jsonDecode(res.body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  @override
  Future<List<Map<String, dynamic>>> listExternalExaminations(
    String machineId,
  ) async {
    final res = await _apiClient.get(
      '${AppUrls.machines}/$machineId/external-examinations',
    );
    final decoded = jsonDecode(res.body);
    final primary = _extractList(decoded, 'externalExaminations');
    if (primary.isNotEmpty) return primary;
    return _extractList(decoded, 'examinations');
  }

  @override
  Future<MachineDamageReportItem> reportMachineDamage(
    String machineId,
    Map<String, dynamic> payload,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryInspection}/machines/$machineId/damage-reports',
      body: payload,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['damageReport'] is Map<String, dynamic>
        ? decoded['damageReport'] as Map<String, dynamic>
        : decoded;
    return MachineDamageReportItem.fromJson(data);
  }

  @override
  Future<({List<MachineDamageReportItem> items, String? nextCursor})>
  listMachineDamageReports(
    String machineId, {
    String? status,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/machines/$machineId/damage-reports',
      queryParameters: {
        'limit': limit.clamp(1, 100).toString(),
        if (status != null && status.isNotEmpty) 'status': status,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final items = _extractList(
      decoded,
      'items',
    ).map(MachineDamageReportItem.fromJson).toList();
    return (items: items, nextCursor: decoded['nextCursor']?.toString());
  }

  @override
  Future<MachineSafetyHoldItem> applyMachineHold(
    String machineId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryInspection}/machines/$machineId/holds',
      body: {'reason': reason, 'idempotencyKey': idempotencyKey},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['hold'] is Map<String, dynamic>
        ? decoded['hold'] as Map<String, dynamic>
        : decoded;
    return MachineSafetyHoldItem.fromJson(data);
  }

  @override
  Future<List<MachineSafetyHoldItem>> listMachineHolds(
    String machineId, {
    int? limit,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/machines/$machineId/holds',
      queryParameters: {
        if (limit != null) 'limit': limit.clamp(1, 100).toString(),
      },
    );
    return _extractList(
      jsonDecode(res.body),
      'holds',
    ).map(MachineSafetyHoldItem.fromJson).toList();
  }

  @override
  Future<UploadedMediaFile> uploadPhoto({
    required String filePath,
    String? siteId,
  }) {
    return _mediaUploadService.uploadImage(filePath: filePath, siteId: siteId);
  }

  @override
  Future<({List<MachineAvailabilityItem> items, String? nextCursor})>
  listMachinesAvailability({
    String? siteId,
    String? projectId,
    String? categoryId,
    String? ownership,
    String? condition,
    bool? availableOnly,
    DateTime? from,
    DateTime? to,
    String? q,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machinesAvailability,
      queryParameters: {
        'limit': limit.clamp(1, 200).toString(),
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
        if (ownership != null && ownership.isNotEmpty) 'ownership': ownership,
        if (condition != null && condition.isNotEmpty) 'condition': condition,
        if (availableOnly != null) 'availableOnly': availableOnly.toString(),
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
        if (q != null && q.isNotEmpty) 'q': q,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final items = _extractList(
      decoded,
      'items',
    ).map(MachineAvailabilityItem.fromJson).toList();
    return (items: items, nextCursor: decoded['nextCursor']?.toString());
  }

  @override
  Future<MachineAvailabilityDetail> getMachineAvailability(
    String machineId, {
    DateTime? from,
    DateTime? to,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machines}/$machineId/availability',
      queryParameters: {
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineAvailabilityDetail.fromJson(decoded);
  }

  @override
  Future<MachineScheduleResponse> getMachineSchedule(
    String machineId, {
    DateTime? from,
    DateTime? to,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machines}/$machineId/schedule',
      queryParameters: {
        'limit': limit.clamp(1, 200).toString(),
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final timeline = _extractList(
      decoded,
      'timeline',
    ).map(MachineScheduleEntry.fromJson).toList();
    return MachineScheduleResponse(
      timeline: timeline,
      openPlacements: _extractList(decoded, 'openPlacements'),
      openMaintenanceEpisodes: _extractList(decoded, 'openMaintenanceEpisodes'),
      activeHolds: _extractList(decoded, 'activeHolds'),
      nextCursor: decoded['nextCursor']?.toString(),
      evaluatedAt: decoded['evaluatedAt'] != null
          ? DateTime.tryParse(decoded['evaluatedAt'].toString())
          : null,
    );
  }

  @override
  Future<ScheduleSearchResponse> searchMachinerySchedule({
    required String siteId,
    String? categoryId,
    String? q,
    required DateTime from,
    required DateTime to,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryScheduleSearch,
      queryParameters: {
        'siteId': siteId,
        'from': from.toUtc().toIso8601String(),
        'to': to.toUtc().toIso8601String(),
        'limit': limit.clamp(1, 50).toString(),
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
        if (q != null && q.isNotEmpty) 'q': q,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return ScheduleSearchResponse.fromJson(decoded);
  }

  @override
  Future<MachineryScheduleWeekResponse> getMachineryScheduleWeek({
    String? machineId,
    String? categoryId,
    String? siteId,
    required DateTime from,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryScheduleWeek,
      queryParameters: {
        'from': from.toUtc().toIso8601String(),
        if (machineId != null && machineId.isNotEmpty) 'machineId': machineId,
        if ((machineId == null || machineId.isEmpty) &&
            categoryId != null &&
            categoryId.isNotEmpty)
          'categoryId': categoryId,
        if ((machineId == null || machineId.isEmpty) &&
            siteId != null &&
            siteId.isNotEmpty)
          'siteId': siteId,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineryScheduleWeekResponse.fromJson(decoded);
  }

  @override
  Future<({List<MachineryRequestItem> items, String? nextCursor})>
  listMachineryRequests({
    String? status,
    String? siteId,
    String? departmentId,
    String? cursor,
    int limit = 50,
  }) async {
    final isDept = departmentId != null && departmentId.isNotEmpty;
    final endpoint = isDept
        ? '${AppUrls.machineryRequests}/department'
        : '${AppUrls.machineryRequests}/my';
    final res = await _apiClient.get(
      endpoint,
      queryParameters: {
        'limit': limit.clamp(1, 100).toString(),
        if (isDept) 'departmentId': departmentId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final items = _extractList(
      decoded,
      'items',
    ).map(MachineryRequestItem.fromJson).toList();
    return (items: items, nextCursor: decoded['nextCursor']?.toString());
  }

  @override
  Future<MachineryRequestItem> getMachineryRequestDetail(
    String requestId,
  ) async {
    final res = await _apiClient.get('${AppUrls.machineryRequests}/$requestId');
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return MachineryRequestItem.fromJson(data);
  }

  @override
  Future<List<MachineryRequestHistoryEvent>> getMachineryRequestHistory(
    String requestId,
  ) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryRequests}/$requestId/history',
    );
    return _extractList(
      jsonDecode(res.body),
      'events',
    ).map(MachineryRequestHistoryEvent.fromJson).toList();
  }

  @override
  Future<MachineryRequestItem> createMachineryRequest(
    Map<String, dynamic> payload,
  ) async {
    final res = await _apiClient.post(AppUrls.machineryRequests, body: payload);
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return MachineryRequestItem.fromJson(data);
  }

  @override
  Future<MachineryRequestItem> updateMachineryRequest(
    String requestId,
    Map<String, dynamic> payload,
  ) async {
    final res = await _apiClient.patch(
      '${AppUrls.machineryRequests}/$requestId',
      body: payload,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return MachineryRequestItem.fromJson(data);
  }

  @override
  Future<MachineryRequestItem> submitMachineryRequest(
    String requestId, {
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/submit',
      body: {'expectedVersion': expectedVersion},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return MachineryRequestItem.fromJson(data);
  }

  @override
  Future<MachineryRequestItem> respondClarification(
    String requestId, {
    required int expectedVersion,
    required String answer,
    required String idempotencyKey,
    List<String>? attachmentDocumentIds,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryRequests}/$requestId/clarification/respond',
      body: {
        'expectedVersion': expectedVersion,
        'answer': answer.trim(),
        'idempotencyKey': idempotencyKey,
        if (attachmentDocumentIds != null && attachmentDocumentIds.isNotEmpty)
          'attachmentDocumentIds': attachmentDocumentIds,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return MachineryRequestItem.fromJson(data);
  }

  @override
  Future<List<NamedEntityRef>> listMachineCategories() async {
    final res = await _apiClient.get(
      AppUrls.machineCategories,
      queryParameters: const {'status': 'PUBLISHED'},
    );
    return _extractList(
      jsonDecode(res.body),
      'categories',
    ).map(NamedEntityRef.fromJson).where((e) => e.id.isNotEmpty).toList();
  }

  @override
  Future<List<NamedEntityRef>> listSiteDepartments(String siteId) async {
    final res = await _apiClient.get(
      AppUrls.departments,
      queryParameters: {
        if (siteId.isNotEmpty) 'siteId': siteId,
        'status': 'ACTIVE',
      },
    );
    return _extractList(
      jsonDecode(res.body),
      'departments',
    ).map(NamedEntityRef.fromJson).where((e) => e.id.isNotEmpty).toList();
  }

  @override
  Future<List<NamedEntityRef>> listSiteTeam(String siteId) async {
    if (siteId.isEmpty) return const [];
    final res = await _apiClient.get(
      '${AppUrls.sites}/$siteId/team',
      queryParameters: const {'status': 'ACTIVE'},
    );
    return _extractList(
      jsonDecode(res.body),
      'team',
    ).map(NamedEntityRef.fromJson).where((e) => e.id.isNotEmpty).toList();
  }
}
