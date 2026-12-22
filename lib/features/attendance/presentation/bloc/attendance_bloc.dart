import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_event.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceRepository _repository;
  final LocationService _locationService;

  AttendanceBloc({
    required AttendanceRepository repository,
    required LocationService locationService,
  })  : _repository = repository,
        _locationService = locationService,
        super(const AttendanceState()) {
    on<AttendanceInitialized>(_onInitialized);
    on<AttendanceAnchorChanged>(_onAnchorChanged);
    on<PunchInRequested>(_onPunchIn);
    on<PunchOutRequested>(_onPunchOut);
    on<StartBreakRequested>(_onStartBreak);
    on<EndBreakRequested>(_onEndBreak);
    on<LoadMoreSessionsRequested>(_onLoadMoreSessions);
    on<LoadDailySummaryRequested>(_onLoadDailySummary);
    on<RegularizeSessionRequested>(_onRegularizeSession);
    on<LoadTvtSessionsRequested>(_onLoadTvtSessions);
    on<CreateTvtRequested>(_onCreateTvt);
    on<RefreshActiveSessionRequested>(_onRefreshActiveSession);
    on<LoadMusterRollRequested>(_onLoadMusterRoll);
    on<LoadSessionDetailRequested>(_onLoadSessionDetail);
  }

  String _formatError(Object e) {
    if (e is LocationException) return e.message;
    if (e is ForbiddenException) return e.message;
    if (e is UnauthorizedException) return e.message;
    if (e is RateLimitException) return e.message;
    if (e is NetworkException) return e.message;
    if (e is ServerException) {
      return switch (e.errorCode) {
        'GEOFENCE_BREACH' => 'Too far from site geofence. Move closer.',
        'TVT_SAFETY_BRIEFING_REQUIRED' || 'TVT_NOT_ATTENDED' =>
          'Complete morning safety talk first.',
        'BREAK_MODE_CONFLICT' => 'Break settings conflict. Contact admin.',
        'ACTIVE_BREAK_EXISTS' => 'End current break first.',
        'NO_ACTIVE_BREAK' => 'No active break.',
        'ACTIVE_SESSION_EXISTS' => 'Already punched in. Synced.',
        'TOKEN_MISSING' => 'Authentication token missing. Sign in again.',
        _ => e.message,
      };
    }
    return 'Something went wrong. Try again.';
  }

  Future<void> _loadCoreData(
    Emitter<AttendanceState> emit, {
    String? siteId,
    String? headOfficeId,
  }) async {
    emit(state.copyWith(
      isLoading: true,
      selectedSiteId: siteId,
      selectedHeadOfficeId: headOfficeId,
      clearSiteId: siteId == null,
      clearHeadOfficeId: headOfficeId == null,
    ));

    try {
      final payloadFuture = _repository.getActiveSessionPayload();
      final sessionsFuture = _repository.getSessions(siteId: siteId, limit: 20);
      final policyFuture = siteId != null
          ? _repository.getEffectivePolicy(siteId: siteId)
          : Future.value(null);

      final payload = await payloadFuture;
      final sessions = await sessionsFuture;
      final policy = await policyFuture;

      emit(state.copyWith(
        isLoading: false,
        hasLoaded: true,
        activeSession: payload.session,
        clearActiveSession: payload.session == null,
        activityLog: payload.activityLog,
        weeklyProgress: payload.weeklyProgress,
        isDelayedClockIn: payload.isDelayedClockIn,
        scheduledClockInAt: payload.scheduledClockInAt,
        targetWorkDurationMins: payload.targetWorkDurationMins,
        sessions: sessions,
        hasMoreSessions: sessions.length >= 20,
        effectivePolicy: policy,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onInitialized(
    AttendanceInitialized event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state.hasLoaded && !event.force) return;

    var effectiveSiteId = event.siteId ?? state.selectedSiteId;
    var effectiveHoId = event.headOfficeId ?? state.selectedHeadOfficeId;

    if ((effectiveSiteId == null || effectiveSiteId.isEmpty) &&
        event.requiresSite &&
        event.projectIds.isNotEmpty) {
      emit(state.copyWith(isLoadingSites: true));
      final fetched = <String, SiteOption>{};
      for (final projectId in event.projectIds) {
        try {
          final sites = await _repository.getSites(projectId: projectId);
          for (final s in sites) {
            fetched[s.id] = s;
          }
        } catch (_) {
          // Continue checking remaining projects.
        }
      }
      final siteList = fetched.values.toList();
      if (siteList.isNotEmpty) {
        effectiveSiteId = siteList.first.id;
        effectiveHoId = null;
      }
      emit(state.copyWith(
        isLoadingSites: false,
        availableSites: siteList,
      ));
    }

    await _loadCoreData(
      emit,
      siteId: effectiveSiteId,
      headOfficeId: effectiveHoId,
    );
  }

  Future<void> _onAnchorChanged(
    AttendanceAnchorChanged event,
    Emitter<AttendanceState> emit,
  ) =>
      _loadCoreData(
        emit,
        siteId: event.siteId,
        headOfficeId: event.headOfficeId,
      );

  Future<void> _onPunchIn(
    PunchInRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state.isSubmitting) return;
    final siteId = state.selectedSiteId;
    final hoId = state.selectedHeadOfficeId;
    final hasSite = siteId != null && siteId.isNotEmpty;
    final hasHo = hoId != null && hoId.isNotEmpty;

    if (!hasSite && !hasHo) {
      emit(state.copyWith(
        errorMessage: 'No site or office anchor assigned. Contact admin.',
      ));
      return;
    }

    emit(state.copyWith(isSubmitting: true));
    try {
      final coords = await _locationService.getCurrentLocation();
      final session = await _repository.punchIn(
        siteId: hasSite ? siteId : null,
        headOfficeId: hasSite ? null : hoId,
        latitude: coords.latitude,
        longitude: coords.longitude,
        remarks: event.remarks,
      );
      ActiveSessionPayload? synced;
      try {
        synced = await _repository.getActiveSessionPayload();
      } catch (_) {}
      final active = synced?.session ?? session;
      final sessions = [active, ...state.sessions.where((s) => s.id != active.id)];
      emit(state.copyWith(
        isSubmitting: false,
        activeSession: active,
        activityLog: synced?.activityLog ?? state.activityLog,
        weeklyProgress: synced?.weeklyProgress ?? state.weeklyProgress,
        isDelayedClockIn: synced?.isDelayedClockIn ?? state.isDelayedClockIn,
        scheduledClockInAt:
            synced?.scheduledClockInAt ?? state.scheduledClockInAt,
        targetWorkDurationMins:
            synced?.targetWorkDurationMins ?? state.targetWorkDurationMins,
        sessions: sessions,
        successMessage: active.isFlagged
            ? 'Punched in (${active.flagReason ?? "Flagged"})'
            : 'Punched in',
      ));
    } catch (e) {
      if (e is ServerException &&
          (e.statusCode == 409 || e.errorCode == 'ACTIVE_SESSION_EXISTS')) {
        try {
          final synced = await _repository.getActiveSessionPayload();
          if (synced.session != null) {
            emit(state.copyWith(
              isSubmitting: false,
              activeSession: synced.session,
              activityLog: synced.activityLog,
              weeklyProgress: synced.weeklyProgress,
              isDelayedClockIn: synced.isDelayedClockIn,
              scheduledClockInAt: synced.scheduledClockInAt,
              targetWorkDurationMins: synced.targetWorkDurationMins,
              errorMessage: _formatError(e),
            ));
            return;
          }
        } catch (_) {
          // Fall through to standard error emission below.
        }
      }
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onPunchOut(
    PunchOutRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state.isSubmitting) return;
    final active = state.activeSession;
    if (active == null) return;

    emit(state.copyWith(isSubmitting: true));
    try {
      final coords = await _locationService.getCurrentLocation();
      final closed = await _repository.punchOut(
        siteId: active.siteId ?? state.selectedSiteId,
        headOfficeId: active.headOfficeId ?? state.selectedHeadOfficeId,
        sessionId: active.id,
        latitude: coords.latitude,
        longitude: coords.longitude,
        remarks: event.remarks,
      );
      ActiveSessionPayload? synced;
      try {
        synced = await _repository.getActiveSessionPayload();
      } catch (_) {}
      final updatedList = state.sessions
          .map((s) => s.id == closed.id ? closed : s)
          .toList();
      emit(state.copyWith(
        isSubmitting: false,
        clearActiveSession: synced?.session == null,
        activeSession: synced?.session,
        lastCompletedSession: closed,
        activityLog: synced?.activityLog ?? state.activityLog,
        weeklyProgress: synced?.weeklyProgress ?? state.weeklyProgress,
        sessions: updatedList,
        successMessage:
            'Punched out · Total ${closed.totalPUnits ?? 0} P-units.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onStartBreak(
    StartBreakRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state.isSubmitting || state.activeSession == null) return;
    emit(state.copyWith(isSubmitting: true));
    try {
      await _repository.startBreak(
        sessionId: state.activeSession!.id,
        breakType: event.breakType,
        remarks: event.remarks,
      );
      final synced = await _repository.getActiveSessionPayload();
      emit(state.copyWith(
        isSubmitting: false,
        activeSession: synced.session,
        activityLog: synced.activityLog,
        weeklyProgress: synced.weeklyProgress,
        successMessage: 'Break started.',
      ));
    } catch (e) {
      if (e is ServerException && e.errorCode == 'ACTIVE_BREAK_EXISTS') {
        try {
          final synced = await _repository.getActiveSessionPayload();
          emit(state.copyWith(
            isSubmitting: false,
            activeSession: synced.session,
            activityLog: synced.activityLog,
            weeklyProgress: synced.weeklyProgress,
            errorMessage: _formatError(e),
          ));
          return;
        } catch (_) {}
      }
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onEndBreak(
    EndBreakRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state.isSubmitting || state.activeSession == null) return;
    final activeBreak = state.activeSession!.activeBreak;
    emit(state.copyWith(isSubmitting: true));
    try {
      final ended = await _repository.endBreak(
        breakId: activeBreak?.id,
        sessionId: state.activeSession!.id,
        remarks: event.remarks,
      );
      final synced = await _repository.getActiveSessionPayload();
      emit(state.copyWith(
        isSubmitting: false,
        activeSession: synced.session,
        activityLog: synced.activityLog,
        weeklyProgress: synced.weeklyProgress,
        successMessage:
            'Break ended (${ended.durationMins ?? 0} mins).',
      ));
    } catch (e) {
      if (e is ServerException && e.errorCode == 'NO_ACTIVE_BREAK') {
        try {
          final synced = await _repository.getActiveSessionPayload();
          emit(state.copyWith(
            isSubmitting: false,
            activeSession: synced.session,
            activityLog: synced.activityLog,
            weeklyProgress: synced.weeklyProgress,
            errorMessage: _formatError(e),
          ));
          return;
        } catch (_) {}
      }
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onLoadMoreSessions(
    LoadMoreSessionsRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    if (state.isLoadingMore ||
        !state.hasMoreSessions ||
        state.sessions.isEmpty) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true));
    try {
      final more = await _repository.getSessions(
        siteId: state.selectedSiteId,
        limit: 20,
        cursor: state.sessions.last.id,
      );
      emit(state.copyWith(
        isLoadingMore: false,
        sessions: [...state.sessions, ...more],
        hasMoreSessions: more.length >= 20,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onLoadDailySummary(
    LoadDailySummaryRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      final summary = await _repository.getDailySummary(
        siteId: event.siteId,
        businessDate: event.businessDate,
      );
      emit(state.copyWith(isLoading: false, dailySummary: summary));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onRegularizeSession(
    RegularizeSessionRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.regularizeSession(
        sessionId: event.sessionId,
        punchInAt: event.punchInAt,
        punchOutAt: event.punchOutAt,
        remarks: event.remarks,
      );
      final updatedList = state.sessions
          .map((s) => s.id == updated.id ? updated : s)
          .toList();
      emit(state.copyWith(
        isSubmitting: false,
        sessions: updatedList,
        successMessage: 'Session regularized successfully.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onLoadTvtSessions(
    LoadTvtSessionsRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      final list = await _repository.getTvtSessions(
        siteId: event.siteId,
        businessDate: event.businessDate,
      );
      emit(state.copyWith(isLoading: false, tvtSessions: list));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onCreateTvt(
    CreateTvtRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final created = await _repository.createTvtSession(
        siteId: event.siteId,
        topic: event.topic,
        remarks: event.remarks,
      );
      emit(state.copyWith(
        isSubmitting: false,
        tvtSessions: [created, ...state.tvtSessions],
        successMessage: 'TVT briefing recorded.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onRefreshActiveSession(
    RefreshActiveSessionRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    try {
      final synced = await _repository.getActiveSessionPayload();
      emit(state.copyWith(
        activeSession: synced.session,
        clearActiveSession: synced.session == null,
        activityLog: synced.activityLog,
        weeklyProgress: synced.weeklyProgress,
        isDelayedClockIn: synced.isDelayedClockIn,
        scheduledClockInAt: synced.scheduledClockInAt,
        targetWorkDurationMins: synced.targetWorkDurationMins,
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: _formatError(e)));
    }
  }

  Future<void> _onLoadMusterRoll(
    LoadMusterRollRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    if (event.employeeId.isEmpty) return;
    emit(state.copyWith(isLoadingMusterRoll: true));
    try {
      final y = event.year.toString();
      final m = event.month.toString().padLeft(2, '0');
      final lastDay = DateTime(event.year, event.month + 1, 0).day;
      final musterDate = '$y-$m-15';
      final fromDate = '$y-$m-01';
      final toDate = '$y-$m-${lastDay.toString().padLeft(2, '0')}';

      final musterFuture = _repository.getMusterRoll(
        employeeId: event.employeeId,
        period: 'MONTHLY',
        date: musterDate,
      );
      final leavesFuture = _repository.getApprovedLeaves(
        employeeId: event.employeeId,
        from: fromDate,
        to: toDate,
        limit: 100,
      );

      final muster = await musterFuture;
      List<LeaveRequestItem> leaves = const [];
      try {
        leaves = await leavesFuture;
      } catch (_) {}

      emit(state.copyWith(
        isLoadingMusterRoll: false,
        musterRoll: muster,
        approvedLeaves: leaves,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingMusterRoll: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onLoadSessionDetail(
    LoadSessionDetailRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(
      isLoadingSessionDetail: true,
      clearSelectedSessionDetail: true,
    ));
    try {
      AttendanceSession? detail;
      if (event.sessionId != null && event.sessionId!.isNotEmpty) {
        detail = await _repository.getSessionById(event.sessionId!);
      } else if (event.employeeId != null &&
          event.employeeId!.isNotEmpty &&
          event.businessDate != null &&
          event.businessDate!.isNotEmpty) {
        final list = await _repository.getSessions(
          employeeId: event.employeeId,
          businessDate: event.businessDate,
          limit: 1,
        );
        detail = list.isNotEmpty ? list.first : null;
      }
      emit(state.copyWith(
        isLoadingSessionDetail: false,
        selectedSessionDetail: detail,
        clearSelectedSessionDetail: detail == null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingSessionDetail: false,
        errorMessage: _formatError(e),
      ));
    }
  }
}
