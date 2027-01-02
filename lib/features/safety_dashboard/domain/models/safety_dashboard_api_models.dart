import 'package:equatable/equatable.dart';

/// Represents a single section or card value that may be restricted by RBAC.
/// Per SAFETY-DASHBOARD-API.md §7:
///   - available == true  => value is authoritative (0 means genuinely empty)
///   - available == false => restricted; UI shows reason instead of 0
class DashboardValue<T> extends Equatable {
  final bool available;
  final T? value;
  final String? reason;

  const DashboardValue.available(this.value)
      : available = true,
        reason = null;

  const DashboardValue.unavailable([this.reason])
      : available = false,
        value = null;

  @override
  List<Object?> get props => [available, value, reason];
}

class DashboardSiteOption extends Equatable {
  final String id;
  final String code;
  final String name;
  final String? projectId;
  final String? projectName;

  const DashboardSiteOption({
    required this.id,
    required this.code,
    required this.name,
    this.projectId,
    this.projectName,
  });

  factory DashboardSiteOption.fromJson(Map<String, dynamic> json) {
    final projectMap = json['project'] is Map<String, dynamic>
        ? json['project'] as Map<String, dynamic>
        : null;
    return DashboardSiteOption(
      id: (json['id'] ?? json['siteId'] ?? '').toString(),
      code: (json['code'] ?? json['siteCode'] ?? '').toString(),
      name: (json['name'] ?? json['siteName'] ?? '').toString(),
      projectId: (json['projectId'] ?? projectMap?['id'])?.toString(),
      projectName: (json['projectName'] ?? projectMap?['name'])?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, code, name, projectId, projectName];
}

class SafetyDashboardOverviewData extends Equatable {
  final String? generatedAt;
  final DashboardValue<int> safetyEmployees;
  final DashboardValue<int> labourAtSites;
  final DashboardValue<int> activeEngagements;
  final DashboardValue<int> tvtToday;
  final DashboardValue<int> hazardsOpen;
  final DashboardValue<int> hazardsCriticalOpen;
  final DashboardValue<int> capaOverdue;
  final DashboardValue<int> recordsPendingReview;
  final DashboardValue<int> documentsPendingVerification;
  final DashboardValue<int> machineInspectionsForSafety;
  final DashboardValue<int> safetyInspectionsOpen;

  const SafetyDashboardOverviewData({
    this.generatedAt,
    this.safetyEmployees = const DashboardValue.unavailable(),
    this.labourAtSites = const DashboardValue.unavailable(),
    this.activeEngagements = const DashboardValue.unavailable(),
    this.tvtToday = const DashboardValue.unavailable(),
    this.hazardsOpen = const DashboardValue.unavailable(),
    this.hazardsCriticalOpen = const DashboardValue.unavailable(),
    this.capaOverdue = const DashboardValue.unavailable(),
    this.recordsPendingReview = const DashboardValue.unavailable(),
    this.documentsPendingVerification = const DashboardValue.unavailable(),
    this.machineInspectionsForSafety = const DashboardValue.unavailable(),
    this.safetyInspectionsOpen = const DashboardValue.unavailable(),
  });

  static DashboardValue<int> _parseCard(dynamic raw, [List<String> keys = const ['value', 'count', 'total']]) {
    if (raw == null) return const DashboardValue.unavailable();
    if (raw is num) return DashboardValue.available(raw.toInt());
    if (raw is Map<String, dynamic>) {
      if (raw['available'] == false) {
        return DashboardValue.unavailable(raw['reason']?.toString());
      }
      for (final k in keys) {
        final v = raw[k];
        if (v is num) return DashboardValue.available(v.toInt());
        if (v is String) {
          final parsed = int.tryParse(v);
          if (parsed != null) return DashboardValue.available(parsed);
        }
      }
      // Handle nested tvtToday.sessions / expected / total objects
      for (final entry in raw.entries) {
        if (entry.key == 'available' ||
            entry.key == 'reason' ||
            entry.key == 'definition' ||
            entry.key == 'timeBasis') {
          continue;
        }
        if (entry.value is num) {
          return DashboardValue.available((entry.value as num).toInt());
        }
      }
      if (raw['value'] == null && raw['available'] == true) {
        return const DashboardValue.available(0);
      }
    }
    return const DashboardValue.unavailable();
  }

