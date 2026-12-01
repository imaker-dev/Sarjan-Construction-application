import 'dart:convert';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';

abstract class AttendanceRemoteDataSource {
  Future<List<SiteOption>> getSites({String? projectId});

  Future<AttendancePolicy> getEffectivePolicy({
    String? siteId,
    String? employeeId,
  });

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

class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  final ApiClient _apiClient;

  AttendanceRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<List<SiteOption>> getSites({String? projectId}) async {
    final res = await _apiClient.get(
      AppUrls.sites,
      queryParameters: {
        if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
      },
    );
    final decoded = jsonDecode(res.body);
    final rawList = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['sites'] ?? decoded['items'] ?? decoded['data'])
            : null);
    if (rawList is! List) return const [];
    final allSites = rawList
        .whereType<Map<String, dynamic>>()
        .where((m) => (m['status']?.toString().toUpperCase() ?? 'ACTIVE') == 'ACTIVE')
        .map(SiteOption.fromJson)
        .where((s) => s.id.isNotEmpty)
        .toList();
    if (projectId != null && projectId.isNotEmpty) {
      return allSites
          .where((s) => s.projectId == null || s.projectId == projectId)
          .toList();
    }
    return allSites;
  }

  @override
  Future<AttendancePolicy> getEffectivePolicy({
    String? siteId,
    String? employeeId,
  }) async {
    final query = <String, dynamic>{
      if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
      if (employeeId != null && employeeId.isNotEmpty) 'employeeId': employeeId,
    };
    final res = await _apiClient.get(
      AppUrls.attendanceEffectivePolicy,
      queryParameters: query,
    );
    return AttendancePolicy.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<AttendanceSession?> getActiveSession({String? employeeId}) async {
    final res = await _apiClient.get(
      AppUrls.attendanceActiveSession,
      queryParameters: {
        if (employeeId != null && employeeId.isNotEmpty)
          'employeeId': employeeId,
      },
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final sessionMap = data['session'];
    if (sessionMap is Map<String, dynamic>) {
      return AttendanceSession.fromJson(sessionMap);
    }
    return null;
  }

  @override
  Future<AttendanceSession> punchIn({
    String? siteId,
    String? headOfficeId,
    required double latitude,
    required double longitude,
    String source = 'MOBILE_SELF',
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      AppUrls.attendancePunchIn,
      body: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (headOfficeId != null && headOfficeId.isNotEmpty)
          'headOfficeId': headOfficeId,
        'latitude': latitude,
        'longitude': longitude,
        'source': source,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      },
    );
    return AttendanceSession.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<AttendanceSession> punchOut({
    String? siteId,
    String? sessionId,
    required double latitude,
    required double longitude,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      AppUrls.attendancePunchOut,
      body: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (sessionId != null && sessionId.isNotEmpty) 'sessionId': sessionId,
        'latitude': latitude,
        'longitude': longitude,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      },
    );
    return AttendanceSession.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<AttendanceBreak> startBreak({
    String? sessionId,
    String breakType = 'LUNCH',
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      AppUrls.attendanceBreaksStart,
      body: {
        if (sessionId != null && sessionId.isNotEmpty) 'sessionId': sessionId,
        'breakType': breakType,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      },
    );
    return AttendanceBreak.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<AttendanceBreak> endBreak({
    String? breakId,
    String? sessionId,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      AppUrls.attendanceBreaksEnd,
      body: {
        if (breakId != null && breakId.isNotEmpty) 'breakId': breakId,
        if (sessionId != null && sessionId.isNotEmpty) 'sessionId': sessionId,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      },
    );
    return AttendanceBreak.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<AttendanceSession>> getSessions({
    String? siteId,
    String? employeeId,
    String? businessDate,
    String? status,
    int limit = 30,
    String? cursor,
  }) async {
    final res = await _apiClient.get(
      AppUrls.attendanceSessions,
      queryParameters: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (employeeId != null && employeeId.isNotEmpty)
          'employeeId': employeeId,
        if (businessDate != null && businessDate.isNotEmpty)
          'businessDate': businessDate,
        if (status != null && status.isNotEmpty) 'status': status,
        'limit': limit,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final decoded = jsonDecode(res.body);
    if (decoded is List<dynamic>) {
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(AttendanceSession.fromJson)
          .toList();
    }
    return const [];
  }

  @override
  Future<DailySummary> getDailySummary({
    required String siteId,
    required String businessDate,
  }) async {
    final res = await _apiClient.get(
      AppUrls.attendanceDailySummary,
      queryParameters: {
        'siteId': siteId,
        'businessDate': businessDate,
      },
    );
    return DailySummary.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<AttendanceSession> regularizeSession({
    required String sessionId,
    DateTime? punchInAt,
    DateTime? punchOutAt,
    required String remarks,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.attendanceSessions}/$sessionId/regularize',
      body: {
        if (punchInAt != null) 'punchInAt': punchInAt.toUtc().toIso8601String(),
        if (punchOutAt != null)
          'punchOutAt': punchOutAt.toUtc().toIso8601String(),
        'remarks': remarks,
      },
    );
    return AttendanceSession.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<TvtSession>> getTvtSessions({
    required String siteId,
    required String businessDate,
  }) async {
    final res = await _apiClient.get(
      AppUrls.attendanceTvt,
      queryParameters: {
        'siteId': siteId,
        'businessDate': businessDate,
      },
    );
    final decoded = jsonDecode(res.body);
    final list = decoded is List<dynamic>
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['items'] as List<dynamic>? ?? const [])
            : const []);
    return list
        .whereType<Map<String, dynamic>>()
        .map(TvtSession.fromJson)
        .toList();
  }

  @override
  Future<TvtSession> createTvtSession({
    required String siteId,
    required String topic,
    String? remarks,
    List<String> attendeeEmployeeIds = const [],
  }) async {
    final res = await _apiClient.post(
      AppUrls.attendanceTvt,
      body: {
        'siteId': siteId,
        'topic': topic,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
        if (attendeeEmployeeIds.isNotEmpty)
          'attendeeEmployeeIds': attendeeEmployeeIds,
      },
    );
    return TvtSession.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  @override
  Future<DailySiteReport> calculateDailyReport({
    required String siteId,
    required String businessDate,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.attendanceDailyReports}/calculate',
      body: {
        'siteId': siteId,
        'businessDate': businessDate,
      },
    );
    return DailySiteReport.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<DailySiteReport>> getDailyReports({
    String? siteId,
    String? status,
  }) async {
    final res = await _apiClient.get(
      AppUrls.attendanceDailyReports,
      queryParameters: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final decoded = jsonDecode(res.body);
    final list = decoded is List<dynamic>
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['items'] as List<dynamic>? ??
                decoded['reports'] as List<dynamic>? ??
                const [])
            : const []);
    return list
        .whereType<Map<String, dynamic>>()
        .map(DailySiteReport.fromJson)
        .toList();
  }

  @override
  Future<DailySiteReport> updateDailyReportDraft({
    required String reportId,
    String? weather,
    String? workProgressNotes,
    String? siteObstaclesRemarks,
    required int version,
  }) async {
    // PATCH via standard http or POST; ApiClient uses http, let's check if patch is on ApiClient
    // Wait: ApiClient currently has get/post/put/delete. Let's add patch() to ApiClient!
    final res = await _apiClient.patch(
      '${AppUrls.attendanceDailyReports}/$reportId',
      body: {
        if (weather != null) 'weather': weather,
        if (workProgressNotes != null) 'workProgressNotes': workProgressNotes,
        if (siteObstaclesRemarks != null)
          'siteObstaclesRemarks': siteObstaclesRemarks,
        'version': version,
      },
    );
    return DailySiteReport.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<DailySiteReport> submitDailyReport(String reportId) async {
    final res = await _apiClient.post(
      '${AppUrls.attendanceDailyReports}/$reportId/submit',
      body: const {},
    );
    return DailySiteReport.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<DailySiteReport> approveDailyReport(String reportId) async {
    final res = await _apiClient.post(
      '${AppUrls.attendanceDailyReports}/$reportId/approve',
      body: const {},
    );
    return DailySiteReport.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<DailySiteReport> rejectDailyReport(
    String reportId,
    String reason,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.attendanceDailyReports}/$reportId/reject',
      body: {'reason': reason},
    );
    return DailySiteReport.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<DailySiteReport> lockDailyReport(
    String reportId, {
    String? reason,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.attendanceDailyReports}/$reportId/lock',
      body: {if (reason != null && reason.isNotEmpty) 'reason': reason},
    );
    return DailySiteReport.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }
}
