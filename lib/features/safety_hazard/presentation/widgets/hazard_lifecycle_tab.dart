import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../domain/models/hazard.dart';
import '../bloc/hazard_bloc.dart';
import '../bloc/hazard_event.dart';
import '../bloc/hazard_state.dart';
import '../constants/safety_hazard_strings.dart';
import '../screens/hazard_details_screen.dart';

/// Builds non-nested slivers for the Logs tab inside [HazardRegisterScreen]'s
/// single unified [CustomScrollView] so there is no scroll conflict.
List<Widget> buildHazardLifecycleSlivers({
  required BuildContext context,
  required ThemeData theme,
  required HazardState state,
  required String? siteId,
  required int totalEvents,
  required int reportedCount,
  required int progressCount,
  required int closedCount,
}) {
  final primary = theme.colorScheme.primary;
  final isDark = theme.brightness == Brightness.dark;
  final dfDate = DateFormat('dd/MM/yyyy');
  final dfEvent = DateFormat('dd MMM yyyy, hh:mm a');
  final hasDateFilter =
      state.lifecycleFrom != null && state.lifecycleTo != null;
  final dateLabel = hasDateFilter
      ? '${dfDate.format(state.lifecycleFrom!)} - ${dfDate.format(state.lifecycleTo!)}'
      : SafetyHazardStrings.dateRangeLabel;

  void selectEventType(String? apiType) {
    context.read<HazardBloc>().add(
      LoadHazardsLifecycle(
        siteId: siteId,
        eventType: apiType,
        clearEventType: apiType == null,
        from: state.lifecycleFrom,
        to: state.lifecycleTo,
      ),
    );
  }

  Future<void> pickDateRange() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initialRange =
        (state.lifecycleFrom != null && state.lifecycleTo != null)
        ? DateTimeRange(
            start: state.lifecycleFrom!,
            end: state.lifecycleTo!.isAfter(today) ? today : state.lifecycleTo!,
          )
        : null;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange: initialRange,
    );
    if (picked == null || !context.mounted) return;
    context.read<HazardBloc>().add(
      LoadHazardsLifecycle(
        siteId: siteId,
        eventType: state.lifecycleEventType,
        from: picked.start,
        to: picked.end,
      ),
    );
  }

  return [
    SliverToBoxAdapter(
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 40,
            child: Container(
              decoration: BoxDecoration(
                color: primary,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
            child: Row(
              children: [
                Expanded(
                  child: _LogKpiCard(
                    icon: Icons.format_list_bulleted_rounded,
                    count: '$totalEvents',
                    label: 'Events',
                    color: primary,
                    isSelected: state.lifecycleEventType == null,
                    onTap: () => selectEventType(null),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _LogKpiCard(
                    icon: Icons.flag_outlined,
                    count: '$reportedCount',
                    label: 'Reported',
                    color: AppPalette.info,
                    isSelected: state.lifecycleEventType == 'REPORTED',
                    onTap: () => selectEventType('REPORTED'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _LogKpiCard(
                    icon: Icons.autorenew_rounded,
                    count: '$progressCount',
                    label: 'Progress',
                    color: Colors.amber.shade700,
                    isSelected: state.lifecycleEventType == 'PROGRESS',
                    onTap: () => selectEventType('PROGRESS'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _LogKpiCard(
                    icon: Icons.check_circle_outline_rounded,
                    count: '$closedCount',
                    label: 'Closed',
                    color: AppPalette.success,
                    isSelected: state.lifecycleEventType == 'CLOSED',
                    onTap: () => selectEventType('CLOSED'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: pickDateRange,
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: isDark ? 0.45 : 0.6),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: primary,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              dateLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (hasDateFilter) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      context.read<HazardBloc>().add(
                        LoadHazardsLifecycle(
                          siteId: siteId,
                          eventType: state.lifecycleEventType,
                          clearDateRange: true,
                        ),
                      );
                    },
                    child: const Text(SafetyHazardStrings.clearDates),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _EventFilterChip(
                    label: SafetyHazardStrings.allEvents,
                    selected: state.lifecycleEventType == null,
                    onSelected: () => selectEventType(null),
                  ),
                  ...HazardLifecycleEventType.values.map((type) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _EventFilterChip(
                        label: type.label,
                        selected: state.lifecycleEventType == type.apiValue,
                        onSelected: () => selectEventType(type.apiValue),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    if (state.isLoadingLifecycle && state.lifecycleItems.isEmpty)
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      )
    else if (state.lifecycleItems.isEmpty)
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Icon(
                Icons.timeline_rounded,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.4),
              ),
              const SizedBox(height: 12),
              Text(
                SafetyHazardStrings.noLifecycleEvents,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                SafetyHazardStrings.noLifecycleEventsDesc,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      )
    else
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
        sliver: SliverList.separated(
          itemCount:
              state.lifecycleItems.length +
              (state.isLoadingMoreLifecycle ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index >= state.lifecycleItems.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              );
            }
            final evt = state.lifecycleItems[index];
            return _LifecycleEventCard(
              event: evt,
              formattedTime: dfEvent.format(evt.timestamp.toLocal()),
              onTap: evt.hazardId == null || evt.hazardId!.isEmpty
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => HazardDetailsScreen(
                            hazardId: evt.hazardId!,
                            initialTab: 1,
                          ),
                        ),
                      );
                    },
            );
          },
        ),
      ),
  ];
}

class HazardLifecycleTab extends StatefulWidget {
  final String? siteId;

  const HazardLifecycleTab({super.key, this.siteId});

  @override
  State<HazardLifecycleTab> createState() => _HazardLifecycleTabState();
}

class _HazardLifecycleTabState extends State<HazardLifecycleTab> {
  final ScrollController _scrollController = ScrollController();
  int? _cachedTotalEvents;
  int? _cachedReportedCount;
  int? _cachedProgressCount;
  int? _cachedClosedCount;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      final state = context.read<HazardBloc>().state;
      if (state.hasMoreLifecycle && !state.isLoadingMoreLifecycle) {
        context.read<HazardBloc>().add(const LoadMoreHazardsLifecycle());
      }
    }
  }

  Future<void> _pickDateRange(BuildContext context, HazardState state) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initialRange =
        (state.lifecycleFrom != null && state.lifecycleTo != null)
        ? DateTimeRange(
            start: state.lifecycleFrom!,
            end: state.lifecycleTo!.isAfter(today) ? today : state.lifecycleTo!,
          )
        : null;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange: initialRange,
    );
    if (picked == null || !context.mounted) return;
    context.read<HazardBloc>().add(
      LoadHazardsLifecycle(
        siteId: widget.siteId,
        eventType: state.lifecycleEventType,
        from: picked.start,
        to: picked.end,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dfDate = DateFormat('dd/MM/yyyy');
    final dfEvent = DateFormat('dd MMM yyyy, hh:mm a');

    return BlocBuilder<HazardBloc, HazardState>(
      builder: (context, state) {
        final hasDateFilter =
            state.lifecycleFrom != null && state.lifecycleTo != null;
        final dateLabel = hasDateFilter
            ? '${dfDate.format(state.lifecycleFrom!)} - ${dfDate.format(state.lifecycleTo!)}'
            : SafetyHazardStrings.dateRangeLabel;
        final primary = theme.colorScheme.primary;
        final isDark = theme.brightness == Brightness.dark;

        // Cache counts from unfiltered lifecycle load so tapping cards/chips never changes KPI numbers
        if (state.lifecycleEventType == null &&
            state.lifecycleItems.isNotEmpty) {
          _cachedTotalEvents = state.lifecycleItems.length;
          _cachedReportedCount = state.lifecycleItems
              .where((e) => e.eventType.toUpperCase() == 'REPORTED')
              .length;
          _cachedProgressCount = state.lifecycleItems
              .where((e) => e.eventType.toUpperCase() == 'PROGRESS')
              .length;
          _cachedClosedCount = state.lifecycleItems
              .where((e) => e.eventType.toUpperCase() == 'CLOSED')
              .length;
        }
        final totalEvents = _cachedTotalEvents ?? state.lifecycleItems.length;
        final reportedCount = _cachedReportedCount ??
            state.lifecycleItems
                .where((e) => e.eventType.toUpperCase() == 'REPORTED')
                .length;
        final progressCount = _cachedProgressCount ??
            state.lifecycleItems
                .where((e) => e.eventType.toUpperCase() == 'PROGRESS')
                .length;
        final closedCount = _cachedClosedCount ??
            state.lifecycleItems
                .where((e) => e.eventType.toUpperCase() == 'CLOSED')
                .length;

        void selectEventType(String? apiType) {
          context.read<HazardBloc>().add(
            LoadHazardsLifecycle(
              siteId: widget.siteId,
              eventType: apiType,
              clearEventType: apiType == null,
              from: state.lifecycleFrom,
              to: state.lifecycleTo,
            ),
          );
        }

        return Column(
          children: [
            // Curved primary backdrop extending halfway behind the 4 floating KPI cards
            Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 40,
                  child: Container(
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(24),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _LogKpiCard(
                          icon: Icons.format_list_bulleted_rounded,
                          count: '$totalEvents',
                          label: 'Events',
                          color: primary,
                          isSelected: state.lifecycleEventType == null,
                          onTap: () => selectEventType(null),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LogKpiCard(
                          icon: Icons.flag_outlined,
                          count: '$reportedCount',
                          label: 'Reported',
                          color: AppPalette.info,
                          isSelected: state.lifecycleEventType == 'REPORTED',
                          onTap: () => selectEventType('REPORTED'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LogKpiCard(
                          icon: Icons.autorenew_rounded,
                          count: '$progressCount',
                          label: 'Progress',
                          color: Colors.amber.shade700,
                          isSelected: state.lifecycleEventType == 'PROGRESS',
                          onTap: () => selectEventType('PROGRESS'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LogKpiCard(
                          icon: Icons.check_circle_outline_rounded,
                          count: '$closedCount',
                          label: 'Closed',
                          color: AppPalette.success,
                          isSelected: state.lifecycleEventType == 'CLOSED',
                          onTap: () => selectEventType('CLOSED'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Date range + rounded pill event chips
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _pickDateRange(context, state),
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: isDark ? 0.45 : 0.6),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: primary,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    dateLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (hasDateFilter) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            context.read<HazardBloc>().add(
                              LoadHazardsLifecycle(
                                siteId: widget.siteId,
                                eventType: state.lifecycleEventType,
                                clearDateRange: true,
                              ),
                            );
                          },
                          child: const Text(SafetyHazardStrings.clearDates),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _EventFilterChip(
                          label: SafetyHazardStrings.allEvents,
                          selected: state.lifecycleEventType == null,
                          onSelected: () {
                            context.read<HazardBloc>().add(
                              LoadHazardsLifecycle(
                                siteId: widget.siteId,
                                clearEventType: true,
                                from: state.lifecycleFrom,
                                to: state.lifecycleTo,
                              ),
                            );
                          },
                        ),
                        ...HazardLifecycleEventType.values.map((type) {
                          return Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _EventFilterChip(
                              label: type.label,
                              selected:
                                  state.lifecycleEventType == type.apiValue,
                              onSelected: () {
                                context.read<HazardBloc>().add(
                                  LoadHazardsLifecycle(
                                    siteId: widget.siteId,
                                    eventType: type.apiValue,
                                    from: state.lifecycleFrom,
                                    to: state.lifecycleTo,
                                  ),
                                );
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Lifecycle List
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  final bloc = context.read<HazardBloc>();
                  bloc.add(
                    LoadHazardsLifecycle(
                      siteId: widget.siteId,
                      eventType: state.lifecycleEventType,
                      from: state.lifecycleFrom,
                      to: state.lifecycleTo,
                    ),
                  );
                  await bloc.stream.firstWhere((s) => !s.isLoadingLifecycle);
                },
                child: state.isLoadingLifecycle && state.lifecycleItems.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : state.lifecycleItems.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(32),
                        children: [
                          const SizedBox(height: 48),
                          Icon(
                            Icons.timeline_rounded,
                            size: 48,
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            SafetyHazardStrings.noLifecycleEvents,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            SafetyHazardStrings.noLifecycleEventsDesc,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount:
                            state.lifecycleItems.length +
                            (state.isLoadingMoreLifecycle ? 1 : 0),
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          if (index >= state.lifecycleItems.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          }
                          final evt = state.lifecycleItems[index];
                          return _LifecycleEventCard(
                            event: evt,
                            formattedTime: dfEvent.format(
                              evt.timestamp.toLocal(),
                            ),
                            onTap: evt.hazardId == null || evt.hazardId!.isEmpty
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => HazardDetailsScreen(
                                          hazardId: evt.hazardId!,
                                          initialTab: 1,
                                        ),
                                      ),
                                    );
                                  },
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LogKpiCard extends StatelessWidget {
  final IconData icon;
  final String count;
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback? onTap;

  const _LogKpiCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: isSelected
          ? Color.alphaBlend(
              color.withValues(alpha: isDark ? 0.18 : 0.08),
              theme.cardColor,
            )
          : theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? color
                  : theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.45 : 0.45),
              width: isSelected ? 1.6 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(height: 5),
              Text(
                count,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? color : theme.colorScheme.onSurface,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      isSelected ? color : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _EventFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onSelected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _LifecycleEventCard extends StatelessWidget {
  final HazardTimelineEvent event;
  final String formattedTime;
  final VoidCallback? onTap;

  const _LifecycleEventCard({
    required this.event,
    required this.formattedTime,
    this.onTap,
  });

  Color _badgeColor(String eventType) {
    switch (eventType.toUpperCase()) {
      case 'REPORTED':
        return Colors.blue;
      case 'ACCEPTED':
      case 'ASSIGNED':
        return Colors.indigo;
      case 'PROGRESS':
      case 'UPDATED':
        return Colors.amber.shade700;
      case 'RESOLUTION_SUBMITTED':
      case 'REVIEWED':
        return Colors.teal;
      case 'CLOSED':
        return Colors.green;
      case 'RETURNED':
      case 'REOPENED':
        return Colors.deepOrange;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeColor = _badgeColor(event.eventType);
    final eventTypeLabel =
        HazardLifecycleEventType.fromApi(event.eventType)?.label ??
        event.eventType;

    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.38 : 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.045),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: status badge + timestamp
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(
                          alpha: isDark ? 0.24 : 0.13,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        eventTypeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: badgeColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formattedTime,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (event.hazardTitle != null &&
                    event.hazardTitle!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    event.hazardTitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
                if (event.hazardCode != null &&
                    event.hazardCode!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    event.hazardCode!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                ],
                if (event.description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    event.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (event.siteName != null &&
                        event.siteName!.isNotEmpty) ...[
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.warning.withValues(
                              alpha: isDark ? 0.22 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            event.siteName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.warning,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        event.actorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (onTap != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: primary.withValues(
                            alpha: isDark ? 0.22 : 0.10,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: primary,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 13.5,
                              color: primary,
                            ),
                          ],
                        ),
                      ),
                    ],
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
