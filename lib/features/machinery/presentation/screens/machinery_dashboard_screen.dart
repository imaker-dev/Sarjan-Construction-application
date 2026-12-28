import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/notifications/presentation/widgets/notification_bell_button.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/add_machinery_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/create_machine_request_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/daily_inspection_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/diesel_request_issue_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_details_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_feedback_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/report_breakdown_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/operator_register_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_calendar_schedule_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/rented_machinery_management_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_transfer_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_document_compliance_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_reports_screen.dart';

class MachineryDashboardScreen extends StatefulWidget {
  const MachineryDashboardScreen({super.key});

  @override
  State<MachineryDashboardScreen> createState() =>
      _MachineryDashboardScreenState();
}

class _MachineryDashboardScreenState extends State<MachineryDashboardScreen> {
  final MachineryRepository _repo = MachineryRepository();

  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    AuthUser? currentUser;
    try {
      currentUser = context.watch<AuthBloc>().state.user;
    } catch (_) {
      currentUser = null;
    }

    final totalCount = _repo.totalMachines;
    final runningCount = _repo.runningCount;
    final availableCount = _repo.availableCount;
    final breakdownCount = _repo.breakdownCount;
    final maintenanceCount = _repo.maintenanceCount;
    final companyCount = _repo.companyOwnedCount;
    final rentedCount = _repo.rentedCount;
    final pendingRequests = _repo.pendingRequestsCount;
    final pendingFuel = _repo.pendingFuelRequestsCount;

