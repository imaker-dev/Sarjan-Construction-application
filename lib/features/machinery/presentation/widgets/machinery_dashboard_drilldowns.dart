import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_dashboard_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_dashboard_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/completion_review_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/fuel_storage_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_inbox_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_details_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_fuel_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_register_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_report_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_task_detail_screen.dart';

String humanizeMachineryKey(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return s;
  return s
      .split('_')
      .where((p) => p.isNotEmpty)
      .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
      .join(' ');
}

String formatMinutesAsHours(int minutes) {
  if (minutes <= 0) return '0h';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

String formatMachineryDateTime(String? raw) {
  if (raw == null || raw.trim().isEmpty) return '—';
  final dt = DateTime.tryParse(raw.trim());
  if (dt == null) return raw.trim();
  return DateFormat('dd MMM, HH:mm').format(dt.toLocal());
}

String formatLitres(double v) {
  if (v == v.roundToDouble()) return '${v.toInt()} L';
  return '${v.toStringAsFixed(1)} L';
}

Color machinerySeverityColor(String severity) {
  switch (severity.toUpperCase()) {
    case 'HIGH':
    case 'CRITICAL':
      return AppPalette.danger;
    case 'MEDIUM':
    case 'WARNING':
      return AppPalette.warning;
    default:
      return AppPalette.info;
  }
}

Color machineryStatusColor(String status) {
  final u = status.toUpperCase();
  if (u == 'AVAILABLE' || u == 'READY' || u == 'ACTIVE' || u == 'ACCEPTED') {
    return AppPalette.success;
  }
  if (u.contains('HOLD') ||
      u.contains('LATE') ||
      u.contains('OVERDUE') ||
      u.contains('NOT_READY') ||
      u.contains('SUSPENDED') ||
      u.contains('REJECTED') ||
      u.contains('CANCELLED')) {
    return AppPalette.danger;
  }
  if (u.contains('IN_USE') ||
      u.contains('RESERVED') ||
      u.contains('HANDED_OVER') ||
      u.contains('ADVISORY')) {
    return AppPalette.info;
  }
  if (u.contains('AWAITING') ||
      u.contains('MAINTENANCE') ||
      u.contains('GARAGE') ||
      u.contains('PENDING') ||
      u.contains('UNKNOWN')) {
    return AppPalette.warning;
  }
  return Colors.blueGrey;
}

IconData machineryActionIcon(String kind) {
  final u = kind.toUpperCase();
  if (u.contains('FUEL')) return Icons.local_gas_station_rounded;
  if (u.contains('INSPECTION') || u.contains('EXAM')) {
    return Icons.fact_check_rounded;
  }
  if (u.contains('HOLD') || u.contains('RETURN_TO_SERVICE')) {
    return Icons.shield_outlined;
  }
  if (u.contains('REQUEST') || u.contains('ADJUSTMENT')) {
    return Icons.move_to_inbox_rounded;
  }
  if (u.contains('LATE') || u.contains('PRE_WORK') || u.contains('COMPLETION')) {
    return Icons.schedule_rounded;
  }
  return Icons.priority_high_rounded;
}

String? _extractIdFromEndpoint(String? endpoint, String segment) {
  if (endpoint == null || endpoint.trim().isEmpty) return null;
  final pathOnly = endpoint.trim().split('?').first;
  final parts = pathOnly.split('/').where((p) => p.isNotEmpty).toList();
  final idx = parts.indexOf(segment);
  if (idx == -1 || idx + 1 >= parts.length) return null;
  final candidate = parts[idx + 1].trim();
  if (candidate.isEmpty) return null;
  return candidate;
}

void _openMachineryTabOrPush(
  BuildContext context,
  int tabIndex,
  Widget fallback,
) {
  if (MainNavScreen.openMachineryTab(context, tabIndex)) return;
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => fallback));
}

