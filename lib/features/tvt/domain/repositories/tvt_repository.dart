import 'package:sarjan_construction/features/tvt/domain/models/tvt_models.dart';

abstract class TvtRepository {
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
