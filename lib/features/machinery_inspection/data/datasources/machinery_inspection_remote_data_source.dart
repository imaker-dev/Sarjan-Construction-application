import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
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

  Future<List<MachineSafetyHoldItem>> listMachineHolds(String machineId);

  Future<UploadedMediaFile> uploadPhoto({
    required String filePath,
    String? siteId,
  });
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
    final taskMap = decoded['task'] is Map<String, dynamic>
        ? decoded['task'] as Map<String, dynamic>
        : decoded;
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
  Future<List<MachineSafetyHoldItem>> listMachineHolds(String machineId) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryInspection}/machines/$machineId/holds',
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
}
