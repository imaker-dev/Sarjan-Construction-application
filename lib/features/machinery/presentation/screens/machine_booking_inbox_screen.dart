import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_booking_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_booking_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_booking_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class MachineBookingInboxScreen extends StatefulWidget {
  const MachineBookingInboxScreen({super.key});

  @override
  State<MachineBookingInboxScreen> createState() =>
      _MachineBookingInboxScreenState();
}

class _MachineBookingInboxScreenState extends State<MachineBookingInboxScreen> {
  late final MachineryBookingBloc _bloc;

  // Cached unfiltered counts so KPI cards stay stable while filtering.
  int _cachedTotal = 0;
  int _cachedPending = 0;
  int _cachedAccepted = 0;
  int _cachedRejected = 0;
  bool _hasCachedCounts = false;

  static const List<(String?, String)> _statusFilters = [
    (null, 'All'),
    ('SUBMITTED', 'Submitted'),
    ('UNDER_REVIEW', 'Under Review'),
    ('ON_HOLD', 'On Hold'),
    ('CLARIFICATION_REQUIRED', 'Clarification'),
    ('ALTERNATIVE_PROPOSED', 'Alt. Proposed'),
    ('ACCEPTED', 'Accepted'),
    ('REJECTED', 'Rejected'),
  ];

