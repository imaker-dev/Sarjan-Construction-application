import 'dart:async';

import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/tvt/presentation/widgets/workforce_tvt_section.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/widgets/pinned_segment_header_delegate.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/contractors_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/digital_labour_card_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_details_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/new_labour_registration_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/qr_attendance_scanner_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/labour_card_item.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/workforce_filter_sheet.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/workforce_stats_header.dart';

class WorkforceScreen extends StatefulWidget {
  final int initialTab;
  final int tabSwitchToken;

  const WorkforceScreen({
    super.key,
    this.initialTab = 0,
    this.tabSwitchToken = 0,
  });

  @override
  State<WorkforceScreen> createState() => _WorkforceScreenState();
}

class _WorkforceScreenState extends State<WorkforceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  final List<String> _skillChips = const [
    'All',
    'SKILLED',
    'UNSKILLED',
    'ALL_ROUNDER',
  ];

  @override
  void initState() {
    super.initState();
    final bloc = context.read<WorkforceBloc>();
    _searchController.text = bloc.state.searchQuery;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    )..addListener(() {
      if (mounted) setState(() {});
    });
    if (bloc.state.allLabours.isEmpty &&
        bloc.state.status == WorkforceStatus.initial) {
      final access = context.read<AuthBloc>().state.access;
      final canViewDirectory = !access.isLoaded ||
          access.hasOperation(OperationKeys.employeeDirectoryView);
      bloc.add(LoadWorkforceEvent(includeDirectory: canViewDirectory));
    }
  }

  @override
  void didUpdateWidget(covariant WorkforceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tabSwitchToken != oldWidget.tabSwitchToken) {
      final target = widget.initialTab.clamp(0, 1);
      if (_tabController.index != target) {
        _tabController.animateTo(target);
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _searchDebounce?.cancel();
    if (val.trim().isEmpty) {
      context.read<WorkforceBloc>().add(const SearchLabourEvent(''));
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      context.read<WorkforceBloc>().add(SearchLabourEvent(val));
    });
  }

  void _openFilterSheet(BuildContext context, WorkforceState state) {
    AppBottomSheet.show<void>(
      context,
      builder: (_) => WorkforceFilterSheet(
        contractors: state.contractors,
        selectedContractorIds: state.selectedContractorIds,
        filtersMeta: state.labourFiltersMeta,
        currentSkill: state.selectedSkill,
        currentStatusFilter: state.selectedStatusFilter,
        currentSource: state.selectedSource,
        onlyIncomplete: state.onlyIncompleteLabours,
        onApply: ({
          required contractorIds,
          skill,
          statusFilter,
          source,
          required onlyIncomplete,
        }) {
          context.read<WorkforceBloc>().add(
                FilterLabourEvent(
                  contractorIds: contractorIds,
                  skill: skill,
                  statusFilter: statusFilter,
                  source: source,
                  onlyIncomplete: onlyIncomplete,
                ),
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final access = context.select((AuthBloc b) => b.state.access);
    final canViewDirectory = !access.isLoaded ||
        access.hasOperation(OperationKeys.employeeDirectoryView);
    final canCreateLabour = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourRecordCreate);
    final canScanQr =
        !access.isLoaded || access.hasOperation(OperationKeys.labourQrScan);

    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton:
          (canCreateLabour && _tabController.index == 0 && !keyboardOpen)
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: primary.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const NewLabourRegistrationScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_rounded, size: 22),
                  label: const Text('Register labour'),
                ),
              ),
            )
          : null,
      body: Column(
        children: [
          Container(height: topPad, color: primary),
          Expanded(
            child: BlocConsumer<WorkforceBloc, WorkforceState>(
              listener: (context, state) {
                if (state.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                      backgroundColor: AppPalette.danger,
                    ),
                  );
                  context
                      .read<WorkforceBloc>()
                      .add(const ClearWorkforceMessagesEvent());
                }
                if (state.successMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.successMessage!),
                      backgroundColor: AppPalette.success,
                    ),
                  );
                  context
                      .read<WorkforceBloc>()
                      .add(const ClearWorkforceMessagesEvent());
                }
              },
              builder: (context, state) {
                return RefreshIndicator(
                  onRefresh: () async {
                    final bloc = context.read<WorkforceBloc>();
                    bloc.add(
                      LoadWorkforceEvent(includeDirectory: canViewDirectory),
                    );
                    await bloc.stream
                        .firstWhere((s) => s.status != WorkforceStatus.loading)
                        .timeout(
                          const Duration(seconds: 12),
                          onTimeout: () => bloc.state,
                        );
                  },
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (_tabController.index == 0 &&
                          notification is ScrollUpdateNotification &&
                          notification.metrics.axis == Axis.vertical &&
                          (notification.scrollDelta ?? 0) > 0 &&
                          notification.metrics.maxScrollExtent > 0 &&
                          notification.metrics.pixels >=
                              notification.metrics.maxScrollExtent - 160 &&
                          state.status != WorkforceStatus.loading &&
                          state.labourHasNextPage &&
                          !state.isLoadingMoreLabours) {
                        context
                            .read<WorkforceBloc>()
                            .add(const LoadMoreLaboursEvent());
                      }
                      return false;
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverToBoxAdapter(
                          child: Container(
                            width: double.infinity,
                            color: primary,
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Workforce',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.15,
                                    ),
                                  ),
                                ),
                                if (canViewDirectory) ...[
                                  InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const ContractorsScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.business_rounded,
                                        color: Colors.white,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                if (canScanQr) ...[
                                  InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const QrAttendanceScannerScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.qr_code_scanner_rounded,
                                        color: Colors.white,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                if (canViewDirectory)
                                  Builder(
                                    builder: (context) {
                                      final hasActiveFilter =
                                          state.selectedContractorIds
                                              .isNotEmpty ||
                                          (state.selectedContractor != null &&
                                              state.selectedContractor !=
                                                  'All') ||
                                          (state.selectedSkill != null &&
                                              state.selectedSkill != 'All') ||
                                          (state.selectedStatusFilter != null &&
                                              state.selectedStatusFilter !=
                                                  'All') ||
                                          state.selectedSource != null ||
                                          state.onlyIncompleteLabours ||
                                          state.selectedStatus != null;
                                      return Stack(
                                        children: [
                                          InkWell(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            onTap: () => _openFilterSheet(
                                                context, state),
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
                                                Icons.filter_list_rounded,
                                                color: Colors.white,
                                                size: 19,
                                              ),
                                            ),
                                          ),
                                          if (hasActiveFilter)
                                            Positioned(
                                              right: 6,
                                              top: 6,
                                              child: Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  color: AppPalette.danger,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: Colors.white,
                                                    width: 1.2,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      );
                                    },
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
                                    final activeIndex = _tabController.index;
                                    const tabs = [
                                      'Labour register',
                                      'Attendance & TBT',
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
                                                    milliseconds: 180),
                                                height: 36,
                                                decoration: BoxDecoration(
                                                  color: activeIndex == i
                                                      ? Colors.white
                                                      : Colors.transparent,
                                                  borderRadius:
                                                      BorderRadius.circular(11),
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  tabs[i],
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w700,
                                                    color: activeIndex == i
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
                        if (state.status == WorkforceStatus.loading &&
                            state.allLabours.isEmpty)
                          const SliverToBoxAdapter(
                            child: AppShimmerList(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: 6,
                              showAvatar: true,
                              lines: 2,
                            ),
                          )
                        else if (state.status == WorkforceStatus.failure &&
                            state.allLabours.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.error_outline_rounded,
                                      size: 48,
                                      color: theme.colorScheme.error,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      state.errorMessage ??
                                          'Failed to load data',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 16),
                                    FilledButton.icon(
                                      onPressed: () {
                                        final access = context
                                            .read<AuthBloc>()
                                            .state
                                            .access;
                                        final canViewDir = !access.isLoaded ||
                                            access.hasOperation(
                                              OperationKeys
                                                  .employeeDirectoryView,
                                            );
                                        context.read<WorkforceBloc>().add(
                                              LoadWorkforceEvent(
                                                includeDirectory: canViewDir,
                                              ),
                                            );
                                      },
                                      icon: const Icon(Icons.refresh_rounded,
                                          size: 18),
                                      label: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        else if (_tabController.index == 0)
                          ..._buildLabourRegisterSlivers(
                            context,
                            theme,
                            state,
                            canViewDirectory,
                          )
                        else
                          SliverPadding(
                            padding:
                                const EdgeInsets.fromLTRB(16, 12, 16, 80),
                            sliver: SliverToBoxAdapter(
                              child: WorkforceTvtSection(
                                siteId: state.sites.isNotEmpty
                                    ? state.sites.first.id
                                    : null,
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
        ],
      ),
    );
  }

  String _resolveSummaryFilter(WorkforceState state) {
    final att = (state.selectedAttendanceFilter ?? '').toUpperCase();
    if (att == 'PRESENT') return 'PRESENT';
    if (att == 'ABSENT') return 'ABSENT';
    final status = (state.selectedStatusFilter ?? '').toUpperCase();
    if (status == 'ENDED') return 'ENDED';
    if (status == 'ACTIVE') return 'ACTIVE';
    return 'TOTAL';
  }

  void _onSelectSummaryFilter(
    BuildContext context,
    WorkforceState state,
    String filterKey,
  ) {
    final bloc = context.read<WorkforceBloc>();
    switch (filterKey) {
      case 'TOTAL':
        bloc.add(
          FilterLabourEvent(
            contractor: state.selectedContractor,
            skill: state.selectedSkill,
            statusFilter: 'All',
            attendanceFilter: 'All',
          ),
        );
        break;
      case 'ACTIVE':
        bloc.add(
          FilterLabourEvent(
            contractor: state.selectedContractor,
            skill: state.selectedSkill,
            statusFilter: 'ACTIVE',
            attendanceFilter: 'All',
          ),
        );
        break;
      case 'ENDED':
        bloc.add(
          FilterLabourEvent(
            contractor: state.selectedContractor,
            skill: state.selectedSkill,
            statusFilter: 'ENDED',
            attendanceFilter: 'All',
          ),
        );
        break;
      case 'PRESENT':
        bloc.add(
          FilterLabourEvent(
            contractor: state.selectedContractor,
            skill: state.selectedSkill,
            statusFilter: 'All',
            attendanceFilter: 'PRESENT',
          ),
        );
        break;
      case 'ABSENT':
        bloc.add(
          FilterLabourEvent(
            contractor: state.selectedContractor,
            skill: state.selectedSkill,
            statusFilter: 'All',
            attendanceFilter: 'ABSENT',
          ),
        );
        break;
    }
  }

  List<Widget> _buildLabourRegisterSlivers(
    BuildContext context,
    ThemeData theme,
    WorkforceState state,
    bool canViewDirectory,
  ) {
    if (!canViewDirectory) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 44,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    WorkforceStrings.directoryPermissionDenied,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    return [
      // Curved primary backdrop extending halfway behind the 5 floating KPI cards
      SliverToBoxAdapter(
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 42,
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(24),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
              child: WorkforceStatsHeader(
                totalLabour: state.totalLabourCount,
                activeCount: state.activeLabourCount,
                endedCount: state.endedLabourCount,
                presentCount: state.presentLabourCount,
                absentCount: state.absentLabourCount,
                selectedFilter: _resolveSummaryFilter(state),
                onSelectFilter: (filterKey) =>
                    _onSelectSummaryFilter(context, state, filterKey),
              ),
            ),
          ],
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 4)),

      SliverPersistentHeader(
        pinned: true,
        delegate: PinnedSegmentHeaderDelegate(
          height: 68,
          backgroundColor: theme.scaffoldBackgroundColor,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color:
                      theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _searchController,
                builder: (context, value, _) {
                  return TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchLabourHint,
                      hintStyle: TextStyle(
                        fontSize: 12.5,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.5),
                      ),
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: value.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchDebounce?.cancel();
                                _searchController.clear();
                                context
                                    .read<WorkforceBloc>()
                                    .add(const SearchLabourEvent(''));
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
          child: SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ...<String>[
                  'All',
                  ...(state.labourFiltersMeta?.skillCategories ??
                      _skillChips.where((s) => s != 'All')),
                ].map((skill) {
                  final isSelected =
                      (state.selectedSkill == null && skill == 'All') ||
                          state.selectedSkill == skill;
                  final displayLabel = skill == 'All'
                      ? 'All'
                      : skill
                          .split('_')
                          .where((p) => p.isNotEmpty)
                          .map((p) =>
                              '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
                          .join(' ');
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        context.read<WorkforceBloc>().add(
                              FilterLabourEvent(
                                contractor: state.selectedContractor,
                                skill: skill == 'All' ? null : skill,
                                status: state.selectedStatus,
                              ),
                            );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant
                                    .withValues(alpha: 0.65),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isSelected) ...[
                              const Icon(
                                Icons.check_rounded,
                                size: 13.5,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Text(
                              displayLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text(
                      'Incomplete',
                      style: TextStyle(fontSize: 11),
                    ),
                    selected: state.onlyIncompleteLabours,
                    onSelected: (val) {
                      context.read<WorkforceBloc>().add(
                            FilterLabourEvent(
                              contractor: state.selectedContractor,
                              skill: state.selectedSkill,
                              status: state.selectedStatus,
                              onlyIncomplete: val,
                            ),
                          );
                    },
                  ),
                ),
                PopupMenuButton<String>(
                  initialValue: state.labourSortBy,
                  onSelected: (val) {
                    context.read<WorkforceBloc>().add(SortLaboursEvent(val));
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'name_asc',
                      child: Text('Sort: Name (A–Z)'),
                    ),
                    PopupMenuItem(
                      value: 'name_desc',
                      child: Text('Sort: Name (Z–A)'),
                    ),
                    PopupMenuItem(
                      value: 'pending_desc',
                      child: Text('Sort: Most Pending'),
                    ),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.sort_rounded, size: 15),
                    label: Text(
                      state.labourSortBy == 'name_desc'
                          ? 'Z–A'
                          : state.labourSortBy == 'pending_desc'
                              ? 'Pending'
                              : 'A–Z',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      if (state.labours.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.person_search_rounded,
                    size: 48,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    (state.searchQuery.isEmpty &&
                            state.selectedContractor == null &&
                            state.selectedSkill == null &&
                            state.selectedStatus == null)
                        ? 'No data available'
                        : WorkforceStrings
                            .noLabourRecordsMatchYourSearchCriteria,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          sliver: SliverList.builder(
            itemCount: state.labours.length,
            itemBuilder: (context, index) {
              final labour = state.labours[index];
              return Padding(
                key: ValueKey(labour.id),
                padding: const EdgeInsets.only(bottom: 10),
                child: LabourCardItem(
                  labour: labour,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => LabourDetailsScreen(labour: labour),
                      ),
                    );
                  },
                  onViewCard: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => DigitalLabourCardScreen(labour: labour),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),

      if (state.isLoadingMoreLabours)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        )
      else if (state.labourHasNextPage && state.labours.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: OutlinedButton.icon(
                onPressed: () => context
                    .read<WorkforceBloc>()
                    .add(const LoadMoreLaboursEvent()),
                icon: const Icon(Icons.expand_more_rounded, size: 18),
                label: const Text('Load more'),
              ),
            ),
          ),
        ),

      SliverToBoxAdapter(child: SizedBox(height: context.h(11))),
    ];
  }
}
