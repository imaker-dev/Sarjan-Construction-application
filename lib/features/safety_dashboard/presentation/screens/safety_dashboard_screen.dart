import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_task_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_inspection_home_screen.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/today_activity.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_bloc.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_event.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_state.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/screens/today_activities_screen.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/widgets/quick_actions_section.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/widgets/safety_header_widget.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_register_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_register_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/contractor_details_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/workforce_screen.dart';

class SafetyDashboardScreen extends StatefulWidget {
  const SafetyDashboardScreen({super.key});

  @override
  State<SafetyDashboardScreen> createState() => _SafetyDashboardScreenState();
}

class _SafetyDashboardScreenState extends State<SafetyDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Loads immediately when empty; refreshes silently when cached data exists.
    context.read<SafetyDashboardBloc>().add(const LoadSafetyDashboard());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            final user = authState.user ?? const AuthUser.empty();

            return BlocConsumer<SafetyDashboardBloc, SafetyDashboardState>(
              listener: (context, state) {
                if (state.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                      backgroundColor: AppPalette.danger,
                    ),
                  );
                }
              },
              builder: (context, state) {
                return RefreshIndicator(
                  color: theme.colorScheme.primary,
                  onRefresh: () async {
                    context.read<SafetyDashboardBloc>().add(const RefreshSafetyDashboard());
                  },
                  child: CustomScrollView(
                    slivers: [

                      SliverToBoxAdapter(
                        child: SafetyHeaderWidget(
                          user: user,
                          filter: state.filter,
                          onOpenFilter: () {},
                          sites: state.bundle?.availableSites ?? const [],
                          selectedSite: state.bundle?.selectedSite,
                          onSiteSelected: (siteId) {
                            context
                                .read<SafetyDashboardBloc>()
                                .add(SelectDashboardSite(siteId));
                          },
                        ),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 16)),

                      SliverToBoxAdapter(
                        child: _LiveKpiStrip(
                          safetyStaff: state.bundle?.safetyEmployeesCount ?? 0,
                          safetyStaffLoaded:
                              (state.bundle?.workforceLoaded ?? false) ||
                                  (state.bundle?.overviewLoaded ?? false),
                          labourCount: state.bundle?.registeredLabour ?? 0,
                          labourLoaded: (state.bundle?.labourLoaded ?? false) ||
                              (state.bundle?.overviewLoaded ?? false),
                          openHazards: state.bundle?.openHazardsCount ?? 0,
                          hazardsLoaded:
                              (state.bundle?.hazardsLoaded ?? false) ||
                                  (state.bundle?.overviewLoaded ?? false),
                          inspectionsCount:
                              (state.bundle?.machinePoolOpen ?? 0) +
                                  (state.bundle?.safetyInspectionsOpen ?? 0),
                          inspectionsLoaded:
                              (state.bundle?.inspectionsLoaded ?? false) ||
                                  (state.bundle?.overviewLoaded ?? false),
                        ),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 14)),

                      SliverToBoxAdapter(
                        child: _ActivitiesAndTodayRow(
                          activities: state.activities,
                          upcomingLoading:
                              !(state.bundle?.upcomingLoaded ?? false),
                          incidentsCount: state.bundle?.openIncidentsCount ?? 0,
                          incidentsLoaded:
                              state.bundle?.hazardsLoaded ?? false,
                          openHazardsCount:
                              state.bundle?.openHazardsCount ?? 0,
                          hazardsLoaded:
                              (state.bundle?.hazardsLoaded ?? false) ||
                                  (state.bundle?.overviewLoaded ?? false),
                          openActionsCount: state.bundle?.actions.length ?? 0,
                          actionsLoaded: state.bundle?.actionsLoaded ?? false,
                          pendingDocsCount: state.bundle?.overview
                                  ?.documentsPendingVerification.value ??
                              0,
                          docsLoaded: state.bundle?.overviewLoaded ?? false,
                          pendingInspectionsCount:
                              (state.bundle?.machinePoolOpen ?? 0) +
                                  (state.bundle?.safetyInspectionsOpen ?? 0),
                          inspectionsLoaded:
                              (state.bundle?.inspectionsLoaded ?? false) ||
                                  (state.bundle?.overviewLoaded ?? false),
                          onViewAllActivities: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const TodayActivitiesScreen(),
                              ),
                            );
                          },
                        ),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 16)),

                      SliverToBoxAdapter(
                        child: QuickActionsSection(
                          user: user,
                          filter: state.filter,
                        ),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 16)),

                      const SliverToBoxAdapter(
                        child: _SafetyFirstBanner(),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 18)),

                      SliverToBoxAdapter(
                        child: Padding(
                          padding: context.pSymmetric(h: 4.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                  Expanded(
                                    child: Text(
                                      AppStrings.safetyAndSiteOperations,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              _SeparateScreenTile(
                                title: AppStrings.todaysScheduleAndActivities,
                                subtitle: (state.bundle?.upcomingLoaded ??
                                        false)
                                    ? '${state.activities.length} planned toolbox talks, audits & permits'
                                    : 'Loading upcoming activities...',
                                badgeText: (state.bundle?.upcomingLoaded ??
                                        false)
                                    ? '${state.activities.where((a) => a.isCompleted).length}/${state.activities.length} Done'
                                    : '...',
                                badgeColor: theme.colorScheme.primary,
                                icon: Icons.event_note_rounded,
                                iconColor: theme.colorScheme.primary,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const TodayActivitiesScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SliverToBoxAdapter(child: SizedBox(height: 32)),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SeparateScreenTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badgeText;
  final Color badgeColor;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _SeparateScreenTile({
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.badgeColor,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [

            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: badgeColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: badgeColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveKpiStrip extends StatelessWidget {
  final int safetyStaff;
  final bool safetyStaffLoaded;
  final int labourCount;
  final bool labourLoaded;
  final int openHazards;
  final bool hazardsLoaded;
  final int inspectionsCount;
  final bool inspectionsLoaded;

  const _LiveKpiStrip({
    required this.safetyStaff,
    required this.safetyStaffLoaded,
    required this.labourCount,
    required this.labourLoaded,
    required this.openHazards,
    required this.hazardsLoaded,
    required this.inspectionsCount,
    required this.inspectionsLoaded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget card({
      required IconData icon,
      required Color color,
      required int value,
      required bool loaded,
      required String label,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.fromLTRB(9, 9, 9, 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withValues(alpha: isDark ? 0.28 : 0.18),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: isDark ? 0.25 : 0.15),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, size: 15, color: color),
                    ),
                    if (loaded)
                      Text(
                        '$value',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: color,
                          height: 1.0,
                        ),
                      )
                    else
                      const AppShimmer(
                        child: AppShimmerBox(
                          width: 24,
                          height: 16,
                          borderRadius: BorderRadius.all(Radius.circular(6)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          card(
            icon: Icons.badge_rounded,
            color: AppPalette.info,
            value: safetyStaff,
            loaded: safetyStaffLoaded,
            label: 'Safety Staff',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AttendanceScreen()),
            ),
          ),
          const SizedBox(width: 7),
          card(
            icon: Icons.groups_rounded,
            color: AppPalette.success,
            value: labourCount,
            loaded: labourLoaded,
            label: 'Labour',
            onTap: () {
              if (MainNavScreen.openWorkforce(context)) return;
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const WorkforceScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 7),
          card(
            icon: Icons.warning_amber_rounded,
            color: AppPalette.warning,
            value: openHazards,
            loaded: hazardsLoaded,
            label: 'Hazards',
            onTap: () {
              if (MainNavScreen.openSafetyHazards(context)) return;
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HazardRegisterScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 7),
          card(
            icon: Icons.fact_check_rounded,
            color: AppPalette.danger,
            value: inspectionsCount,
            loaded: inspectionsLoaded,
            label: 'Inspections',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MachineryInspectionHomeScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyFirstBanner extends StatelessWidget {
  const _SafetyFirstBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final secondary = theme.colorScheme.secondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              primary.withValues(alpha: isDark ? 0.22 : 0.12),
              secondary.withValues(alpha: isDark ? 0.12 : 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: primary.withValues(alpha: isDark ? 0.28 : 0.18),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _SafetySkylinePainter(
                    color: primary.withValues(alpha: isDark ? 0.30 : 0.26),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 14, right: 86),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.verified_user_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Safety First',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Work Safe  •  Follow SOP  •  Report Hazards',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SafetySkylinePainter extends CustomPainter {
  final Color color;

  const _SafetySkylinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = color;

    // Gentle hill curve on the bottom right.
    final hill = Path()
      ..moveTo(w * 0.56, h)
      ..quadraticBezierTo(w * 0.72, h * 0.58, w * 0.88, h * 0.72)
      ..quadraticBezierTo(w * 0.95, h * 0.78, w, h * 0.65)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(hill, paint);

    // Subtle crane mast and jib on the right side.
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.82, h * 0.72), Offset(w * 0.82, h * 0.16), linePaint);
    canvas.drawLine(Offset(w * 0.74, h * 0.22), Offset(w * 0.93, h * 0.20), linePaint);
    canvas.drawLine(Offset(w * 0.82, h * 0.16), Offset(w * 0.90, h * 0.20), linePaint);
    canvas.drawLine(Offset(w * 0.89, h * 0.205), Offset(w * 0.89, h * 0.42), linePaint);

    // Small building blocks silhouette.
    canvas.drawRect(Rect.fromLTWH(w * 0.88, h * 0.46, w * 0.05, h * 0.54), paint);
    canvas.drawRect(Rect.fromLTWH(w * 0.935, h * 0.56, w * 0.045, h * 0.44), paint);
  }

  @override
  bool shouldRepaint(covariant _SafetySkylinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ActivitiesAndTodayRow extends StatelessWidget {
  final List<TodayActivity> activities;
  final bool upcomingLoading;
  final int incidentsCount;
  final bool incidentsLoaded;
  final int openHazardsCount;
  final bool hazardsLoaded;
  final int openActionsCount;
  final bool actionsLoaded;
  final int pendingDocsCount;
  final bool docsLoaded;
  final int pendingInspectionsCount;
  final bool inspectionsLoaded;
  final VoidCallback onViewAllActivities;

  const _ActivitiesAndTodayRow({
    required this.activities,
    required this.upcomingLoading,
    required this.incidentsCount,
    required this.incidentsLoaded,
    required this.openHazardsCount,
    required this.hazardsLoaded,
    required this.openActionsCount,
    required this.actionsLoaded,
    required this.pendingDocsCount,
    required this.docsLoaded,
    required this.pendingInspectionsCount,
    required this.inspectionsLoaded,
    required this.onViewAllActivities,
  });

  Color _categoryColor(ActivityCategory category) {
    return switch (category) {
      ActivityCategory.toolboxTalk => AppPalette.success,
      ActivityCategory.inspection => AppPalette.info,
      ActivityCategory.training => const Color(0xFF7C3AED),
      ActivityCategory.permitExpiry => AppPalette.warning,
      ActivityCategory.safetyTask => AppPalette.danger,
    };
  }

  IconData _categoryIcon(ActivityCategory category) {
    return switch (category) {
      ActivityCategory.toolboxTalk => Icons.groups_rounded,
      ActivityCategory.inspection => Icons.search_rounded,
      ActivityCategory.training => Icons.school_rounded,
      ActivityCategory.permitExpiry => Icons.assignment_late_rounded,
      ActivityCategory.safetyTask => Icons.verified_user_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final visibleActivities = activities.take(3).toList();
    final borderColor = theme.colorScheme.outlineVariant
        .withValues(alpha: isDark ? 0.45 : 0.65);

    Widget todayRow({
      required IconData icon,
      required Color color,
      required String label,
      required bool loaded,
      required VoidCallback onTap,
    }) {
      if (!loaded) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 5),
          child: AppShimmer(
            child: Row(
              children: [
                AppShimmerBox(
                  width: 24,
                  height: 24,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                SizedBox(width: 7),
                Expanded(
                  child: AppShimmerBox(height: 10),
                ),
              ],
            ),
          ),
        );
      }
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left: Upcoming Safety Activities timeline card.
            Expanded(
              flex: 14,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.event_note_rounded,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Upcoming Activities',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: onViewAllActivities,
                          borderRadius: BorderRadius.circular(6),
                          child: Text(
                            'View All',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (upcomingLoading)
                      const AppShimmer(
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  AppShimmerBox.circle(size: 7),
                                  SizedBox(width: 6),
                                  AppShimmerBox(
                                    width: 26,
                                    height: 26,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(8)),
                                  ),
                                  SizedBox(width: 7),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppShimmerBox(height: 10),
                                        SizedBox(height: 4),
                                        AppShimmerBox(width: 64, height: 8),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  AppShimmerBox.circle(size: 7),
                                  SizedBox(width: 6),
                                  AppShimmerBox(
                                    width: 26,
                                    height: 26,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(8)),
                                  ),
                                  SizedBox(width: 7),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppShimmerBox(height: 10),
                                        SizedBox(height: 4),
                                        AppShimmerBox(width: 78, height: 8),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  AppShimmerBox.circle(size: 7),
                                  SizedBox(width: 6),
                                  AppShimmerBox(
                                    width: 26,
                                    height: 26,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(8)),
                                  ),
                                  SizedBox(width: 7),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppShimmerBox(height: 10),
                                        SizedBox(height: 4),
                                        AppShimmerBox(width: 56, height: 8),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (visibleActivities.isEmpty)
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            child: Text(
                              'No upcoming activities',
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      for (final act in visibleActivities) ...[
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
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
                            if (act.category == ActivityCategory.safetyTask) {
                              if (MainNavScreen.openSafetyHazards(context)) {
                                return;
                              }
                            } else if (act.category ==
                                    ActivityCategory.toolboxTalk ||
                                act.category == ActivityCategory.training) {
                              if (MainNavScreen.openWorkforceTbt(context)) {
                                return;
                              }
                            }
                            final Widget dest = switch (act.category) {
                              ActivityCategory.inspection =>
                                InspectionTaskDetailScreen(taskId: act.id),
                              ActivityCategory.safetyTask =>
                                const HazardRegisterScreen(),
                              ActivityCategory.permitExpiry =>
                                const DocumentRegisterScreen(),
                              ActivityCategory.toolboxTalk ||
                              ActivityCategory.training =>
                                const WorkforceScreen(initialTab: 1),
                            };
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => dest),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: _categoryColor(act.category),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: _categoryColor(act.category)
                                        .withValues(alpha: isDark ? 0.2 : 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    _categoryIcon(act.category),
                                    size: 14,
                                    color: _categoryColor(act.category),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        act.displayTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        act.time,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Right: Today at Site live summary card.
            Expanded(
              flex: 10,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.track_changes_rounded,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Today at Site',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    todayRow(
                      icon: incidentsCount == 0
                          ? Icons.check_circle_rounded
                          : Icons.report_rounded,
                      color: incidentsCount == 0
                          ? AppPalette.success
                          : AppPalette.danger,
                      label: incidentsCount == 0
                          ? 'No Incident'
                          : '$incidentsCount Incident(s)',
                      loaded: incidentsLoaded,
                      onTap: () {
                        if (MainNavScreen.openSafetyHazards(context)) return;
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const HazardRegisterScreen(),
                          ),
                        );
                      },
                    ),
                    todayRow(
                      icon: openHazardsCount == 0
                          ? Icons.check_circle_rounded
                          : Icons.warning_amber_rounded,
                      color: openHazardsCount == 0
                          ? AppPalette.success
                          : AppPalette.warning,
                      label: openHazardsCount == 0
                          ? 'No Hazards'
                          : '$openHazardsCount Hazard(s)',
                      loaded: hazardsLoaded,
                      onTap: () {
                        if (MainNavScreen.openSafetyHazards(context)) return;
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const HazardRegisterScreen(),
                          ),
                        );
                      },
                    ),
                    todayRow(
                      icon: Icons.schedule_rounded,
                      color: openActionsCount == 0
                          ? AppPalette.success
                          : AppPalette.warning,
                      label: openActionsCount == 0
                          ? '0 Open Actions'
                          : '$openActionsCount Open Actions',
                      loaded: actionsLoaded,
                      onTap: onViewAllActivities,
                    ),
                    todayRow(
                      icon: Icons.folder_outlined,
                      color: pendingDocsCount == 0
                          ? AppPalette.success
                          : AppPalette.warning,
                      label: '$pendingDocsCount Pending Docs',
                      loaded: docsLoaded,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const DocumentRegisterScreen(),
                        ),
                      ),
                    ),
                    todayRow(
                      icon: Icons.fact_check_rounded,
                      color: AppPalette.info,
                      label: '$pendingInspectionsCount Insp. Due',
                      loaded: inspectionsLoaded,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MachineryInspectionHomeScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
