import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/pinned_segment_header_delegate.dart';
import 'package:sarjan_construction/core/widgets/realtime_notification_listener.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_qr_scanner_screen.dart';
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
  bool _inboxLoaded = false;
  bool _myTasksLoaded = false;
  bool _machinesLoaded = false;
  bool _historyLoaded = false;

  // Tappable KPI filter state per tab
  String? _inboxKpiFilter;
  String? _myKpiFilter;
  String? _machinesKpiFilter;
  String? _historyKpiFilter;

  // Cached unfiltered counts for My Tasks so API status=RETURNED never overwrites KPI cards
  int _cachedMyTotal = 0;
  int _cachedMyAssigned = 0;
  int _cachedMyInProgress = 0;
  int _cachedMyOverdue = 0;
  bool _hasCachedMyCounts = false;

  @override
  void initState() {
    super.initState();
    _bloc = MachineryInspectionBloc();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 3),
    )..addListener(_onTabChanged);

    _loadForTab(_tabController.index);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() {});
    _loadForTab(_tabController.index);
  }

  void _loadForTab(int index) {
    final siteId = context
        .read<AuthBloc>()
        .state
        .user
        ?.resolveAttendanceAnchor()
        .siteId;
    if (index == 0 && !_myTasksLoaded) {
      _myTasksLoaded = true;
      _bloc.add(const LoadMyTasksEvent(view: 'active'));
    } else if (index == 1 && !_inboxLoaded) {
      _inboxLoaded = true;
      _bloc.add(const LoadDepartmentInboxEvent());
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
            if (_inboxLoaded) {
              _bloc.add(const LoadDepartmentInboxEvent());
            }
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
            final theme = Theme.of(context);
            final primary = theme.colorScheme.primary;
            final isDark = theme.brightness == Brightness.dark;
            final topPad = MediaQuery.paddingOf(context).top;
            final activeIdx = _tabController.index;

            if (!state.isLoadingMyActive && state.myStatusFilter == null) {
              _cachedMyTotal = state.myActiveTasks.length;
              _cachedMyAssigned = state.myActiveTasks
                  .where((t) => t.isAssigned)
                  .length;
              _cachedMyInProgress = state.myActiveTasks
                  .where((t) => t.isInProgress)
                  .length;
              _cachedMyOverdue = state.myActiveTasks
                  .where((t) => t.overdue)
                  .length;
              _hasCachedMyCounts = true;
            }

            final filteredInbox = _filterInboxTasks(state.inboxTasks);
            final filteredMyTasks = _filterMyTasks(state.myActiveTasks);
            final filteredMachines = _filterMachines(state.machines);
            final filteredHistory = _filterHistoryTasks(state.myHistoryTasks);

            return Scaffold(
              body: Column(
                children: [
                  Container(height: topPad, color: primary),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        if (activeIdx == 0) {
                          _bloc.add(
                            LoadMyTasksEvent(
                              view: 'active',
                              status: state.myStatusFilter,
                            ),
                          );
                        } else if (activeIdx == 1) {
                          _bloc.add(const LoadDepartmentInboxEvent());
                        } else if (activeIdx == 2) {
                          _bloc.add(
                            LoadMachinesListEvent(
                              siteId: siteId,
                              query: _machineSearchCtrl.text,
                            ),
                          );
                        } else {
                          _bloc.add(const LoadMyTasksEvent(view: 'history'));
                        }
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Container(
                              width: double.infinity,
                              color: primary,
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                              child: Row(
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () =>
                                        Navigator.of(context).maybePop(),
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withValues(alpha: 0.16),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.arrow_back_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          MachineryInspectionStrings
                                              .screenTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            height: 1.15,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          (context
                                                      .read<AuthBloc>()
                                                      .state
                                                      .user
                                                      ?.isMachineryUser ??
                                                  false)
                                              ? 'Machinery Dept • Health & Readiness'
                                              : MachineryInspectionStrings
                                                  .screenSubtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Tooltip(
                                    message: MachineryInspectionStrings.scanQr,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const MachineQrScannerScreen(),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.qr_code_scanner_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: PinnedSegmentHeaderDelegate(
                              height: 60,
                              backgroundColor: primary,
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 8),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: AnimatedBuilder(
                                    animation: _tabController,
                                    builder: (context, _) {
                                      const tabs = [
                                        'My Tasks',
                                        'Inbox',
                                        'Machines',
                                        'History',
                                      ];
                                      return Row(
                                        children: [
                                          for (var i = 0; i < tabs.length; i++)
                                            Expanded(
                                              child: InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(11),
                                                onTap: () =>
                                                    _tabController.animateTo(i),
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 180,
                                                  ),
                                                  height: 36,
                                                  decoration: BoxDecoration(
                                                    color: _tabController
                                                                .index ==
                                                            i
                                                        ? Colors.white
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            11),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    tabs[i],
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: _tabController
                                                                  .index ==
                                                              i
                                                          ? primary
                                                          : Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (activeIdx == 0) ...[
                            _buildKpiHeaderSliver(
                              theme,
                              primary,
                              _taskKpis(state.myActiveTasks, primary),
                            ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 12, 14, 4),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _pillChip(
                                        theme,
                                        isDark,
                                        label: MachineryInspectionStrings
                                            .allFilter,
                                        selected:
                                            state.myStatusFilter == null &&
                                            _myKpiFilter == null,
                                        onTap: () {
                                          setState(() => _myKpiFilter = null);
                                          if (state.myStatusFilter != null) {
                                            _bloc.add(
                                              const LoadMyTasksEvent(
                                                view: 'active',
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      _pillChip(
                                        theme,
                                        isDark,
                                        label: 'Assigned',
                                        selected:
                                            state.myStatusFilter == null &&
                                            _myKpiFilter == 'ASSIGNED',
                                        onTap: () {
                                          setState(
                                            () => _myKpiFilter = 'ASSIGNED',
                                          );
                                          if (state.myStatusFilter != null) {
                                            _bloc.add(
                                              const LoadMyTasksEvent(
                                                view: 'active',
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      _pillChip(
                                        theme,
                                        isDark,
                                        label: 'In Progress',
                                        selected:
                                            state.myStatusFilter == null &&
                                            _myKpiFilter == 'IN_PROGRESS',
                                        onTap: () {
                                          setState(
                                            () => _myKpiFilter = 'IN_PROGRESS',
                                          );
                                          if (state.myStatusFilter != null) {
                                            _bloc.add(
                                              const LoadMyTasksEvent(
                                                view: 'active',
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      _pillChip(
                                        theme,
                                        isDark,
                                        label: MachineryInspectionStrings
                                            .returnedFilter,
                                        selected:
                                            state.myStatusFilter == 'RETURNED',
                                        onTap: () {
                                          setState(() => _myKpiFilter = null);
                                          _bloc.add(
                                            const LoadMyTasksEvent(
                                              view: 'active',
                                              status: 'RETURNED',
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            ..._buildTaskListSlivers(
                              tasks: filteredMyTasks,
                              loading: state.isLoadingMyActive,
                              hasMore:
                                  _myKpiFilter == null &&
                                  state.myActiveNextCursor != null,
                              emptyText: MachineryInspectionStrings.noMyTasks,
                              showClaim: false,
                              isSubmitting: state.isSubmitting,
                              onLoadMore: () => _bloc.add(
                                LoadMyTasksEvent(
                                  view: 'active',
                                  status: state.myStatusFilter,
                                  loadMore: true,
                                ),
                              ),
                            ),
                          ] else if (activeIdx == 1) ...[
                            _buildKpiHeaderSliver(
                              theme,
                              primary,
                              _inboxKpis(state.inboxTasks, primary),
                            ),
                            ..._buildTaskListSlivers(
                              tasks: filteredInbox,
                              loading: state.isLoadingInbox,
                              hasMore:
                                  _inboxKpiFilter == null &&
                                  state.inboxNextCursor != null,
                              emptyText:
                                  MachineryInspectionStrings.noInboxTasks,
                              showClaim: true,
                              isSubmitting: state.isSubmitting,
                              onLoadMore: () => _bloc.add(
                                const LoadDepartmentInboxEvent(loadMore: true),
                              ),
                            ),
                          ] else if (activeIdx == 2) ...[
                            _buildKpiHeaderSliver(
                              theme,
                              primary,
                              _machineKpis(state.machines, primary),
                            ),
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: PinnedSegmentHeaderDelegate(
                                height: 66,
                                backgroundColor: theme.scaffoldBackgroundColor,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    10,
                                    14,
                                    8,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: theme.cardColor,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: theme
                                                  .colorScheme.outlineVariant
                                                  .withValues(
                                                alpha: isDark ? 0.45 : 0.6,
                                              ),
                                            ),
                                          ),
                                          child: TextField(
                                            controller: _machineSearchCtrl,
                                            textInputAction:
                                                TextInputAction.search,
                                            onSubmitted: (_) =>
                                                _lookupMachineByQuery(),
                                            decoration: const InputDecoration(
                                              hintText:
                                                  MachineryInspectionStrings
                                                      .searchMachinesHint,
                                              prefixIcon: Icon(
                                                Icons.search_rounded,
                                                size: 20,
                                              ),
                                              border: InputBorder.none,
                                              isDense: true,
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      InkWell(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                        onTap: _lookupMachineByQuery,
                                        child: Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: primary,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            ..._buildMachinesSlivers(
                              state,
                              filteredMachines,
                              siteId,
                            ),
                          ] else ...[
                            _buildKpiHeaderSliver(
                              theme,
                              primary,
                              _historyKpis(state.myHistoryTasks, primary),
                            ),
                            ..._buildTaskListSlivers(
                              tasks: filteredHistory,
                              loading: state.isLoadingHistory,
                              hasMore:
                                  _historyKpiFilter == null &&
                                  state.myHistoryNextCursor != null,
                              emptyText:
                                  MachineryInspectionStrings.noHistoryTasks,
                              showClaim: false,
                              isSubmitting: state.isSubmitting,
                              onLoadMore: () => _bloc.add(
                                const LoadMyTasksEvent(
                                  view: 'history',
                                  loadMore: true,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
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

  List<InspectionTaskItem> _filterInboxTasks(List<InspectionTaskItem> items) {
    return switch (_inboxKpiFilter) {
      'OVERDUE' => items.where((t) => t.overdue).toList(),
      'ASSIGNED' => items.where((t) => t.isAssigned).toList(),
      'IN_PROGRESS' => items.where((t) => t.isInProgress).toList(),
      _ => items,
    };
  }

  List<InspectionTaskItem> _filterMyTasks(List<InspectionTaskItem> items) {
    if (_bloc.state.myStatusFilter != null) return items;
    return switch (_myKpiFilter) {
      'ASSIGNED' => items.where((t) => t.isAssigned).toList(),
      'IN_PROGRESS' => items.where((t) => t.isInProgress).toList(),
      'OVERDUE' => items.where((t) => t.overdue).toList(),
      _ => items,
    };
  }

  List<InspectionMachineSummary> _filterMachines(
    List<InspectionMachineSummary> items,
  ) {
    return switch (_machinesKpiFilter) {
      'REGISTERED' =>
        items
            .where((m) => (m.status ?? '').toUpperCase() == 'REGISTERED')
            .toList(),
      'ACTIVE' =>
        items.where((m) => (m.status ?? '').toUpperCase() == 'ACTIVE').toList(),
      'OTHER' =>
        items.where((m) {
          final s = (m.status ?? '').toUpperCase();
          return s != 'REGISTERED' && s != 'ACTIVE';
        }).toList(),
      _ => items,
    };
  }

  List<InspectionTaskItem> _filterHistoryTasks(List<InspectionTaskItem> items) {
    return switch (_historyKpiFilter) {
      'COMPLETED' =>
        items
            .where(
              (t) =>
                  t.status == 'COMPLETED' ||
                  t.status == 'ACCEPTED' ||
                  t.status == 'CLOSED',
            )
            .toList(),
      'AWAITING_REVIEW' =>
        items
            .where(
              (t) => t.status == 'AWAITING_REVIEW' || t.status == 'SUBMITTED',
            )
            .toList(),
      'REINSPECTION' =>
        items
            .where(
              (t) =>
                  (t.reportStatus ?? '').toUpperCase() ==
                      'REINSPECTION_REQUIRED' ||
                  t.isReturned,
            )
            .toList(),
      _ => items,
    };
  }

  void _onTapMyKpi(String? filter) {
    final next = (filter != null && _myKpiFilter == filter) ? null : filter;
    setState(() => _myKpiFilter = next);
    if (_bloc.state.myStatusFilter != null) {
      _bloc.add(const LoadMyTasksEvent(view: 'active'));
    }
  }

  List<_InspKpiData> _inboxKpis(List<InspectionTaskItem> items, Color primary) {
    return [
      _InspKpiData(
        Icons.inbox_outlined,
        '${items.length}',
        'Total',
        primary,
        isSelected: _inboxKpiFilter == null,
        onTap: () => setState(() => _inboxKpiFilter = null),
      ),
      _InspKpiData(
        Icons.warning_amber_rounded,
        '${items.where((t) => t.overdue).length}',
        'Overdue',
        AppPalette.danger,
        isSelected: _inboxKpiFilter == 'OVERDUE',
        onTap: () => setState(
          () => _inboxKpiFilter = _inboxKpiFilter == 'OVERDUE'
              ? null
              : 'OVERDUE',
        ),
      ),
      _InspKpiData(
        Icons.assignment_ind_outlined,
        '${items.where((t) => t.isAssigned).length}',
        'Assigned',
        AppPalette.info,
        isSelected: _inboxKpiFilter == 'ASSIGNED',
        onTap: () => setState(
          () => _inboxKpiFilter = _inboxKpiFilter == 'ASSIGNED'
              ? null
              : 'ASSIGNED',
        ),
      ),
      _InspKpiData(
        Icons.schedule_rounded,
        '${items.where((t) => t.isInProgress).length}',
        'In prog.',
        AppPalette.warning,
        isSelected: _inboxKpiFilter == 'IN_PROGRESS',
        onTap: () => setState(
          () => _inboxKpiFilter = _inboxKpiFilter == 'IN_PROGRESS'
              ? null
              : 'IN_PROGRESS',
        ),
      ),
    ];
  }

  List<_InspKpiData> _taskKpis(List<InspectionTaskItem> items, Color primary) {
    final total = _hasCachedMyCounts ? _cachedMyTotal : items.length;
    final assigned = _hasCachedMyCounts
        ? _cachedMyAssigned
        : items.where((t) => t.isAssigned).length;
    final inProg = _hasCachedMyCounts
        ? _cachedMyInProgress
        : items.where((t) => t.isInProgress).length;
    final overdue = _hasCachedMyCounts
        ? _cachedMyOverdue
        : items.where((t) => t.overdue).length;
    final noApiFilter = _bloc.state.myStatusFilter == null;
    return [
      _InspKpiData(
        Icons.format_list_bulleted_rounded,
        '$total',
        'Total',
        primary,
        isSelected: noApiFilter && _myKpiFilter == null,
        onTap: () => _onTapMyKpi(null),
      ),
      _InspKpiData(
        Icons.assignment_ind_outlined,
        '$assigned',
        'Assigned',
        AppPalette.info,
        isSelected: noApiFilter && _myKpiFilter == 'ASSIGNED',
        onTap: () => _onTapMyKpi('ASSIGNED'),
      ),
      _InspKpiData(
        Icons.schedule_rounded,
        '$inProg',
        'In prog.',
        AppPalette.warning,
        isSelected: noApiFilter && _myKpiFilter == 'IN_PROGRESS',
        onTap: () => _onTapMyKpi('IN_PROGRESS'),
      ),
      _InspKpiData(
        Icons.warning_amber_rounded,
        '$overdue',
        'Overdue',
        AppPalette.danger,
        isSelected: noApiFilter && _myKpiFilter == 'OVERDUE',
        onTap: () => _onTapMyKpi('OVERDUE'),
      ),
    ];
  }

  List<_InspKpiData> _machineKpis(
    List<InspectionMachineSummary> items,
    Color primary,
  ) {
    final registered = items
        .where((m) => (m.status ?? '').toUpperCase() == 'REGISTERED')
        .length;
    final active = items
        .where((m) => (m.status ?? '').toUpperCase() == 'ACTIVE')
        .length;
    final other = (items.length - registered - active).clamp(0, items.length);
    return [
      _InspKpiData(
        Icons.precision_manufacturing_outlined,
        '${items.length}',
        'Total',
        primary,
        isSelected: _machinesKpiFilter == null,
        onTap: () => setState(() => _machinesKpiFilter = null),
      ),
      _InspKpiData(
        Icons.check_rounded,
        '$registered',
        'Registered',
        AppPalette.success,
        isSelected: _machinesKpiFilter == 'REGISTERED',
        onTap: () => setState(
          () => _machinesKpiFilter = _machinesKpiFilter == 'REGISTERED'
              ? null
              : 'REGISTERED',
        ),
      ),
      _InspKpiData(
        Icons.play_arrow_rounded,
        '$active',
        'Active',
        AppPalette.info,
        isSelected: _machinesKpiFilter == 'ACTIVE',
        onTap: () => setState(
          () => _machinesKpiFilter = _machinesKpiFilter == 'ACTIVE'
              ? null
              : 'ACTIVE',
        ),
      ),
      _InspKpiData(
        Icons.more_horiz_rounded,
        '$other',
        'Other',
        AppPalette.warning,
        isSelected: _machinesKpiFilter == 'OTHER',
        onTap: () => setState(
          () => _machinesKpiFilter = _machinesKpiFilter == 'OTHER'
              ? null
              : 'OTHER',
        ),
      ),
    ];
  }

  List<_InspKpiData> _historyKpis(
    List<InspectionTaskItem> items,
    Color primary,
  ) {
    final completed = items
        .where(
          (t) =>
              t.status == 'COMPLETED' ||
              t.status == 'ACCEPTED' ||
              t.status == 'CLOSED',
        )
        .length;
    final inReview = items
        .where((t) => t.status == 'AWAITING_REVIEW' || t.status == 'SUBMITTED')
        .length;
    final reinspection = items
        .where(
          (t) =>
              (t.reportStatus ?? '').toUpperCase() == 'REINSPECTION_REQUIRED' ||
              t.isReturned,
        )
        .length;
    return [
      _InspKpiData(
        Icons.history_rounded,
        '${items.length}',
        'Total',
        primary,
        isSelected: _historyKpiFilter == null,
        onTap: () => setState(() => _historyKpiFilter = null),
      ),
      _InspKpiData(
        Icons.check_rounded,
        '$completed',
        'Completed',
        AppPalette.success,
        isSelected: _historyKpiFilter == 'COMPLETED',
        onTap: () => setState(
          () => _historyKpiFilter = _historyKpiFilter == 'COMPLETED'
              ? null
              : 'COMPLETED',
        ),
      ),
      _InspKpiData(
        Icons.rate_review_outlined,
        '$inReview',
        'In review',
        AppPalette.info,
        isSelected: _historyKpiFilter == 'AWAITING_REVIEW',
        onTap: () => setState(
          () => _historyKpiFilter = _historyKpiFilter == 'AWAITING_REVIEW'
              ? null
              : 'AWAITING_REVIEW',
        ),
      ),
      _InspKpiData(
        Icons.replay_rounded,
        '$reinspection',
        'Reinspect.',
        AppPalette.danger,
        isSelected: _historyKpiFilter == 'REINSPECTION',
        onTap: () => setState(
          () => _historyKpiFilter = _historyKpiFilter == 'REINSPECTION'
              ? null
              : 'REINSPECTION',
        ),
      ),
    ];
  }

  Widget _buildKpiHeaderSliver(
    ThemeData theme,
    Color primary,
    List<_InspKpiData> kpis,
  ) {
    return SliverToBoxAdapter(
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 42,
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
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
            child: Row(
              children: [
                for (var i = 0; i < kpis.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: _InspKpiCard(data: kpis[i])),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pillChip(
    ThemeData theme,
    bool isDark, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant
                    .withValues(alpha: isDark ? 0.45 : 0.65),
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

  List<Widget> _buildTaskListSlivers({
    required List<InspectionTaskItem> tasks,
    required bool loading,
    required bool hasMore,
    required String emptyText,
    required bool showClaim,
    required bool isSubmitting,
    required VoidCallback onLoadMore,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final df = DateFormat('dd MMM, hh:mm a');

    if (loading && tasks.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (tasks.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                emptyText,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
        sliver: SliverList.builder(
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
                : task.status == 'AWAITING_REVIEW' ||
                      task.status == 'SUBMITTED' ||
                      task.isAssigned
                ? AppPalette.info
                : task.isInProgress
                ? AppPalette.warning
                : AppPalette.success;
            final reportStatusUpper = (task.reportStatus ?? '').toUpperCase();
            final reportStatusColor = reportStatusUpper == 'ACCEPTED'
                ? AppPalette.success
                : reportStatusUpper == 'REINSPECTION_REQUIRED' ||
                      reportStatusUpper == 'RETURNED'
                ? AppPalette.danger
                : AppPalette.info;

            return StaggerListRow(
              index: index,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: task.overdue
                        ? AppPalette.danger.withValues(alpha: 0.45)
                        : theme.colorScheme.outlineVariant
                            .withValues(alpha: isDark ? 0.38 : 0.45),
                    width: task.overdue ? 1.3 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: isDark ? 0.20 : 0.045),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      if (task.reportId != null &&
                          (task.status == 'AWAITING_REVIEW' ||
                              task.status == 'COMPLETED' ||
                              task.status == 'SUBMITTED' ||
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
                        final changed = await Navigator.of(context).push<bool>(
                          MaterialPageRoute<bool>(
                            builder: (_) =>
                                InspectionTaskDetailScreen(taskId: task.id),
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
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(
                                          alpha: isDark ? 0.24 : 0.13,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _humanize(task.status),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: statusColor,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme
                                            .colorScheme.surfaceContainerHighest
                                            .withValues(
                                          alpha: isDark ? 0.45 : 0.65,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _humanize(task.purpose),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    if (task.reportCode != null &&
                                        task.reportCode!.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          task.reportCode!,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                      ),
                                    if (task.reportStatus != null &&
                                        task.reportStatus!.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: reportStatusColor.withValues(
                                            alpha: isDark ? 0.24 : 0.13,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          _humanize(task.reportStatus!),
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: reportStatusColor,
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
                                          : theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      df.format(task.dueAt!.toLocal()),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: task.overdue
                                            ? AppPalette.danger
                                            : theme
                                                .colorScheme.onSurfaceVariant,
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
                                size: 68,
                                borderRadius: 12,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${task.machine.name} (${task.machine.code})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    if (task.machine.categoryName != null &&
                                        task.machine.categoryName!
                                            .isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        task.machine.categoryName!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 2),
                                    Text(
                                      [
                                        if (task.machine.manufacturer != null &&
                                            task.machine.manufacturer!
                                                .isNotEmpty)
                                          task.machine.manufacturer!,
                                        if (task.machine.model != null &&
                                            task.machine.model!.isNotEmpty)
                                          task.machine.model!,
                                        if (task.machine.manufacturingYear !=
                                            null)
                                          '${task.machine.manufacturingYear}',
                                        if (task.machine.energyType != null &&
                                            task.machine.energyType!.isNotEmpty)
                                          _humanize(task.machine.energyType!),
                                      ].join(' • '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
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
                                      if (task.siteName != null) task.siteName!,
                                      if (task.storageLocation != null)
                                        task.storageLocation!,
                                    ].join(' • '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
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
                                      if (task.backingDepartmentName != null &&
                                          task.assignedDepartmentName != null)
                                        '${task.backingDepartmentName} → ${task.assignedDepartmentName}'
                                      else if (task.assignedDepartmentName !=
                                          null)
                                        task.assignedDepartmentName!,
                                      if (task.leadName != null)
                                        '${task.leadName}${task.callerRole != null ? ' (${_humanize(task.callerRole!)})' : ''}',
                                      if (task.origin.isNotEmpty)
                                        _humanize(task.origin),
                                    ].join(' • '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: theme.colorScheme.onSurfaceVariant,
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
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.warning.withValues(
                                  alpha: isDark ? 0.16 : 0.10,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color:
                                      AppPalette.warning.withValues(alpha: 0.4),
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
                                        color: AppPalette.warning,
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
                                style: FilledButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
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
              ),
            );
          },
        ),
      ),
    ];
  }

  List<Widget> _buildMachinesSlivers(
    MachineryInspectionState state,
    List<InspectionMachineSummary> machines,
    String? siteId,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (state.isLoadingMachines && state.machines.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (machines.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                MachineryInspectionStrings.noMachines,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ];
    }

    final showLoadMore =
        _machinesKpiFilter == null && state.machinesNextCursor != null;

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        sliver: SliverList.builder(
          itemCount: machines.length + (showLoadMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= machines.length) {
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
            final m = machines[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.38 : 0.45),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withValues(alpha: isDark ? 0.20 : 0.045),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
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
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        MachinePhotoThumb(
                          imageUrl: m.primaryPhotoUrl,
                          size: 56,
                          borderRadius: 12,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                m.code,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  if (m.categoryName != null &&
                                      m.categoryName!.isNotEmpty)
                                    m.categoryName!,
                                  if (m.storageLocation != null &&
                                      m.storageLocation!.isNotEmpty)
                                    m.storageLocation!,
                                ].join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (m.status != null && m.status!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.success.withValues(
                                alpha: isDark ? 0.22 : 0.12,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _humanize(m.status!),
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppPalette.success,
                              ),
                            ),
                          ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  String _humanize(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return cleaned;
    return cleaned
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }
}

class _InspKpiData {
  final IconData icon;
  final String count;
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback? onTap;

  const _InspKpiData(
    this.icon,
    this.count,
    this.label,
    this.color, {
    this.isSelected = false,
    this.onTap,
  });
}

class _InspKpiCard extends StatelessWidget {
  final _InspKpiData data;

  const _InspKpiCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selected = data.isSelected;
    final cardBg = selected
        ? Color.alphaBlend(
            data.color.withValues(alpha: isDark ? 0.22 : 0.10),
            theme.cardColor,
          )
        : theme.cardColor;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: data.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? data.color
                  : theme.colorScheme.outlineVariant
                        .withValues(alpha: isDark ? 0.45 : 0.45),
              width: selected ? 1.5 : 1.0,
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
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(data.icon, size: 16, color: data.color),
              ),
              const SizedBox(height: 5),
              Text(
                data.count,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? data.color
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