  @override
  void initState() {
    super.initState();
    _bloc = MachineryBookingBloc(
      bookingRepository: ServiceLocator.instance.get<MachineryBookingRepository>(),
      onboardingRepository:
          ServiceLocator.instance.get<MachineryOnboardingRepository>(),
    )..add(const LoadMachineryBookingInboxRequested());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  void _reloadInbox({String? siteId, String? status}) {
    final s = _bloc.state;
    _bloc.add(
      LoadMachineryBookingInboxRequested(
        departmentId: s.selectedDepartmentId,
        siteId: siteId,
        status: status,
        priority: s.selectedPriority,
      ),
    );
  }

  String _formatWindow(String? startRaw, String? endRaw) {
    final start = startRaw != null ? DateTime.tryParse(startRaw)?.toLocal() : null;
    final end = endRaw != null ? DateTime.tryParse(endRaw)?.toLocal() : null;
    if (start == null && end == null) return '—';
    final dateFmt = DateFormat('dd MMM');
    final timeFmt = DateFormat('hh:mm a');
    if (start != null && end != null) {
      if (start.year == end.year &&
          start.month == end.month &&
          start.day == end.day) {
        return '${dateFmt.format(start)} • ${timeFmt.format(start)} – ${timeFmt.format(end)}';
      }
      return '${dateFmt.format(start)} ${timeFmt.format(start)} → ${dateFmt.format(end)} ${timeFmt.format(end)}';
    }
    return start != null
        ? '${dateFmt.format(start)} • ${timeFmt.format(start)}'
        : '${dateFmt.format(end!)} • ${timeFmt.format(end)}';
  }

  Color _statusColor(MachineryRequestStatus status) {
    switch (status) {
      case MachineryRequestStatus.submitted:
        return AppPalette.info;
      case MachineryRequestStatus.underReview:
        return AppPalette.primary;
      case MachineryRequestStatus.onHold:
        return AppPalette.warning;
      case MachineryRequestStatus.clarificationRequired:
        return Colors.deepOrange;
      case MachineryRequestStatus.alternativeProposed:
        return Colors.purple;
      case MachineryRequestStatus.accepted:
        return AppPalette.success;
      case MachineryRequestStatus.rejected:
      case MachineryRequestStatus.cancelled:
        return AppPalette.danger;
      case MachineryRequestStatus.draft:
        return Colors.blueGrey;
    }
  }

  Color _priorityColor(MachineryRequestPriority priority) {
    switch (priority) {
      case MachineryRequestPriority.urgent:
        return AppPalette.danger;
      case MachineryRequestPriority.high:
        return AppPalette.warning;
      case MachineryRequestPriority.normal:
        return AppPalette.info;
      case MachineryRequestPriority.low:
        return Colors.blueGrey;
    }
  }

  String _humanize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  Widget _headerIconBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: Colors.white, size: 19),
        ),
      ),
    );
  }

  Widget _buildKpiCard({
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
                    alpha: isSelected ? 0.14 : (isDark ? 0.18 : 0.05),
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
                    fontSize: 15.5,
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
                    fontSize: 9.8,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? color
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metaChip({
    required ThemeData theme,
    required IconData icon,
    required String label,
    Color? color,
  }) {
    final fg = color ?? theme.colorScheme.onSurfaceVariant;
    final bg = (color ?? theme.colorScheme.primary).withValues(alpha: 0.08);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 3.5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isPendingStatus(MachineryRequestStatus s) =>
      s == MachineryRequestStatus.submitted ||
      s == MachineryRequestStatus.underReview ||
      s == MachineryRequestStatus.onHold ||
      s == MachineryRequestStatus.clarificationRequired ||
      s == MachineryRequestStatus.alternativeProposed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;

    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<MachineryBookingBloc, MachineryBookingState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppPalette.danger,
              ),
            );
            _bloc.add(const ClearMachineryBookingMessages());
          }
        },
        builder: (context, state) {
          if (!state.isLoadingInbox && state.selectedStatus == null) {
            _cachedTotal = state.items.length;
            _cachedPending =
                state.items.where((i) => _isPendingStatus(i.status)).length;
            _cachedAccepted = state.items
                .where((i) => i.status == MachineryRequestStatus.accepted)
                .length;
            _cachedRejected = state.items
                .where(
                  (i) =>
                      i.status == MachineryRequestStatus.rejected ||
                      i.status == MachineryRequestStatus.cancelled,
                )
                .length;
            _hasCachedCounts = true;
          }

          final totalCount =
              _hasCachedCounts ? _cachedTotal : state.items.length;
          final pendingCount = _hasCachedCounts
              ? _cachedPending
              : state.items.where((i) => _isPendingStatus(i.status)).length;
          final acceptedCount = _hasCachedCounts
              ? _cachedAccepted
              : state.items
                  .where((i) => i.status == MachineryRequestStatus.accepted)
                  .length;
          final rejectedCount = _hasCachedCounts
              ? _cachedRejected
              : state.items
                  .where(
                    (i) =>
                        i.status == MachineryRequestStatus.rejected ||
                        i.status == MachineryRequestStatus.cancelled,
                  )
                  .length;

          return Scaffold(
            body: Column(
              children: [
                Container(height: topPad, color: primary),
                Expanded(
                  child: RefreshIndicator(
                    color: primary,
                    onRefresh: () async {
                      _reloadInbox(
                        siteId: state.selectedSiteId,
                        status: state.selectedStatus,
                      );
                      await _bloc.stream
                          .firstWhere((s) => !s.isLoadingInbox)
                          .timeout(
                            const Duration(seconds: 12),
                            onTimeout: () => _bloc.state,
                          );
                    },
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification is ScrollUpdateNotification &&
                            notification.metrics.axis == Axis.vertical &&
                            (notification.scrollDelta ?? 0) > 0 &&
                            notification.metrics.maxScrollExtent > 0 &&
                            notification.metrics.pixels >=
                                notification.metrics.maxScrollExtent - 160 &&
                            !state.isLoadingMore &&
                            !state.isLoadingInbox &&
                            state.nextCursor != null) {
                          _bloc.add(
                            const LoadMoreMachineryBookingInboxRequested(),
                          );
                        }
                        return false;
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          // Themed header
                          SliverToBoxAdapter(
                            child: Container(
                              width: double.infinity,
                              color: primary,
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Machinery Bookings',
                                          style: TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            height: 1.15,
                                          ),
                                        ),
                                        Text(
                                          'Requests & Allocations Inbox',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _headerIconBtn(
                                    icon: Icons.refresh_rounded,
                                    tooltip: 'Refresh',
                                    onTap: state.isLoadingInbox
                                        ? null
                                        : () => _reloadInbox(
                                              siteId: state.selectedSiteId,
                                              status: state.selectedStatus,
                                            ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Curved backdrop + 4 tappable KPI cards
                          SliverToBoxAdapter(
                            child: Stack(
                              children: [
                                Container(
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(22),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 2, 12, 0),
                                  child: Row(
                                    children: [
                                      _buildKpiCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Total',
                                        count: totalCount,
                                        color: primary,
                                        icon: Icons.inbox_rounded,
                                        isSelected:
                                            state.selectedStatus == null,
                                        onTap: () => _reloadInbox(
                                          siteId: state.selectedSiteId,
                                          status: null,
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      _buildKpiCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Pending',
                                        count: pendingCount,
                                        color: AppPalette.warning,
                                        icon: Icons.hourglass_top_rounded,
                                        isSelected: state.selectedStatus ==
                                            'SUBMITTED',
                                        onTap: () => _reloadInbox(
                                          siteId: state.selectedSiteId,
                                          status: state.selectedStatus ==
                                                  'SUBMITTED'
                                              ? null
                                              : 'SUBMITTED',
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      _buildKpiCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Accepted',
                                        count: acceptedCount,
                                        color: AppPalette.success,
                                        icon: Icons.check_circle_rounded,
                                        isSelected: state.selectedStatus ==
                                            'ACCEPTED',
                                        onTap: () => _reloadInbox(
                                          siteId: state.selectedSiteId,
                                          status: state.selectedStatus ==
                                                  'ACCEPTED'
                                              ? null
                                              : 'ACCEPTED',
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      _buildKpiCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Rejected',
                                        count: rejectedCount,
                                        color: AppPalette.danger,
                                        icon: Icons.cancel_rounded,
                                        isSelected: state.selectedStatus ==
                                            'REJECTED',
                                        onTap: () => _reloadInbox(
                                          siteId: state.selectedSiteId,
                                          status: state.selectedStatus ==
                                                  'REJECTED'
                                              ? null
                                              : 'REJECTED',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 10)),
                          // Site selector + horizontal status pills
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: 36,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                children: [
                                  if (state.sites.isNotEmpty) ...[
                                    _buildSiteChip(context, state),
                                    const SizedBox(width: 7),
                                  ],
                                  ..._statusFilters.map((entry) {
                                    final (value, label) = entry;
                                    final selected =
                                        state.selectedStatus == value;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 7),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(18),
                                        onTap: () => _reloadInbox(
                                          siteId: state.selectedSiteId,
                                          status: value,
                                        ),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 160),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          decoration: BoxDecoration(
                                            color: selected
                                                ? primary
                                                : theme.cardColor,
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            border: Border.all(
                                              color: selected
                                                  ? primary
                                                  : theme
                                                      .colorScheme.outlineVariant
                                                      .withValues(alpha: 0.65),
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            label,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: selected
                                                  ? FontWeight.w700
                                                  : FontWeight.w600,
                                              color: selected
                                                  ? Colors.white
                                                  : theme.colorScheme.onSurface,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 10)),
                          // List body
                          if (state.isLoadingInbox && state.items.isEmpty)
                            const SliverToBoxAdapter(
                              child: AppShimmerList(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: 6,
                                showAvatar: true,
                                lines: 2,
                              ),
                            )
                          else if (state.items.isEmpty)
                            const SliverFillRemaining(
                              hasScrollBody: false,
                              child: CommonEmptyState(
                                icon: Icons.inbox_outlined,
                                title: 'No Machinery Requests',
                                message:
                                    'Try changing the status or site filter.',
                              ),
                            )
                          else
                            SliverPadding(
                              padding:
                                  const EdgeInsets.fromLTRB(14, 0, 14, 28),
                              sliver: SliverList.builder(
                                itemCount: state.items.length +
                                    (state.nextCursor != null ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index >= state.items.length) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Center(
                                        child: state.isLoadingMore
                                            ? const CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                              )
                                            : OutlinedButton(
                                                onPressed: () => _bloc.add(
                                                  const LoadMoreMachineryBookingInboxRequested(),
                                                ),
                                                child: const Text('Load More'),
                                              ),
                                      ),
                                    );
                                  }
                                  return _buildRequestCard(
                                    state.items[index],
                                    state,
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSiteChip(BuildContext context, MachineryBookingState state) {
    final theme = Theme.of(context);
    final selectedSite = state.selectedSiteId == null
        ? null
        : state.sites.where((s) => s.id == state.selectedSiteId).firstOrNull;
    final label = selectedSite?.name ?? 'All Sites';
    final isFiltered = selectedSite != null;
    final primary = theme.colorScheme.primary;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () async {
        final chosen = await AppBottomSheet.showOptions<String>(
          context,
          title: 'Filter by Site',
          subtitle: 'Select a site to filter bookings',
          icon: Icons.location_on_outlined,
          options: [
            AppBottomSheetOption<String>(
              value: '__ALL__',
              label: 'All Sites',
              icon: Icons.public_rounded,
              isSelected: state.selectedSiteId == null,
            ),
            ...state.sites.map(
              (s) => AppBottomSheetOption<String>(
                value: s.id,
                label: s.name,
                subtitle: s.code,
                icon: Icons.location_city_rounded,
                isSelected: state.selectedSiteId == s.id,
              ),
            ),
          ],
        );
        if (chosen == null || !mounted) return;
        _reloadInbox(
          siteId: chosen == '__ALL__' ? null : chosen,
          status: state.selectedStatus,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: isFiltered ? primary.withValues(alpha: 0.1) : theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isFiltered
                ? primary.withValues(alpha: 0.45)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 14,
              color: isFiltered ? primary : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isFiltered ? FontWeight.w700 : FontWeight.w600,
                  color: isFiltered ? primary : theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 15,
              color: isFiltered ? primary : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(
    MachineryBookingRequestItem item,
    MachineryBookingState state,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _statusColor(item.status);
    final priorityColor = _priorityColor(item.priority);
    final primary = theme.colorScheme.primary;
    final machineLabel = [
      if (item.machineCode != null && item.machineCode!.isNotEmpty)
        item.machineCode,
      if (item.machineName != null && item.machineName!.isNotEmpty)
        item.machineName,
    ].join(' • ');
    final machineOrCategory = machineLabel.isNotEmpty
        ? machineLabel
        : (item.categoryName ?? item.selectionMode);
    final photoUrl = item.machine?.primaryPhotoUrl ?? '';
    final purposeLabel = _humanize(item.purpose ?? '');

    return Container(
      key: ValueKey(item.id),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.35 : 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
            blurRadius: 9,
            offset: const Offset(0, 2.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            await Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => MachineBookingDetailScreen(
                  requestId: item.id,
                  initialItem: item,
                ),
              ),
            );
            if (mounted) {
              _reloadInbox(
                siteId: state.selectedSiteId,
                status: state.selectedStatus,
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: thumbnail + title/code/machine + status pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MachineryImageThumbnail(
                      key: ValueKey(item.id),
                      imagePath: photoUrl,
                      width: 54,
                      height: 54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  item.workTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.8,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(
                                    alpha: isDark ? 0.24 : 0.13,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  item.status.label,
                                  style: TextStyle(
                                    fontSize: 9.8,
                                    fontWeight: FontWeight.w700,
                                    color: statusColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2.5),
                          Text(
                            '${item.code} · $machineOrCategory',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                          if (item.requestingDepartmentName != null ||
                              item.requesterName != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (item.requestingDepartmentName != null)
                                  item.requestingDepartmentName!,
                                if (item.requesterName != null)
                                  item.requesterName!,
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Metadata chips
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    _metaChip(
                      theme: theme,
                      icon: Icons.flag_outlined,
                      label: item.priority.label,
                      color: priorityColor,
                    ),
                    if (purposeLabel.isNotEmpty)
                      _metaChip(
                        theme: theme,
                        icon: Icons.handyman_outlined,
                        label: purposeLabel,
                      ),
                    if (item.operatorRequired)
                      _metaChip(
                        theme: theme,
                        icon: Icons.badge_outlined,
                        label: 'Operator Req.',
                        color: AppPalette.info,
                      ),
                    if (item.allocation != null)
                      _metaChip(
                        theme: theme,
                        icon: Icons.check_circle_outline_rounded,
                        label: item.allocation!.status.label,
                        color: AppPalette.success,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(
                  height: 1,
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.25 : 0.45),
                ),
                const SizedBox(height: 7),
                // Footer: requested slot + View pill
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 13.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _formatWindow(
                          item.requestedStartAt,
                          item.requestedEndAt,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: isDark ? 0.22 : 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 12.5,
                            color: primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
