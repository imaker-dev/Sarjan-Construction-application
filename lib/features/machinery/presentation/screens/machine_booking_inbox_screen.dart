import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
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
  final ScrollController _scrollController = ScrollController();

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

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      final state = _bloc.state;
      if (!state.isLoadingMore &&
          !state.isLoadingInbox &&
          state.nextCursor != null) {
        _bloc.add(const LoadMoreMachineryBookingInboxRequested());
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
    String fmt(String? raw) {
      if (raw == null || raw.trim().isEmpty) return '—';
      final dt = DateTime.tryParse(raw)?.toLocal();
      if (dt == null) return raw;
      final y = dt.year.toString().padLeft(4, '0');
      final m = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      final hh = dt.hour.toString().padLeft(2, '0');
      final mm = dt.minute.toString().padLeft(2, '0');
      return '$d/$m/$y $hh:$mm';
    }

    return '${fmt(startRaw)} → ${fmt(endRaw)}';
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
        return Colors.grey;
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
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<MachineryBookingBloc, MachineryBookingState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
            _bloc.add(const ClearMachineryBookingMessages());
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Machinery Requests Inbox',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: state.isLoadingInbox
                      ? null
                      : () => _reloadInbox(
                            siteId: state.selectedSiteId,
                            status: state.selectedStatus,
                          ),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            body: Column(
              children: [
                _buildFiltersBar(state),
                const Divider(height: 1),
                Expanded(
                  child: _buildListBody(state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFiltersBar(MachineryBookingState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.sites.isNotEmpty) ...[
            DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: state.selectedSiteId,
              decoration: InputDecoration(
                labelText: 'Filter by Site',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All Sites'),
                ),
                ...state.sites.map(
                  (site) => DropdownMenuItem<String?>(
                    value: site.id,
                    child: Text(
                      site.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (siteId) {
                _reloadInbox(
                  siteId: siteId,
                  status: state.selectedStatus,
                );
              },
            ),
            const SizedBox(height: 8),
          ],
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statusFilters.map((entry) {
                final (value, label) = entry;
                final selected = state.selectedStatus == value;
                final primary = Theme.of(context).colorScheme.primary;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.w500,
                        color: selected ? primary : null,
                      ),
                    ),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: primary.withValues(alpha: 0.12),
                    side: BorderSide(
                      color: selected
                          ? primary
                          : Theme.of(context)
                              .colorScheme
                              .outline
                              .withValues(alpha: 0.25),
                      width: selected ? 1.4 : 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onSelected: (_) {
                      _reloadInbox(
                        siteId: state.selectedSiteId,
                        status: value,
                      );
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListBody(MachineryBookingState state) {
    if (state.isLoadingInbox && state.items.isEmpty) {
      return const AppShimmerList(itemCount: 6, showAvatar: false, lines: 3);
    }

    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => _reloadInbox(
          siteId: state.selectedSiteId,
          status: state.selectedStatus,
        ),
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: const Center(
                child: CommonEmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'No Machinery Requests',
                  message: 'Try changing the status or site filter.',
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _reloadInbox(
        siteId: state.selectedSiteId,
        status: state.selectedStatus,
      ),
      child: ListView.separated(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 12),
        itemCount: state.items.length + (state.nextCursor != null ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: state.isLoadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        onPressed: () => _bloc.add(
                          const LoadMoreMachineryBookingInboxRequested(),
                        ),
                        child: const Text('Load More'),
                      ),
              ),
            );
          }

          final item = state.items[index];
          return _buildRequestCard(item, state);
        },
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

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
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
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: primary.withValues(alpha: isDark ? 0.35 : 0.25),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      item.code,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                        color: primary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  _chip(item.priority.label, priorityColor),
                  const SizedBox(width: 6),
                  _chip(item.status.label, statusColor),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MachineryImageThumbnail(
                    imagePath: photoUrl,
                    width: 56,
                    height: 56,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.workTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          machineOrCategory,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.machine != null &&
                            item.machine!.manufacturer.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            '${item.machine!.manufacturer} ${item.machine!.model}'
                                .trim(),
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(
                height: 1,
                color: isDark
                    ? Colors.white10
                    : Colors.grey.withValues(alpha: 0.15),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  if (item.requestingDepartmentName != null)
                    _metaItem(
                      Icons.apartment_outlined,
                      item.requestingDepartmentName!,
                    ),
                  if (item.requesterName != null)
                    _metaItem(
                      Icons.person_outline,
                      item.requesterEmployeeCode != null
                          ? '${item.requesterName} (${item.requesterEmployeeCode})'
                          : item.requesterName!,
                    ),
                  if (item.siteName != null)
                    _metaItem(Icons.location_on_outlined, item.siteName!),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _formatWindow(
                        item.requestedStartAt,
                        item.requestedEndAt,
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (item.operatorRequired) ...[
                    _chip('Operator', AppPalette.info),
                    const SizedBox(width: 6),
                  ],
                  if (item.allocation != null)
                    _chip(
                      item.allocation!.status.label,
                      AppPalette.success,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _metaItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