Future<void> openMachineryActionTarget(
  BuildContext context,
  MachineryActionRequiredItem item, {
  Future<void> Function()? onReturned,
}) async {
  final endpoint = item.hintEndpoint;
  final reqId = _extractIdFromEndpoint(endpoint, 'machinery-requests');
  final allocId = _extractIdFromEndpoint(endpoint, 'machinery-allocations');
  final machineId = _extractIdFromEndpoint(endpoint, 'machines');
  final taskId = _extractIdFromEndpoint(endpoint, 'tasks');
  final reportId = _extractIdFromEndpoint(endpoint, 'reports');
  final operatorId = _extractIdFromEndpoint(endpoint, 'machinery-operators');
  final storageId = _extractIdFromEndpoint(endpoint, 'storages');

  final u = item.kind.toUpperCase();
  Widget? dest;

  if (reqId != null) {
    dest = MachineBookingDetailScreen(requestId: reqId);
  } else if (machineId != null) {
    dest = MachineDetailsScreen(machineId: machineId);
  } else if (taskId != null) {
    dest = InspectionTaskDetailScreen(taskId: taskId);
  } else if (reportId != null) {
    dest = InspectionReportDetailScreen(reportId: reportId);
  } else if (operatorId != null) {
    dest = MachineryOperatorDetailScreen(employeeId: operatorId);
  } else if (allocId != null) {
    dest = CompletionReviewScreen(
      allocationId: allocId,
      siteId: item.siteId ?? '',
      allowDisputeResolve: true,
    );
  } else if (storageId != null) {
    dest = FuelStorageDetailScreen(
      storage: FuelStorage(
        id: storageId,
        code: '',
        name: item.label.isNotEmpty ? item.label : 'Fuel Storage',
        siteId: item.siteId ?? '',
      ),
    );
  } else if (u == 'REQUEST_REVIEW_PENDING' && item.id.isNotEmpty) {
    dest = MachineBookingDetailScreen(requestId: item.id);
  } else if ((u == 'INSPECTION_OVERDUE' ||
          u == 'INSPECTION_ESCALATED_UNASSIGNED') &&
      item.id.isNotEmpty) {
    dest = InspectionTaskDetailScreen(taskId: item.id);
  } else if ((u == 'LATE_RETURN' ||
          u == 'MISSING_PRE_WORK_REPORT' ||
          u == 'COMPLETION_REVIEW_PENDING' ||
          u == 'ADJUSTMENT_DECISION_PENDING') &&
      item.id.isNotEmpty) {
    dest = CompletionReviewScreen(
      allocationId: item.id,
      siteId: item.siteId ?? '',
      allowDisputeResolve: true,
    );
  } else if (u.startsWith('FUEL_')) {
    _openMachineryTabOrPush(context, 4, const MachineryFuelScreen());
    return;
  } else if (u == 'REQUEST_REVIEW_PENDING' ||
      u == 'LATE_RETURN' ||
      u == 'ADJUSTMENT_DECISION_PENDING' ||
      u == 'MISSING_PRE_WORK_REPORT' ||
      u == 'COMPLETION_REVIEW_PENDING') {
    _openMachineryTabOrPush(context, 2, const MachineBookingInboxScreen());
    return;
  } else {
    _openMachineryTabOrPush(context, 1, const MachineryRegisterScreen());
    return;
  }

  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => dest!),
  );
  if (onReturned != null) await onReturned();
}

Future<void> openMachineryActivityTarget(
  BuildContext context,
  MachineryActivityItem item, {
  Future<void> Function()? onReturned,
}) async {
  Widget? dest;
  if (item.machineId != null && item.machineId!.isNotEmpty) {
    dest = MachineDetailsScreen(machineId: item.machineId!);
  } else if (item.taskId != null && item.taskId!.isNotEmpty) {
    dest = InspectionTaskDetailScreen(taskId: item.taskId!);
  } else if (item.allocationId != null && item.allocationId!.isNotEmpty) {
    dest = CompletionReviewScreen(
      allocationId: item.allocationId!,
      siteId: item.siteId ?? '',
      allowDisputeResolve: true,
    );
  }
  if (dest == null) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => dest!),
  );
  if (onReturned != null) await onReturned();
}

// -----------------------------------------------------------------------------
// Shared Curved Header + Overlapping Stat Strip (matches TodayActivitiesScreen)
// -----------------------------------------------------------------------------
Widget _buildCurvedScreenHeader({
  required BuildContext context,
  required String title,
  required String subtitle,
  required bool loading,
  required VoidCallback onRefresh,
  required List<Widget> statCards,
}) {
  final theme = Theme.of(context);
  final primary = theme.colorScheme.primary;
  final topPad = MediaQuery.paddingOf(context).top;

  return Column(
    children: [
      Container(
        color: primary,
        padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 10),
        child: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: loading ? null : onRefresh,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
          ],
        ),
      ),
      Stack(
        children: [
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: primary,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(22),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
            child: Row(children: statCards),
          ),
        ],
      ),
    ],
  );
}

