import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';

abstract class AttendanceRepository {
  Future<List<SiteOption>> getSites({String? projectId});

  Future<AttendancePolicy> getEffectivePolicy({
    String? siteId,
    String? employeeId,
  });

  Future<ActiveSessionPayload> getActiveSessionPayload({String? employeeId});

  Future<AttendanceSession?> getActiveSession({String? employeeId});

  Future<AttendanceSession> punchIn({
    String? siteId,
    String? headOfficeId,
    required double latitude,
    required double longitude,
    String source = 'MOBILE_SELF',
    String? remarks,
  });

  Future<AttendanceSession> punchOut({
    String? siteId,
    String? headOfficeId,
    String? sessionId,
    required double latitude,
    required double longitude,
    String? remarks,
  });

  Future<AttendanceBreak> startBreak({
    String? sessionId,
    String breakType = 'LUNCH',
    String? remarks,
  });

  Future<AttendanceBreak> endBreak({
    String? breakId,
    String? sessionId,
    String? remarks,
  });

  Future<List<AttendanceSession>> getSessions({
    String? siteId,
    String? employeeId,
    String? businessDate,
    String? status,
    int limit = 30,
    String? cursor,
  });

  Future<AttendanceSession> getSessionById(String sessionId);

  Future<MusterRollResponse> getMusterRoll({
    required String employeeId,
    String period = 'MONTHLY',
    required String date,
  });

  Future<List<LeaveRequestItem>> getApprovedLeaves({
    required String employeeId,
    required String from,
    required String to,
    int limit = 100,
  });

  Future<DailySummary> getDailySummary({
    required String siteId,
    required String businessDate,
  });

  Future<AttendanceSession> regularizeSession({
    required String sessionId,
    DateTime? punchInAt,
    DateTime? punchOutAt,
    required String remarks,
  });

  Future<List<TvtSession>> getTvtSessions({
    required String siteId,
    required String businessDate,
  });

  Future<TvtSession> createTvtSession({
    required String siteId,
    required String topic,
    String? remarks,
    List<String> attendeeEmployeeIds = const [],
  });

  Future<DailySiteReport> calculateDailyReport({
    required String siteId,
    required String businessDate,
  });

  Future<List<DailySiteReport>> getDailyReports({
    String? siteId,
    String? status,
  });

  Future<DailySiteReport> updateDailyReportDraft({
    required String reportId,
    String? weather,
    String? workProgressNotes,
    String? siteObstaclesRemarks,
    required int version,
  });

  Future<DailySiteReport> submitDailyReport(String reportId);
  Future<DailySiteReport> approveDailyReport(String reportId);
  Future<DailySiteReport> rejectDailyReport(String reportId, String reason);
  Future<DailySiteReport> lockDailyReport(String reportId, {String? reason});
}
