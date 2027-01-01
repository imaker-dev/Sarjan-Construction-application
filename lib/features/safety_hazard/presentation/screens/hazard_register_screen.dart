import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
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
  late final TabController _tabController;
  bool _lifecycleLoaded = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(_onTabChanged);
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

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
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
            return Scaffold(
              appBar: AppCommonAppBar(
                title: AppStrings.safetyModuleTitle,
                subtitle: AppStrings.safetySubtitle,
                badgeText: AppStrings.screenIdSafety023,
                actions: [
                  if (currentUser.role.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.account_circle_rounded,
                                size: 15,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                currentUser.role,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.tune_rounded),
                        tooltip: SafetyHazardStrings.filterHazards,
                        onPressed: () => _openFilterSheet(context, state),
                      ),
                      if (state.filter.hasActiveFilters)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppPalette.danger,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                bottom: TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.list_alt_rounded, size: 18),
                      text: SafetyHazardStrings.hazardsTabLabel,
                    ),
                    Tab(
                      icon: Icon(Icons.timeline_rounded, size: 18),
                      text: SafetyHazardStrings.lifecycleTabLabel,
                    ),
                  ],
                ),
              ),
              floatingActionButton: _tabController.index == 0
                  ? FloatingActionButton.extended(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ReportHazardScreen(),
                          ),
                        );
                      },
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      icon: const Icon(Icons.add_rounded),
                      label: Text(
                        AppStrings.reportHazardTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : null,
              body: TabBarView(
                controller: _tabController,
                children: [
                  RefreshIndicator(
                    onRefresh: () async {
                      final bloc = context.read<HazardBloc>();
                      bloc.add(
                        RefreshHazards(
                          siteId: currentUser.resolveAttendanceAnchor().siteId,
                        ),
                      );
                      await bloc.stream.firstWhere(
                        (s) => s.status != HazardStatus.loading,
                      );
                    },
                    child: CustomScrollView(
                      slivers: [
                        const SliverToBoxAdapter(child: SizedBox(height: 12)),
                        SliverToBoxAdapter(
                          child: HazardStatsHeader(
                            state: state,
                            onFilterSelected: (newFilter) {
                              context.read<HazardBloc>().add(
                                ApplyHazardFilter(newFilter),
                              );
                            },
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 14)),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextField(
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
                                      color: Colors.grey.withValues(alpha: 0.8),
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
                                    fillColor: isDark
                                        ? Colors.white.withValues(alpha: 0.05)
                                        : Colors.grey.withValues(alpha: 0.08),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                                if (state.filter.hasActiveFilters) ...[
                                  const SizedBox(height: 8),
                                  Row(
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
                                                  'Status: ${state.filter.status!.label}',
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
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 8)),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                  SafetyHazardStrings.mandatory5StepWorkflow,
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
                                      color: Colors.grey.withValues(alpha: 0.4),
                                    ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      SafetyHazardStrings.noHazardsMatchFilters,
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
                        const SliverToBoxAdapter(child: SizedBox(height: 80)),
                      ],
                    ),
                  ),
                  HazardLifecycleTab(
                    siteId: currentUser.resolveAttendanceAnchor().siteId,
                  ),
                ],
              ),
            );
          },
        );
      },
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