Widget _buildOverlapStatCard({
  required ThemeData theme,
  required bool isDark,
  required String label,
  required int count,
  required Color color,
  required IconData icon,
  required bool isSelected,
  required VoidCallback onTap,
}) {
  final bgColor = isSelected
      ? Color.alphaBlend(
          color.withValues(alpha: isDark ? 0.24 : 0.12),
          theme.cardColor,
        )
      : theme.cardColor;

  return Expanded(
    child: Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? color
                  : theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.3 : 0.55),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isSelected ? color : Colors.black).withValues(
                  alpha: isSelected ? 0.15 : (isDark ? 0.18 : 0.05),
                ),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isSelected ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(height: 4),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? color : theme.colorScheme.onSurface,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? color : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// -----------------------------------------------------------------------------
// 1. Action Required Screen (GET /api/v1/machinery/dashboard/action-required)
// -----------------------------------------------------------------------------
class MachineryActionRequiredScreen extends StatefulWidget {
  final MachineryDashboardRepository repo;
  final MachineryDashboardQuery baseQuery;
  final List<MachineryActionRequiredItem> initialItems;
  final String? initialCursor;

  const MachineryActionRequiredScreen({
    super.key,
    required this.repo,
    required this.baseQuery,
    this.initialItems = const [],
    this.initialCursor,
  });

  @override
  State<MachineryActionRequiredScreen> createState() =>
      _MachineryActionRequiredScreenState();
}

