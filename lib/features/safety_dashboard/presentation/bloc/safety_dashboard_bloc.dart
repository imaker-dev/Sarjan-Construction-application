import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/attendance_overview.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_dashboard_api_models.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_filter.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_metrics.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/today_activity.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/repositories/safety_dashboard_repository.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_event.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_state.dart';

class SafetyDashboardBloc
    extends Bloc<SafetyDashboardEvent, SafetyDashboardState> {
  final SafetyDashboardRepository _repository;
  bool _isFetching = false;
  int _requestSeq = 0;

  SafetyDashboardBloc({required SafetyDashboardRepository repository})
      : _repository = repository,
        super(const SafetyDashboardState()) {
    on<LoadSafetyDashboard>(_onLoad);
    on<RefreshSafetyDashboard>(_onRefresh);
    on<SelectDashboardSite>(_onSelectSite);
    on<SafetyFilterUpdated>(_onFilterUpdated);
    on<ResetSafetyFilters>(_onResetFilters);
    on<ResolveAlertEvent>(_onResolveAlert);
    on<ToggleActivityEvent>(_onToggleActivity);
  }

  void _emitBundle(
    Emitter<SafetyDashboardState> emit,
    SafetyDashboardBundle bundle, {
    required SafetyFilterState filter,
    required SafetyDashboardStatus status,
    String? siteId,
    bool clearActionMessage = false,
  }) {
    final selected = bundle.selectedSite;
    final nextFilter = selected != null
        ? filter.copyWith(
            project: selected.projectName?.isNotEmpty == true
                ? selected.projectName!
                : selected.code,
            site: selected.name.isNotEmpty ? selected.name : selected.code,
          )
        : filter;

    final metrics = SafetyMetrics(
      totalLabour: bundle.registeredLabour,
      labourPresent: bundle.clockedInCount + bundle.clockedOutCount,
      labourAbsent: bundle.noPunchCount,
      pendingOnboarding: bundle.onboardingPending,
      safetyIncidents: bundle.openIncidentsCount,
      openHazards: bundle.openHazardsCount,
      pendingInspections:
          bundle.safetyInspectionsOpen + bundle.machinePoolOpen,
      ppeCompliance: bundle.tvtAttendanceRate ?? 0,
      expiredDocuments:
          bundle.overview?.documentsPendingVerification.value ?? 0,
      pendingActions: bundle.capaOverdueCount,
    );

    final attendance = AttendanceOverview(
      totalActiveLabour: bundle.safetyEmployeesCount,
      attendanceCompleted: bundle.clockedInCount + bundle.clockedOutCount,
      attendanceNotRecorded: bundle.noPunchCount,
      currentSession: bundle.tvtCurrentLabel ?? '',
      sessionStatus: bundle.tvtAvailable ? 'ACTIVE' : '',
      missingCheckoutRecords: bundle.missingCheckoutCount,
      departmentBreakdown: {
        if (bundle.clockedInCount > 0) 'Clocked In': bundle.clockedInCount,
        if (bundle.clockedOutCount > 0) 'Clocked Out': bundle.clockedOutCount,
        if (bundle.leaveApprovedToday > 0)
          'On Leave': bundle.leaveApprovedToday,
      },
    );

    // Wait for /upcoming before switching activities list so cards never
    // flash /actions or "No upcoming activities" prematurely.
    final List<DashboardActionItem> upcomingSource = bundle.upcomingLoaded
        ? (bundle.upcoming.isNotEmpty ? bundle.upcoming : bundle.actions)
        : const [];
    final activities = upcomingSource
        .map(
          (a) => TodayActivity(
            id: a.id,
            category: _mapCategory(a.type),
            title: a.title,
            subtitle: a.subtitle ?? a.status ?? '',
            time: (a.dueAt ?? '').split('T').first,
            location: selected?.name ?? '',
            status: a.status ?? 'OPEN',
          ),
        )
        .toList();

    emit(state.copyWith(
      status: status,
      bundle: bundle,
      filter: nextFilter,
      selectedSiteId: selected?.id ?? siteId,
      metrics: metrics,
      attendanceOverview: attendance,
      activities: bundle.upcomingLoaded ? activities : state.activities,
      clearActionMessage: clearActionMessage,
    ));
  }

  Future<void> _fetchAndEmit(
    Emitter<SafetyDashboardState> emit, {
    required SafetyFilterState filter,
    String? siteId,
    required bool showLoading,
    bool resetSections = false,
    bool clearActionMessage = false,
  }) async {
    if (_isFetching && !showLoading) return;
    _isFetching = true;
    final seq = ++_requestSeq;
    if (showLoading) {
      final preservedSites = state.bundle?.availableSites ?? const [];
      final preservedSelected = siteId != null
          ? preservedSites.where((s) => s.id == siteId).firstOrNull
          : state.bundle?.selectedSite;
      emit(state.copyWith(
        status: SafetyDashboardStatus.loading,
        bundle: resetSections
            ? SafetyDashboardBundle(
                availableSites: preservedSites,
                selectedSite: preservedSelected,
                sitesLoaded: preservedSites.isNotEmpty,
              )
            : state.bundle,
        activities: resetSections ? const [] : state.activities,
      ));
    }
    try {
      final bundle = await _repository.getDashboardBundle(
        filter,
        siteId: siteId,
        onProgress: (partial) {
          if (seq != _requestSeq || emit.isDone) return;
          _emitBundle(
            emit,
            partial,
            filter: filter,
            status: showLoading
                ? SafetyDashboardStatus.loading
                : SafetyDashboardStatus.success,
            siteId: siteId,
            clearActionMessage: clearActionMessage,
          );
        },
      );
      if (seq != _requestSeq || emit.isDone) return;
      _emitBundle(
        emit,
        bundle,
        filter: filter,
        status: SafetyDashboardStatus.success,
        siteId: siteId,
        clearActionMessage: clearActionMessage,
      );
    } catch (e) {
      if (seq != _requestSeq || emit.isDone) return;
      emit(state.copyWith(
        status: state.bundle != null
            ? SafetyDashboardStatus.success
            : SafetyDashboardStatus.failure,
        errorMessage: 'Failed to load safety dashboard: $e',
      ));
    } finally {
      if (seq == _requestSeq) {
        _isFetching = false;
      }
    }
  }

  ActivityCategory _mapCategory(String type) {
    final t = type.toUpperCase();
    if (t.contains('TVT') || t.contains('TBT')) {
      return ActivityCategory.toolboxTalk;
    }
    if (t.contains('INSPECT')) return ActivityCategory.inspection;
    if (t.contains('TRAIN')) return ActivityCategory.training;
    if (t.contains('PERMIT') ||
        t.contains('DOCUMENT') ||
        t.contains('EXPIRY') ||
        t.contains('RECORD')) {
      return ActivityCategory.permitExpiry;
    }
    return ActivityCategory.safetyTask;
  }

  Future<void> _onLoad(
    LoadSafetyDashboard event,
    Emitter<SafetyDashboardState> emit,
  ) async {
    // Silent background refresh when cached dashboard data is already visible.
    await _fetchAndEmit(
      emit,
      filter: state.filter,
      siteId: state.selectedSiteId,
      showLoading: state.bundle == null,
    );
  }

  Future<void> _onRefresh(
    RefreshSafetyDashboard event,
    Emitter<SafetyDashboardState> emit,
  ) async {
    await _fetchAndEmit(
      emit,
      filter: state.filter,
      siteId: state.selectedSiteId,
      showLoading: false,
      clearActionMessage: true,
    );
  }

  Future<void> _onSelectSite(
    SelectDashboardSite event,
    Emitter<SafetyDashboardState> emit,
  ) async {
    await _fetchAndEmit(
      emit,
      filter: state.filter,
      siteId: event.siteId,
      showLoading: true,
      resetSections: true,
    );
  }

  Future<void> _onFilterUpdated(
    SafetyFilterUpdated event,
    Emitter<SafetyDashboardState> emit,
  ) async {
    await _fetchAndEmit(
      emit,
      filter: event.filter,
      siteId: state.selectedSiteId,
      showLoading: true,
    );
  }

  Future<void> _onResetFilters(
    ResetSafetyFilters event,
    Emitter<SafetyDashboardState> emit,
  ) async {
    final reset = SafetyFilterState(
      project: event.defaultProject,
      site: event.defaultSite,
      department: 'All',
      contractor: 'All',
      dateRange: 'Today',
      status: 'All',
      severity: 'All',
    );
    add(SafetyFilterUpdated(reset));
  }

  Future<void> _onResolveAlert(
    ResolveAlertEvent event,
    Emitter<SafetyDashboardState> emit,
  ) async {
    await _repository.resolveAlert(event.alertId);
    final alerts = await _repository.getAlerts(state.filter);
    emit(state.copyWith(
      alerts: alerts,
      actionSuccessMessage: 'Safety alert resolved and action logged.',
    ));
  }

  Future<void> _onToggleActivity(
    ToggleActivityEvent event,
    Emitter<SafetyDashboardState> emit,
  ) async {
    await _repository.toggleActivityCompletion(event.activityId);
    final activities = await _repository.getTodayActivities(state.filter);
    emit(state.copyWith(
      activities: activities,
    ));
  }
}
