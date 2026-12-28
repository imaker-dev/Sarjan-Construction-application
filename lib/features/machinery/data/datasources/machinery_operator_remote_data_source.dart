import 'dart:convert';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';

abstract class MachineryOperatorRemoteDataSource {
  Future<MachineryOperatorPage> listOperators({
    String? q,
    String? eligibility,
    String? siteId,
    String? cursor,
    int limit = 50,
  });

  Future<MachineryOperatorRecord> getOperatorDetail(String employeeId);

  Future<MachineryOperatorRecord> createOperator({
    required String employeeId,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  });

  Future<MachineryOperatorRecord> updateOperator(
    String employeeId, {
    required int expectedVersion,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  });

  Future<MachineryOperatorRecord> setOperatorEligibility(
    String employeeId, {
    required String eligibility,
    required String reason,
    required int expectedVersion,
  });

  Future<List<MachineryOperatorHistoryEvent>> getOperatorHistory(
    String employeeId,
  );
}

class MachineryOperatorRemoteDataSourceImpl
    implements MachineryOperatorRemoteDataSource {
  final ApiClient _apiClient;

  MachineryOperatorRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  List<dynamic> _extractList(
    dynamic decoded, [
    List<String> keys = const ['items', 'operators', 'events', 'history', 'data'],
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
  Future<MachineryOperatorPage> listOperators({
    String? q,
    String? eligibility,
    String? siteId,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryOperators,
      queryParameters: {
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        if (eligibility != null && eligibility.isNotEmpty)
          'eligibility': eligibility,
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    final rawList = _extractList(decoded, const ['items', 'operators', 'data']);
    final nextCursor = decoded is Map<String, dynamic>
        ? decoded['nextCursor']?.toString()
        : null;
    return MachineryOperatorPage(
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(MachineryOperatorRecord.fromJson)
          .toList(),
      nextCursor: nextCursor,
    );
  }

  @override
  Future<MachineryOperatorRecord> getOperatorDetail(String employeeId) async {
    final res = await _apiClient.get('${AppUrls.machineryOperators}/$employeeId');
    return MachineryOperatorRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryOperatorRecord> createOperator({
    required String employeeId,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  }) async {
    final res = await _apiClient.post(
      AppUrls.machineryOperators,
      body: {
        'employeeId': employeeId,
        if (dateOfBirth != null && dateOfBirth.trim().isNotEmpty)
          'dateOfBirth': dateOfBirth.trim(),
        if (currentAddress != null && currentAddress.trim().isNotEmpty)
          'currentAddress': currentAddress.trim(),
        if (permanentAddress != null && permanentAddress.trim().isNotEmpty)
          'permanentAddress': permanentAddress.trim(),
        if (profilePhotoDocumentId != null &&
            profilePhotoDocumentId.trim().isNotEmpty)
          'profilePhotoDocumentId': profilePhotoDocumentId.trim(),
        if (experienceStartDate != null &&
            experienceStartDate.trim().isNotEmpty)
          'experienceStartDate': experienceStartDate.trim(),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    return MachineryOperatorRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryOperatorRecord> updateOperator(
    String employeeId, {
    required int expectedVersion,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  }) async {
    final res = await _apiClient.patch(
      '${AppUrls.machineryOperators}/$employeeId',
      body: {
        'expectedVersion': expectedVersion,
        if (dateOfBirth != null && dateOfBirth.trim().isNotEmpty)
          'dateOfBirth': dateOfBirth.trim(),
        if (currentAddress != null && currentAddress.trim().isNotEmpty)
          'currentAddress': currentAddress.trim(),
        if (permanentAddress != null && permanentAddress.trim().isNotEmpty)
          'permanentAddress': permanentAddress.trim(),
        if (profilePhotoDocumentId != null &&
            profilePhotoDocumentId.trim().isNotEmpty)
          'profilePhotoDocumentId': profilePhotoDocumentId.trim(),
        if (experienceStartDate != null &&
            experienceStartDate.trim().isNotEmpty)
          'experienceStartDate': experienceStartDate.trim(),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    return MachineryOperatorRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryOperatorRecord> setOperatorEligibility(
    String employeeId, {
    required String eligibility,
    required String reason,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryOperators}/$employeeId/eligibility',
      body: {
        'eligibility': eligibility,
        'reason': reason.trim(),
        'expectedVersion': expectedVersion,
      },
    );
    return MachineryOperatorRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<MachineryOperatorHistoryEvent>> getOperatorHistory(
    String employeeId,
  ) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryOperators}/$employeeId/history',
    );
    return _extractList(
      jsonDecode(res.body),
      const ['items', 'events', 'history', 'data'],
    )
        .whereType<Map<String, dynamic>>()
        .map(MachineryOperatorHistoryEvent.fromJson)
        .toList();
  }
}
