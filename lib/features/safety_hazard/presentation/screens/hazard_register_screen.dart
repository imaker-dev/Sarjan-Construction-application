import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';
  import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/safety/domain/models/ppe_and_permit_models.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_incident.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_inspection.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_bloc.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_state.dart';
import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:sarjan_construction/features/safety/presentation/screens/conduct_inspection_screen.dart';
import 'package:sarjan_construction/features/safety/presentation/screens/create_permit_screen.dart';
import 'package:sarjan_construction/features/safety/presentation/screens/incident_details_screen.dart';
import 'package:sarjan_construction/features/safety/presentation/screens/inspection_schedule_screen.dart';
import 'package:sarjan_construction/features/safety/presentation/screens/issue_ppe_screen.dart';
import 'package:sarjan_construction/features/safety/presentation/screens/permit_details_screen.dart';
import 'package:sarjan_construction/features/safety/presentation/screens/ppe_inspection_screen.dart';
import 'package:sarjan_construction/features/safety/presentation/screens/report_incident_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_bloc.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_state.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/engineer_resolution_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_details_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/report_hazard_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/safety_verification_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/assign_engineer_sheet.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_card_item.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_filter_sheet.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_stats_header.dart';

class HazardRegisterScreen extends StatefulWidget {
  const HazardRegisterScreen({super.key});

  @override
  State<HazardRegisterScreen> createState() => _HazardRegisterScreenState();
}

