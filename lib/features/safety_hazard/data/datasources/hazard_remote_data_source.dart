import 'dart:convert';
import 'dart:typed_data';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';

abstract class HazardRemoteDataSource {
  Future<({List<Hazard> items, String? nextCursor})> listHazards({
    String? siteId,
    String? projectId,
    String? status,
    String? severity,
    String? cursor,
    int limit = 50,
  });

  Future<Hazard> getHazardDetail(String id);

  Future<List<HazardTimelineEvent>> getHazardEvents(String id);

  Future<({List<HazardTimelineEvent> items, String? nextCursor})>
  getHazardsLifecycle({
    String? siteId,
    String? projectId,
    String? hazardId,
    String? eventType,
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  });

  Future<({List<HazardTimelineEvent> items, String? nextCursor})>
  getHazardLifecycle(
    String id, {
    String? siteId,
    String? projectId,
    String? hazardId,
    String? eventType,
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  });

  Future<Hazard> reportHazard({
    required String siteId,
    required String title,
    required String description,
    required String location,
    required String category,
    required String severity,
    String? floor,
    String? zone,
    double? gpsLat,
    double? gpsLng,
    String? observedAt,
    String? observedTimezone,
    String? immediateAction,
    String? reportingDepartmentId,
    String? linkedEquipment,
    String? workActivity,
    Map<String, dynamic>? audience,
    List<String> documentIds = const [],
    String? linkedEmployeeId,
    String? linkedLabourId,
    String? linkedContractorId,
    String? incidentId,
    required String idempotencyKey,
  });

  Future<Hazard> updateHazard(String id, Map<String, dynamic> payload);

  Future<Uint8List> getHazardDocumentBytes(String id, String documentId);

  Future<Hazard> acceptHazard({
    required String id,
    required int expectedVersion,
  });

  Future<Hazard> startProgress({
    required String id,
    required String note,
    required int expectedVersion,
  });

  Future<Hazard> submitResolution({
    required String id,
    required String notes,
    required List<String> documentIds,
    required int expectedVersion,
  });

  Future<Hazard> verifyHazard({
    required String id,
    required String decision,
    String? reason,
    String? notes,
    required int expectedVersion,
  });

  Future<Hazard> reopenHazard({
    required String id,
    required String reason,
    required int expectedVersion,
  });

  Future<List<Map<String, String>>> listSiteDepartments(String siteId);

  Future<List<Map<String, String>>> listSiteTeam(String siteId);

  Future<List<Map<String, String>>> listDepartmentMembers(String departmentId);

  Future<Hazard> reviewHazard({
    required String id,
    required String status,
    required String notes,
    required int expectedVersion,
  });

  Future<Hazard> closeHazard({
    required String id,
    required String closureNotes,
    required int expectedVersion,
  });
}

class HazardRemoteDataSourceImpl implements HazardRemoteDataSource {
  final ApiClient _apiClient;

  HazardRemoteDataSourceImpl({required ApiClient apiClient})
    : _apiClient = apiClient;

  @override
  Future<({List<Hazard> items, String? nextCursor})> listHazards({
    String? siteId,
    String? projectId,
    String? status,
    String? severity,
    String? cursor,
    int limit = 50,
  }) async {
    final queryParameters = <String, dynamic>{
      'limit': limit.clamp(1, 100).toString(),
      if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
      if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
      if (status != null && status.isNotEmpty) 'status': status,
      if (severity != null && severity.isNotEmpty) 'severity': severity,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };

    final response = await _apiClient.get(
      AppUrls.safetyHazards,
      queryParameters: queryParameters,
    );

    final decoded = jsonDecode(response.body);
    if (decoded is List<dynamic>) {
      return (
        items: decoded
            .whereType<Map<String, dynamic>>()
            .map(Hazard.fromApiJson)
            .toList(),
        nextCursor: null,
      );
    }

    final map = decoded as Map<String, dynamic>;
    final rawItems =
        map['items'] as List<dynamic>? ??
        map['data'] as List<dynamic>? ??
        const <dynamic>[];
    return (
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(Hazard.fromApiJson)
          .toList(),
      nextCursor: map['nextCursor']?.toString(),
    );
  }

