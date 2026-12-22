import 'package:sarjan_construction/features/attendance/data/datasources/attendance_remote_data_source.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource _remoteDataSource;

  AttendanceRepositoryImpl({
    required AttendanceRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<List<SiteOption>> getSites({String? projectId}) =>
      _remoteDataSource.getSites(projectId: projectId);

  @override
  Future<AttendancePolicy> getEffectivePolicy({
    String? siteId,
    String? employeeId,
  }) =>
      _remoteDataSource.getEffectivePolicy(
        siteId: siteId,
        employeeId: employeeId,
      );

  @override
  Future<ActiveSessionPayload> getActiveSessionPayload({String? employeeId}) =>
      _remoteDataSource.getActiveSessionPayload(employeeId: employeeId);

  @override
  Future<AttendanceSession?> getActiveSession({String? employeeId}) =>
      _remoteDataSource.getActiveSession(employeeId: employeeId);

  @override
  Future<AttendanceSession> punchIn({
    String? siteId,
    String? headOfficeId,
    required double latitude,
    required double longitude,
    String source = 'MOBILE_SELF',
    String? remarks,
  }) =>
      _remoteDataSource.punchIn(
        siteId: siteId,
        headOfficeId: headOfficeId,
        latitude: latitude,
        longitude: longitude,
        source: source,
        remarks: remarks,
      );

  @override
  Future<AttendanceSession> punchOut({
    String? siteId,
    String? headOfficeId,
    String? sessionId,
    required double latitude,
    required double longitude,
    String? remarks,
  }) =>
      _remoteDataSource.punchOut(
        siteId: siteId,
        headOfficeId: headOfficeId,
        sessionId: sessionId,
        latitude: latitude,
        longitude: longitude,
        remarks: remarks,
      );

  @override
  Future<AttendanceBreak> startBreak({
    String? sessionId,
    String breakType = 'LUNCH',
    String? remarks,
  }) =>
      _remoteDataSource.startBreak(
        sessionId: sessionId,
        breakType: breakType,
        remarks: remarks,
      );

  @override
  Future<AttendanceBreak> endBreak({
    String? breakId,
    String? sessionId,
    String? remarks,
  }) =>
      _remoteDataSource.endBreak(
        breakId: breakId,
        sessionId: sessionId,
        remarks: remarks,
      );

  @override
  Future<List<AttendanceSession>> getSessions({
    String? siteId,
    String? employeeId,
    String? businessDate,
    String? status,
    int limit = 30,
    String? cursor,
  }) =>
      _remoteDataSource.getSessions(
        siteId: siteId,
        employeeId: employeeId,
        businessDate: businessDate,
        status: status,
        limit: limit,
        cursor: cursor,
      );

  @override
  Future<DailySummary> getDailySummary({
    required String siteId,
    required String businessDate,
  }) =>
      _remoteDataSource.getDailySummary(
        siteId: siteId,
        businessDate: businessDate,
      );

  @override
  Future<AttendanceSession> regularizeSession({
    required String sessionId,
    DateTime? punchInAt,
    DateTime? punchOutAt,
    required String remarks,
  }) =>
      _remoteDataSource.regularizeSession(
        sessionId: sessionId,
        punchInAt: punchInAt,
        punchOutAt: punchOutAt,
        remarks: remarks,
      );

  @override
  Future<List<TvtSession>> getTvtSessions({
    required String siteId,
    required String businessDate,
  }) =>
      _remoteDataSource.getTvtSessions(
        siteId: siteId,
        businessDate: businessDate,
      );

  @override
  Future<TvtSession> createTvtSession({
    required String siteId,
    required String topic,
    String? remarks,
    List<String> attendeeEmployeeIds = const [],
  }) =>
      _remoteDataSource.createTvtSession(
        siteId: siteId,
        topic: topic,
        remarks: remarks,
        attendeeEmployeeIds: attendeeEmployeeIds,
      );

  @override
  Future<DailySiteReport> calculateDailyReport({
    required String siteId,
    required String businessDate,
  }) =>
      _remoteDataSource.calculateDailyReport(
        siteId: siteId,
        businessDate: businessDate,
      );

  @override
  Future<List<DailySiteReport>> getDailyReports({
    String? siteId,
    String? status,
  }) =>
      _remoteDataSource.getDailyReports(siteId: siteId, status: status);

  @override
  Future<DailySiteReport> updateDailyReportDraft({
    required String reportId,
    String? weather,
    String? workProgressNotes,
    String? siteObstaclesRemarks,
    required int version,
  }) =>
      _remoteDataSource.updateDailyReportDraft(
        reportId: reportId,
        weather: weather,
        workProgressNotes: workProgressNotes,
        siteObstaclesRemarks: siteObstaclesRemarks,
        version: version,
      );

  @override
  Future<DailySiteReport> submitDailyReport(String reportId) =>
      _remoteDataSource.submitDailyReport(reportId);

  @override
  Future<DailySiteReport> approveDailyReport(String reportId) =>
      _remoteDataSource.approveDailyReport(reportId);

  @override
  Future<DailySiteReport> rejectDailyReport(String reportId, String reason) =>
      _remoteDataSource.rejectDailyReport(reportId, reason);

  @override
  Future<DailySiteReport> lockDailyReport(String reportId, {String? reason}) =>
      _remoteDataSource.lockDailyReport(reportId, reason: reason);

  @override
  Future<AttendanceSession> getSessionById(String sessionId) =>
      _remoteDataSource.getSessionById(sessionId);

  @override
  Future<MusterRollResponse> getMusterRoll({
    required String employeeId,
    String period = 'MONTHLY',
    required String date,
  }) =>
      _remoteDataSource.getMusterRoll(
        employeeId: employeeId,
        period: period,
        date: date,
      );

  @override
  Future<List<LeaveRequestItem>> getApprovedLeaves({
    required String employeeId,
    required String from,
    required String to,
    int limit = 100,
  }) =>
      _remoteDataSource.getApprovedLeaves(
        employeeId: employeeId,
        from: from,
        to: to,
        limit: limit,
      );
}