  factory SafetyDashboardOverviewData.fromJson(Map<String, dynamic> json) {
    final cards = json['cards'] is Map<String, dynamic>
        ? json['cards'] as Map<String, dynamic>
        : json;
    return SafetyDashboardOverviewData(
      generatedAt: json['generatedAt']?.toString(),
      safetyEmployees: _parseCard(cards['safetyEmployees']),
      labourAtSites: _parseCard(cards['labourAtSites']),
      activeEngagements: _parseCard(cards['activeEngagements']),
      tvtToday: _parseCard(
        cards['tvtToday'],
        const ['value', 'sessions', 'total', 'count', 'scheduled'],
      ),
      hazardsOpen: _parseCard(cards['hazardsOpen']),
      hazardsCriticalOpen: _parseCard(cards['hazardsCriticalOpen']),
      capaOverdue: _parseCard(cards['capaOverdue']),
      recordsPendingReview: _parseCard(cards['recordsPendingReview']),
      documentsPendingVerification:
          _parseCard(cards['documentsPendingVerification']),
      machineInspectionsForSafety:
          _parseCard(cards['machineInspectionsForSafety']),
      safetyInspectionsOpen: _parseCard(cards['safetyInspectionsOpen']),
    );
  }

  @override
  List<Object?> get props => [
        generatedAt,
        safetyEmployees,
        labourAtSites,
        activeEngagements,
        tvtToday,
        hazardsOpen,
        hazardsCriticalOpen,
        capaOverdue,
        recordsPendingReview,
        documentsPendingVerification,
        machineInspectionsForSafety,
        safetyInspectionsOpen,
      ];
}

class DashboardActionItem extends Equatable {
  final String id;
  final String type;
  final String title;
  final String? subtitle;
  final String? status;
  final String? priority;
  final String? siteId;
  final String? dueAt;

  const DashboardActionItem({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle,
    this.status,
    this.priority,
    this.siteId,
    this.dueAt,
  });

  factory DashboardActionItem.fromJson(Map<String, dynamic> json) {
    final type = (json['type'] ?? json['kind'] ?? 'ACTION').toString();
    final refId = (json['refId'] ?? json['id'] ?? '').toString();
    final rawTitle = json['title']?.toString().trim();
    final rawLabel = json['label']?.toString().trim();
    final label = (rawTitle != null && rawTitle.isNotEmpty)
        ? rawTitle
        : (rawLabel != null && rawLabel.isNotEmpty
            ? rawLabel
            : _humanize(type));
    final rawSubtitle =
        (json['subtitle'] ?? json['code'] ?? json['description'])
            ?.toString()
            .trim();
    final status = json['status']?.toString();
    final hints = json['hints'];
    final hintText = (hints is List && hints.isNotEmpty)
        ? hints.first.toString()
        : null;
    final subtitle = (rawSubtitle != null && rawSubtitle.isNotEmpty)
        ? rawSubtitle
        : [
            if (status != null && status.isNotEmpty) _humanize(status),
            if (hintText != null && hintText.isNotEmpty) _humanize(hintText),
          ].join(' • ');
    return DashboardActionItem(
      id: refId,
      type: type,
      title: label,
      subtitle: subtitle.isNotEmpty ? subtitle : null,
      status: status,
      priority: (json['priority'] ?? json['severity'])?.toString(),
      siteId: json['siteId']?.toString(),
      dueAt: (json['dueAt'] ?? json['dueDate'] ?? json['at'])?.toString(),
    );
  }

  static String _humanize(String raw) {
    return raw
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  @override
  List<Object?> get props =>
      [id, type, title, subtitle, status, priority, siteId, dueAt];
}

class DashboardActivityItem extends Equatable {
  final String type;
  final String refId;
  final String? siteId;
  final String? at;

  const DashboardActivityItem({
    required this.type,
    required this.refId,
    this.siteId,
    this.at,
  });

