import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/employee_document_upload_screen.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_task_detail_screen.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/today_activity.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_bloc.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_event.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_state.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/widgets/today_activities_section.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_register_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_register_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/contractor_details_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_details_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/workforce_screen.dart';

class TodayActivitiesScreen extends StatefulWidget {
  const TodayActivitiesScreen({super.key});

  static Future<void> openEmployeeDocument(
    BuildContext context,
    String employeeId,
    String? documentType,
  ) async {
    final wfBloc = context.read<WorkforceBloc>();
    final cached = wfBloc.state.allLabours
        .where((l) => l.id == employeeId)
        .firstOrNull;
    if (cached != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LabourDetailsScreen(labour: cached, initialTab: 1),
        ),
      );
      return;
    }

    final api = wfBloc.apiRepository;
    if (api != null) {
      try {
        final record = await api.getLabourDetail(employeeId);
        if (!context.mounted) return;
        final mapped = wfBloc.mapRecordToLabour(record);
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LabourDetailsScreen(labour: mapped, initialTab: 1),
          ),
        );
        return;
      } catch (_) {
        // Not a labour record — fall through to employee document upload.
      }
    }

    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EmployeeDocumentUploadScreen(
          employeeId: employeeId,
          initialDocumentType: documentType,
        ),
      ),
    );
  }

  @override
  State<TodayActivitiesScreen> createState() => _TodayActivitiesScreenState();
}

class _TodayActivitiesScreenState extends State<TodayActivitiesScreen> {
  ActivityCategory? _selectedCategory;

  void _openActivity(BuildContext context, TodayActivity act) {
    final contractorId = act.contractorId;
    if (contractorId != null && contractorId.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ContractorDetailsScreen(
            contractor: LabourContractor(
              id: contractorId,
              code: '',
              name: 'Contractor',
              type: 'CONTRACTOR',
            ),
          ),
        ),
      );
      return;
    }

    final employeeId = act.employeeId;
    if (employeeId != null && employeeId.isNotEmpty) {
      TodayActivitiesScreen.openEmployeeDocument(
        context,
        employeeId,
        act.documentTypeKey,
      );
      return;
    }

    Widget destination;
    switch (act.category) {
      case ActivityCategory.inspection:
        destination = InspectionTaskDetailScreen(taskId: act.id);
        break;
      case ActivityCategory.safetyTask:
        destination = const HazardRegisterScreen();
        break;
      case ActivityCategory.permitExpiry:
        destination = const DocumentRegisterScreen();
        break;
      case ActivityCategory.toolboxTalk:
      case ActivityCategory.training:
        destination = const WorkforceScreen(initialTab: 1);
        break;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  Widget _buildStatCard({
    required ThemeData theme,
    required bool isDark,
    required String label,
    required int count,
    required Color color,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final bgColor = isSelected
        ? Color.alphaBlend(
            color.withValues(alpha: isDark ? 0.24 : 0.12),
            theme.cardColor,
          )
        : theme.cardColor;
    return Expanded(
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? color
                    : theme.colorScheme.outlineVariant
                        .withValues(alpha: isDark ? 0.3 : 0.55),
                width: isSelected ? 1.6 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isSelected ? color : Colors.black)
                      .withValues(alpha: isSelected ? 0.16 : (isDark ? 0.18 : 0.05)),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isSelected ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 15, color: color),
                ),
                const SizedBox(height: 5),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? color : theme.colorScheme.onSurface,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.2,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? color
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: BlocBuilder<SafetyDashboardBloc, SafetyDashboardState>(
        builder: (context, state) {
          final totalCount = state.activities.length;
          final inspectionsCount = state.activities
              .where((a) => a.category == ActivityCategory.inspection)
              .length;
          final docsCount = state.activities
              .where((a) => a.category == ActivityCategory.permitExpiry)
              .length;

          return Column(
            children: [
              // Compact themed header
              Container(
                color: primary,
                padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 12),
                child: Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppStrings.todaysScheduleAndActivities,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$totalCount upcoming items • Inspections & Docs',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.isLoading && state.activities.isEmpty
                    ? const AppShimmerList(
                        itemCount: 5,
                        showAvatar: false,
                        lines: 3,
                      )
                    : RefreshIndicator(
                        color: primary,
                        onRefresh: () async {
                          context
                              .read<SafetyDashboardBloc>()
                              .add(const RefreshSafetyDashboard());
                        },
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            Stack(
                              children: [
                                Container(
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(20),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 0, 14, 0),
                                  child: Row(
                                    children: [
                                      _buildStatCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Total',
                                        count: totalCount,
                                        color: primary,
                                        icon: Icons.event_note_rounded,
                                        isSelected: _selectedCategory == null,
                                        onTap: () => setState(
                                          () => _selectedCategory = null,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _buildStatCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Inspections',
                                        count: inspectionsCount,
                                        color: AppPalette.info,
                                        icon: Icons.fact_check_outlined,
                                        isSelected: _selectedCategory ==
                                            ActivityCategory.inspection,
                                        onTap: () => setState(() {
                                          _selectedCategory =
                                              _selectedCategory ==
                                                      ActivityCategory.inspection
                                                  ? null
                                                  : ActivityCategory.inspection;
                                        }),
                                      ),
                                      const SizedBox(width: 8),
                                      _buildStatCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Documents',
                                        count: docsCount,
                                        color: AppPalette.warning,
                                        icon: Icons.description_outlined,
                                        isSelected: _selectedCategory ==
                                            ActivityCategory.permitExpiry,
                                        onTap: () => setState(() {
                                          _selectedCategory =
                                              _selectedCategory ==
                                                      ActivityCategory
                                                          .permitExpiry
                                                  ? null
                                                  : ActivityCategory
                                                      .permitExpiry;
                                        }),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (state.activities.isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 48),
                                child: Center(
                                  child: Text(
                                    'No live actions or activities for this site.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              )
                            else
                              TodayActivitiesSection(
                                activities: state.activities,
                                selectedCategory: _selectedCategory,
                                onCategoryChanged: (cat) =>
                                    setState(() => _selectedCategory = cat),
                                onToggleActivity: (act) {
                                  context
                                      .read<SafetyDashboardBloc>()
                                      .add(ToggleActivityEvent(act.id));
                                },
                                onActivityTap: (act) =>
                                    _openActivity(context, act),
                              ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
