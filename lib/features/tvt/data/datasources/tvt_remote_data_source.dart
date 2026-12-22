import 'dart:convert';

import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/tvt/domain/models/tvt_models.dart';

abstract class TvtRemoteDataSource {
  Future<({List<ScheduledTvtSession> items, String? nextCursor})> listSessions({
    String? siteId,
    String? status,
    String? dateFrom,
    String? dateTo,
    String? cursor,
    int limit = 50,
  });

  Future<ScheduledTvtSession> getSessionDetail(String sessionId);

  Future<ScheduledTvtSession> startSession(
    String sessionId, {
    required int expectedVersion,
  });

  Future<ScheduledTvtSession> closeSession(
    String sessionId, {
    required int expectedVersion,
  });

  Future<({List<TvtRosterItem> items, String? nextCursor})> getSessionRoster(
    String sessionId, {
    String? status,
    String? cursor,
    int limit = 100,
  });

  Future<List<TvtManualAttendanceResult>> markManualAttendance(
    String sessionId, {
    required List<String> employeeIds,
    required String idempotencyKey,
  });

  Future<TvtQrScanOutcome> scanQrAttendance(
    String sessionId, {
    required String qrValue,
    required String idempotencyKey,
  });
}

class TvtRemoteDataSourceImpl implements TvtRemoteDataSource {
  TvtRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  List<dynamic> _extractList(dynamic decoded, List<String> keys) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in keys) {
        final v = decoded[key];
        if (v is List) return v;
      }
    }
    return const <dynamic>[];
  }

  String? _extractNextCursor(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      return decoded['nextCursor']?.toString();
    }
    return null;
  }

  @override
  Future<({List<ScheduledTvtSession> items, String? nextCursor})> listSessions({
    String? siteId,
    String? status,
    String? dateFrom,
    String? dateTo,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.tvtSessions,
      queryParameters: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (dateFrom != null && dateFrom.isNotEmpty) 'dateFrom': dateFrom,
        if (dateTo != null && dateTo.isNotEmpty) 'dateTo': dateTo,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    return (
      items: _extractList(decoded, ['items', 'sessions', 'data'])
          .whereType<Map<String, dynamic>>()
          .map(ScheduledTvtSession.fromJson)
          .toList(),
      nextCursor: _extractNextCursor(decoded),
    );
  }

  @override
  Future<ScheduledTvtSession> getSessionDetail(String sessionId) async {
    final res = await _apiClient.get('${AppUrls.tvtSessions}/$sessionId');
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['session'] as Map<String, dynamic>?) ?? decoded;
    return ScheduledTvtSession.fromJson(data);
  }

  @override
  Future<ScheduledTvtSession> startSession(
    String sessionId, {
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.tvtSessions}/$sessionId/start',
      body: {'expectedVersion': expectedVersion},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['session'] as Map<String, dynamic>?) ?? decoded;
    return ScheduledTvtSession.fromJson(data);
  }

  @override
  Future<ScheduledTvtSession> closeSession(
    String sessionId, {
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.tvtSessions}/$sessionId/close',
      body: {'expectedVersion': expectedVersion},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['session'] as Map<String, dynamic>?) ?? decoded;
    return ScheduledTvtSession.fromJson(data);
  }

  @override
  Future<({List<TvtRosterItem> items, String? nextCursor})> getSessionRoster(
    String sessionId, {
    String? status,
    String? cursor,
    int limit = 100,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.tvtSessions}/$sessionId/roster',
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    return (
      items: _extractList(decoded, ['items', 'roster', 'data'])
          .whereType<Map<String, dynamic>>()
          .map(TvtRosterItem.fromJson)
          .toList(),
      nextCursor: _extractNextCursor(decoded),
    );
  }

  @override
  Future<List<TvtManualAttendanceResult>> markManualAttendance(
    String sessionId, {
    required List<String> employeeIds,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.tvtSessions}/$sessionId/attendance/manual',
      body: {
        'employeeIds': employeeIds,
        'idempotencyKey': idempotencyKey,
      },
    );
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, ['results', 'items', 'data'])
        .whereType<Map<String, dynamic>>()
        .map(TvtManualAttendanceResult.fromJson)
        .toList();
  }

  @override
  Future<TvtQrScanOutcome> scanQrAttendance(
    String sessionId, {
    required String qrValue,
    required String idempotencyKey,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.tvtSessions}/$sessionId/attendance/qr',
      body: {
        'qrValue': qrValue,
        'idempotencyKey': idempotencyKey,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return TvtQrScanOutcome.fromJson(decoded);
  }
}
