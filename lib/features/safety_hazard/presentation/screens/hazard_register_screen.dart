import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/widgets/pinned_segment_header_delegate.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_bloc.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_state.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/engineer_resolution_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_details_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/report_hazard_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/safety_verification_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_card_item.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_filter_sheet.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_lifecycle_tab.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_stats_header.dart';

class HazardRegisterScreen extends StatefulWidget {
  const HazardRegisterScreen({super.key});

  @override
  State<HazardRegisterScreen> createState() => _HazardRegisterScreenState();
}

class _HazardRegisterScreenState extends State<HazardRegisterScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final TabController _tabController;
  bool _lifecycleLoaded = false;
  int? _cachedLogTotal;
  int? _cachedLogReported;
  int? _cachedLogProgress;
  int? _cachedLogClosed;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(_onTabChanged);
    _scrollController.addListener(_onScroll);
    final bloc = context.read<HazardBloc>();
    final siteId = context
        .read<AuthBloc>()
        .state
        .user
        ?.resolveAttendanceAnchor()
        .siteId;
    if (bloc.state.status == HazardStatus.initial ||
        bloc.state.status == HazardStatus.failure) {
      bloc.add(LoadHazards(siteId: siteId));
    }
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() {});
    if (_tabController.index == 1 && !_lifecycleLoaded) {
      _lifecycleLoaded = true;
      final siteId = context
          .read<AuthBloc>()
          .state
          .user
          ?.resolveAttendanceAnchor()
          .siteId;
      context.read<HazardBloc>().add(LoadHazardsLifecycle(siteId: siteId));
    }
  }

  void _onScroll() {
    if (_tabController.index != 1 || !_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      final state = context.read<HazardBloc>().state;
      if (state.hasMoreLifecycle && !state.isLoadingMoreLifecycle) {
        context.read<HazardBloc>().add(const LoadMoreHazardsLifecycle());
      }
    }
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet(BuildContext context, HazardState state) {
    showSpringModalBottomSheet<void>(
      context: context,
      builder: (_) => HazardFilterSheet(
        currentFilter: state.filter,
        onApply: (newFilter) {
          context.read<HazardBloc>().add(ApplyHazardFilter(newFilter));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final currentUser = authState.user ?? const AuthUser.empty();

        return BlocConsumer<HazardBloc, HazardState>(
          listener: (context, state) {
            if (state.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.successMessage!),
                  backgroundColor: AppPalette.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              context.read<HazardBloc>().add(const ClearHazardMessages());
            }
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: AppPalette.danger,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              context.read<HazardBloc>().add(const ClearHazardMessages());
            }
          },
          builder: (context, state) {
            final primary = theme.colorScheme.primary;
            final topPad = MediaQuery.paddingOf(context).top;
            final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
            return Scaffold(
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerFloat,
              floatingActionButton: (_tabController.index == 0 && !keyboardOpen)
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
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ReportHazardScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_rounded, size: 22),
                          label: const Text('Report hazard'),
                        ),
                      ),
                    )
                  : null,
              body: Column(
                children: [
                  Container(height: topPad, color: primary),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        if (_tabController.index == 0) {
                          final bloc = context.read<HazardBloc>();
                          bloc.add(
                            RefreshHazards(
                              siteId: currentUser
                                  .resolveAttendanceAnchor()
                                  .siteId,
                            ),
                          );
                          await bloc.stream.firstWhere(
                            (s) => s.status != HazardStatus.loading,
                          );
                        } else {
                          context.read<HazardBloc>().add(
                            LoadHazardsLifecycle(
                              siteId: currentUser
                                  .resolveAttendanceAnchor()
                                  .siteId,
                            ),
                          );
                        }
                      },
                      child: CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Container(
                              width: double.infinity,
                              color: primary,
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Safety',
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            height: 1.15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          [
                                            if (currentUser.role.isNotEmpty)
                                              currentUser.role,
                                            AppStrings.screenIdSafety023,
                                          ].join(' • '),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Stack(
                                    children: [
                                      InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        onTap: () =>
                                            _openFilterSheet(context, state),
                                        child: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: Colors.black
                                                .withValues(alpha: 0.16),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.filter_list_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                      if (state.filter.hasActiveFilters)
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
                                      const tabs = ['Hazards', 'Logs'];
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
                                                    color: activeIndex == i
                                                        ? Colors.white
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            11),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    tabs[i],
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w700,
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
                          if (_tabController.index == 0) ...[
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
                                        color: primary,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                          bottom: Radius.circular(24),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: HazardStatsHeader(
                                      state: state,
                                      onFilterSelected: (newFilter) {
                                        context.read<HazardBloc>().add(
                                          ApplyHazardFilter(newFilter),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SliverToBoxAdapter(
                                child: SizedBox(height: 4)),
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: PinnedSegmentHeaderDelegate(
                                height: 68,
                                backgroundColor: theme.scaffoldBackgroundColor,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 10, 16, 8),
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: (query) {
                                      context.read<HazardBloc>().add(
                                        SearchHazards(query),
                                      );
                                    },
                                    decoration: InputDecoration(
                                      hintText: AppStrings.searchHazardsHint,
                                      hintStyle: TextStyle(
                                        fontSize: 13,
                                        color:
                                            Colors.grey.withValues(alpha: 0.8),
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.search_rounded,
                                      ),
                                      suffixIcon:
                                          _searchController.text.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(
                                                Icons.clear,
                                                size: 18,
                                              ),
                                              onPressed: () {
                                                _searchController.clear();
                                                context.read<HazardBloc>().add(
                                                  const SearchHazards(''),
                                                );
                                              },
                                            )
                                          : null,
                                      filled: true,
                                      fillColor: theme.cardColor.withValues(
                                        alpha: isDark ? 0.88 : 0.94,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 10,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: theme.colorScheme.primary
                                              .withValues(alpha: 0.20),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide(
                                          color: theme
                                              .colorScheme.outlineVariant
                                              .withValues(alpha: 0.65),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (state.filter.hasActiveFilters)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children: [
                                              if (state.filter.severity != null)
                                                _buildActiveFilterPill(
                                                  'Sev: ${state.filter.severity!.label}',
                                                  () => context
                                                      .read<HazardBloc>()
                                                      .add(
                                                        ApplyHazardFilter(
                                                          state.filter.copyWith(
                                                            clearSeverity: true,
                                                          ),
                                                        ),
                                                      ),
                                                ),
                                              if (state.filter.status != null)
                                                _buildActiveFilterPill(
                                                  'Status: ${_statusFilterLabel(state.filter.status!)}',
                                                  () => context
                                                      .read<HazardBloc>()
                                                      .add(
                                                        ApplyHazardFilter(
                                                          state.filter.copyWith(
                                                            clearStatus: true,
                                                          ),
                                                        ),
                                                      ),
                                                ),
                                              if (state.filter.category != null)
                                                _buildActiveFilterPill(
                                                  'Cat: ${state.filter.category!.label}',
                                                  () => context
                                                      .read<HazardBloc>()
                                                      .add(
                                                        ApplyHazardFilter(
                                                          state.filter.copyWith(
                                                            clearCategory: true,
                                                          ),
                                                        ),
                                                      ),
                                                ),
                                              if (state.filter.site != null &&
                                                  state.filter.site != 'All')
                                                _buildActiveFilterPill(
                                                  'Site: ${state.filter.site}',
                                                  () => context
                                                      .read<HazardBloc>()
                                                      .add(
                                                        ApplyHazardFilter(
                                                          state.filter.copyWith(
                                                            clearSite: true,
                                                          ),
                                                        ),
                                                      ),
                                                ),
                                              if (state
                                                          .filter
                                                          .assignedEngineer !=
                                                      null &&
                                                  state
                                                          .filter
                                                          .assignedEngineer !=
                                                      'All')
                                                _buildActiveFilterPill(
                                                  'Eng: ${state.filter.assignedEngineer}',
                                                  () => context
                                                      .read<HazardBloc>()
                                                      .add(
                                                        ApplyHazardFilter(
                                                          state.filter.copyWith(
                                                            clearAssignedEngineer:
                                                                true,
                                                          ),
                                                        ),
                                                      ),
                                                ),
                                              if (state.filter.isOverdueOnly ==
                                                  true)
                                                _buildActiveFilterPill(
                                                  'Overdue Only',
                                                  () => context
                                                      .read<HazardBloc>()
                                                      .add(
                                                        ApplyHazardFilter(
                                                          state.filter.copyWith(
                                                            clearOverdueOnly:
                                                                true,
                                                          ),
                                                        ),
                                                      ),
                                                  color: AppPalette.danger,
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          context.read<HazardBloc>().add(
                                            const ResetHazardFilter(),
                                          );
                                        },
                                        child: const Text(
                                          SafetyHazardStrings.clear,
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SliverToBoxAdapter(
                                child: SizedBox(height: 8)),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Hazard Records (${state.filteredHazards.length})',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      SafetyHazardStrings
                                          .mandatory5StepWorkflow,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (state.status == HazardStatus.loading &&
                                state.allHazards.isNotEmpty)
                              const SliverToBoxAdapter(
                                child: LinearProgressIndicator(minHeight: 2),
                              ),
                            if (state.status == HazardStatus.loading &&
                                state.allHazards.isEmpty)
                              const SliverToBoxAdapter(
                                child: AppShimmerList(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: 5,
                                  showAvatar: false,
                                  lines: 3,
                                ),
                              )
                            else if (state.filteredHazards.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(32),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.search_off_rounded,
                                          size: 54,
                                          color: Colors.grey
                                              .withValues(alpha: 0.4),
                                        ),
                                        const SizedBox(height: 14),
                                        const Text(
                                          SafetyHazardStrings
                                              .noHazardsMatchFilters,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          SafetyHazardStrings
                                              .tryAdjustingYourSearchQueryStatusOrSever,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                        OutlinedButton.icon(
                                          onPressed: () {
                                            _searchController.clear();
                                            context.read<HazardBloc>().add(
                                              const ResetHazardFilter(),
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.refresh_rounded,
                                            size: 16,
                                          ),
                                          label: const Text(
                                            SafetyHazardStrings.resetAllFilters,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            else
                              SliverList(
                                delegate: SliverChildBuilderDelegate((
                                  context,
                                  index,
                                ) {
                                  final hazard = state.filteredHazards[index];
                                  return StaggerListRow(
                                    index: index,
                                    child: HazardCardItem(
                                      hazard: hazard,
                                      currentUser: currentUser,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => HazardDetailsScreen(
                                              hazardId: hazard.id,
                                            ),
                                          ),
                                        );
                                      },
                                      onTrackResolutionTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => HazardDetailsScreen(
                                              hazardId: hazard.id,
                                              initialTab: 1,
                                            ),
                                          ),
                                        );
                                      },
                                      onResolveTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                EngineerResolutionScreen(
                                                  hazardId: hazard.id,
                                                ),
                                          ),
                                        );
                                      },
                                      onVerifyTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                SafetyVerificationScreen(
                                                  hazardId: hazard.id,
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                }, childCount: state.filteredHazards.length),
                              ),
                            if (state.hasMore)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  child: state.isLoadingMore
                                      ? const Center(
                                          child: CircularProgressIndicator(),
                                        )
                                      : OutlinedButton.icon(
                                          onPressed: () {
                                            context.read<HazardBloc>().add(
                                              const LoadMoreHazards(),
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.expand_more_rounded,
                                          ),
                                          label: const Text(
                                            SafetyHazardStrings.loadMoreHazards,
                                          ),
                                        ),
                                ),
                              ),
                            const SliverToBoxAdapter(
                                child: SizedBox(height: 80)),
                          ] else ...[
                            ..._buildLifecycleSlivers(
                              context,
                              theme,
                              state,
                              currentUser.resolveAttendanceAnchor().siteId,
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
        );
      },
    );
  }

  String _statusFilterLabel(HazardWorkflowStatus status) {
    return switch (status) {
      HazardWorkflowStatus.reported => 'Open',
      HazardWorkflowStatus.assigned => 'In Progress',
      HazardWorkflowStatus.closed => 'Closed',
      _ => status.label,
    };
  }

  List<Widget> _buildLifecycleSlivers(
    BuildContext context,
    ThemeData theme,
    HazardState state,
    String? siteId,
  ) {
    if (state.lifecycleEventType == null && state.lifecycleItems.isNotEmpty) {
      _cachedLogTotal = state.lifecycleItems.length;
      _cachedLogReported = state.lifecycleItems
          .where((e) => e.eventType.toUpperCase() == 'REPORTED')
          .length;
      _cachedLogProgress = state.lifecycleItems
          .where((e) => e.eventType.toUpperCase() == 'PROGRESS')
          .length;
      _cachedLogClosed = state.lifecycleItems
          .where((e) => e.eventType.toUpperCase() == 'CLOSED')
          .length;
    }
    return buildHazardLifecycleSlivers(
      context: context,
      theme: theme,
      state: state,
      siteId: siteId,
      totalEvents: _cachedLogTotal ?? state.lifecycleItems.length,
      reportedCount: _cachedLogReported ??
          state.lifecycleItems
              .where((e) => e.eventType.toUpperCase() == 'REPORTED')
              .length,
      progressCount: _cachedLogProgress ??
          state.lifecycleItems
              .where((e) => e.eventType.toUpperCase() == 'PROGRESS')
              .length,
      closedCount: _cachedLogClosed ??
          state.lifecycleItems
              .where((e) => e.eventType.toUpperCase() == 'CLOSED')
              .length,
    );
  }

  Widget _buildActiveFilterPill(
    String label,
    VoidCallback onRemove, {
    Color? color,
  }) {
    final activeColor = color ?? Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: activeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: activeColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: activeColor,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            child: Icon(Icons.close, size: 12, color: activeColor),
          ),
        ],
      ),
    );
  }
}