class _MachineryActionRequiredScreenState
    extends State<MachineryActionRequiredScreen> {
  late List<MachineryActionRequiredItem> _items =
      List.of(widget.initialItems);
  late String? _cursor = widget.initialCursor;
  String? _severityFilter;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (_items.isEmpty) {
      _fetch(reset: true);
    }
  }

  Future<void> _fetch({required bool reset}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
      });
    } else {
      if (_loadingMore || _cursor == null || _cursor!.isEmpty) return;
      setState(() {
        _loadingMore = true;
        _error = null;
      });
    }
    final res = await widget.repo.getActionRequired(
      query: widget.baseQuery.copyWith(
        cursor: reset ? null : _cursor,
        clearCursor: reset,
        limit: 25,
      ),
    );
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _loadingMore = false;
        _error = f.message;
      }),
      (page) => setState(() {
        _loading = false;
        _loadingMore = false;
        _items = reset ? page.items : [..._items, ...page.items];
        _cursor = page.nextCursor;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final highCount = _items.where((e) => e.severity == 'HIGH').length;
    final medCount = _items.where((e) => e.severity == 'MEDIUM').length;
    final lowCount = _items.where((e) => e.severity == 'LOW').length;
    final visible = _severityFilter == null
        ? _items
        : _items.where((e) => e.severity == _severityFilter).toList();

    return Scaffold(
      body: Column(
        children: [
          _buildCurvedScreenHeader(
            context: context,
            title: 'Action Required',
            subtitle: '${_items.length} ranked operational items',
            loading: _loading,
            onRefresh: () => _fetch(reset: true),
            statCards: [
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'All',
                count: _items.length,
                color: theme.colorScheme.primary,
                icon: Icons.list_alt_rounded,
                isSelected: _severityFilter == null,
                onTap: () => setState(() => _severityFilter = null),
              ),
              const SizedBox(width: 7),
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'High',
                count: highCount,
                color: AppPalette.danger,
                icon: Icons.priority_high_rounded,
                isSelected: _severityFilter == 'HIGH',
                onTap: () => setState(
                  () => _severityFilter =
                      _severityFilter == 'HIGH' ? null : 'HIGH',
                ),
              ),
              const SizedBox(width: 7),
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'Medium',
                count: medCount,
                color: AppPalette.warning,
                icon: Icons.warning_amber_rounded,
                isSelected: _severityFilter == 'MEDIUM',
                onTap: () => setState(
                  () => _severityFilter =
                      _severityFilter == 'MEDIUM' ? null : 'MEDIUM',
                ),
              ),
              const SizedBox(width: 7),
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'Low',
                count: lowCount,
                color: AppPalette.info,
                icon: Icons.info_outline_rounded,
                isSelected: _severityFilter == 'LOW',
                onTap: () => setState(
                  () => _severityFilter =
                      _severityFilter == 'LOW' ? null : 'LOW',
                ),
              ),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _fetch(reset: true),
              child: _loading
                  ? const AppShimmerList(itemCount: 6)
                  : visible.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 110),
                            Center(
                              child: Text(
                                _error ?? 'No pending actionable items.',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                          itemCount: visible.length +
                              (_cursor != null &&
                                      _cursor!.isNotEmpty &&
                                      _severityFilter == null
                                  ? 1
                                  : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 9),
                          itemBuilder: (ctx, i) {
                            if (i >= visible.length) {
                              return OutlinedButton(
                                onPressed: _loadingMore
                                    ? null
                                    : () => _fetch(reset: false),
                                child: _loadingMore
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Load More Actions'),
                              );
                            }
                            final item = visible[i];
                            final color = machinerySeverityColor(item.severity);
                            return InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => openMachineryActionTarget(
                                context,
                                item,
                                onReturned: () => _fetch(reset: true),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: theme.cardColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: color.withValues(
                                      alpha: isDark ? 0.35 : 0.25,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        machineryActionIcon(item.kind),
                                        size: 19,
                                        color: color,
                                      ),
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.label.isNotEmpty
                                                ? item.label
                                                : humanizeMachineryKey(
                                                    item.kind,
                                                  ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12.8,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            [
                                              humanizeMachineryKey(item.kind),
                                              if (item.dueAt != null &&
                                                  item.dueAt!.isNotEmpty)
                                                'Due ${formatMachineryDateTime(item.dueAt)}',
                                            ].join(' • '),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10.8,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Text(
                                        item.severity,
                                        style: TextStyle(
                                          fontSize: 9.8,
                                          fontWeight: FontWeight.w800,
                                          color: color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 2. Activity Feed Screen (GET /api/v1/machinery/dashboard/activity)
// -----------------------------------------------------------------------------
class MachineryActivityScreen extends StatefulWidget {
  final MachineryDashboardRepository repo;
  final MachineryDashboardQuery baseQuery;
  final List<MachineryActivityItem> initialItems;
  final String? initialCursor;

  const MachineryActivityScreen({
    super.key,
    required this.repo,
    required this.baseQuery,
    this.initialItems = const [],
    this.initialCursor,
  });

  @override
  State<MachineryActivityScreen> createState() =>
      _MachineryActivityScreenState();
}

class _MachineryActivityScreenState extends State<MachineryActivityScreen> {
  late List<MachineryActivityItem> _items = List.of(widget.initialItems);
  late String? _cursor = widget.initialCursor;
  String? _kindFilter;
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (_items.isEmpty) {
      _fetch(reset: true);
    }
  }

  Future<void> _fetch({required bool reset}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
      });
    } else {
      if (_loadingMore || _cursor == null || _cursor!.isEmpty) return;
      setState(() {
        _loadingMore = true;
        _error = null;
      });
    }
    final res = await widget.repo.getActivity(
      query: widget.baseQuery.copyWith(
        cursor: reset ? null : _cursor,
        clearCursor: reset,
        limit: 25,
      ),
    );
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _loadingMore = false;
        _error = f.message;
      }),
      (page) => setState(() {
        _loading = false;
        _loadingMore = false;
        _items = reset ? page.items : [..._items, ...page.items];
        _cursor = page.nextCursor;
      }),
    );
  }

  bool _matchesKind(MachineryActivityItem item, String filter) {
    final k = item.kind.toUpperCase();
    if (filter == 'MACHINE') return k.contains('MACHINE') && !k.contains('INSPECTION') && !k.contains('ALLOCATION');
    if (filter == 'ALLOCATION') return k.contains('ALLOCATION');
    if (filter == 'INSPECTION') return k.contains('INSPECTION');
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final machineCount =
        _items.where((e) => _matchesKind(e, 'MACHINE')).length;
    final allocCount =
        _items.where((e) => _matchesKind(e, 'ALLOCATION')).length;
    final inspCount =
        _items.where((e) => _matchesKind(e, 'INSPECTION')).length;
    final visible = _kindFilter == null
        ? _items
        : _items.where((e) => _matchesKind(e, _kindFilter!)).toList();

    return Scaffold(
      body: Column(
        children: [
          _buildCurvedScreenHeader(
            context: context,
            title: 'Activity Timeline',
            subtitle: '${_items.length} merged machinery events',
            loading: _loading,
            onRefresh: () => _fetch(reset: true),
            statCards: [
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'All',
                count: _items.length,
                color: theme.colorScheme.primary,
                icon: Icons.timeline_rounded,
                isSelected: _kindFilter == null,
                onTap: () => setState(() => _kindFilter = null),
              ),
              const SizedBox(width: 7),
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'Machines',
                count: machineCount,
                color: AppPalette.info,
                icon: Icons.precision_manufacturing_outlined,
                isSelected: _kindFilter == 'MACHINE',
                onTap: () => setState(
                  () => _kindFilter =
                      _kindFilter == 'MACHINE' ? null : 'MACHINE',
                ),
              ),
              const SizedBox(width: 7),
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'Bookings',
                count: allocCount,
                color: AppPalette.warning,
                icon: Icons.event_available_outlined,
                isSelected: _kindFilter == 'ALLOCATION',
                onTap: () => setState(
                  () => _kindFilter =
                      _kindFilter == 'ALLOCATION' ? null : 'ALLOCATION',
                ),
              ),
              const SizedBox(width: 7),
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'Checks',
                count: inspCount,
                color: AppPalette.success,
                icon: Icons.fact_check_outlined,
                isSelected: _kindFilter == 'INSPECTION',
                onTap: () => setState(
                  () => _kindFilter =
                      _kindFilter == 'INSPECTION' ? null : 'INSPECTION',
                ),
              ),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _fetch(reset: true),
              child: _loading
                  ? const AppShimmerList(itemCount: 6)
                  : visible.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 110),
                            Center(
                              child: Text(
                                _error ?? 'No recent machinery activity.',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                          itemCount: visible.length +
                              (_cursor != null &&
                                      _cursor!.isNotEmpty &&
                                      _kindFilter == null
                                  ? 1
                                  : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (ctx, i) {
                            if (i >= visible.length) {
                              return OutlinedButton(
                                onPressed: _loadingMore
                                    ? null
                                    : () => _fetch(reset: false),
                                child: _loadingMore
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Load More Activity'),
                              );
                            }
                            final item = visible[i];
                            final color = item.kind
                                    .toUpperCase()
                                    .contains('INSPECTION')
                                ? AppPalette.success
                                : item.kind.toUpperCase().contains('ALLOCATION')
                                    ? AppPalette.warning
                                    : AppPalette.info;
                            return Container(
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: ListTile(
                                dense: true,
                                onTap: () => openMachineryActivityTarget(
                                  context,
                                  item,
                                  onReturned: () => _fetch(reset: true),
                                ),
                                leading: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    item.kind
                                            .toUpperCase()
                                            .contains('INSPECTION')
                                        ? Icons.fact_check_outlined
                                        : item.kind
                                                .toUpperCase()
                                                .contains('ALLOCATION')
                                            ? Icons.event_available_outlined
                                            : Icons
                                                .precision_manufacturing_outlined,
                                    size: 17,
                                    color: color,
                                  ),
                                ),
                                title: Text(
                                  item.label.isNotEmpty
                                      ? item.label
                                      : humanizeMachineryKey(item.action),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${humanizeMachineryKey(item.kind)} • ${formatMachineryDateTime(item.occurredAt)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 17,
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 3. Fleet Readiness Drilldown Screen (GET /machinery/dashboard/fleet/machines)
//    Used only for availabilityNow / flag filters not present in Register tab.
// -----------------------------------------------------------------------------
class MachineryFleetDrilldownScreen extends StatefulWidget {
  final MachineryDashboardRepository repo;
  final MachineryDashboardQuery baseQuery;
  final String? initialAvailability;
  final String? initialFlag;

  const MachineryFleetDrilldownScreen({
    super.key,
    required this.repo,
    required this.baseQuery,
    this.initialAvailability,
    this.initialFlag,
  });

  @override
  State<MachineryFleetDrilldownScreen> createState() =>
      _MachineryFleetDrilldownScreenState();
}

class _MachineryFleetDrilldownScreenState
    extends State<MachineryFleetDrilldownScreen> {
  List<MachineryFleetMachineItem> _items = const [];
  String? _cursor;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch(reset: true);
  }

  Future<void> _fetch({required bool reset}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
      });
    } else {
      if (_loadingMore || _cursor == null || _cursor!.isEmpty) return;
      setState(() {
        _loadingMore = true;
        _error = null;
      });
    }
    final res = await widget.repo.getFleetMachines(
      query: widget.baseQuery.copyWith(
        availabilityNow: widget.initialAvailability,
        flag: widget.initialFlag,
        cursor: reset ? null : _cursor,
        clearCursor: reset,
        limit: 20,
      ),
    );
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _loadingMore = false;
        _error = f.message;
      }),
      (page) => setState(() {
        _loading = false;
        _loadingMore = false;
        _items = reset ? page.items : [..._items, ...page.items];
        _cursor = page.nextCursor;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final filterLabel = [
      if (widget.initialAvailability != null)
        humanizeMachineryKey(widget.initialAvailability!),
      if (widget.initialFlag != null)
        'Flag: ${humanizeMachineryKey(widget.initialFlag!)}',
    ].join(' • ');
    final holdsCount = _items.where((m) => m.activeHoldCount > 0).length;
    final defectsCount = _items.where((m) => m.openCriticalDefects > 0).length;
    final availCount =
        _items.where((m) => m.availabilityNow == 'AVAILABLE').length;

    return Scaffold(
      body: Column(
        children: [
          _buildCurvedScreenHeader(
            context: context,
            title: 'Fleet Drilldown',
            subtitle: filterLabel.isNotEmpty
                ? filterLabel
                : '${_items.length} machines in scope',
            loading: _loading,
            onRefresh: () => _fetch(reset: true),
            statCards: [
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'Matched',
                count: _items.length,
                color: theme.colorScheme.primary,
                icon: Icons.precision_manufacturing_rounded,
                isSelected: true,
                onTap: () {},
              ),
              const SizedBox(width: 7),
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'Available',
                count: availCount,
                color: AppPalette.success,
                icon: Icons.check_circle_outline_rounded,
                isSelected: false,
                onTap: () {},
              ),
              const SizedBox(width: 7),
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'Holds',
                count: holdsCount,
                color: AppPalette.danger,
                icon: Icons.shield_outlined,
                isSelected: false,
                onTap: () {},
              ),
              const SizedBox(width: 7),
              _buildOverlapStatCard(
                theme: theme,
                isDark: isDark,
                label: 'Crit. Def.',
                count: defectsCount,
                color: AppPalette.warning,
                icon: Icons.warning_amber_rounded,
                isSelected: false,
                onTap: () {},
              ),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _fetch(reset: true),
              child: _loading
                  ? const AppShimmerList(itemCount: 6)
                  : _items.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 110),
                            Center(
                              child: Text(
                                _error ?? 'No machines match this filter.',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                          itemCount: _items.length +
                              (_cursor != null && _cursor!.isNotEmpty ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 9),
                          itemBuilder: (ctx, i) {
                            if (i >= _items.length) {
                              return OutlinedButton(
                                onPressed: _loadingMore
                                    ? null
                                    : () => _fetch(reset: false),
                                child: _loadingMore
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Load More Machines'),
                              );
                            }
                            final m = _items[i];
                            final color =
                                machineryStatusColor(m.availabilityNow);
                            return InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => MachineDetailsScreen(
                                      machineId: m.machineId,
                                    ),
                                  ),
                                );
                                if (mounted) await _fetch(reset: true);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: theme.cardColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: theme.colorScheme.outlineVariant
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.precision_manufacturing_rounded,
                                        size: 19,
                                        color: color,
                                      ),
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m.name.isNotEmpty ? m.name : m.code,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12.8,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            [
                                              m.code,
                                              if (m.readinessState.isNotEmpty)
                                                humanizeMachineryKey(
                                                  m.readinessState,
                                                ),
                                              if (m.activeHoldCount > 0)
                                                '${m.activeHoldCount} Hold',
                                              if (m.openCriticalDefects > 0)
                                                '${m.openCriticalDefects} Crit. Defect',
                                            ].join(' • '),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10.8,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Text(
                                        humanizeMachineryKey(m.availabilityNow),
                                        style: TextStyle(
                                          fontSize: 9.8,
                                          fontWeight: FontWeight.w800,
                                          color: color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