class _HazardRegisterScreenState extends State<HazardRegisterScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _activeSafetyTab = 0;
  int _ppePermitSubTab = 0;
  IncidentType? _selectedIncidentType;
  InspectionStatus? _selectedInspectionStatus;

  final List<String> _safetySubModules = [
    'Hazards',
    'Incidents',
    'Inspections',
    'PPE & Permits',
  ];

  @override
  void initState() {
    super.initState();
    final bloc = context.read<HazardBloc>();
    final siteId =
        context.read<AuthBloc>().state.user?.resolveAttendanceAnchor().siteId;
    if (bloc.state.status == HazardStatus.initial ||
        bloc.state.status == HazardStatus.failure) {
      bloc.add(LoadHazards(siteId: siteId));
    }
    final safetyBloc = context.read<SafetyOperationsBloc>();
    if (safetyBloc.state.status == SafetyOperationsStatus.initial) {
      safetyBloc.add(const LoadSafetyOperationsEvent());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet(BuildContext context, HazardState state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HazardFilterSheet(
        currentFilter: state.filter,
        onApply: (newFilter) {
          context.read<HazardBloc>().add(ApplyHazardFilter(newFilter));
        },
      ),
    );
  }

  void _openAssignSheet(BuildContext context, Hazard hazard, AuthUser user) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AssignEngineerSheet(
        hazard: hazard,
        onAssign: (data) {
          context.read<HazardBloc>().add(
                AssignEngineerEvent(
                  hazardId: hazard.id,
                  engineerId: data['engineerId']!,
                  engineerName: data['engineerName']!,
                  assignedBy: user.name,
                  assignedByRole: user.role,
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
            return BlocBuilder<SafetyOperationsBloc, SafetyOperationsState>(
              builder: (context, safetyOpsState) {

                final String activeScreenId;
                final String activeSubtitle;
                if (_activeSafetyTab == 0) {
                  activeScreenId = AppStrings.screenIdSafety023;
                  activeSubtitle = AppStrings.safetySubtitle;
                } else if (_activeSafetyTab == 1) {
                  activeScreenId = AppStrings.screenIdSafety028;
                  activeSubtitle = 'Accidents, near misses & root-cause investigations';
                } else if (_activeSafetyTab == 2) {
                  activeScreenId = AppStrings.screenIdSafety032;
                  activeSubtitle = 'Site safety audits & checklist inspections';
                } else {
                  activeScreenId = _ppePermitSubTab == 0
                      ? AppStrings.screenIdSafety040
                      : AppStrings.screenIdSafety020;
                  activeSubtitle = 'High-risk work permits & PPE warehouse inventory';
                }

                Widget? activeFab;
                if (_activeSafetyTab == 0) {
                  activeFab = FloatingActionButton.extended(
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
                  );
                } else if (_activeSafetyTab == 1) {
                  activeFab = FloatingActionButton.extended(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ReportIncidentScreen(),
                        ),
                      );
                    },
                    backgroundColor: AppPalette.danger,
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.warning_amber_rounded),
                    label: Text(
                      AppStrings.reportIncidentTitle,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  );
                } else if (_activeSafetyTab == 2) {
                  activeFab = FloatingActionButton.extended(
                    onPressed: () {
                      if (safetyOpsState.inspections.isNotEmpty) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ConductInspectionScreen(
                              inspection: safetyOpsState.inspections.first,
                            ),
                          ),
                        );
                      }
                    },
                    backgroundColor: AppPalette.primary,
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.checklist_rounded),
                    label: Text(
                      AppStrings.startInspection,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  );
                } else if (_activeSafetyTab == 3) {
                  if (_ppePermitSubTab == 0) {
                    activeFab = FloatingActionButton.extended(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CreatePermitScreen(),
                          ),
                        );
                      },
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      icon: const Icon(Icons.note_add_outlined),
                      label: Text(
                        AppStrings.createPermitTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    );
                  } else {
                    activeFab = FloatingActionButton.extended(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const IssuePpeScreen(),
                          ),
                        );
                      },
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      icon: const Icon(Icons.shield_outlined),
                      label: Text(
                        AppStrings.issuePpeTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    );
                  }
                }

                return Scaffold(
                  appBar: AppBar(
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Flexible(
                              child: Text(
                                AppStrings.safetyModuleTitle,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                activeScreenId,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          activeSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                    actions: [

                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: theme.colorScheme.primary.withValues(alpha: 0.3),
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
                                  currentUser.role.isNotEmpty
                                      ? currentUser.role
                                      : 'Safety Officer',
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

                      if (_activeSafetyTab == 0)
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

                      if (_activeSafetyTab == 2)
                        IconButton(
                          icon: const Icon(Icons.calendar_month_rounded),
                          tooltip: SafetyHazardStrings.safety033Schedule,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const InspectionScheduleScreen(),
                              ),
                            );
                          },
                        ),

                      if (_activeSafetyTab == 3 && _ppePermitSubTab == 1)
                        IconButton(
                          icon: const Icon(Icons.verified_user_outlined),
                          tooltip: SafetyHazardStrings.safety022PpeInspection,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PpeInspectionScreen(),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                  floatingActionButton: activeFab,
                  body: RefreshIndicator(
                    onRefresh: () async {
                      if (_activeSafetyTab == 0) {
                        context.read<HazardBloc>().add(
                              RefreshHazards(siteId: currentUser.resolveAttendanceAnchor().siteId),
                            );
                      } else {
                        context.read<SafetyOperationsBloc>().add(const LoadSafetyOperationsEvent());
                      }
                    },
                    child: CustomScrollView(
                      slivers: [
                        const SliverToBoxAdapter(child: SizedBox(height: 8)),

                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: List.generate(_safetySubModules.length, (idx) {
                                  final isSelected = _activeSafetyTab == idx;
                                  final label = _safetySubModules[idx];

                                  int count = 0;
                                  if (idx == 0) count = state.openCount;
                                  if (idx == 1) count = safetyOpsState.openIncidentsCount;
                                  if (idx == 2) count = safetyOpsState.inspectionsDueToday;
                                  if (idx == 3) count = safetyOpsState.activePermitsCount;

                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            label,
                                            style: TextStyle(
                                              fontWeight: isSelected
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                              fontSize: 12.5,
                                              color: isSelected
                                                  ? Colors.white
                                                  : null,
                                            ),
                                          ),
                                          if (count > 0) ...[
                                            const SizedBox(width: 5),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 5, vertical: 1.5),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? Colors.white.withValues(alpha: 0.3)
                                                    : (idx == 1 ? AppPalette.danger : AppPalette.warning),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                '$count',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : Colors.black87,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      selected: isSelected,
                                      selectedColor: theme.colorScheme.primary,
                                      onSelected: (_) {
                                        setState(() {
                                          _activeSafetyTab = idx;
                                        });
                                      },
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                        ),

                        const SliverToBoxAdapter(child: SizedBox(height: 12)),

                        if (_activeSafetyTab == 0) ...[

                          SliverToBoxAdapter(
                            child: HazardStatsHeader(
                              state: state,
                              onFilterSelected: (newFilter) {
                                context
                                    .read<HazardBloc>()
                                    .add(ApplyHazardFilter(newFilter));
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
                                      context
                                          .read<HazardBloc>()
                                          .add(SearchHazards(query));
                                    },
                                    decoration: InputDecoration(
                                      hintText: AppStrings.searchHazardsHint,
                                      hintStyle: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.withValues(alpha: 0.8),
                                      ),
                                      prefixIcon: const Icon(Icons.search_rounded),
                                      suffixIcon:
                                          _searchController.text.isNotEmpty
                                              ? IconButton(
                                                  icon: const Icon(Icons.clear,
                                                      size: 18),
                                                  onPressed: () {
                                                    _searchController.clear();
                                                    context.read<HazardBloc>().add(
                                                        const SearchHazards(''));
                                                  },
                                                )
                                              : null,
                                      filled: true,
                                      fillColor: isDark
                                          ? Colors.white.withValues(alpha: 0.05)
                                          : Colors.grey.withValues(alpha: 0.08),
                                      contentPadding:
                                          const EdgeInsets.symmetric(vertical: 10),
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
                                                                clearSeverity:
                                                                    true),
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
                                                                clearStatus: true),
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
                                                                clearCategory:
                                                                    true),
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
                                                                clearSite: true),
                                                          ),
                                                        ),
                                                  ),
                                                if (state.filter.assignedEngineer !=
                                                        null &&
                                                    state.filter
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
                                                                    true),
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
                                                                    true),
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
                                            context
                                                .read<HazardBloc>()
                                                .add(const ResetHazardFilter());
                                          },
                                          child: const Text(SafetyHazardStrings.clear,
                                              style: TextStyle(fontSize: 12)),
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
                                  horizontal: 16, vertical: 4),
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
                              state.allHazards.isEmpty)
                            const SliverFillRemaining(
                              child: Center(child: CircularProgressIndicator()),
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
                                        SafetyHazardStrings.tryAdjustingYourSearchQueryStatusOrSever,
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
                                          context
                                              .read<HazardBloc>()
                                              .add(const ResetHazardFilter());
                                        },
                                        icon: const Icon(Icons.refresh_rounded,
                                            size: 16),
                                        label: const Text(SafetyHazardStrings.resetAllFilters),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          else
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final hazard = state.filteredHazards[index];
                                  return HazardCardItem(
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
                                    onAssignTap: () => _openAssignSheet(
                                        context, hazard, currentUser),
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
                                          builder: (_) => EngineerResolutionScreen(
                                            hazardId: hazard.id,
                                          ),
                                        ),
                                      );
                                    },
                                    onVerifyTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => SafetyVerificationScreen(
                                            hazardId: hazard.id,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                                childCount: state.filteredHazards.length,
                              ),
                            ),

                          if (state.hasMore)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                child: state.isLoadingMore
                                    ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    : OutlinedButton.icon(
                                        onPressed: () {
                                          context
                                              .read<HazardBloc>()
                                              .add(const LoadMoreHazards());
                                        },
                                        icon: const Icon(Icons.expand_more_rounded),
                                        label: const Text(
                                          SafetyHazardStrings.loadMoreHazards,
                                        ),
                                      ),
                              ),
                            ),

                          const SliverToBoxAdapter(child: SizedBox(height: 80)),
                        ] else if (_activeSafetyTab == 1) ...[

                          ..._buildIncidentsSlivers(context, safetyOpsState, theme, isDark),
                        ] else if (_activeSafetyTab == 2) ...[

                          ..._buildInspectionsSlivers(context, safetyOpsState, theme, isDark),
                        ] else ...[

                          ..._buildPpeAndPermitsSlivers(context, safetyOpsState, theme, isDark),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required ThemeData theme,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? theme.colorScheme.surface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildIncidentsSlivers(
    BuildContext context,
    SafetyOperationsState safetyOpsState,
    ThemeData theme,
    bool isDark,
  ) {
    final filteredIncidents = _selectedIncidentType == null
        ? safetyOpsState.incidents
        : safetyOpsState.incidents
            .where((i) => i.type == _selectedIncidentType)
            .toList();

    return [

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.openIncidents,
                      value: '${safetyOpsState.openIncidentsCount}',
                      icon: Icons.error_outline_rounded,
                      color: AppPalette.danger,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.nearMisses,
                      value: '${safetyOpsState.nearMissCount}',
                      icon: Icons.flag_outlined,
                      color: Colors.amber.shade800,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.injuriesLogged,
                      value: '${safetyOpsState.injuryCount}',
                      icon: Icons.medical_services_outlined,
                      color: Colors.deepOrange,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.totalRecorded,
                      value: '${safetyOpsState.incidents.length}',
                      icon: Icons.assessment_outlined,
                      color: theme.colorScheme.primary,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 12)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text(SafetyHazardStrings.allIncidents, style: TextStyle(fontSize: 12)),
                  selected: _selectedIncidentType == null,
                  onSelected: (_) => setState(() => _selectedIncidentType = null),
                ),
                const SizedBox(width: 8),
                ...IncidentType.values.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(t.label, style: const TextStyle(fontSize: 12)),
                      selected: _selectedIncidentType == t,
                      onSelected: (sel) => setState(() => _selectedIncidentType = sel ? t : null),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 10)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Incident Records (${filteredIncidents.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                SafetyHazardStrings.safety028InvestigationClosure,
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

      if (filteredIncidents.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                SafetyHazardStrings.noIncidentRecordsMatchingFilter,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        )
      else
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final incident = filteredIncidents[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark ? theme.colorScheme.surface : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => IncidentDetailsScreen(incidentId: incident.id),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        incident.displayCode,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'monospace',
                                          color: theme.colorScheme.primary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: incident.severity.color.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: incident.severity.color.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Text(
                                        incident.severity.label,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: incident.severity.color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: incident.closureStatus.color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  incident.closureStatus.label,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: incident.closureStatus.color,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          Text(
                            incident.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 6),

                          Row(
                            children: [
                              Icon(Icons.place_outlined,
                                  size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${incident.site} • ${incident.location}',
                                  style: TextStyle(
                                      fontSize: 11.5, color: Colors.grey.shade600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.access_time_rounded,
                                  size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                incident.dateTime,
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          Row(
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.grey.shade800
                                            : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.search_rounded,
                                            size: 12,
                                            color: incident.investigationStatus ==
                                                    InvestigationStatus.completed
                                                ? AppPalette.success
                                                : Colors.amber.shade800,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              'Investigation: ${incident.investigationStatus.label}',
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w600,
                                                color: incident.investigationStatus ==
                                                        InvestigationStatus.completed
                                                    ? AppPalette.success
                                                    : Colors.amber.shade800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (incident.hasInjury)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppPalette.danger.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.medical_services_outlined,
                                                size: 11, color: AppPalette.danger),
                                            SizedBox(width: 3),
                                            Text(
                                              SafetyHazardStrings.injuryLogged,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: AppPalette.danger,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.chevron_right,
                                  size: 18, color: Colors.grey),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
            childCount: filteredIncidents.length,
          ),
        ),

      if (safetyOpsState.hasMoreIncidents)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: safetyOpsState.isLoadingMoreIncidents
                ? const Center(child: CircularProgressIndicator())
                : OutlinedButton.icon(
                    onPressed: () {
                      context
                          .read<SafetyOperationsBloc>()
                          .add(const LoadMoreIncidentsEvent());
                    },
                    icon: const Icon(Icons.expand_more_rounded),
                    label: const Text(SafetyStrings.loadMoreIncidents),
                  ),
          ),
        ),

      const SliverToBoxAdapter(child: SizedBox(height: 80)),
    ];
  }

  List<Widget> _buildInspectionsSlivers(
    BuildContext context,
    SafetyOperationsState safetyOpsState,
    ThemeData theme,
    bool isDark,
  ) {
    final filteredInspections = _selectedInspectionStatus == null
        ? safetyOpsState.inspections
        : safetyOpsState.inspections
            .where((i) => i.status == _selectedInspectionStatus)
            .toList();

    final passedCount = safetyOpsState.inspections
        .where((i) => i.status == InspectionStatus.passed)
        .length;

    return [

      SliverToBoxAdapter(
        child: Padding(
          padding:  EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.dueToday,
                      value: '${safetyOpsState.inspectionsDueToday}',
                      icon: Icons.today_outlined,
                      color: Colors.amber.shade800,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.findingsFailed,
                      value: '${safetyOpsState.failedInspectionsCount}',
                      icon: Icons.warning_amber_rounded,
                      color: AppPalette.danger,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.passedCompliant,
                      value: '$passedCount',
                      icon: Icons.check_circle_outline_rounded,
                      color: AppPalette.success,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.totalAudits,
                      value: '${safetyOpsState.inspections.length}',
                      icon: Icons.checklist_rtl_rounded,
                      color: theme.colorScheme.primary,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 12)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text(SafetyHazardStrings.allAudits, style: TextStyle(fontSize: 12)),
                  selected: _selectedInspectionStatus == null,
                  onSelected: (_) => setState(() => _selectedInspectionStatus = null),
                ),
                const SizedBox(width: 8),
                ...InspectionStatus.values.map(
                  (st) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(st.label, style: const TextStyle(fontSize: 12)),
                      selected: _selectedInspectionStatus == st,
                      onSelected: (sel) => setState(
                          () => _selectedInspectionStatus = sel ? st : null),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 10)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Inspection Audits (${filteredInspections.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                SafetyHazardStrings.safety032Safety034,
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

      if (filteredInspections.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                SafetyHazardStrings.noInspectionsMatchingFilter,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        )
      else
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final inspection = filteredInspections[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark ? theme.colorScheme.surface : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ConductInspectionScreen(inspection: inspection),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        inspection.id,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'monospace',
                                          color: theme.colorScheme.primary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.grey.shade800
                                            : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        inspection.frequency.label,
                                        style: const TextStyle(
                                            fontSize: 10, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: inspection.status.color
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(inspection.status.icon,
                                        size: 12, color: inspection.status.color),
                                    const SizedBox(width: 4),
                                    Text(
                                      inspection.status.label,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: inspection.status.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          Text(
                            inspection.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 6),

                          Row(
                            children: [
                              Icon(Icons.place_outlined,
                                  size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${inspection.site} • ${inspection.workArea}',
                                  style: TextStyle(
                                      fontSize: 11.5, color: Colors.grey.shade600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 4),

                          Row(
                            children: [
                              Icon(Icons.person_outline,
                                  size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Inspector: ${inspection.assignedInspector}',
                                  style: TextStyle(
                                      fontSize: 11, color: Colors.grey.shade600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${inspection.items.length} checks',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey),
                              ),
                            ],
                          ),

                          if (inspection.findings.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppPalette.danger.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color:
                                        AppPalette.danger.withValues(alpha: 0.2)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.report_problem_outlined,
                                      size: 14, color: AppPalette.danger),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${inspection.findings.length} findings: ${inspection.findings.first}',
                                      style: const TextStyle(
                                          fontSize: 11, color: AppPalette.danger),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 10),

                          AppButton(
                            text: inspection.status == InspectionStatus.scheduled
                                ? 'Conduct Checklist Inspection'
                                : 'Review Findings (${inspection.status.label})',
                            icon: inspection.status == InspectionStatus.scheduled
                                ? Icons.edit_note_rounded
                                : Icons.visibility_outlined,
                            isOutlined:
                                inspection.status != InspectionStatus.scheduled,
                            isFullWidth: true,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ConductInspectionScreen(
                                      inspection: inspection),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
            childCount: filteredInspections.length,
          ),
        ),

      const SliverToBoxAdapter(child: SizedBox(height: 80)),
    ];
  }

  List<Widget> _buildPpeAndPermitsSlivers(
    BuildContext context,
    SafetyOperationsState safetyOpsState,
    ThemeData theme,
    bool isDark,
  ) {
    return [

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? theme.colorScheme.surface : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _ppePermitSubTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _ppePermitSubTab == 0
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          SafetyHazardStrings.permitsToWorkPtw,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _ppePermitSubTab == 0 ? Colors.white : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _ppePermitSubTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _ppePermitSubTab == 1
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          SafetyHazardStrings.ppeStockIssuance,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _ppePermitSubTab == 1 ? Colors.white : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 12)),

      if (_ppePermitSubTab == 0)
        ..._buildPermitsContent(context, safetyOpsState, theme, isDark)
      else
        ..._buildPpeContent(context, safetyOpsState, theme, isDark),
    ];
  }

  List<Widget> _buildPermitsContent(
    BuildContext context,
    SafetyOperationsState safetyOpsState,
    ThemeData theme,
    bool isDark,
  ) {
    final closedCount = safetyOpsState.permits
        .where((p) => p.status == PermitStatus.closed)
        .length;

    return [

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.activeApproved,
                      value: '${safetyOpsState.activePermitsCount}',
                      icon: Icons.check_circle_outlined,
                      color: AppPalette.success,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.pendingApproval,
                      value: '${safetyOpsState.pendingPermitsCount}',
                      icon: Icons.pending_actions_outlined,
                      color: Colors.amber.shade800,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.closedRestored,
                      value: '$closedCount',
                      icon: Icons.task_alt_outlined,
                      color: Colors.grey,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiCard(
                      label: SafetyHazardStrings.totalPermits,
                      value: '${safetyOpsState.permits.length}',
                      icon: Icons.article_outlined,
                      color: Colors.deepOrange,
                      theme: theme,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 12)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppButton(
            text: SafetyHazardStrings.requestPermitToWorkSafety041,
            icon: Icons.add_moderator_outlined,
            color: Colors.deepOrange,
            isFullWidth: true,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CreatePermitScreen(),
                ),
              );
            },
          ),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 10)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Permit Records (${safetyOpsState.permits.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                SafetyHazardStrings.safety040HighRiskControls,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepOrange,
                ),
              ),
            ],
          ),
        ),
      ),

      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final permit = safetyOpsState.permits[index];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? theme.colorScheme.surface : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PermitDetailsScreen(permit: permit),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: permit.type.color.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(permit.type.icon,
                                            size: 13, color: permit.type.color),
                                        const SizedBox(width: 4),
                                        Text(
                                          permit.type.label,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                            color: permit.type.color,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      permit.id,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: permit.status.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                permit.status.label,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: permit.status.color,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text(
                          permit.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 6),

                        Row(
                          children: [
                            Icon(Icons.place_outlined,
                                size: 14, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '${permit.site} • ${permit.workArea}',
                                style: TextStyle(
                                    fontSize: 11.5, color: Colors.grey.shade600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 4),

                        Row(
                          children: [
                            Icon(Icons.business_outlined,
                                size: 14, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                permit.contractor,
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey.shade600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${permit.requiredControls.length} safety controls',
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppPalette.success),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
          childCount: safetyOpsState.permits.length,
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 80)),
    ];
  }

  List<Widget> _buildPpeContent(
    BuildContext context,
    SafetyOperationsState safetyOpsState,
    ThemeData theme,
    bool isDark,
  ) {
    return [

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  label: SafetyHazardStrings.ppeStockItems,
                  value: '${safetyOpsState.ppeItems.length}',
                  icon: Icons.category_outlined,
                  color: theme.colorScheme.primary,
                  theme: theme,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKpiCard(
                  label: SafetyHazardStrings.labourIssuances,
                  value: '${safetyOpsState.ppeIssuances.length}',
                  icon: Icons.assignment_turned_in_outlined,
                  color: AppPalette.success,
                  theme: theme,
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 12)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppButton(
            text: SafetyHazardStrings.issuePpeToLabourSafety021,
            icon: Icons.front_hand_outlined,
            isFullWidth: true,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const IssuePpeScreen(),
                ),
              );
            },
          ),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 14)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  SafetyHazardStrings.warehousePpeStockSafety020,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${safetyOpsState.ppeItems.length} types',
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

      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = safetyOpsState.ppeItems[index];
            final isLowStock = item.inStockQuantity < 20;

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? theme.colorScheme.surface : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(item.category.icon,
                        color: theme.colorScheme.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.itemName,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.sizeOrSpec} • Std: ${item.standardCode}',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isLowStock
                              ? AppPalette.warning.withValues(alpha: 0.15)
                              : AppPalette.success.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${item.inStockQuantity} in stock',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: isLowStock
                                ? AppPalette.warning
                                : AppPalette.success,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.totalIssued} issued',
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
          childCount: safetyOpsState.ppeItems.length,
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 14)),

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  SafetyHazardStrings.recentLabourIssuancesSafety021,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${safetyOpsState.ppeIssuances.length} records',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.success,
                ),
              ),
            ],
          ),
        ),
      ),

      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final rec = safetyOpsState.ppeIssuances[index];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? theme.colorScheme.surface : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.1),
                    child: Text(
                      rec.labourName.substring(0, 1),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${rec.labourName} (${rec.trade})',
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${rec.ppeItemName} • Size: ${rec.size}',
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Issued: ${rec.issuedDate}',
                        style:
                            const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              size: 11, color: AppPalette.success),
                          const SizedBox(width: 3),
                          Text(
                            rec.condition.label,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: AppPalette.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
          childCount: safetyOpsState.ppeIssuances.length,
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 80)),
    ];
  }

  Widget _buildActiveFilterPill(String label, VoidCallback onRemove,
      {Color? color}) {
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
