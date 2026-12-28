import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/attendance_overview.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_alert.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_filter.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/safety_metrics.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/today_activity.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/repositories/safety_dashboard_repository.dart';

class SafetyDashboardRepositoryImpl implements SafetyDashboardRepository {
  final ApiClient? _injectedApiClient;
  final Set<String> _resolvedAlertIds = <String>{};
  final Map<String, bool> _toggledActivityStates = <String, bool>{};
  ({String? siteId, String siteName, String projectName})? _cachedSite;
  String? _cachedSiteFilterName;
  Future<({String? siteId, String siteName, String projectName})>?
      _inFlightSiteLookup;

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

  List<Map<String, dynamic>> _extractItems(dynamic decoded) {
    if (decoded is List<dynamic>) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    if (decoded is Map<String, dynamic>) {
      final raw = decoded['items'] ?? decoded['data'] ?? decoded['results'];
      if (raw is List<dynamic>) {
        return raw.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const [];
  }

  Future<({String? siteId, String siteName, String projectName})>
      _resolveActiveSite(SafetyFilterState filter) async {
    if (_cachedSite != null && _cachedSiteFilterName == filter.site) {
      return _cachedSite!;
    }
    if (_inFlightSiteLookup != null && _cachedSiteFilterName == filter.site) {
      return _inFlightSiteLookup!;
    }

    final client = _apiClient;
    if (client == null) {
      return (siteId: null, siteName: filter.site, projectName: filter.project);
    }

    _cachedSiteFilterName = filter.site;
    _inFlightSiteLookup = () async {
      try {
        final res = await client.get(AppUrls.sites);
        final sites = _extractItems(jsonDecode(res.body));
        if (sites.isEmpty) {
          return (
            siteId: null,
            siteName: filter.site,
            projectName: filter.project,
          );
        }
        Map<String, dynamic> chosen = sites.first;
        if (filter.site.isNotEmpty) {
          for (final s in sites) {
            final name = (s['name'] ?? '').toString();
            if (name == filter.site) {
              chosen = s;
              break;
            }
          }
        }
        final siteId = chosen['id']?.toString();
        final siteName = (chosen['name'] ?? chosen['code'] ?? '').toString();
        final projectMap = chosen['project'] is Map<String, dynamic>
            ? chosen['project'] as Map<String, dynamic>
            : null;
        final projectName = (projectMap?['name'] ??
                chosen['projectName'] ??
                chosen['code'] ??
                '')
            .toString();
        final resolved = (
          siteId: siteId,
          siteName: siteName,
          projectName: projectName,
        );
        _cachedSite = resolved;
        return resolved;
      } catch (_) {
        return (
          siteId: null,
          siteName: filter.site,
          projectName: filter.project,
        );
      } finally {
        _inFlightSiteLookup = null;
      }
    }();
    return _inFlightSiteLookup!;
  }

  @override
  Future<({String project, String site})> getSiteHeader(
    SafetyFilterState filter,
  ) async {
    final resolved = await _resolveActiveSite(filter);
    return (project: resolved.projectName, site: resolved.siteName);
  }

  @override
  Future<SafetyMetrics> getMetrics(SafetyFilterState filter) async {
    final client = _apiClient;
    if (client == null) {
      return const SafetyMetrics(
        totalLabour: 0,
        labourPresent: 0,
        labourAbsent: 0,
        pendingOnboarding: 0,
        safetyIncidents: 0,
        openHazards: 0,
        pendingInspections: 0,
        ppeCompliance: 0,
        expiredDocuments: 0,
        pendingActions: 0,
      );
    }

    final site = await _resolveActiveSite(filter);
    final siteQuery = site.siteId != null ? '&siteId=${site.siteId}' : '';

    int totalLabour = 0;
    int presentToday = 0;
    int absentToday = 0;
    int pendingOnboarding = 0;
    int openHazards = 0;
    int expiredDocuments = 0;
    int pendingActions = 0;

    await Future.wait([
      () async {
        try {
          final res = await client.get(
            '${AppUrls.labours}?status=ACTIVE&limit=1$siteQuery',
          );
          final decoded = jsonDecode(res.body);
          if (decoded is Map<String, dynamic>) {
            final summary = decoded['summary'] as Map<String, dynamic>?;
            if (summary != null) {
              totalLabour =
                  (summary['activeLabour'] ?? summary['totalLabour'] ?? 0)
                      as int;
              presentToday = (summary['presentToday'] ?? 0) as int;
              absentToday = (summary['absentToday'] ?? 0) as int;
            }
          }
        } catch (_) {}
      }(),
      () async {
        try {
          final res = await client.get(
            '${AppUrls.labours}?status=ACTIVE&onlyIncomplete=true&limit=1$siteQuery',
          );
          final decoded = jsonDecode(res.body);
          if (decoded is Map<String, dynamic>) {
            final pagination = decoded['pagination'] as Map<String, dynamic>?;
            pendingOnboarding = (pagination?['total'] ??
                    _extractItems(decoded).length) as int;
          }
        } catch (_) {}
      }(),
      () async {
        try {
          final res = await client.get(
            '${AppUrls.safetyHazards}?limit=50$siteQuery',
          );
          final items = _extractItems(jsonDecode(res.body));
          openHazards = items
              .where((h) =>
                  (h['status'] ?? '').toString().toUpperCase() != 'CLOSED')
              .length;
          pendingActions = items
              .where((h) {
                final st = (h['status'] ?? '').toString().toUpperCase();
                return st == 'OPEN' || st == 'RETURNED' || st == 'ACCEPTED';
              })
              .length;
        } catch (_) {}
      }(),
      if (site.siteId != null)
        () async {
          try {
            final res = await client.get(
              '${AppUrls.sites}/${site.siteId}/documents',
            );
            final items = _extractItems(jsonDecode(res.body));
            expiredDocuments = items
                .where((d) {
                  final ls = (d['linkStatus'] ?? '').toString().toUpperCase();
                  return ls == 'SUPERSEDED' || ls == 'VOID';
                })
                .length;
          } catch (_) {}
        }(),
    ]);

    final ppeCompliance = totalLabour > 0
        ? ((totalLabour - pendingOnboarding).clamp(0, totalLabour) /
                totalLabour) *
            100.0
        : 0.0;

    return SafetyMetrics(
      totalLabour: totalLabour,
      labourPresent: presentToday,
      labourAbsent: absentToday,
      pendingOnboarding: pendingOnboarding,
      safetyIncidents: 0,
      openHazards: openHazards,
      pendingInspections: 0,
      ppeCompliance: double.parse(ppeCompliance.toStringAsFixed(1)),
      expiredDocuments: expiredDocuments,
      pendingActions: pendingActions,
    );
  }

  @override
  Future<AttendanceOverview> getAttendanceOverview(
    SafetyFilterState filter,
  ) async {
    final client = _apiClient;
    if (client == null) {
      return const AttendanceOverview(
        totalActiveLabour: 0,
        attendanceCompleted: 0,
        attendanceNotRecorded: 0,
        currentSession: '',
        sessionStatus: '',
        missingCheckoutRecords: 0,
        departmentBreakdown: {},
      );
    }

    final site = await _resolveActiveSite(filter);
    final siteQuery = site.siteId != null ? '&siteId=${site.siteId}' : '';

    int totalActive = 0;
    int presentToday = 0;
    int absentToday = 0;
    String currentSession = '';
    String sessionStatus = '';
    int missingCheckout = 0;
    final breakdown = <String, int>{};

    await Future.wait([
      () async {
        try {
          final res = await client.get(
            '${AppUrls.labours}?status=ACTIVE&limit=50$siteQuery',
          );
          final decoded = jsonDecode(res.body);
          if (decoded is Map<String, dynamic>) {
            final summary = decoded['summary'] as Map<String, dynamic>?;
            if (summary != null) {
              totalActive =
                  (summary['activeLabour'] ?? summary['totalLabour'] ?? 0)
                      as int;
              presentToday = (summary['presentToday'] ?? 0) as int;
              absentToday = (summary['absentToday'] ?? 0) as int;
            }
          }
          final items = _extractItems(decoded);
          if (totalActive == 0 && items.isNotEmpty) {
            totalActive = items.length;
          }
          for (final item in items) {
            final dept = item['department'] is Map<String, dynamic>
                ? (item['department']['name'] ?? '').toString()
                : (item['tradeCategory'] ??
                        item['skillCategory'] ??
                        '')
                    .toString();
            if (dept.isNotEmpty) {
              breakdown[dept] = (breakdown[dept] ?? 0) + 1;
            }
          }
        } catch (_) {}
      }(),
      () async {
        try {
          final res = await client.get(
            '${AppUrls.tvtSessions}?limit=5$siteQuery',
          );
          final items = _extractItems(jsonDecode(res.body));
          if (items.isNotEmpty) {
            final openSession = items.firstWhere(
              (s) => (s['status'] ?? '').toString().toUpperCase() == 'OPEN',
              orElse: () => items.first,
            );
            currentSession =
                (openSession['title'] ?? openSession['topic'] ?? '').toString();
            sessionStatus = (openSession['status'] ?? '').toString();
          }
        } catch (_) {}
      }(),
      if (site.siteId != null)
        () async {
          try {
            final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
            final res = await client.get(
              '${AppUrls.attendanceDailySummary}?siteId=${site.siteId}&businessDate=$todayStr',
            );
            final decoded = jsonDecode(res.body);
            if (decoded is Map<String, dynamic>) {
              missingCheckout =
                  (decoded['openSessions'] ??
                          decoded['missingCheckoutCount'] ??
                          decoded['openSessionsCount'] ??
                          0) as int;
              final workers = (decoded['totalWorkers'] as num?)?.toInt() ?? 0;
              final completed =
                  (decoded['completedSessions'] as num?)?.toInt() ?? 0;
              if (totalActive == 0 && workers > 0) {
                totalActive = workers;
              }
              if (presentToday == 0 && (completed > 0 || missingCheckout > 0)) {
                presentToday = completed + missingCheckout;
                if (totalActive >= presentToday) {
                  absentToday = totalActive - presentToday;
                }
              }
            }
          } catch (_) {}
        }(),
    ]);

    return AttendanceOverview(
      totalActiveLabour: totalActive,
      attendanceCompleted: presentToday,
      attendanceNotRecorded: absentToday,
      currentSession: currentSession,
      sessionStatus: sessionStatus,
      missingCheckoutRecords: missingCheckout,
      departmentBreakdown: breakdown,
    );
  }

  @override
  Future<List<SafetyAlert>> getAlerts(SafetyFilterState filter) async {
    final client = _apiClient;
    if (client == null) return const [];

    final site = await _resolveActiveSite(filter);
    final siteQuery = site.siteId != null ? '&siteId=${site.siteId}' : '';
    final alerts = <SafetyAlert>[];

    await Future.wait([
      () async {
        try {
          final res = await client.get(
            '${AppUrls.safetyHazards}?limit=20$siteQuery',
          );
          final items = _extractItems(jsonDecode(res.body));
          for (final h in items) {
            final id = (h['id'] ?? '').toString();
            final status = (h['status'] ?? '').toString().toUpperCase();
            if (status == 'CLOSED' || _resolvedAlertIds.contains(id)) continue;
            final sevRaw = (h['severity'] ?? 'MEDIUM').toString().toUpperCase();
            final severity = switch (sevRaw) {
              'CRITICAL' => AlertSeverity.critical,
              'HIGH' => AlertSeverity.high,
              'LOW' => AlertSeverity.low,
              _ => AlertSeverity.medium,
            };
            alerts.add(
              SafetyAlert(
                id: id,
                category: SafetyAlertCategory.criticalHazard,
                title: (h['title'] ?? h['code'] ?? '').toString(),
                description: (h['description'] ?? '').toString(),
                location: (h['location'] ?? '').toString(),
                severity: severity,
                timeAgo: (h['createdAt'] ?? '').toString().split('T').first,
                status: status,
                actionLabel: (h['code'] ?? status).toString(),
              ),
            );
          }
        } catch (_) {}
      }(),
    ]);

    if (filter.severity != 'All') {
      return alerts
          .where(
            (a) => a.severity.label.toLowerCase() == filter.severity.toLowerCase(),
          )
          .toList();
    }
    return alerts;
  }

  @override
  Future<List<TodayActivity>> getTodayActivities(
    SafetyFilterState filter,
  ) async {
    final client = _apiClient;
    if (client == null) return const [];

    final site = await _resolveActiveSite(filter);
    final siteQuery = site.siteId != null ? '&siteId=${site.siteId}' : '';
    final activities = <TodayActivity>[];

    await Future.wait([
      () async {
        try {
          final res = await client.get(
            '${AppUrls.tvtSessions}?limit=20$siteQuery',
          );
          final items = _extractItems(jsonDecode(res.body));
          for (final s in items) {
            final id = (s['id'] ?? '').toString();
            final status = (s['status'] ?? '').toString().toUpperCase();
            final completed =
                _toggledActivityStates[id] ?? (status == 'CLOSED');
            activities.add(
              TodayActivity(
                id: id,
                category: ActivityCategory.toolboxTalk,
                title: (s['title'] ?? s['topic'] ?? '').toString(),
                subtitle: (s['notes'] ?? s['status'] ?? '').toString(),
                time: (s['scheduledAt'] ?? s['createdAt'] ?? '')
                    .toString()
                    .split('T')
                    .first,
                location: site.siteName,
                status: status,
                attendeesCount: (s['presentCount'] as num?)?.toInt(),
                isCompleted: completed,
              ),
            );
          }
        } catch (_) {}
      }(),
    ]);

    return activities;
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
