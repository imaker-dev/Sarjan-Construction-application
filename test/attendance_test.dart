import 'package:flutter_test/flutter_test.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_event.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_state.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/daily_reports_cubit.dart';
import 'package:sarjan_construction/features/auth/domain/models/access_context.dart';

class _FakeLocationService implements LocationService {
  @override
  Future<LocationCoordinates> getCurrentLocation() async =>
      const LocationCoordinates(latitude: 25.5941, longitude: 85.1376);
}

class _FakeAttendanceRepository implements AttendanceRepository {
  bool throwGeofence = false;
  bool throwActiveSessionExists = false;
  int getSitesCallCount = 0;
  AttendanceSession? activeSession;

  static const _samplePolicy = AttendancePolicy(
    id: 'pol-1',
    name: 'Site Policy',
    scope: 'SITE',
    breakMode: 'DYNAMIC',
    requireTvtGate: true,
    tvtGateAction: 'FLAG',
  );

  static const _sampleSession = AttendanceSession(
    id: 'sess-1',
    employeeId: 'emp-1',
    siteId: 'site-1',
    policyId: 'pol-1',
    businessDate: '2026-12-01',
    status: 'IN_PROGRESS',
    source: 'MOBILE_SELF',
    punchInWithinGeofence: true,
    punchInDistanceM: 25,
  );

  static const _closedSession = AttendanceSession(
    id: 'sess-1',
    employeeId: 'emp-1',
    siteId: 'site-1',
    policyId: 'pol-1',
    businessDate: '2026-12-01',
    status: 'COMPLETED',
    source: 'MOBILE_SELF',
    netDurationMins: 510,
    totalPUnits: 1.0,
    overtimeHours: 0.5,
  );

  @override
  Future<List<SiteOption>> getSites({String? projectId}) async {
    getSitesCallCount++;
    return [
      SiteOption(
        id: 'site-proj-1',
        name: 'Skyline Tower A',
        code: 'SKY-A',
        projectId: projectId,
      ),
    ];
  }

  @override
  Future<AttendancePolicy> getEffectivePolicy({
    String? siteId,
    String? employeeId,
  }) async =>
      _samplePolicy;

  @override
  Future<AttendanceSession?> getActiveSession({String? employeeId}) async =>
      activeSession;

  @override
  Future<AttendanceSession> punchIn({
    String? siteId,
    String? headOfficeId,
    required double latitude,
    required double longitude,
    String source = 'MOBILE_SELF',
    String? remarks,
  }) async {
    if (throwGeofence) {
      throw const ServerException(
        message: 'Outside geofence',
        statusCode: 400,
        errorCode: 'GEOFENCE_BREACH',
      );
    }
    if (throwActiveSessionExists) {
      activeSession = _sampleSession;
      throw const ServerException(
        message: 'Active session already exists',
        statusCode: 409,
        errorCode: 'ACTIVE_SESSION_EXISTS',
      );
    }
    activeSession = _sampleSession;
    return _sampleSession;
  }

  @override
  Future<AttendanceSession> punchOut({
    String? siteId,
    String? sessionId,
    required double latitude,
    required double longitude,
    String? remarks,
  }) async {
    activeSession = null;
    return _closedSession;
  }

  @override
  Future<AttendanceBreak> startBreak({
    String? sessionId,
    String breakType = 'LUNCH',
    String? remarks,
  }) async {
    const brk = AttendanceBreak(
      id: 'brk-1',
      sessionId: 'sess-1',
      breakType: 'LUNCH',
    );
    activeSession = const AttendanceSession(
      id: 'sess-1',
      employeeId: 'emp-1',
      siteId: 'site-1',
      policyId: 'pol-1',
      businessDate: '2026-12-01',
      status: 'IN_PROGRESS',
      source: 'MOBILE_SELF',
      breaks: [brk],
    );
    return brk;
  }

  @override
  Future<AttendanceBreak> endBreak({
    String? breakId,
    String? sessionId,
    String? remarks,
  }) async {
    activeSession = _sampleSession;
    return const AttendanceBreak(
      id: 'brk-1',
      sessionId: 'sess-1',
      breakType: 'LUNCH',
      durationMins: 30,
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
  }) async =>
      const [];

  @override
  Future<DailySummary> getDailySummary({
    required String siteId,
    required String businessDate,
  }) async =>
      DailySummary(
        siteId: siteId,
        businessDate: businessDate,
        totalWorkers: 12,
        completedSessions: 10,
        inProgressSessions: 2,
        totalTotalPUnits: 11.5,
      );

