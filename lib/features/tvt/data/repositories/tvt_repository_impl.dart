import 'package:sarjan_construction/features/tvt/data/datasources/tvt_remote_data_source.dart';
import 'package:sarjan_construction/features/tvt/domain/models/tvt_models.dart';
import 'package:sarjan_construction/features/tvt/domain/repositories/tvt_repository.dart';

class TvtRepositoryImpl implements TvtRepository {
  TvtRepositoryImpl({required TvtRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final TvtRemoteDataSource _remoteDataSource;

  @override
  Future<({List<ScheduledTvtSession> items, String? nextCursor})> listSessions({
    String? siteId,
    String? status,
    String? dateFrom,
    String? dateTo,
    String? cursor,
    int limit = 50,
  }) =>
      _remoteDataSource.listSessions(
        siteId: siteId,
        status: status,
        dateFrom: dateFrom,
        dateTo: dateTo,
        cursor: cursor,
        limit: limit,
      );

  @override
  Future<ScheduledTvtSession> getSessionDetail(String sessionId) =>
      _remoteDataSource.getSessionDetail(sessionId);

  @override
  Future<ScheduledTvtSession> startSession(
    String sessionId, {
    required int expectedVersion,
  }) =>
      _remoteDataSource.startSession(
        sessionId,
        expectedVersion: expectedVersion,
      );

  @override
  Future<ScheduledTvtSession> closeSession(
    String sessionId, {
    required int expectedVersion,
  }) =>
      _remoteDataSource.closeSession(
        sessionId,
        expectedVersion: expectedVersion,
      );

  @override
  Future<({List<TvtRosterItem> items, String? nextCursor})> getSessionRoster(
    String sessionId, {
    String? status,
    String? cursor,
    int limit = 100,
  }) =>
      _remoteDataSource.getSessionRoster(
        sessionId,
        status: status,
        cursor: cursor,
        limit: limit,
      );

  @override
  Future<List<TvtManualAttendanceResult>> markManualAttendance(
    String sessionId, {
    required List<String> employeeIds,
    required String idempotencyKey,
  }) =>
      _remoteDataSource.markManualAttendance(
        sessionId,
        employeeIds: employeeIds,
        idempotencyKey: idempotencyKey,
      );

  @override
  Future<TvtQrScanOutcome> scanQrAttendance(
    String sessionId, {
    required String qrValue,
    required String idempotencyKey,
  }) =>
      _remoteDataSource.scanQrAttendance(
        sessionId,
        qrValue: qrValue,
        idempotencyKey: idempotencyKey,
      );
}
