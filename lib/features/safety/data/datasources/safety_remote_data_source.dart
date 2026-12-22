import 'dart:convert';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_incident.dart';

abstract class SafetyRemoteDataSource {
  Future<({List<SafetyIncident> items, String? nextCursor})> listIncidents({
    String? siteId,
    String? projectId,
    String? type,
    String? status,
    String? severity,
    String? cursor,
    int limit = 50,
  });

  Future<SafetyIncident> getIncidentDetail(String id);

  Future<SafetyIncident> reportIncident({
    required String siteId,
    required String type,
    required String title,
    required String description,
    required String location,
    required String occurredAt,
    required String severity,
    required int injuredCount,
    String? immediateAction,
    List<String> documentIds = const [],
    required String idempotencyKey,
  });

  Future<SafetyIncident> investigateIncident({
    required String id,
    required String rootCause,
    required String immediateAction,
    required int expectedVersion,
  });

  Future<SafetyIncident> reviewIncident({
    required String id,
    required String reviewNotes,
    required int expectedVersion,
  });

  Future<SafetyIncident> closeIncident({
    required String id,
    required String closureNotes,
    required int expectedVersion,
  });
}

class SafetyRemoteDataSourceImpl implements SafetyRemoteDataSource {
  final ApiClient _apiClient;

  SafetyRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<({List<SafetyIncident> items, String? nextCursor})> listIncidents({
    String? siteId,
    String? projectId,
    String? type,
    String? status,
    String? severity,
    String? cursor,
    int limit = 50,
  }) async {
    final queryParameters = <String, dynamic>{
      'limit': limit.clamp(1, 100).toString(),
      if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
      if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
      if (type != null && type.isNotEmpty) 'type': type,
      if (status != null && status.isNotEmpty) 'status': status,
      if (severity != null && severity.isNotEmpty) 'severity': severity,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };

    final response = await _apiClient.get(
      AppUrls.safetyIncidents,
      queryParameters: queryParameters,
    );

    final decoded = jsonDecode(response.body);
    if (decoded is List<dynamic>) {
      return (
        items: decoded
            .whereType<Map<String, dynamic>>()
            .map(SafetyIncident.fromApiJson)
            .toList(),
        nextCursor: null,
      );
    }

    final map = decoded as Map<String, dynamic>;
    final rawItems = map['items'] as List<dynamic>? ??
        map['data'] as List<dynamic>? ??
        const <dynamic>[];
    return (
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(SafetyIncident.fromApiJson)
          .toList(),
      nextCursor: map['nextCursor']?.toString(),
    );
  }

  @override
  Future<SafetyIncident> getIncidentDetail(String id) async {
    final response = await _apiClient.get('${AppUrls.safetyIncidents}/$id');
    final decoded = jsonDecode(response.body);
    final map = decoded is Map<String, dynamic> &&
            decoded['incident'] is Map<String, dynamic>
        ? decoded['incident'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return SafetyIncident.fromApiJson(map);
  }

  @override
  Future<SafetyIncident> reportIncident({
    required String siteId,
    required String type,
    required String title,
    required String description,
    required String location,
    required String occurredAt,
    required String severity,
    required int injuredCount,
    String? immediateAction,
    List<String> documentIds = const [],
    required String idempotencyKey,
  }) async {
    final response = await _apiClient.post(
      AppUrls.safetyIncidents,
      body: {
        'siteId': siteId,
        'type': type,
        'title': title,
        'description': description,
        'location': location,
        'occurredAt': occurredAt,
        'severity': severity,
        'injuredCount': injuredCount,
        if (immediateAction != null && immediateAction.isNotEmpty)
          'immediateAction': immediateAction,
        'documentIds': documentIds,
        'idempotencyKey': idempotencyKey,
      },
    );
    final decoded = jsonDecode(response.body);
    final map = decoded is Map<String, dynamic> &&
            decoded['incident'] is Map<String, dynamic>
        ? decoded['incident'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return SafetyIncident.fromApiJson(map);
  }

  @override
  Future<SafetyIncident> investigateIncident({
    required String id,
    required String rootCause,
    required String immediateAction,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyIncidents}/$id/investigate',
      body: {
        'rootCause': rootCause,
        'immediateAction': immediateAction,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(response.body);
    final map = decoded is Map<String, dynamic> &&
            decoded['incident'] is Map<String, dynamic>
        ? decoded['incident'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return SafetyIncident.fromApiJson(map);
  }

  @override
  Future<SafetyIncident> reviewIncident({
    required String id,
    required String reviewNotes,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyIncidents}/$id/review',
      body: {
        'reviewNotes': reviewNotes,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(response.body);
    final map = decoded is Map<String, dynamic> &&
            decoded['incident'] is Map<String, dynamic>
        ? decoded['incident'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return SafetyIncident.fromApiJson(map);
  }

  @override
  Future<SafetyIncident> closeIncident({
    required String id,
    required String closureNotes,
    required int expectedVersion,
  }) async {
    final response = await _apiClient.post(
      '${AppUrls.safetyIncidents}/$id/close',
      body: {
        'closureNotes': closureNotes,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(response.body);
    final map = decoded is Map<String, dynamic> &&
            decoded['incident'] is Map<String, dynamic>
        ? decoded['incident'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return SafetyIncident.fromApiJson(map);
  }
}