  String get displayLabel => type
      .split('_')
      .where((p) => p.isNotEmpty)
      .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
      .join(' ');

  factory DashboardActivityItem.fromJson(Map<String, dynamic> json) {
    return DashboardActivityItem(
      type: (json['type'] ?? 'EVENT').toString(),
      refId: (json['refId'] ?? json['id'] ?? '').toString(),
      siteId: json['siteId']?.toString(),
      at: (json['at'] ?? json['createdAt'])?.toString(),
    );
  }

  @override
  List<Object?> get props => [type, refId, siteId, at];
}

class SafetyDashboardBundle extends Equatable {
  final List<DashboardSiteOption> availableSites;
  final DashboardSiteOption? selectedSite;
  final SafetyDashboardOverviewData? overview;
  final List<DashboardActionItem> actions;
  final List<DashboardActionItem> upcoming;
  final List<DashboardActivityItem> recentActivity;
  final int safetyEmployeesCount;
  final int clockedInCount;
  final int clockedOutCount;
  final int missingCheckoutCount;
  final int noPunchCount;
  final int leaveApprovedToday;
  final int? leavePendingRequests;
  final int registeredLabour;
  final int onboardingPending;
  final int openHazardsCount;
  final int openIncidentsCount;
  final int capaOverdueCount;
  final int safetyInspectionsOpen;
  final int machinePoolOpen;
  final int machineSafetyHolds;
  final double? tvtAttendanceRate;
  final String? tvtCurrentLabel;
  final bool tvtAvailable;
  final String? tvtUnavailableReason;
  final bool sitesLoaded;
  final bool overviewLoaded;
  final bool workforceLoaded;
  final bool labourLoaded;
  final bool hazardsLoaded;
  final bool inspectionsLoaded;
  final bool actionsLoaded;
  final bool upcomingLoaded;
  final bool activityLoaded;
  final bool tvtLoaded;

  const SafetyDashboardBundle({
    this.availableSites = const [],
    this.selectedSite,
    this.overview,
    this.actions = const [],
    this.upcoming = const [],
    this.recentActivity = const [],
    this.safetyEmployeesCount = 0,
    this.clockedInCount = 0,
    this.clockedOutCount = 0,
    this.missingCheckoutCount = 0,
    this.noPunchCount = 0,
    this.leaveApprovedToday = 0,
    this.leavePendingRequests,
    this.registeredLabour = 0,
    this.onboardingPending = 0,
    this.openHazardsCount = 0,
    this.openIncidentsCount = 0,
    this.capaOverdueCount = 0,
    this.safetyInspectionsOpen = 0,
    this.machinePoolOpen = 0,
    this.machineSafetyHolds = 0,
    this.tvtAttendanceRate,
    this.tvtCurrentLabel,
    this.tvtAvailable = false,
    this.tvtUnavailableReason,
    this.sitesLoaded = false,
    this.overviewLoaded = false,
    this.workforceLoaded = false,
    this.labourLoaded = false,
    this.hazardsLoaded = false,
    this.inspectionsLoaded = false,
    this.actionsLoaded = false,
    this.upcomingLoaded = false,
    this.activityLoaded = false,
    this.tvtLoaded = false,
  });

