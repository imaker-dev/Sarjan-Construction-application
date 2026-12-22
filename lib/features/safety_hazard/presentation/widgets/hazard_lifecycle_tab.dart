import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../domain/models/hazard.dart';
import '../bloc/hazard_bloc.dart';
import '../bloc/hazard_event.dart';
import '../bloc/hazard_state.dart';
import '../constants/safety_hazard_strings.dart';
import '../screens/hazard_details_screen.dart';

class HazardLifecycleTab extends StatefulWidget {
  final String? siteId;

  const HazardLifecycleTab({super.key, this.siteId});

  @override
  State<HazardLifecycleTab> createState() => _HazardLifecycleTabState();
}

class _HazardLifecycleTabState extends State<HazardLifecycleTab> {
  final ScrollController _scrollController = ScrollController();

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

  Future<void> _pickDateRange(
    BuildContext context,
    HazardState state,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initialRange = (state.lifecycleFrom != null &&
            state.lifecycleTo != null)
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
    final dfDate = DateFormat('dd MMM yyyy');
    final dfEvent = DateFormat('dd MMM yyyy, hh:mm a');

    return BlocBuilder<HazardBloc, HazardState>(
      builder: (context, state) {
        final hasDateFilter =
            state.lifecycleFrom != null && state.lifecycleTo != null;
        final dateLabel = hasDateFilter
            ? '${dfDate.format(state.lifecycleFrom!)} - ${dfDate.format(state.lifecycleTo!)}'
            : SafetyHazardStrings.dateRangeLabel;

        return Column(
          children: [
            // Filter Bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  bottom: BorderSide(
                    color: theme.dividerColor.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDateRange(context, state),
                          icon: const Icon(Icons.date_range_rounded, size: 18),
                          label: Text(
                            dateLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            visualDensity: VisualDensity.compact,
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
                  const SizedBox(height: 8),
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
                            padding: const EdgeInsets.only(left: 6),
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
                            itemCount: state.lifecycleItems.length +
                                (state.isLoadingMoreLifecycle ? 1 : 0),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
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
                                onTap: evt.hazardId == null ||
                                        evt.hazardId!.isEmpty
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
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      visualDensity: VisualDensity.compact,
      labelStyle: theme.textTheme.labelSmall?.copyWith(
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurfaceVariant,
      ),
      selectedColor: theme.colorScheme.primary,
      backgroundColor:
          theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      side: BorderSide(
        color: selected
            ? theme.colorScheme.primary
            : theme.dividerColor.withValues(alpha: 0.3),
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

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.dividerColor.withValues(alpha: 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              eventTypeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: badgeColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        if (event.hazardCode != null &&
                            event.hazardCode!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              event.hazardCode!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formattedTime,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11,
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
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (event.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  event.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      event.actorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (event.siteName != null && event.siteName!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        event.siteName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
