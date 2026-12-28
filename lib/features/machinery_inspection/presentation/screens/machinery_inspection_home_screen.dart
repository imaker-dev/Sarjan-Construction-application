import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/core/widgets/realtime_notification_listener.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_qr_scanner_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_inspection_bloc.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_inspection_event.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_inspection_state.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/constants/machinery_inspection_strings.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_report_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_task_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machine_health_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/widgets/machine_photo_thumb.dart';

class MachineryInspectionHomeScreen extends StatefulWidget {
  final int initialTab;

  const MachineryInspectionHomeScreen({super.key, this.initialTab = 0});

  @override
  State<MachineryInspectionHomeScreen> createState() =>
      _MachineryInspectionHomeScreenState();
}

class _MachineryInspectionHomeScreenState
    extends State<MachineryInspectionHomeScreen>
    with SingleTickerProviderStateMixin {
  late final MachineryInspectionBloc _bloc;
  late final TabController _tabController;
  final _machineSearchCtrl = TextEditingController();
  bool _myTasksLoaded = false;
  bool _machinesLoaded = false;
  bool _historyLoaded = false;

  @override
  void initState() {
    super.initState();
    _bloc = MachineryInspectionBloc();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 3),
    )..addListener(_onTabChanged);

    _bloc.add(const LoadDepartmentInboxEvent());
    _loadForTab(_tabController.index);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    _loadForTab(_tabController.index);
  }

  void _loadForTab(int index) {
    final siteId = context
        .read<AuthBloc>()
        .state
        .user
        ?.resolveAttendanceAnchor()
        .siteId;
    if (index == 1 && !_myTasksLoaded) {
      _myTasksLoaded = true;
      _bloc.add(const LoadMyTasksEvent(view: 'active'));
    } else if (index == 2 && !_machinesLoaded) {
      _machinesLoaded = true;
      _bloc.add(LoadMachinesListEvent(siteId: siteId));
    } else if (index == 3 && !_historyLoaded) {
      _historyLoaded = true;
      _bloc.add(const LoadMyTasksEvent(view: 'history'));
    }
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    _machineSearchCtrl.dispose();
    _bloc.close();
    super.dispose();
  }

  Future<void> _lookupMachineByQuery() async {
    final q = _machineSearchCtrl.text.trim();
    final siteId = context
        .read<AuthBloc>()
        .state
        .user
        ?.resolveAttendanceAnchor()
        .siteId;
    if (q.isEmpty) {
      _bloc.add(LoadMachinesListEvent(siteId: siteId));
      return;
    }
    try {
      final repo = ServiceLocator.instance.get<MachineryInspectionRepository>();
      final found = await repo.lookupMachines(q: q);
      if (!mounted) return;
      if (found.length == 1) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MachineHealthDetailScreen(
              machineId: found.first.id,
              initialTitle: found.first.name,
            ),
          ),
        );
      } else {
        _bloc.add(LoadMachinesListEvent(siteId: siteId, query: q));
      }
    } catch (_) {
      _bloc.add(LoadMachinesListEvent(siteId: siteId, query: q));
    }
  }

  @override
  Widget build(BuildContext context) {
    final siteId = context
        .read<AuthBloc>()
        .state
        .user
        ?.resolveAttendanceAnchor()
        .siteId;

    return BlocProvider<MachineryInspectionBloc>.value(
      value: _bloc,
      child: RealtimeNotificationListener(
        onNotification: (notif) {
          final e = notif.eventType.toUpperCase();
          if (e.contains('MACHINE')) {
            _bloc.add(const LoadDepartmentInboxEvent());
            if (_myTasksLoaded) {
              _bloc.add(
                LoadMyTasksEvent(
                  view: 'active',
                  status: _bloc.state.myStatusFilter,
                ),
              );
            }
          }
        },
        child: BlocConsumer<MachineryInspectionBloc, MachineryInspectionState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: AppPalette.danger,
                ),
              );
              _bloc.add(const ClearInspectionMessagesEvent());
            } else if (state.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.successMessage!),
                  backgroundColor: AppPalette.success,
                ),
              );
              _bloc.add(const ClearInspectionMessagesEvent());
            }
          },
          builder: (context, state) {
            return Scaffold(
              appBar: AppCommonAppBar(
                title: MachineryInspectionStrings.screenTitle,
                subtitle: MachineryInspectionStrings.screenSubtitle,
                actions: [
                  IconButton(
                    tooltip: MachineryInspectionStrings.scanQr,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MachineQrScannerScreen(),
                        ),
                      );
                    },
                  ),
                ],
                bottom: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: const [
                    Tab(text: MachineryInspectionStrings.deptInboxTab),
                    Tab(text: MachineryInspectionStrings.myTasksTab),
                    Tab(text: MachineryInspectionStrings.machinesTab),
                    Tab(text: MachineryInspectionStrings.historyTab),
                  ],
                ),
              ),
              body: TabBarView(
                controller: _tabController,
                children: [
                  _buildTasksTab(
                    tasks: state.inboxTasks,
                    loading: state.isLoadingInbox,
                    hasMore: state.inboxNextCursor != null,
                    emptyText: MachineryInspectionStrings.noInboxTasks,
                    showClaim: true,
                    isSubmitting: state.isSubmitting,
                    onRefresh: () async {
                      _bloc.add(const LoadDepartmentInboxEvent());
                    },
                    onLoadMore: () => _bloc.add(
                      const LoadDepartmentInboxEvent(loadMore: true),
                    ),
                  ),
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text(
                                MachineryInspectionStrings.allFilter,
                              ),
                              selected: state.myStatusFilter == null,
                              onSelected: (_) => _bloc.add(
                                const LoadMyTasksEvent(view: 'active'),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text(
                                MachineryInspectionStrings.returnedFilter,
                              ),
                              selected: state.myStatusFilter == 'RETURNED',
                              onSelected: (_) => _bloc.add(
                                const LoadMyTasksEvent(
                                  view: 'active',
                                  status: 'RETURNED',
                                ),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _buildTasksTab(
                          tasks: state.myActiveTasks,
                          loading: state.isLoadingMyActive,
                          hasMore: state.myActiveNextCursor != null,
                          emptyText: MachineryInspectionStrings.noMyTasks,
                          showClaim: false,
                          isSubmitting: state.isSubmitting,
                          onRefresh: () async {
                            _bloc.add(
                              LoadMyTasksEvent(
                                view: 'active',
                                status: state.myStatusFilter,
                              ),
                            );
                          },
                          onLoadMore: () => _bloc.add(
                            LoadMyTasksEvent(
                              view: 'active',
                              status: state.myStatusFilter,
                              loadMore: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildMachinesTab(state, siteId),
                  _buildTasksTab(
                    tasks: state.myHistoryTasks,
                    loading: state.isLoadingHistory,
                    hasMore: state.myHistoryNextCursor != null,
                    emptyText: MachineryInspectionStrings.noHistoryTasks,
                    showClaim: false,
                    isSubmitting: state.isSubmitting,
                    onRefresh: () async {
                      _bloc.add(const LoadMyTasksEvent(view: 'history'));
                    },
                    onLoadMore: () => _bloc.add(
                      const LoadMyTasksEvent(view: 'history', loadMore: true),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTasksTab({
    required List<InspectionTaskItem> tasks,
    required bool loading,
    required bool hasMore,
    required String emptyText,
    required bool showClaim,
    required bool isSubmitting,
    required Future<void> Function() onRefresh,
    required VoidCallback onLoadMore,
  }) {
    final theme = Theme.of(context);
    final df = DateFormat('dd MMM, hh:mm a');

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: FilterReflow(
        stateKey: '${tasks.length}_${tasks.isEmpty}_$loading',
        child: loading && tasks.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : tasks.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(32),
                children: [
                  const SizedBox(height: 48),
                  Center(child: Text(emptyText)),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: tasks.length + (hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= tasks.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: OutlinedButton(
                          onPressed: onLoadMore,
                          child: const Text('Load More'),
                        ),
                      ),
                    );
                  }
                  final task = tasks[index];
                  final statusColor = task.isReturned
                      ? AppPalette.danger
                      : task.status == 'SUBMITTED'
                      ? AppPalette.info
                      : task.isInProgress
                      ? AppPalette.warning
                      : AppPalette.success;

                  final cardBg = theme.brightness == Brightness.dark
                      ? Colors.black
                      : Colors.white;

                  return StaggerListRow(
                    index: index,
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 0,
                      color: cardBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: task.overdue
                              ? AppPalette.danger
                              : theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          if (task.reportId != null &&
                              (task.status == 'SUBMITTED' ||
                                  task.status == 'ACCEPTED' ||
                                  task.status == 'CLOSED')) {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => InspectionReportDetailScreen(
                                  reportId: task.reportId!,
                                ),
                              ),
                            );
                          } else {
                            final changed = await Navigator.of(context)
                                .push<bool>(
                                  MaterialPageRoute<bool>(
                                    builder: (_) => InspectionTaskDetailScreen(
                                      taskId: task.id,
                                    ),
                                  ),
                                );
                            if (changed == true && mounted) {
                              _bloc.add(const LoadDepartmentInboxEvent());
                              if (_myTasksLoaded) {
                                _bloc.add(
                                  LoadMyTasksEvent(
                                    view: 'active',
                                    status: _bloc.state.myStatusFilter,
                                  ),
                                );
                              }
                            }
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cardBg,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            border: Border.all(
                                              color: statusColor,
                                            ),
                                          ),
                                          child: Text(
                                            formatApiLabel(task.status),
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: statusColor,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cardBg,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            border: Border.all(
                                              color: theme
                                                  .colorScheme
                                                  .outlineVariant,
                                            ),
                                          ),
                                          child: Text(
                                            formatApiLabel(task.purpose),
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        if (task.reportCode != null &&
                                            task.reportCode!.isNotEmpty)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: cardBg,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                            ),
                                            child: Text(
                                              task.reportCode!,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (task.dueAt != null) ...[
                                    const SizedBox(width: 8),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.schedule_rounded,
                                          size: 13,
                                          color: task.overdue
                                              ? AppPalette.danger
                                              : theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          df.format(task.dueAt!.toLocal()),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: task.overdue
                                                    ? AppPalette.danger
                                                    : theme
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                fontWeight: task.overdue
                                                    ? FontWeight.w700
                                                    : null,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MachinePhotoThumb(
                                    imageUrl: task.machine.primaryPhotoUrl,
                                    size: 72,
                                    borderRadius: 10,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${task.machine.name} (${task.machine.code})',
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        if (task.machine.categoryName != null &&
                                            task
                                                .machine
                                                .categoryName!
                                                .isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            task.machine.categoryName!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color:
                                                      theme.colorScheme.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ],
                                        const SizedBox(height: 3),
                                        Text(
                                          [
                                            if (task.machine.manufacturer !=
                                                    null &&
                                                task
                                                    .machine
                                                    .manufacturer!
                                                    .isNotEmpty)
                                              task.machine.manufacturer!,
                                            if (task.machine.model != null &&
                                                task.machine.model!.isNotEmpty)
                                              task.machine.model!,
                                            if (task
                                                    .machine
                                                    .manufacturingYear !=
                                                null)
                                              '${task.machine.manufacturingYear}',
                                            if (task.machine.energyType !=
                                                    null &&
                                                task
                                                    .machine
                                                    .energyType!
                                                    .isNotEmpty)
                                              formatApiLabel(
                                                task.machine.energyType!,
                                              ),
                                          ].join(' • '),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (task.siteName != null ||
                                  task.storageLocation != null) ...[
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        [
                                          if (task.siteName != null)
                                            task.siteName!,
                                          if (task.storageLocation != null)
                                            task.storageLocation!,
                                        ].join(' • '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                              ],
                              if (task.assignedDepartmentName != null ||
                                  task.leadName != null)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.groups_outlined,
                                      size: 14,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        [
                                          if (task.backingDepartmentName !=
                                                  null &&
                                              task.assignedDepartmentName !=
                                                  null)
                                            '${task.backingDepartmentName} → ${task.assignedDepartmentName}'
                                          else if (task
                                                  .assignedDepartmentName !=
                                              null)
                                            task.assignedDepartmentName!,
                                          if (task.leadName != null)
                                            '${task.leadName}${task.callerRole != null ? ' (${formatApiLabel(task.callerRole!)})' : ''}',
                                          if (task.origin.isNotEmpty)
                                            formatApiLabel(task.origin),
                                        ].join(' • '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              if (task.configurationGap != null &&
                                  task.configurationGap!.trim().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cardBg,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppPalette.warning,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.warning_amber_rounded,
                                        size: 15,
                                        color: AppPalette.warning,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          task.configurationGap!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (showClaim && task.canClaim) ...[
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: FilledButton.tonal(
                                    onPressed: isSubmitting
                                        ? null
                                        : () => _bloc.add(
                                            ClaimInspectionTaskEvent(
                                              taskId: task.id,
                                              expectedVersion: task.version,
                                            ),
                                          ),
                                    child: const Text(
                                      MachineryInspectionStrings.claimTask,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildMachinesTab(MachineryInspectionState state, String? siteId) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: TextField(
            controller: _machineSearchCtrl,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _lookupMachineByQuery(),
            decoration: InputDecoration(
              hintText: MachineryInspectionStrings.searchMachinesHint,
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                onPressed: _lookupMachineByQuery,
              ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              _bloc.add(
                LoadMachinesListEvent(
                  siteId: siteId,
                  query: _machineSearchCtrl.text,
                ),
              );
            },
            child: state.isLoadingMachines && state.machines.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.machines.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(32),
                    children: const [
                      SizedBox(height: 48),
                      Center(
                        child: Text(MachineryInspectionStrings.noMachines),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount:
                        state.machines.length +
                        (state.machinesNextCursor != null ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= state.machines.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: OutlinedButton(
                              onPressed: () => _bloc.add(
                                LoadMachinesListEvent(
                                  siteId: siteId,
                                  query: _machineSearchCtrl.text,
                                  loadMore: true,
                                ),
                              ),
                              child: const Text('Load More'),
                            ),
                          ),
                        );
                      }
                      final m = state.machines[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(
                              Icons.precision_manufacturing_rounded,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            m.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            [
                              m.code,
                              if (m.status != null) formatApiLabel(m.status),
                              if (m.storageLocation != null) m.storageLocation!,
                            ].join(' • '),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => MachineHealthDetailScreen(
                                  machineId: m.id,
                                  initialTitle: m.name,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
