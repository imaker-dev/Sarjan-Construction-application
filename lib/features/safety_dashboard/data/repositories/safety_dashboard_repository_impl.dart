import 'dart:convert';

import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/attendance_overview.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_alert.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_dashboard_api_models.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_filter.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_metrics.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/today_activity.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/repositories/safety_dashboard_repository.dart';

/// Exclusively uses the dedicated Safety Department Dashboard APIs
/// (`/api/v1/safety/dashboard/*`) documented in SAFETY-DASHBOARD-API.md.
/// Never reads operational lists from other screens.
class SafetyDashboardRepositoryImpl implements SafetyDashboardRepository {
  final ApiClient? _injectedApiClient;
  final Set<String> _resolvedAlertIds = <String>{};
  final Map<String, bool> _toggledActivityStates = <String, bool>{};

  SafetyDashboardRepositoryImpl({ApiClient? apiClient})
      : _injectedApiClient = apiClient;

  ApiClient? get _apiClient {
    if (_injectedApiClient != null) return _injectedApiClient;
    try {
      return ServiceLocator.instance.get<ApiClient>();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _safeGetMap(
    ApiClient client,
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final res = await client.get(path, queryParameters: queryParameters);
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return null;
  }

  int _readInt(dynamic value, [List<String> keys = const ['count', 'value', 'total', 'open']]) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is Map<String, dynamic>) {
      if (value['available'] == false) return 0;
      for (final k in keys) {
        final v = value[k];
        if (v is num) return v.toInt();
        if (v is String) {
          final parsed = int.tryParse(v);
          if (parsed != null) return parsed;
        }
      }
    }
    return 0;
  }