    final activeOps = _repo.operations.where((o) => !o.isClosed).toList();
    final breakdownList = _repo.breakdowns.where((b) => !b.isResolved).toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => MainNavScreen.openUserDrawer(context),
          icon: CircleAvatar(
            radius: 16,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              (currentUser?.name.isNotEmpty ?? false)
                  ? currentUser!.name[0].toUpperCase()
                  : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        title: GestureDetector(
          onTap: () => MainNavScreen.openUserDrawer(context),
          child: Column(
            children: [
              Text(
                MachineryStrings.moduleTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                MachineryStrings.moduleSubtitle,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        centerTitle: true,
        actions: [
          const NotificationBellButton(),
          IconButton(
            tooltip: MachineryStrings.calendarTitle,
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MachineCalendarScheduleScreen(),
                    ),
                  )
                  .then((_) => _refresh());
            },
          ),
          IconButton(
            tooltip: MachineryStrings.reportsTitle,
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MachineryReportsScreen(),
                    ),
                  )
                  .then((_) => _refresh());
            },
          ),
          IconButton(
            tooltip: MachineryStrings.actionEmergencySos,
            icon: const Icon(Icons.emergency_rounded, color: AppPalette.danger),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MachineryFeedbackScreen(initialTab: 2),
                ),
              );
            },
          ),
          IconButton(
            tooltip: MachineryStrings.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 12),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                      : [const Color(0xFF1E3A8A), const Color(0xFF2563EB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.precision_manufacturing_rounded,
                              color: Colors.amber,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                MachineryStrings.machineryDepartment,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                currentUser?.name ?? 'Fleet Officer',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$totalCount Units',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _buildHeaderMiniMetric(
                        label: MachineryStrings.owned,
                        value: '$companyCount',
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      _buildHeaderMiniMetric(
                        label: MachineryStrings.rented,
                        value: '$rentedCount',
                        color: Colors.amberAccent,
                      ),
                      const SizedBox(width: 8),
                      _buildHeaderMiniMetric(
                        label: MachineryStrings.running,
                        value: '$runningCount',
                        color: Colors.greenAccent,
                      ),
                      const SizedBox(width: 8),
                      _buildHeaderMiniMetric(
                        label: MachineryStrings.kpiAvailable,
                        value: '$availableCount',
                        color: Colors.lightBlueAccent,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (breakdownList.isNotEmpty) ...[
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppPalette.danger.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppPalette.danger,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${breakdownList.length} Machine Breakdown Reported',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppPalette.danger,
                              ),
                            ),
                            Text(
                              '${breakdownList.first.machineName} - ${breakdownList.first.problemDescription}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppPalette.danger,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 18),

            const AppSectionHeader(
              title: MachineryStrings.quickOperations,
              badge: MachineryStrings.quickOperationsBadge,
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.05,
              children: [
                _buildActionTile(
                  context,
                  icon: Icons.add_circle_outline_rounded,
                  label: MachineryStrings.actionAddMachine,
                  color: theme.colorScheme.primary,
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AddMachineryScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.post_add_rounded,
                  label: MachineryStrings.actionRequestMachine,
                  color: Colors.indigo,
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CreateMachineRequestScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.checklist_rounded,
                  label: MachineryStrings.actionDailyPreOp,
                  color: AppPalette.success,
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) => const DailyInspectionScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.local_gas_station_rounded,
                  label: MachineryStrings.actionDieselFuel,
                  color: Colors.amber.shade700,
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) => const DieselRequestIssueScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.car_crash_rounded,
                  label: MachineryStrings.actionBreakdown,
                  color: AppPalette.danger,
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ReportBreakdownScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.emergency_share_rounded,
                  label: MachineryStrings.actionEmergencySos,
                  color: Colors.red.shade700,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          const MachineryFeedbackScreen(initialTab: 2),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            const AppSectionHeader(
              title: MachineryStrings.fleetGovernance,
              badge: MachineryStrings.fleetGovernanceBadge,
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.05,
              children: [
                _buildActionTile(
                  context,
                  icon: Icons.badge_rounded,
                  label: MachineryStrings.actionOperators,
                  color: const Color(0xFF0284C7),
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) => const OperatorRegisterScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.calendar_month_rounded,
                  label: MachineryStrings.actionCalendar,
                  color: const Color(0xFF9333EA),
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MachineCalendarScheduleScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.handshake_outlined,
                  label: MachineryStrings.actionRentedOffHire,
                  color: const Color(0xFF0D9488),
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const RentedMachineryManagementScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.swap_horiz_rounded,
                  label: MachineryStrings.actionTransfers,
                  color: const Color(0xFF0891B2),
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MachineryTransferScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.verified_outlined,
                  label: MachineryStrings.actionCompliance,
                  color: const Color(0xFFEA580C),
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const MachineryDocumentComplianceScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
                _buildActionTile(
                  context,
                  icon: Icons.bar_chart_rounded,
                  label: MachineryStrings.actionReports,
                  color: const Color(0xFF4F46E5),
                  onTap: () => Navigator.of(context)
                      .push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MachineryReportsScreen(),
                        ),
                      )
                      .then((_) => _refresh()),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const AppSectionHeader(
              title: MachineryStrings.fleetKpis,
              badge: MachineryStrings.fleetKpisBadge,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: MachineryStrings.kpiAvailable,
                    count: '$availableCount',
                    subtitle: MachineryStrings.kpiAvailableDesc,
                    color: AppPalette.success,
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    title: MachineryStrings.kpiRunning,
                    count: '$runningCount',
                    subtitle: MachineryStrings.kpiRunningDesc,
                    color: Colors.blue,
                    icon: Icons.play_circle_outline_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: MachineryStrings.kpiMaintenance,
                    count: '$maintenanceCount',
                    subtitle: MachineryStrings.kpiMaintenanceDesc,
                    color: Colors.orange,
                    icon: Icons.build_circle_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    title: MachineryStrings.kpiBreakdown,
                    count: '$breakdownCount',
                    subtitle: MachineryStrings.kpiBreakdownDesc,
                    color: AppPalette.danger,
                    icon: Icons.error_outline_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: MachineryStrings.kpiPendingBookings,
                    count: '$pendingRequests',
                    subtitle: MachineryStrings.kpiPendingBookingsDesc,
                    color: Colors.purple,
                    icon: Icons.pending_actions_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    title: MachineryStrings.kpiPendingFuel,
                    count: '$pendingFuel',
                    subtitle: MachineryStrings.kpiPendingFuelDesc,
                    color: Colors.teal,
                    icon: Icons.oil_barrel_outlined,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            AppSectionHeader(
              title: MachineryStrings.runningMachinery,
              badge: MachineryStrings.runningMachineryBadge,
              trailing: Text(
                '${activeOps.length} Active',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (activeOps.isEmpty)
              const CommonEmptyState(
                icon: Icons.pause_circle_outline_rounded,
                title: MachineryStrings.noMachinesCurrentlyRunning,
                message:
                    MachineryStrings.allEquipmentIsEitherAvailableInThePlantYar,
              )
            else
              ...activeOps.map((op) {
                final matching = _repo.machinery.where(
                  (m) => m.id == op.machineId,
                );
                final machine = matching.isNotEmpty
                    ? matching.first
                    : MachineryAsset(
                        id: op.machineId,
                        machineCode: 'MACH-RUN',
                        machineName: op.machineName,
                        category: MachineryCategory.other,
                        brand: 'Sarjan Fleet',
                        model: 'Heavy Equipment',
                        serialNumber: '',
                        registrationNumber: 'N/A',
                        ownership: MachineryOwnership.company,
                        status: MachineryStatus.running,
                        currentProject: 'Active Site',
                        currentSite: 'Main Yard',
                        currentWorkLocation: 'Work Front',
                        currentOperator: op.operatorName,
                        hourMeterReading: op.startingHourMeter,
                        odometerReading: 0.0,
                        fuelTankCapacityLiters: 100.0,
                        currentFuelLevelPercent: 50.0,
                        lastInspectionDate: DateTime.now(),
                        nextServiceDueDate: DateTime.now().add(
                          const Duration(days: 30),
                        ),
                      );
                return _buildActiveOperationCard(context, op, machine);
              }),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderMiniMetric({
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? Colors.white12
                  : Colors.grey.withValues(alpha: 0.2),
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String count,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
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

  Widget _buildActiveOperationCard(
    BuildContext context,
    MachineOperationRecord op,
    MachineryAsset machine,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MachineDetailsScreen(machineId: machine.id),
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
                              machine.machineCode,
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
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              machine.category.label,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.play_circle_fill,
                            size: 11,
                            color: Colors.blue,
                          ),
                          SizedBox(width: 4),
                          Text(
                            MachineryStrings.running,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  machine.machineName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${machine.currentSite} • ${machine.currentWorkLocation}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 13,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Operator: ${op.operatorName}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Meter: ${op.startingHourMeter} hrs',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