  SafetyDashboardBundle copyWith({
    List<DashboardSiteOption>? availableSites,
    DashboardSiteOption? selectedSite,
    SafetyDashboardOverviewData? overview,
    List<DashboardActionItem>? actions,
    List<DashboardActionItem>? upcoming,
    List<DashboardActivityItem>? recentActivity,
    int? safetyEmployeesCount,
    int? clockedInCount,
    int? clockedOutCount,
    int? missingCheckoutCount,
    int? noPunchCount,
    int? leaveApprovedToday,
    int? leavePendingRequests,
    int? registeredLabour,
    int? onboardingPending,
    int? openHazardsCount,
    int? openIncidentsCount,
    int? capaOverdueCount,
    int? safetyInspectionsOpen,
    int? machinePoolOpen,
    int? machineSafetyHolds,
    double? tvtAttendanceRate,
    String? tvtCurrentLabel,
    bool? tvtAvailable,
    String? tvtUnavailableReason,
    bool? sitesLoaded,
    bool? overviewLoaded,
    bool? workforceLoaded,
    bool? labourLoaded,
    bool? hazardsLoaded,
    bool? inspectionsLoaded,
    bool? actionsLoaded,
    bool? upcomingLoaded,
    bool? activityLoaded,
    bool? tvtLoaded,
  }) {
    return SafetyDashboardBundle(
      availableSites: availableSites ?? this.availableSites,
      selectedSite: selectedSite ?? this.selectedSite,
      overview: overview ?? this.overview,
      actions: actions ?? this.actions,
      upcoming: upcoming ?? this.upcoming,
      recentActivity: recentActivity ?? this.recentActivity,
      safetyEmployeesCount: safetyEmployeesCount ?? this.safetyEmployeesCount,
      clockedInCount: clockedInCount ?? this.clockedInCount,
      clockedOutCount: clockedOutCount ?? this.clockedOutCount,
      missingCheckoutCount: missingCheckoutCount ?? this.missingCheckoutCount,
      noPunchCount: noPunchCount ?? this.noPunchCount,
      leaveApprovedToday: leaveApprovedToday ?? this.leaveApprovedToday,
      leavePendingRequests: leavePendingRequests ?? this.leavePendingRequests,
      registeredLabour: registeredLabour ?? this.registeredLabour,
      onboardingPending: onboardingPending ?? this.onboardingPending,
      openHazardsCount: openHazardsCount ?? this.openHazardsCount,
      openIncidentsCount: openIncidentsCount ?? this.openIncidentsCount,
      capaOverdueCount: capaOverdueCount ?? this.capaOverdueCount,
      safetyInspectionsOpen:
          safetyInspectionsOpen ?? this.safetyInspectionsOpen,
      machinePoolOpen: machinePoolOpen ?? this.machinePoolOpen,
      machineSafetyHolds: machineSafetyHolds ?? this.machineSafetyHolds,
      tvtAttendanceRate: tvtAttendanceRate ?? this.tvtAttendanceRate,
      tvtCurrentLabel: tvtCurrentLabel ?? this.tvtCurrentLabel,
      tvtAvailable: tvtAvailable ?? this.tvtAvailable,
      tvtUnavailableReason: tvtUnavailableReason ?? this.tvtUnavailableReason,
      sitesLoaded: sitesLoaded ?? this.sitesLoaded,
      overviewLoaded: overviewLoaded ?? this.overviewLoaded,
      workforceLoaded: workforceLoaded ?? this.workforceLoaded,
      labourLoaded: labourLoaded ?? this.labourLoaded,
      hazardsLoaded: hazardsLoaded ?? this.hazardsLoaded,
      inspectionsLoaded: inspectionsLoaded ?? this.inspectionsLoaded,
      actionsLoaded: actionsLoaded ?? this.actionsLoaded,
      upcomingLoaded: upcomingLoaded ?? this.upcomingLoaded,
      activityLoaded: activityLoaded ?? this.activityLoaded,
      tvtLoaded: tvtLoaded ?? this.tvtLoaded,
    );
  }

  @override
  List<Object?> get props => [
        availableSites,
        selectedSite,
        overview,
        actions,
        upcoming,
        recentActivity,
        safetyEmployeesCount,
        clockedInCount,
        clockedOutCount,
        missingCheckoutCount,
        noPunchCount,
        leaveApprovedToday,
        leavePendingRequests,
        registeredLabour,
        onboardingPending,
        openHazardsCount,
        openIncidentsCount,
        capaOverdueCount,
        safetyInspectionsOpen,
        machinePoolOpen,
        machineSafetyHolds,
        tvtAttendanceRate,
        tvtCurrentLabel,
        tvtAvailable,
        tvtUnavailableReason,
        sitesLoaded,
        overviewLoaded,
        workforceLoaded,
        labourLoaded,
        hazardsLoaded,
        inspectionsLoaded,
        actionsLoaded,
        upcomingLoaded,
        activityLoaded,
        tvtLoaded,
      ];
}