  int? _readNullableInt(dynamic value, [List<String> keys = const ['count', 'value', 'total', 'open']]) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    if (value is Map<String, dynamic>) {
      if (value['available'] == false) return null;
      for (final k in keys) {
        final v = value[k];
        if (v is num) return v.toInt();
        if (v is String) {
          final parsed = int.tryParse(v);
          if (parsed != null) return parsed;
        }
      }
    }
    return null;
  }

  double? _readNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    if (value is Map<String, dynamic>) {
      final v = value['value'];
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
    }
    return null;
  }

  int _sumByStatus(dynamic byStatus, {Set<String> exclude = const {}}) {
    if (byStatus is! Map<String, dynamic>) return 0;
    var sum = 0;
    for (final entry in byStatus.entries) {
      if (exclude.contains(entry.key.toUpperCase())) continue;
      sum += _readInt(entry.value);
    }
    return sum;
  }

  bool _isAvailable(Map<String, dynamic>? section) {
    if (section == null) return false;
    final avail = section['available'];
    if (avail is bool) return avail;
    if (avail is Map<String, dynamic> && avail['available'] == false) {
      return false;
    }
    return true;
  }

  List<DashboardSiteOption> _parseSites(Map<String, dynamic>? filterOptions) {
    if (filterOptions == null) return const [];
    final raw = filterOptions['sites'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(DashboardSiteOption.fromJson)
        .where((s) => s.id.isNotEmpty)
        .toList();
  }

  @override
  Future<SafetyDashboardBundle> getDashboardBundle(
    SafetyFilterState filter, {
    String? siteId,
    void Function(SafetyDashboardBundle partial)? onProgress,
  }) async {
    final client = _apiClient;
    if (client == null) return const SafetyDashboardBundle();

    // Step 1: Resolve authorized sites from /safety/dashboard/filter-options.
    final filterOpts =
        await _safeGetMap(client, AppUrls.safetyDashboardFilterOptions);
    final sites = _parseSites(filterOpts);

    DashboardSiteOption? selectedSite;
    if (siteId != null && siteId.isNotEmpty) {
      for (final s in sites) {
        if (s.id == siteId) {
          selectedSite = s;
          break;
        }
      }
    } else if (filter.site.isNotEmpty) {
      for (final s in sites) {
        if (s.name == filter.site || s.code == filter.site) {
          selectedSite = s;
          break;
        }
      }
    }
    selectedSite ??= sites.isNotEmpty ? sites.first : null;

    var bundle = SafetyDashboardBundle(
      availableSites: sites,
      selectedSite: selectedSite,
      sitesLoaded: true,
    );
    onProgress?.call(bundle);

    final query = <String, dynamic>{
      if (selectedSite != null && selectedSite.id.isNotEmpty)
        'siteId': selectedSite.id,
    };

    void updateAndNotify(SafetyDashboardBundle next) {
      bundle = next;
      onProgress?.call(bundle);
    }

    // Step 2: Fetch each dashboard aggregate endpoint concurrently and emit
    // each section immediately as soon as its own response arrives. Each
    // section flips its `*Loaded` flag even if the endpoint fails so no card
    // stays stuck shimmering.
    final futures = <Future<void>>[
      _safeGetMap(
        client,
        AppUrls.safetyDashboardOverview,
        queryParameters: query,
      ).then((overviewJson) {
        if (overviewJson == null) {
          updateAndNotify(bundle.copyWith(overviewLoaded: true));
          return;
        }
        final overview = SafetyDashboardOverviewData.fromJson(overviewJson);
        updateAndNotify(
          bundle.copyWith(
            overview: overview,
            overviewLoaded: true,
            openHazardsCount: overview.hazardsOpen.value,
            capaOverdueCount: overview.capaOverdue.value,
            safetyInspectionsOpen: overview.safetyInspectionsOpen.value,
            machinePoolOpen: overview.machineInspectionsForSafety.value,
            safetyEmployeesCount: bundle.safetyEmployeesCount > 0
                ? bundle.safetyEmployeesCount
                : overview.safetyEmployees.value,
            registeredLabour: bundle.registeredLabour > 0
                ? bundle.registeredLabour
                : overview.labourAtSites.value,
          ),
        );
      }),
      _safeGetMap(
        client,
        AppUrls.safetyDashboardWorkforce,
        queryParameters: query,
      ).then((workforceJson) {
        if (workforceJson == null) {
          updateAndNotify(bundle.copyWith(workforceLoaded: true));
          return;
        }
        final membersMap = workforceJson['members'] is Map<String, dynamic>
            ? workforceJson['members'] as Map<String, dynamic>
            : null;
        final attendanceMap =
            workforceJson['attendance'] is Map<String, dynamic>
                ? workforceJson['attendance'] as Map<String, dynamic>
                : null;
        final leaveMap = workforceJson['leave'] is Map<String, dynamic>
            ? workforceJson['leave'] as Map<String, dynamic>
            : null;
        final safetyEmpCount = _readInt(
          membersMap?['total'] ??
              workforceJson['safetyEmployees'] ??
              bundle.overview?.safetyEmployees.value ??
              0,
        );
        updateAndNotify(
          bundle.copyWith(
            workforceLoaded: true,
            safetyEmployeesCount: safetyEmpCount,
            clockedInCount: _readInt(attendanceMap?['clockedIn']),
            clockedOutCount: _readInt(attendanceMap?['clockedOut']),
            missingCheckoutCount: _readInt(attendanceMap?['missingCheckout']),
            noPunchCount: _readInt(attendanceMap?['noPunch']),
            leaveApprovedToday: _readInt(leaveMap?['approvedToday']),
            leavePendingRequests: _isAvailable(leaveMap)
                ? _readNullableInt(leaveMap?['pendingRequests'])
                : null,
          ),
        );
      }),
      _safeGetMap(
        client,
        AppUrls.safetyDashboardLabour,
        queryParameters: query,
      ).then((labourJson) {
        if (labourJson == null) {
          updateAndNotify(bundle.copyWith(labourLoaded: true));
          return;
        }
        final labourTotals = labourJson['totals'] is Map<String, dynamic>
            ? labourJson['totals'] as Map<String, dynamic>
            : null;
        final registeredLabour = _isAvailable(labourJson)
            ? _readInt(
                labourTotals?['registeredLabour'] ??
                    bundle.overview?.labourAtSites.value ??
                    0,
              )
            : (bundle.overview?.labourAtSites.value ?? 0);
        final onboardingPending = _isAvailable(labourJson)
            ? _readInt(labourTotals?['onboardingPending'])
            : 0;
        updateAndNotify(
          bundle.copyWith(
            labourLoaded: true,
            registeredLabour: registeredLabour,
            onboardingPending: onboardingPending,
          ),
        );
      }),
      _safeGetMap(
        client,
        AppUrls.safetyDashboardTvt,
        queryParameters: query,
      ).then((tvtJson) {
        if (tvtJson == null) {
          updateAndNotify(bundle.copyWith(tvtLoaded: true));
          return;
        }
        final tvtAvailable = _isAvailable(tvtJson);
        final tvtReason =
            tvtJson['reason']?.toString() ??
            (tvtJson['available'] is Map<String, dynamic>
                ? (tvtJson['available'] as Map<String, dynamic>)['reason']
                      ?.toString()
                : null);
        final tvtRate = tvtAvailable
            ? _readNullableDouble(
                tvtJson['attendanceRate'] ??
                    (tvtJson['roster'] is Map<String, dynamic>
                        ? (tvtJson['roster']
                              as Map<String, dynamic>)['attendanceRate']
                        : null),
              )
            : null;
        final tvtSessionsMap = tvtJson['sessions'] is Map<String, dynamic>
            ? tvtJson['sessions'] as Map<String, dynamic>
            : null;
        final tvtSessionsCount = tvtAvailable
            ? _readNullableInt(
                tvtSessionsMap?['total'] ??
                    tvtJson['sessionsToday'] ??
                    bundle.overview?.tvtToday.value,
              )
            : null;
        final tvtCurrentLabel = tvtSessionsCount != null
            ? '$tvtSessionsCount TBT session(s) today'
            : null;
        updateAndNotify(
          bundle.copyWith(
            tvtLoaded: true,
            tvtAttendanceRate: tvtRate,
            tvtCurrentLabel: tvtCurrentLabel,
            tvtAvailable: tvtAvailable,
            tvtUnavailableReason: tvtReason,
          ),
        );
      }),
      _safeGetMap(
        client,
        AppUrls.safetyDashboardHazards,
        queryParameters: query,
      ).then((hazardsJson) {
        if (hazardsJson == null) {
          updateAndNotify(bundle.copyWith(hazardsLoaded: true));
          return;
        }
        final hazardsMap = hazardsJson['hazards'] is Map<String, dynamic>
            ? hazardsJson['hazards'] as Map<String, dynamic>
            : hazardsJson;
        final capaMap = hazardsJson['capa'] is Map<String, dynamic>
            ? hazardsJson['capa'] as Map<String, dynamic>
            : (hazardsJson['correctiveActions'] is Map<String, dynamic>
                  ? hazardsJson['correctiveActions'] as Map<String, dynamic>
                  : null);
        final incidentsMap = hazardsJson['incidents'] is Map<String, dynamic>
            ? hazardsJson['incidents'] as Map<String, dynamic>
            : null;

        final openHazardsFromMap = _sumByStatus(
          hazardsMap['byStatus'],
          exclude: const {'CLOSED', 'MITIGATED'},
        );
        final openHazards =
            bundle.overview?.hazardsOpen.value ??
            (openHazardsFromMap > 0
                ? openHazardsFromMap
                : _readInt(hazardsMap['open'] ?? hazardsMap['totalOpen']));
        final capaOverdue =
            bundle.overview?.capaOverdue.value ?? _readInt(capaMap?['overdue']);
        final openIncidents = _isAvailable(incidentsMap)
            ? (_sumByStatus(
                        incidentsMap?['byStatus'],
                        exclude: const {'CLOSED', 'RESOLVED'},
                      ) >
                      0
                  ? _sumByStatus(
                      incidentsMap?['byStatus'],
                      exclude: const {'CLOSED', 'RESOLVED'},
                    )
                  : _readInt(incidentsMap?['open'] ?? incidentsMap?['total']))
            : 0;
        updateAndNotify(
          bundle.copyWith(
            hazardsLoaded: true,
            openHazardsCount: openHazards,
            openIncidentsCount: openIncidents,
            capaOverdueCount: capaOverdue,
          ),
        );
      }),
      _safeGetMap(
        client,
        AppUrls.safetyDashboardInspections,
        queryParameters: query,
      ).then((inspectionsJson) {
        if (inspectionsJson == null) {
          updateAndNotify(bundle.copyWith(inspectionsLoaded: true));
          return;
        }
        final safetyInspMap =
            inspectionsJson['safetyInspections'] is Map<String, dynamic>
            ? inspectionsJson['safetyInspections'] as Map<String, dynamic>
            : null;
        final machTasksMap =
            inspectionsJson['machineryTasks'] is Map<String, dynamic>
            ? inspectionsJson['machineryTasks'] as Map<String, dynamic>
            : null;
        final holdsMap =
            inspectionsJson['machineSafetyHolds'] is Map<String, dynamic>
            ? inspectionsJson['machineSafetyHolds'] as Map<String, dynamic>
            : null;
        final safetyInspOpen =
            bundle.overview?.safetyInspectionsOpen.value ??
            _readInt(safetyInspMap?['open'] ?? safetyInspMap?['scheduledToday']);
        final machPoolOpen =
            bundle.overview?.machineInspectionsForSafety.value ??
            _readInt(machTasksMap?['assignedToMe']) +
                _readInt(machTasksMap?['poolOpen']);
        final holdsCount = _readInt(holdsMap?['count']);
        updateAndNotify(
          bundle.copyWith(
            inspectionsLoaded: true,
            safetyInspectionsOpen: safetyInspOpen,
            machinePoolOpen: machPoolOpen,
            machineSafetyHolds: holdsCount,
          ),
        );
      }),
      _safeGetMap(
        client,
        AppUrls.safetyDashboardActions,
        queryParameters: {...query, 'limit': 10},
      ).then((actionsJson) {
        if (actionsJson == null) {
          updateAndNotify(bundle.copyWith(actionsLoaded: true));
          return;
        }
        final rawActions = actionsJson['items'];
        final actions = rawActions is List
            ? rawActions
                  .whereType<Map<String, dynamic>>()
                  .map(DashboardActionItem.fromJson)
                  .toList()
            : const <DashboardActionItem>[];
        updateAndNotify(bundle.copyWith(actionsLoaded: true, actions: actions));
      }),
      _safeGetMap(
        client,
        AppUrls.safetyDashboardActivity,
        queryParameters: {...query, 'limit': 10},
      ).then((activityJson) {
        if (activityJson == null) {
          updateAndNotify(bundle.copyWith(activityLoaded: true));
          return;
        }
        final rawActivity = activityJson['items'];
        final recentActivity = rawActivity is List
            ? rawActivity
                  .whereType<Map<String, dynamic>>()
                  .map(DashboardActivityItem.fromJson)
                  .toList()
            : const <DashboardActivityItem>[];
        updateAndNotify(
          bundle.copyWith(activityLoaded: true, recentActivity: recentActivity),
        );
      }),
      _safeGetMap(
        client,
        AppUrls.safetyDashboardUpcoming,
        queryParameters: {...query, 'limit': 10},
      ).then((upcomingJson) {
        if (upcomingJson == null) {
          updateAndNotify(bundle.copyWith(upcomingLoaded: true));
          return;
        }
        final rawUpcoming =
            upcomingJson['items'] ??
            upcomingJson['upcoming'] ??
            upcomingJson['data'];
        final upcoming = rawUpcoming is List
            ? rawUpcoming
                  .whereType<Map<String, dynamic>>()
                  .map(DashboardActionItem.fromJson)
                  .toList()
            : const <DashboardActionItem>[];
        updateAndNotify(
          bundle.copyWith(upcomingLoaded: true, upcoming: upcoming),
        );
      }),
    ];

    await Future.wait(futures);
    return bundle;
  }

  @override
  Future<({String project, String site})> getSiteHeader(
    SafetyFilterState filter,
  ) async {
    final client = _apiClient;
    if (client == null) {
      return (project: filter.project, site: filter.site);
    }
    final filterOpts =
        await _safeGetMap(client, AppUrls.safetyDashboardFilterOptions);
    final sites = _parseSites(filterOpts);
    if (sites.isEmpty) return (project: filter.project, site: filter.site);
    final s = sites.first;
    return (
      project: s.projectName?.isNotEmpty == true ? s.projectName! : s.code,
      site: s.name.isNotEmpty ? s.name : s.code,
    );
  }

  @override
  Future<SafetyMetrics> getMetrics(SafetyFilterState filter) async {
    final bundle = await getDashboardBundle(filter);
    return SafetyMetrics(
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
  }

  @override
  Future<AttendanceOverview> getAttendanceOverview(
    SafetyFilterState filter,
  ) async {
    final bundle = await getDashboardBundle(filter);
    return AttendanceOverview(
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
  }

  @override
  Future<List<SafetyAlert>> getAlerts(SafetyFilterState filter) async {
    final bundle = await getDashboardBundle(filter);
    return bundle.actions
        .where((a) => !_resolvedAlertIds.contains(a.id))
        .map(
          (a) => SafetyAlert(
            id: a.id,
            category: SafetyAlertCategory.criticalHazard,
            title: a.title,
            description: a.subtitle ?? '',
            location: bundle.selectedSite?.name ?? '',
            severity: switch ((a.priority ?? '').toUpperCase()) {
              'CRITICAL' => AlertSeverity.critical,
              'HIGH' => AlertSeverity.high,
              'LOW' => AlertSeverity.low,
              _ => AlertSeverity.medium,
            },
            timeAgo: (a.dueAt ?? '').split('T').first,
            status: a.status ?? 'OPEN',
            actionLabel: a.type,
          ),
        )
        .toList();
  }

  @override
  Future<List<TodayActivity>> getTodayActivities(
    SafetyFilterState filter,
  ) async {
    final bundle = await getDashboardBundle(filter);
    return bundle.actions
        .map(
          (a) => TodayActivity(
            id: a.id,
            category: _mapCategory(a.type),
            title: a.title,
            subtitle: a.subtitle ?? a.status ?? '',
            time: (a.dueAt ?? '').split('T').first,
            location: bundle.selectedSite?.name ?? '',
            status: a.status ?? 'OPEN',
            isCompleted: _toggledActivityStates[a.id] ?? false,
          ),
        )
        .toList();
  }

  ActivityCategory _mapCategory(String type) {
    final t = type.toUpperCase();
    if (t.contains('TVT')) return ActivityCategory.toolboxTalk;
    if (t.contains('INSPECT')) return ActivityCategory.inspection;
    if (t.contains('TRAIN')) return ActivityCategory.training;
    if (t.contains('PERMIT')) return ActivityCategory.permitExpiry;
    return ActivityCategory.safetyTask;
  }

  @override
  Future<void> resolveAlert(String alertId) async {
    _resolvedAlertIds.add(alertId);
  }

  @override
  Future<void> toggleActivityCompletion(String activityId) async {
    _toggledActivityStates[activityId] =
        !(_toggledActivityStates[activityId] ?? false);
  }
}
