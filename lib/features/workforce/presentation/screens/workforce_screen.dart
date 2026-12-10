import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_entry.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/attendance_correction_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/attendance_dashboard_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/auto_checkout_monitoring_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/contractors_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/digital_labour_card_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/geofence_exception_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_details_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/manual_attendance_screen.dart';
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
    _tabController = TabController(length: 2, vsync: this);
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
      floatingActionButton: canCreateLabour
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

        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const AttendanceDashboardScreen(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.schedule_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      WorkforceStrings.dailyToolboxTalkTvtSession,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        WorkforceStrings.active,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  WorkforceStrings.tvtBriefingWindow0800Am0830Am,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        WorkforceStrings.businessDay800AmTo800AmNextDayAutoChecko,
                        style: TextStyle(fontSize: 11, color: Colors.white70),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded,
                        color: Colors.white70, size: 12),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _submoduleChip(
                label: 'Corrections (${state.corrections.length})',
                icon: Icons.edit_calendar_rounded,
                color: Colors.teal,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AttendanceCorrectionScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              _submoduleChip(
                label: 'Auto-Checkout (${state.autoCheckoutRecords.length})',
                icon: Icons.departure_board_rounded,
                color: Colors.indigo,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AutoCheckoutMonitoringScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              _submoduleChip(
                label: 'Geofence Exceptions (${state.geofenceExceptions.length})',
                icon: Icons.location_off_rounded,
                color: Colors.deepPurple,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const GeofenceExceptionScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _actionButton(
                icon: Icons.qr_code_scanner_rounded,
                label: WorkforceStrings.scanQrAttendance,
                color: theme.colorScheme.primary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const QrAttendanceScannerScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _actionButton(
                icon: Icons.edit_note_rounded,
                label: WorkforceStrings.manualAttendance1,
                color: theme.colorScheme.secondary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const ManualAttendanceScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const SevenDayAbsenceScreen(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppPalette.danger.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppPalette.danger.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppPalette.danger, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        WorkforceStrings.txt7DayConsecutiveTvtAbsenceWatch,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: AppPalette.danger,
                        ),
                      ),
                      Text(
                        '${state.sevenDayAbsenceList.length} workers flagged for automatic deactivation review',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 13, color: AppPalette.danger),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Today Attendance Register (${state.attendanceEntries.length})',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (state.attendanceEntries.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text(
                'No data available',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
          )
        else
          ...state.attendanceEntries.map((entry) {
            return _AttendanceEntryCard(entry: entry, isDark: isDark);
          }),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _submoduleChip({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceEntryCard extends StatelessWidget {
  final AttendanceEntry entry;
  final bool isDark;

  const _AttendanceEntryCard({
    required this.entry,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => AttendanceCorrectionScreen(initialEntry: entry),
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: entry.isException
                ? AppPalette.warning.withValues(alpha: 0.35)
                : theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          children: [

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    entry.tvtTime,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    WorkforceStrings.tvt,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          entry.labourName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        entry.labourId,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${entry.skillCategory} • ${entry.contractor}',
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (entry.isException && entry.exceptionReason != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Ex: ${entry.exceptionReason}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppPalette.warning,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: entry.source == AttendanceSource.qrScan
                        ? AppPalette.success.withValues(alpha: 0.1)
                        : AppPalette.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    entry.source.label,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: entry.source == AttendanceSource.qrScan
                          ? AppPalette.success
                          : AppPalette.warning,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  WorkforceStrings.tapToCorrect,
                  style: TextStyle(fontSize: 8.5, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
