import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/tvt/presentation/widgets/workforce_tvt_section.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/contractors_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/digital_labour_card_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_details_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/new_labour_registration_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/qr_attendance_scanner_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/seven_day_absence_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/labour_card_item.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/workforce_filter_sheet.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/workforce_stats_header.dart';

class WorkforceScreen extends StatefulWidget {
  const WorkforceScreen({super.key});

  @override
  State<WorkforceScreen> createState() => _WorkforceScreenState();
}

class _WorkforceScreenState extends State<WorkforceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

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
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (mounted) setState(() {});
      });
    final access = context.read<AuthBloc>().state.access;
    final canViewDirectory = !access.isLoaded ||
        access.hasOperation(OperationKeys.employeeDirectoryView);
    bloc.add(LoadWorkforceEvent(includeDirectory: canViewDirectory));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet(BuildContext context, WorkforceState state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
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
    final isDark = theme.brightness == Brightness.dark;
    final access = context.select((AuthBloc b) => b.state.access);
    final canViewDirectory = !access.isLoaded ||
        access.hasOperation(OperationKeys.employeeDirectoryView);
    final canCreateLabour = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourRecordCreate);
    final canScanQr =
        !access.isLoaded || access.hasOperation(OperationKeys.labourQrScan);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.workforceManagement),
        centerTitle: false,
        actions: [
          if (canViewDirectory)
            IconButton(
              icon: const Icon(Icons.business_rounded),
              tooltip: 'Contractors',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const ContractorsScreen(),
                  ),
                );
              },
            ),
          if (canScanQr)
            IconButton(
              icon: Icon(
                Icons.qr_code_scanner_rounded,
                color: theme.colorScheme.primary,
              ),
              tooltip: AppStrings.qrAttendanceScanner,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const QrAttendanceScannerScreen(),
                  ),
                );
              },
            ),
          if (canViewDirectory)
            BlocBuilder<WorkforceBloc, WorkforceState>(
            builder: (context, state) {
              final hasActiveFilter = state.selectedContractorIds.isNotEmpty ||
                  (state.selectedContractor != null &&
                      state.selectedContractor != 'All') ||
                  (state.selectedSkill != null &&
                      state.selectedSkill != 'All') ||
                  state.selectedStatusFilter != null ||
                  state.selectedSource != null ||
                  state.onlyIncompleteLabours ||
                  state.selectedStatus != null;

              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    tooltip: WorkforceStrings.filterWorkforce,
                    onPressed: () => _openFilterSheet(context, state),
                  ),
                  if (hasActiveFilter)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor:
              theme.colorScheme.onSurface.withValues(alpha: 0.6),
          indicatorColor: theme.colorScheme.primary,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: const [
            Tab(
              icon: Icon(Icons.people_alt_outlined, size: 18),
              text: AppStrings.labourRegister,
            ),
            Tab(
              icon: Icon(Icons.how_to_reg_outlined, size: 18),
              text: AppStrings.attendanceAndTvt,
            ),
          ],
        ),
      ),
      floatingActionButton: (canCreateLabour && _tabController.index == 0)
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const NewLabourRegistrationScreen(),
                  ),
                );
              },
              backgroundColor: theme.colorScheme.primary,
              icon: const Icon(Icons.person_add_alt_1_rounded,
                  color: Colors.white),
              label: const Text(
                AppStrings.registerLabour,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      body: SafeArea(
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
            if (state.status == WorkforceStatus.loading &&
                state.allLabours.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == WorkforceStatus.failure &&
                state.allLabours.isEmpty) {
              return Center(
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
                        state.errorMessage ?? 'Failed to load data',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () {
                          final access = context.read<AuthBloc>().state.access;
                          final canViewDirectory = !access.isLoaded ||
                              access.hasOperation(
                                  OperationKeys.employeeDirectoryView);
                          context.read<WorkforceBloc>().add(
                                LoadWorkforceEvent(
                                    includeDirectory: canViewDirectory),
                              );
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return TabBarView(
              controller: _tabController,
              children: [
                _buildLabourRegisterTab(context, theme, state, isDark),
                _buildAttendanceTab(context, theme, state, isDark),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLabourRegisterTab(
    BuildContext context,
    ThemeData theme,
    WorkforceState state,
    bool isDark,
  ) {
    final access = context.select((AuthBloc b) => b.state.access);
    final canViewDirectory = !access.isLoaded ||
        access.hasOperation(OperationKeys.employeeDirectoryView);

    if (!canViewDirectory) {
      return Center(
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
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context
            .read<WorkforceBloc>()
            .add(LoadWorkforceEvent(includeDirectory: canViewDirectory));
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels >=
                  notification.metrics.maxScrollExtent - 180 &&
              state.labourHasNextPage &&
              !state.isLoadingMoreLabours) {
            context
                .read<WorkforceBloc>()
                .add(const LoadMoreLaboursEvent());
          }
          return false;
        },
        child: ListView(
        padding: EdgeInsets.fromLTRB(
          context.w(4),
          context.h(1.5),
          context.w(4),
          context.h(10),
        ),
        children: [

          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.15),
              ),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                context.read<WorkforceBloc>().add(SearchLabourEvent(val));
              },
              decoration: InputDecoration(
                hintText: AppStrings.searchLabourHint,
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          context
                              .read<WorkforceBloc>()
                              .add(const SearchLabourEvent(''));
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ),

          const SizedBox(height: 12),

          WorkforceStatsHeader(
            totalLabour: state.totalLabourCount,
            presentCount: state.presentLabourCount,
            absentCount: state.absentLabourCount,
            sevenDayWatchCount: state.sevenDayAbsenceList.length,
            onSevenDayWatchTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const SevenDayAbsenceScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          SizedBox(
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
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        skill,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (_) {
                        context.read<WorkforceBloc>().add(
                              FilterLabourEvent(
                                contractor: state.selectedContractor,
                                skill: skill == 'All' ? null : skill,
                                status: state.selectedStatus,
                              ),
                            );
                      },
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

          const SizedBox(height: 12),

          if (state.labours.isEmpty)
            Padding(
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
                          : WorkforceStrings.noLabourRecordsMatchYourSearchCriteria,
                      style: TextStyle(
                        fontSize: 13,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...state.labours.map(
              (labour) => Padding(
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
              ),
            ),
          if (state.isLoadingMoreLabours)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
        ],
      ),
      ),
    );
  }

  Widget _buildAttendanceTab(
    BuildContext context,
    ThemeData theme,
    WorkforceState state,
    bool isDark,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      children: [
        WorkforceTvtSection(
          siteId: state.sites.isNotEmpty ? state.sites.first.id : null,
        ),
      ],
    );
  }
}