  Hazard _parseHazard(String body) {
    final decoded = jsonDecode(body);
    final map =
        decoded is Map<String, dynamic> &&
            decoded['hazard'] is Map<String, dynamic>
        ? decoded['hazard'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return Hazard.fromApiJson(map);
  }

  @override
  Future<Hazard> getHazardDetail(String id) async {
    final response = await _apiClient.get('${AppUrls.safetyHazards}/$id');
    return _parseHazard(response.body);
  }

  @override
  Future<List<HazardTimelineEvent>> getHazardEvents(String id) async {
    final response = await _apiClient.get(
      '${AppUrls.safetyHazards}/$id/events',
    );
    final decoded = jsonDecode(response.body);
    final raw = decoded is List<dynamic>
        ? decoded
        : (decoded is Map<String, dynamic>
              ? (decoded['items'] ??
                        decoded['events'] ??
                        decoded['data'] ??
                        const <dynamic>[])
                    as List<dynamic>
              : const <dynamic>[]);
    return raw
        .whereType<Map<String, dynamic>>()
        .map(HazardTimelineEvent.fromJson)
        .toList();
  }

  Future<({List<HazardTimelineEvent> items, String? nextCursor})>
  _fetchLifecycle(
    String path, {
    String? siteId,
    String? projectId,
    String? hazardId,
    String? eventType,
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  }) async {
    final queryParameters = <String, dynamic>{
      'limit': limit.clamp(1, 100).toString(),
      if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
      if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
      if (hazardId != null && hazardId.isNotEmpty) 'hazardId': hazardId,
      if (eventType != null && eventType.isNotEmpty) 'eventType': eventType,
      if (from != null && from.isNotEmpty) 'from': from,
      if (to != null && to.isNotEmpty) 'to': to,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };

    final response = await _apiClient.get(
      path,
      queryParameters: queryParameters,
    );
    final decoded = jsonDecode(response.body);
    if (decoded is List<dynamic>) {
      return (
        items: decoded
            .whereType<Map<String, dynamic>>()
            .map(HazardTimelineEvent.fromJson)
            .toList(),
        nextCursor: null,
      );
    }

    final map = decoded as Map<String, dynamic>;
    final raw =
        (map['items'] ??
                map['events'] ??
                map['lifecycle'] ??
                map['data'] ??
                const <dynamic>[])
            as List<dynamic>;
    return (
      items: raw
          .whereType<Map<String, dynamic>>()
          .map(HazardTimelineEvent.fromJson)
          .toList(),
      nextCursor: map['nextCursor']?.toString(),
    );
  }

  @override
  Future<({List<HazardTimelineEvent> items, String? nextCursor})>
  getHazardsLifecycle({
    String? siteId,
    String? projectId,
    String? hazardId,
    String? eventType,
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  }) => _fetchLifecycle(
    '${AppUrls.safetyHazards}/lifecycle',
    siteId: siteId,
    projectId: projectId,
    hazardId: hazardId,
    eventType: eventType,
    from: from,
    to: to,
    cursor: cursor,
    limit: limit,
  );

  @override
  Future<({List<HazardTimelineEvent> items, String? nextCursor})>
  getHazardLifecycle(
    String id, {
    String? siteId,
    String? projectId,
    String? hazardId,
    String? eventType,
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  }) => _fetchLifecycle(
    '${AppUrls.safetyHazards}/$id/lifecycle',
    siteId: siteId,
    projectId: projectId,
    hazardId: hazardId,
    eventType: eventType,
    from: from,
    to: to,
    cursor: cursor,
    limit: limit,
  );

  @override
  Future<Hazard> reportHazard({
    required String siteId,
    required String title,
    required String description,
    required String location,
    required String category,
    required String severity,
    String? floor,
    String? zone,
    double? gpsLat,
    double? gpsLng,
    String? observedAt,
    String? observedTimezone,
    String? immediateAction,
    String? reportingDepartmentId,
    String? linkedEquipment,
    String? workActivity,
    Map<String, dynamic>? audience,
    List<String> documentIds = const [],
    String? linkedEmployeeId,
    String? linkedLabourId,
    String? linkedContractorId,
    String? incidentId,
    required String idempotencyKey,
  }) async {
    final hasGps = gpsLat != null && gpsLng != null;
    final body = <String, dynamic>{
      'siteId': siteId,
      'title': title,
      'description': description,
      'location': location,
      'category': category,
      'severity': severity,
      if (floor != null && floor.trim().isNotEmpty) 'floor': floor.trim(),
      if (zone != null && zone.trim().isNotEmpty) 'zone': zone.trim(),
      if (hasGps) 'gpsLat': gpsLat,
      if (hasGps) 'gpsLng': gpsLng,
      if (observedAt != null && observedAt.trim().isNotEmpty)
        'observedAt': observedAt.trim(),
      if (observedTimezone != null && observedTimezone.trim().isNotEmpty)
        'observedTimezone': observedTimezone.trim(),
      if (immediateAction != null && immediateAction.trim().isNotEmpty)
        'immediateAction': immediateAction.trim(),
      if (reportingDepartmentId != null &&
          reportingDepartmentId.trim().isNotEmpty)
        'reportingDepartmentId': reportingDepartmentId.trim(),
      'audience': audience ?? const {'mode': 'SITE'},
      if (linkedEquipment != null && linkedEquipment.trim().isNotEmpty)
        'linkedEquipment': linkedEquipment.trim(),
      if (workActivity != null && workActivity.trim().isNotEmpty)
        'workActivity': workActivity.trim(),
      'documentIds': documentIds,
      if (linkedEmployeeId != null && linkedEmployeeId.trim().isNotEmpty)
        'linkedEmployeeId': linkedEmployeeId.trim(),
      if (linkedLabourId != null && linkedLabourId.trim().isNotEmpty)
        'linkedLabourId': linkedLabourId.trim(),
      if (linkedContractorId != null && linkedContractorId.trim().isNotEmpty)
        'linkedContractorId': linkedContractorId.trim(),
      if (incidentId != null && incidentId.trim().isNotEmpty)
        'incidentId': incidentId.trim(),
      'idempotencyKey': idempotencyKey,
    };

    final response = await _apiClient.post(AppUrls.safetyHazards, body: body);
    return _parseHazard(response.body);
  }

  @override
  Future<Hazard> updateHazard(String id, Map<String, dynamic> payload) async {
    final response = await _apiClient.patch(
      '${AppUrls.safetyHazards}/$id',
      body: payload,
    );
    return _parseHazard(response.body);
  }

  @override
  Future<Uint8List> getHazardDocumentBytes(String id, String documentId) async {
    final response = await _apiClient.get(
      '${AppUrls.safetyHazards}/$id/documents/$documentId',
    );
    return response.bodyBytes;
  }

  @override
  Future<Hazard> acceptHazard({
    required String id,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyHazards}/$id/accept',
      body: {'expectedVersion': expectedVersion},
    );
    return _parseHazard(response.body);
  }