  @override
  Future<AttendanceSession> regularizeSession({
    required String sessionId,
    DateTime? punchInAt,
    DateTime? punchOutAt,
    required String remarks,
  }) async =>
      _closedSession;

  @override
  Future<List<TvtSession>> getTvtSessions({
    required String siteId,
    required String businessDate,
  }) async =>
      const [];

  @override
  Future<TvtSession> createTvtSession({
    required String siteId,
    required String topic,
    String? remarks,
    List<String> attendeeEmployeeIds = const [],
  }) async =>
      TvtSession(
        id: 'tvt-1',
        siteId: siteId,
        businessDate: '2026-12-01',
        topic: topic,
      );

  @override
  Future<DailySiteReport> calculateDailyReport({
    required String siteId,
    required String businessDate,
  }) async =>
      DailySiteReport(
        id: 'dsr-1',
        siteId: siteId,
        businessDate: businessDate,
        status: 'DRAFT',
        totalWorkersHeadcount: 42,
        totalPresentUnits: 40.5,
      );

  @override
  Future<List<DailySiteReport>> getDailyReports({
    String? siteId,
    String? status,
  }) async =>
      const [];

  @override
  Future<DailySiteReport> updateDailyReportDraft({
    required String reportId,
    String? weather,
    String? workProgressNotes,
    String? siteObstaclesRemarks,
    required int version,
  }) async =>
      const DailySiteReport(
        id: 'dsr-1',
        siteId: 'site-1',
        businessDate: '2026-12-01',
        status: 'DRAFT',
        version: 1,
      );

  @override
  Future<DailySiteReport> submitDailyReport(String reportId) async =>
      const DailySiteReport(
        id: 'dsr-1',
        siteId: 'site-1',
        businessDate: '2026-12-01',
        status: 'SUBMITTED',
      );

  @override
  Future<DailySiteReport> approveDailyReport(String reportId) async =>
      const DailySiteReport(
        id: 'dsr-1',
        siteId: 'site-1',
        businessDate: '2026-12-01',
        status: 'APPROVED',
      );

  @override
  Future<DailySiteReport> rejectDailyReport(
    String reportId,
    String reason,
  ) async =>
      DailySiteReport(
        id: 'dsr-1',
        siteId: 'site-1',
        businessDate: '2026-12-01',
        status: 'REJECTED',
        rejectionReason: reason,
      );

  @override
  Future<DailySiteReport> lockDailyReport(
    String reportId, {
    String? reason,
  }) async =>
      const DailySiteReport(
        id: 'dsr-1',
        siteId: 'site-1',
        businessDate: '2026-12-01',
        status: 'LOCKED',
      );
}

