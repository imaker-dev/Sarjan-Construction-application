import 'dart:convert';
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

  Future<Hazard> reportHazard({
    required String siteId,
    required String title,
    required String description,
    required String location,
    required String category,
    required String severity,
    List<String> documentIds = const [],
    required String idempotencyKey,
  });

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
    final rawItems = map['items'] as List<dynamic>? ??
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

  @override
  Future<Hazard> getHazardDetail(String id) async {
    final response = await _apiClient.get('${AppUrls.safetyHazards}/$id');
    final decoded = jsonDecode(response.body);
    final map = decoded is Map<String, dynamic> &&
            decoded['hazard'] is Map<String, dynamic>
        ? decoded['hazard'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return Hazard.fromApiJson(map);
  }

  @override
  Future<Hazard> reportHazard({
    required String siteId,
    required String title,
    required String description,
    required String location,
    required String category,
    required String severity,
    List<String> documentIds = const [],
    required String idempotencyKey,
  }) async {
    final response = await _apiClient.post(
      AppUrls.safetyHazards,
      body: {
        'siteId': siteId,
        'title': title,
        'description': description,
        'location': location,
        'category': category,
        'severity': severity,
        'documentIds': documentIds,
        'idempotencyKey': idempotencyKey,
      },
    );
    final decoded = jsonDecode(response.body);
    final map = decoded is Map<String, dynamic> &&
            decoded['hazard'] is Map<String, dynamic>
        ? decoded['hazard'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return Hazard.fromApiJson(map);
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
    final map = decoded is Map<String, dynamic> &&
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
      body: {
        'closureNotes': closureNotes,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(response.body);
    final map = decoded is Map<String, dynamic> &&
            decoded['hazard'] is Map<String, dynamic>
        ? decoded['hazard'] as Map<String, dynamic>
        : decoded as Map<String, dynamic>;
    return Hazard.fromApiJson(map);
  }
}