  @override
  Future<Hazard> startProgress({
    required String id,
    required String note,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyHazards}/$id/progress',
      body: {'note': note, 'expectedVersion': expectedVersion},
    );
    return _parseHazard(response.body);
  }

  @override
  Future<Hazard> submitResolution({
    required String id,
    required String notes,
    required List<String> documentIds,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyHazards}/$id/resolution',
      body: {
        'notes': notes,
        'documentIds': documentIds,
        'expectedVersion': expectedVersion,
      },
    );
    return _parseHazard(response.body);
  }

  @override
  Future<Hazard> verifyHazard({
    required String id,
    required String decision,
    String? reason,
    String? notes,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyHazards}/$id/verify',
      body: {
        'decision': decision,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        'expectedVersion': expectedVersion,
      },
    );
    return _parseHazard(response.body);
  }

  @override
  Future<Hazard> reopenHazard({
    required String id,
    required String reason,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyHazards}/$id/reopen',
      body: {'reason': reason, 'expectedVersion': expectedVersion},
    );
    return _parseHazard(response.body);
  }

  @override
  Future<Hazard> reviewHazard({
    required String id,
    required String status,
    required String notes,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyHazards}/$id/review',
      body: {
        'status': status,
        'notes': notes,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(response.body);
    final map =
        decoded is Map<String, dynamic> &&
            decoded['hazard'] is Map<String, dynamic>
        ? decoded['hazard'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return Hazard.fromApiJson(map);
  }

  @override
  Future<Hazard> closeHazard({
    required String id,
    required String closureNotes,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyHazards}/$id/close',
      body: {'closureNotes': closureNotes, 'expectedVersion': expectedVersion},
    );
    final decoded = jsonDecode(response.body);
    final map =
        decoded is Map<String, dynamic> &&
            decoded['hazard'] is Map<String, dynamic>
        ? decoded['hazard'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return Hazard.fromApiJson(map);
  }

  List<Map<String, String>> _extractDirectoryList(
    String body,
    List<String> keys,
  ) {
    final decoded = jsonDecode(body);
    List<dynamic> raw = const [];
    if (decoded is List) {
      raw = decoded;
    } else if (decoded is Map<String, dynamic>) {
      for (final k in keys) {
        if (decoded[k] is List) {
          raw = decoded[k] as List<dynamic>;
          break;
        }
      }
      if (raw.isEmpty && decoded['data'] is Map<String, dynamic>) {
        final dataMap = decoded['data'] as Map<String, dynamic>;
        for (final k in keys) {
          if (dataMap[k] is List) {
            raw = dataMap[k] as List<dynamic>;
            break;
          }
        }
      }
      if (raw.isEmpty) {
        for (final v in decoded.values) {
          if (v is List) {
            raw = v;
            break;
          }
        }
      }
    }
    return raw
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final nested = item['employee'] is Map<String, dynamic>
              ? item['employee'] as Map<String, dynamic>
              : (item['user'] is Map<String, dynamic>
                    ? item['user'] as Map<String, dynamic>
                    : (item['member'] is Map<String, dynamic>
                          ? item['member'] as Map<String, dynamic>
                          : (item['department'] is Map<String, dynamic>
                                ? item['department'] as Map<String, dynamic>
                                : null)));
          final src = nested ?? item;
          final id =
              (item['employeeId'] ??
                      src['employeeId'] ??
                      src['id'] ??
                      item['id'] ??
                      '')
                  .toString();
          final name =
              (src['displayName'] ??
                      src['name'] ??
                      src['departmentName'] ??
                      item['displayName'] ??
                      item['name'] ??
                      src['employeeCode'] ??
                      src['code'] ??
                      id)
                  .toString();
          final subtitle =
              (src['designation'] ??
                      src['roleName'] ??
                      src['role'] ??
                      item['roleName'] ??
                      item['role'] ??
                      src['code'] ??
                      src['departmentCode'] ??
                      '')
                  .toString();
          return <String, String>{'id': id, 'name': name, 'subtitle': subtitle};
        })
        .where((e) => e['id']!.isNotEmpty)
        .toList();
  }

  @override
  Future<List<Map<String, String>>> listSiteDepartments(String siteId) async {
    final response = await _apiClient.get(
      AppUrls.departments,
      queryParameters: {
        if (siteId.isNotEmpty) 'siteId': siteId,
        'status': 'ACTIVE',
      },
    );
    return _extractDirectoryList(response.body, const [
      'departments',
      'items',
      'data',
    ]);
  }

  @override
  Future<List<Map<String, String>>> listSiteTeam(String siteId) async {
    try {
      final response = await _apiClient.get(
        '${AppUrls.sites}/$siteId/team',
        queryParameters: const {'status': 'ACTIVE'},
      );
      final team = _extractDirectoryList(response.body, const [
        'team',
        'members',
        'employees',
        'items',
        'data',
      ]);
      if (team.isNotEmpty) return team;
    } catch (_) {
      // Fall back to department members if /org/sites/:id/team is unavailable.
    }

    try {
      final depts = await listSiteDepartments(siteId);
      final byId = <String, Map<String, String>>{};
      for (final dept in depts) {
        final deptId = dept['id'] ?? '';
        if (deptId.isEmpty) continue;
        try {
          final members = await listDepartmentMembers(deptId);
          for (final m in members) {
            final id = m['id'] ?? '';
            if (id.isNotEmpty) byId.putIfAbsent(id, () => m);
          }
        } catch (_) {}
      }
      if (byId.isNotEmpty) return byId.values.toList();
    } catch (_) {}

    return const [];
  }

  @override
  Future<List<Map<String, String>>> listDepartmentMembers(
    String departmentId,
  ) async {
    final response = await _apiClient.get(
      '${AppUrls.departments}/$departmentId/members',
      queryParameters: const {'status': 'ACTIVE'},
    );
    return _extractDirectoryList(response.body, const [
      'members',
      'employees',
      'items',
      'data',
    ]);
  }
}