void main() {
  group('Attendance Models', () {
    test('parses AttendanceSession and DailySiteReport JSON', () {
      final session = AttendanceSession.fromJson({
        'id': 's1',
        'employeeId': 'e1',
        'siteId': 'site-1',
        'policyId': 'p1',
        'businessDate': '2026-11-19',
        'status': 'COMPLETED',
        'source': 'MOBILE_SELF',
        'totalPUnits': '1.0',
        'overtimeHours': '0.50',
        'breaks': [
          {'id': 'b1', 'sessionId': 's1', 'breakType': 'LUNCH', 'durationMins': 30}
        ],
      });

      expect(session.totalPUnits, equals(1.0));
      expect(session.overtimeHours, equals(0.5));
      expect(session.breaks.length, equals(1));

      final dsr = DailySiteReport.fromJson({
        'id': 'd1',
        'siteId': 'site-1',
        'businessDate': '2026-11-21',
        'status': 'DRAFT',
        'totalWorkersHeadcount': 42,
        'totalPresentUnits': '40.5',
      });
      expect(dsr.totalPresentUnits, equals(40.5));
      expect(dsr.totalWorkersHeadcount, equals(42));
    });
  });

  group('AttendanceBloc', () {
    test('loads policy, punches in, takes dynamic break, and punches out', () async {
      final repo = _FakeAttendanceRepository();
      final bloc = AttendanceBloc(
        repository: repo,
        locationService: _FakeLocationService(),
      );
      addTearDown(bloc.close);

      bloc.add(const AttendanceInitialized(siteId: 'site-1'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.isLoading, 'loading', isFalse)
              .having((s) => s.effectivePolicy?.isDynamicBreak, 'dyn', isTrue),
        ),
      );

      bloc.add(const PunchInRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.activeSession?.id, 'active', equals('sess-1')),
        ),
      );

      bloc.add(const StartBreakRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.activeSession?.activeBreak?.isOpen, 'brk', isTrue),
        ),
      );

      bloc.add(const EndBreakRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.activeSession?.activeBreak, 'brk', isNull),
        ),
      );

      bloc.add(const PunchOutRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.activeSession, 'active', isNull)
              .having((s) => s.sessions.first.status, 'status', equals('COMPLETED')),
        ),
      );
    });

    test('surfaces user-friendly message on GEOFENCE_BREACH', () async {
      final repo = _FakeAttendanceRepository()..throwGeofence = true;
      final bloc = AttendanceBloc(
        repository: repo,
        locationService: _FakeLocationService(),
      );
      addTearDown(bloc.close);

      bloc.add(const AttendanceInitialized(siteId: 'site-1'));
      await expectLater(
        bloc.stream,
        emitsThrough(isA<AttendanceState>().having((s) => s.isLoading, 'loading', isFalse)),
      );

      bloc.add(const PunchInRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.errorMessage, 'err', contains('geofence')),
        ),
      );
    });

    test('blocks punchIn when both siteId and headOfficeId are missing', () async {
      final repo = _FakeAttendanceRepository();
      final bloc = AttendanceBloc(
        repository: repo,
        locationService: _FakeLocationService(),
      );
      addTearDown(bloc.close);

      bloc.add(const AttendanceInitialized());
      await expectLater(
        bloc.stream,
        emitsThrough(isA<AttendanceState>().having((s) => s.isLoading, 'loading', isFalse)),
      );

      bloc.add(const PunchInRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.activeSession, 'session', isNull)
              .having((s) => s.errorMessage, 'err', contains('anchor')),
        ),
      );
    });

    test('punches in with headOfficeId for office/department employees', () async {
      final repo = _FakeAttendanceRepository();
      final bloc = AttendanceBloc(
        repository: repo,
        locationService: _FakeLocationService(),
      );
      addTearDown(bloc.close);

      bloc.add(const AttendanceInitialized(headOfficeId: 'ho-1'));
      await expectLater(
        bloc.stream,
        emitsThrough(isA<AttendanceState>().having((s) => s.isLoading, 'loading', isFalse)),
      );

      bloc.add(const PunchInRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.activeSession?.id, 'session', equals('sess-1'))
              .having((s) => s.errorMessage, 'err', isNull),
        ),
      );
    });

    test('syncs activeSession when punchIn returns ACTIVE_SESSION_EXISTS', () async {
      final repo = _FakeAttendanceRepository()..throwActiveSessionExists = true;
      final bloc = AttendanceBloc(
        repository: repo,
        locationService: _FakeLocationService(),
      );
      addTearDown(bloc.close);

      bloc.add(const AttendanceInitialized(siteId: 'site-1'));
      await expectLater(
        bloc.stream,
        emitsThrough(isA<AttendanceState>().having((s) => s.isLoading, 'loading', isFalse)),
      );

      bloc.add(const PunchInRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.activeSession?.id, 'synced', equals('sess-1'))
              .having((s) => s.errorMessage, 'err', contains('Synced')),
        ),
      );
    });

    test('resolves headOfficeId for Finance/HR/company-wide and requires siteId for Project Incharge/Director', () {
      final financeCtx = UserAccessContext.fromMeJson(const {
        'user': {'id': 'u-fin'},
        'roles': ['FINANCE_MANAGER'],
        'assignments': [
          {
            'id': 'a-1',
            'roleKey': 'FINANCE_MANAGER',
            'roleName': 'Finance Manager',
            'scopeType': 'COMPANY',
          },
        ],
        'departments': [
          {
            'departmentId': 'dep-fin',
            'departmentName': 'Finance',
            'isPrimary': true,
            'headOffice': {'id': 'ho-hq', 'name': 'Corporate HQ'},
          },
        ],
      });
      final financeAnchor = financeCtx.resolveAnchor();
      expect(financeAnchor.headOfficeId, equals('ho-hq'));
      expect(financeAnchor.headOfficeName, equals('Corporate HQ'));
      expect(financeAnchor.siteId, isNull);
      expect(financeAnchor.requiresSite, isFalse);

      final directorCtx = UserAccessContext.fromMeJson(const {
        'user': {'id': 'u-dir'},
        'roles': ['PROJECT_DIRECTOR'],
        'headOffice': {'id': 'ho-hq', 'name': 'Corporate HQ'},
        'assignments': [
          {
            'id': 'a-2',
            'roleKey': 'PROJECT_DIRECTOR',
            'roleName': 'Project Director',
            'scopeType': 'PROJECT',
            'projectId': 'proj-1',
          },
        ],
      });
      final directorAnchor = directorCtx.resolveAnchor();
      expect(directorAnchor.requiresSite, isTrue);
      expect(directorAnchor.headOfficeId, isNull);
      expect(directorAnchor.siteId, isNull);

      final inchargeCtx = UserAccessContext.fromMeJson(const {
        'user': {'id': 'u-pi'},
        'roles': ['PROJECT_INCHARGE'],
        'assignments': [
          {
            'id': 'a-3',
            'roleKey': 'PROJECT_INCHARGE',
            'roleName': 'Project Incharge',
            'scopeType': 'SITE',
            'site': {'id': 'site-7', 'name': 'Bridge Package 2'},
          },
        ],
      });
      final inchargeAnchor = inchargeCtx.resolveAnchor();
      expect(inchargeAnchor.requiresSite, isTrue);
      expect(inchargeAnchor.siteId, equals('site-7'));
      expect(inchargeAnchor.siteName, equals('Bridge Package 2'));
      expect(inchargeAnchor.headOfficeId, isNull);

      final empSiteCtx = UserAccessContext.fromMeJson(const {
        'user': {'id': 'u-pi2'},
        'roles': ['PROJECT_INCHARGE'],
        'employee': {
          'id': 'emp-2',
          'site': {'id': 'site-42', 'name': 'Metro Depot'},
        },
        'assignments': [
          {
            'id': 'a-4',
            'roleKey': 'PROJECT_INCHARGE',
            'scopeType': 'PROJECT',
            'projectId': 'proj-9',
          },
        ],
      });
      final empSiteAnchor = empSiteCtx.resolveAnchor();
      expect(empSiteAnchor.requiresSite, isTrue);
      expect(empSiteAnchor.siteId, equals('site-42'));
      expect(empSiteAnchor.siteName, equals('Metro Depot'));

      final piProjectCtx = UserAccessContext.fromMeJson(const {
        'id': '39e12c9d-4030-4288-8564-4d73945548bd',
        'roles': ['PROJECT_INCHARGE'],
        'assignments': [
          {
            'id': 'cbbf3796-838b-4b0b-9c50-11f6f7417b40',
            'roleKey': 'PROJECT_INCHARGE',
            'roleName': 'Project Incharge',
            'scopeType': 'PROJECT',
            'projectId': '403d2361-ff72-48a8-8592-bbddb3283acd',
            'projectName': 'Skyline Residency',
          },
        ],
        'departments': [
          {
            'departmentId': 'e96098e5-1ab9-485e-8112-985084ea3c94',
            'departmentCode': 'PROJECT-INCHARGE',
            'departmentName': 'Project Incharge',
            'isPrimary': true,
            'category': 'OPERATIONS',
            'headOfficeId': 'f7a4c715-f0ca-4116-986e-f72799f3d98c',
            'headOfficeName': 'Ahmedabad Head Office',
          },
        ],
      });
      final piAnchor = piProjectCtx.resolveAnchor();
      expect(piAnchor.requiresSite, isTrue);
      expect(piAnchor.headOfficeId, isNull);
      expect(piAnchor.projectIds,
          equals(['403d2361-ff72-48a8-8592-bbddb3283acd']));
    });

    test('fetches and auto-selects project site when PROJECT_INCHARGE has projectIds', () async {
      final repo = _FakeAttendanceRepository();
      final bloc = AttendanceBloc(
        repository: repo,
        locationService: _FakeLocationService(),
      );
      addTearDown(bloc.close);

      bloc.add(const AttendanceInitialized(
        projectIds: ['403d2361-ff72-48a8-8592-bbddb3283acd'],
        requiresSite: true,
      ));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.isLoading, 'loading', isFalse)
              .having((s) => s.selectedSiteId, 'siteId', equals('site-proj-1'))
              .having((s) => s.availableSites.length, 'sites', equals(1)),
        ),
      );

      bloc.add(const PunchInRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AttendanceState>()
              .having((s) => s.activeSession?.id, 'session', equals('sess-1'))
              .having((s) => s.errorMessage, 'err', isNull),
        ),
      );

      // Re-emitting AttendanceInitialized without force should not re-fetch sites.
      bloc.add(const AttendanceInitialized(
        projectIds: ['403d2361-ff72-48a8-8592-bbddb3283acd'],
        requiresSite: true,
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(repo.getSitesCallCount, equals(1));

      // Explicit force: true (pull-to-refresh) re-fetches.
      bloc.add(const AttendanceInitialized(
        projectIds: ['403d2361-ff72-48a8-8592-bbddb3283acd'],
        requiresSite: true,
        force: true,
      ));
      await expectLater(
        bloc.stream,
        emitsThrough(isA<AttendanceState>().having((s) => s.isLoading, 'loading', isFalse)),
      );
      expect(repo.getSitesCallCount, equals(1));
    });

    test('parses nested site info on AttendanceSession and departments on UserAccessContext', () {
      final session = AttendanceSession.fromJson(const {
        'id': 's-1',
        'employeeId': 'e-1',
        'policyId': 'p-1',
        'businessDate': '2026-12-01',
        'status': 'IN_PROGRESS',
        'source': 'MOBILE_SELF',
        'site': {
          'id': 'site-99',
          'code': 'ST-099',
          'name': 'North Tower',
        },
      });
      expect(session.siteId, equals('site-99'));
      expect(session.siteCode, equals('ST-099'));
      expect(session.siteName, equals('North Tower'));

      final ctx = UserAccessContext.fromMeJson(const {
        'user': {
          'id': 'u-1',
          'email': 'w@sarjan.com',
          'fullName': 'Worker One',
        },
        'departments': [
          {
            'departmentId': 'dep-1',
            'departmentName': 'Engineering',
            'headOfficeId': 'ho-1',
            'headOfficeName': 'HQ Patna',
          },
        ],
      });
      expect(ctx.departments, hasLength(1));
      expect(ctx.departments.first.departmentId, equals('dep-1'));
      expect(ctx.departments.first.departmentName, equals('Engineering'));
      expect(ctx.departments.first.headOfficeId, equals('ho-1'));
      expect(ctx.departments.first.headOfficeName, equals('HQ Patna'));
    });

    test('pauses netWorkedDuration during active break and resumes after endBreak', () {
      final t0 = DateTime.utc(2026, 12, 1, 9, 0, 0);
      final tBreakStart = DateTime.utc(2026, 12, 1, 9, 10, 0); // 10m worked
      final tDuringBreak = DateTime.utc(2026, 12, 1, 9, 15, 0); // 5m break
      final tBreakEnd = DateTime.utc(2026, 12, 1, 9, 20, 0); // 10m break
      final tAfterResume = DateTime.utc(2026, 12, 1, 9, 25, 0); // +5m worked = 15m

      final onBreakSession = AttendanceSession(
        id: 's-1',
        employeeId: 'e-1',
        policyId: 'p-1',
        businessDate: '2026-12-01',
        status: 'IN_PROGRESS',
        source: 'MOBILE_SELF',
        punchInAt: t0,
        breaks: [
          AttendanceBreak(
            id: 'b-1',
            sessionId: 's-1',
            breakType: 'LUNCH',
            startedAt: tBreakStart,
          ),
        ],
      );

      expect(
        onBreakSession.netWorkedDuration(tDuringBreak),
        equals(const Duration(minutes: 10)),
      );
      expect(
        onBreakSession.activeBreakDuration(tDuringBreak),
        equals(const Duration(minutes: 5)),
      );

      final resumedSession = AttendanceSession(
        id: 's-1',
        employeeId: 'e-1',
        policyId: 'p-1',
        businessDate: '2026-12-01',
        status: 'IN_PROGRESS',
        source: 'MOBILE_SELF',
        punchInAt: t0,
        breaks: [
          AttendanceBreak(
            id: 'b-1',
            sessionId: 's-1',
            breakType: 'LUNCH',
            startedAt: tBreakStart,
            endedAt: tBreakEnd,
            durationMins: 10,
          ),
        ],
      );

      expect(
        resumedSession.netWorkedDuration(tAfterResume),
        equals(const Duration(minutes: 15)),
      );
      expect(
        resumedSession.activeBreakDuration(tAfterResume),
        equals(Duration.zero),
      );
    });
  });

  group('DailyReportsCubit', () {
    test('calculates, submits, and approves DSR', () async {
      final repo = _FakeAttendanceRepository();
      final cubit = DailyReportsCubit(repository: repo);
      addTearDown(cubit.close);

      await cubit.calculateReport(siteId: 'site-1', businessDate: '2026-12-01');
      expect(cubit.state.reports.single.status, equals('DRAFT'));

      await cubit.submitReport('dsr-1');
      expect(cubit.state.reports.single.status, equals('SUBMITTED'));

      await cubit.approveReport('dsr-1');
      expect(cubit.state.reports.single.status, equals('APPROVED'));
    });
  });
}
