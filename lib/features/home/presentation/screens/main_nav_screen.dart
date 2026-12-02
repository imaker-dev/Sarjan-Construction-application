import 'package:sarjan_construction/features/home/presentation/constants/home_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/core/config/app_constants.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_bloc.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_event.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_state.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/daily_reports_screen.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/mfa_settings_cubit.dart';
import 'package:sarjan_construction/features/auth/presentation/widgets/security_settings_card.dart';
import 'package:sarjan_construction/features/contractor_safety/presentation/screens/contractor_profile_screen.dart';
import 'package:sarjan_construction/features/emergency/presentation/screens/emergency_dashboard_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/home_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/theme_selection_screen.dart';
import 'package:sarjan_construction/features/housekeeping/presentation/screens/housekeeping_screen.dart';
import 'package:sarjan_construction/features/labour_transfer/presentation/screens/labour_transfer_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_dashboard_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_register_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_inbox_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_operations_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/diesel_request_issue_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/daily_inspection_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/report_breakdown_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_maintenance_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_feedback_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/operator_register_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_calendar_schedule_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/rented_machinery_management_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_transfer_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_document_compliance_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_reports_screen.dart';
import 'package:sarjan_construction/features/safety_audits/presentation/screens/audit_register_screen.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/widgets/notifications_bottom_sheet.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_register_screen.dart';
import 'package:sarjan_construction/features/safety_equipment/presentation/screens/equipment_register_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_register_screen.dart';
import 'package:sarjan_construction/features/safety_induction/presentation/screens/induction_register_screen.dart';
import 'package:sarjan_construction/features/safety_material/presentation/screens/safety_material_request_screen.dart';
import 'package:sarjan_construction/features/safety_meetings/presentation/screens/meeting_register_screen.dart';
import 'package:sarjan_construction/features/safety_reports/presentation/screens/reports_dashboard_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/client_inventory_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/department_request_inbox_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/direct_issue_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/emergency_material_request_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/goods_receipt_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/inventory_register_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/purchase_request_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/retainable_register_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/stock_audit_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/stock_transfer_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/store_dashboard_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/store_documents_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/store_feedback_complaint_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/store_masters_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/store_reports_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/store_tasks_approvals_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/store_team_screen.dart';
import 'package:sarjan_construction/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/qr_attendance_scanner_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/workforce_screen.dart';

enum ActiveDepartment { safety, store, machinery }

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0;
  ActiveDepartment? _interactiveDepartmentOverride;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthBloc>().state;
    final currentUser = authState.user;

    final ActiveDepartment effectiveDept;
    if (_interactiveDepartmentOverride != null) {
      effectiveDept = _interactiveDepartmentOverride!;
    } else if (AppConstants.demoDepartmentOverride != null) {
      final override = AppConstants.demoDepartmentOverride!.toLowerCase();
      if (override.contains('machin') || override.contains('equip')) {
        effectiveDept = ActiveDepartment.machinery;
      } else if (override.contains('safety')) {
        effectiveDept = ActiveDepartment.safety;
      } else {
        effectiveDept = ActiveDepartment.store;
      }
    } else if (currentUser != null) {
      if (currentUser.isMachineryUser) {
        effectiveDept = ActiveDepartment.machinery;
      } else if (currentUser.isSafetyUser) {
        effectiveDept = ActiveDepartment.safety;
      } else {
        effectiveDept = ActiveDepartment.store;
      }
    } else {
      effectiveDept = ActiveDepartment.store;
    }

    final isSafety = effectiveDept == ActiveDepartment.safety;
    final isMachinery = effectiveDept == ActiveDepartment.machinery;

    final List<Widget> pages;
    if (isMachinery) {
      pages = [
        const MachineryDashboardScreen(),
        const MachineryRegisterScreen(),
        const MachineBookingInboxScreen(),
        const MachineOperationsScreen(),
        SettingsTab(
          activeDepartment: ActiveDepartment.machinery,
          onDepartmentChanged: (dept) {
            setState(() {
              _interactiveDepartmentOverride = dept;
              _currentIndex = 0;
            });
          },
        ),
      ];
    } else if (isSafety) {
      pages = [
        const HomeScreen(),
        const WorkforceScreen(),
        const HazardRegisterScreen(),
        const TasksScreen(),
        SettingsTab(
          activeDepartment: ActiveDepartment.safety,
          onDepartmentChanged: (dept) {
            setState(() {
              _interactiveDepartmentOverride = dept;
              _currentIndex = 0;
            });
          },
        ),
      ];
    } else {
      pages = [
        const StoreDashboardScreen(),
        const InventoryRegisterScreen(),
        const DepartmentRequestInboxScreen(),
        const RetainableRegisterScreen(),
        SettingsTab(
          activeDepartment: ActiveDepartment.store,
          onDepartmentChanged: (dept) {
            setState(() {
              _interactiveDepartmentOverride = dept;
              _currentIndex = 0;
            });
          },
        ),
      ];
    }

    final List<BottomNavigationBarItem> navItems;
    if (isMachinery) {
      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.precision_manufacturing_rounded),
          label: AppStrings.machineryNavDashboard,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.commute_rounded),
          label: AppStrings.machineryNavRegister,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.move_to_inbox_rounded),
          label: AppStrings.machineryNavBookings,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.engineering_rounded),
          label: AppStrings.machineryNavOperations,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_rounded),
          label: AppStrings.navMore,
        ),
      ];
    } else if (isSafety) {
      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: AppStrings.navHome,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.badge_outlined),
          label: AppStrings.navWorkforce,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.health_and_safety_outlined),
          label: AppStrings.navSafety,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment_outlined),
          label: AppStrings.navTasks,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_rounded),
          label: AppStrings.navMore,
        ),
      ];
    } else {
      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.storefront_rounded),
          label: AppStrings.storeNavHome,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inventory_2_rounded),
          label: AppStrings.storeNavInventory,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.move_to_inbox_rounded),
          label: AppStrings.storeNavRequests,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.handyman_rounded),
          label: AppStrings.storeNavAssets,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_rounded),
          label: AppStrings.navMore,
        ),
      ];
    }

    final safeIndex = _currentIndex.clamp(0, pages.length - 1);

    return Scaffold(
      body: pages[safeIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: navItems,
        selectedItemColor: theme.colorScheme.primary,
      ),
    );
  }
}

class SettingsTab extends StatefulWidget {
  final ActiveDepartment? activeDepartment;
  final ValueChanged<ActiveDepartment>? onDepartmentChanged;

  const SettingsTab({
    super.key,
    this.activeDepartment,
    this.onDepartmentChanged,
  });

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    AuthRepository? authRepository;
    try {
      authRepository = context.read<AuthRepository>();
    } catch (_) {
      authRepository = null;
    }

    if (authRepository == null) {
      return _buildContent(context, hasMfaCubit: false);
    }

    return BlocProvider(
      create: (_) =>
          MfaSettingsCubit(authRepository: authRepository!)..loadStatus(),
      child: _buildContent(context, hasMfaCubit: true),
    );
  }

  Widget _buildContent(BuildContext context, {required bool hasMfaCubit}) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthBloc>().state;
    final currentUser = authState.user;

    AttendanceRepository? attendanceRepository;
    try {
      attendanceRepository = context.read<AttendanceRepository>();
    } catch (_) {
      attendanceRepository = null;
    }

    final ActiveDepartment effectiveDept;
    if (widget.activeDepartment != null) {
      effectiveDept = widget.activeDepartment!;
    } else if (currentUser != null && currentUser.isMachineryUser) {
      effectiveDept = ActiveDepartment.machinery;
    } else if (currentUser != null && currentUser.isSafetyUser) {
      effectiveDept = ActiveDepartment.safety;
    } else {
      effectiveDept = ActiveDepartment.store;
    }

    final isStore = effectiveDept == ActiveDepartment.store;
    final isSafety = effectiveDept == ActiveDepartment.safety;
    final isMachinery = effectiveDept == ActiveDepartment.machinery;

    return Scaffold(
      appBar: AppBar(
        title: const Text(HomeStrings.moreDepartmentHub),
        centerTitle: true,
      ),
      body: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          final currentTheme = themeState.colorTheme;

          return ListView(
            padding: context.pAll(4),
            children: [

              if (currentUser == null)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                        child: Icon(Icons.person_outline_rounded, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.notSignedIn,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppStrings.notSignedInSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/login'),
                        child: const Text(AppStrings.signIn),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: currentTheme.primary.withValues(alpha: 0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: currentTheme.primary.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: currentTheme.primary,
                            child: Text(
                              currentUser.name.isNotEmpty
                                  ? currentUser.name[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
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
                                        currentUser.name,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () {
                                        if (widget.onDepartmentChanged != null) {
                                          final nextDept = isStore
                                              ? ActiveDepartment.safety
                                              : (isSafety
                                                  ? ActiveDepartment.machinery
                                                  : ActiveDepartment.store);
                                          widget.onDepartmentChanged!(nextDept);
                                        }
                                      },
                                      child: Tooltip(
                                        message: HomeStrings.tapToSwitchDepartmentViewDemo,
                                        child: AppStatusChip(
                                          label: isMachinery
                                              ? 'MACHINERY • SWITCH'
                                              : (isSafety ? HomeStrings.safetySwitch : HomeStrings.storeSwitch),
                                          color: isMachinery
                                              ? Colors.amber.shade800
                                              : (isSafety ? AppPalette.success : Colors.teal),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  currentUser.email,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${currentUser.role} • ${currentUser.department}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: currentTheme.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              currentUser.companyName.isNotEmpty
                                  ? currentUser.companyName
                                  : 'Sarjan Construction',
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _CommonQuickToolButton(
                        icon: Icons.emergency_rounded,
                        color: AppPalette.danger,
                        label: AppStrings.emergencySos,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const EmergencyDashboardScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: theme.colorScheme.outline.withValues(alpha: 0.15),
                    ),
                    Expanded(
                      child: _CommonQuickToolButton(
                        icon: Icons.qr_code_scanner_rounded,
                        color: theme.colorScheme.primary,
                        label: AppStrings.qrScanner,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const QrAttendanceScannerScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: theme.colorScheme.outline.withValues(alpha: 0.15),
                    ),
                    Expanded(
                      child: _CommonQuickToolButton(
                        icon: Icons.notifications_active_rounded,
                        color: AppPalette.warning,
                        label: AppStrings.notifications,
                        onTap: () {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const NotificationsBottomSheet(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              if (attendanceRepository != null) ...[
                const AppSectionHeader(title: 'Attendance & Time'),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.access_time_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(
                          'Self Attendance & Punch',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'GPS punch in/out, breaks, summary & TVT briefings',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AttendanceScreen(),
                            ),
                          );
                        },
                      ),
                      Divider(
                        height: 1,
                        color: theme.colorScheme.outline.withValues(alpha: 0.15),
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.assignment_turned_in_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(
                          'Daily Site Reports (DSR)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Calculate, edit, submit & approve site reports',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DailyReportsScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              const AppSectionHeader(title: AppStrings.appearanceAndTheme),
              const SizedBox(height: 6),

              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.18),
                  ),
                ),
                child: Column(
                  children: [
                    InkWell(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ThemeSelectionScreen(),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    currentTheme.primary,
                                    currentTheme.secondary,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: const Icon(
                                Icons.palette_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.colorTheme,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'Active: ${currentTheme.label}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentTheme.primary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentTheme.secondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Divider(height: 1, color: theme.colorScheme.outline.withValues(alpha: 0.15)),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                      title: Text(
                        AppStrings.darkMode,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        themeState.isDarkMode ? AppStrings.darkThemeActive : AppStrings.lightThemeActive,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      secondary: Icon(
                        themeState.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                        color: theme.colorScheme.primary,
                        size: 22,
                      ),
                      value: themeState.isDarkMode,
                      onChanged: (_) {
                        context.read<ThemeBloc>().add(const ToggleThemeMode());
                      },
                    ),
                    Divider(height: 1, color: theme.colorScheme.outline.withValues(alpha: 0.15)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Row(
                        children: [
                          Icon(
                            isMachinery
                                ? Icons.precision_manufacturing_rounded
                                : (isStore ? Icons.storefront_rounded : Icons.health_and_safety_rounded),
                            color: isMachinery
                                ? Colors.amber.shade800
                                : (isStore ? Colors.teal : AppPalette.success),
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  HomeStrings.customerPresentationView,
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  isMachinery
                                      ? 'Showing Machinery Department'
                                      : (isStore ? HomeStrings.showingStoreDepartment : HomeStrings.showingSafetyDepartment),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SegmentedButton<ActiveDepartment>(
                            showSelectedIcon: false,
                            style: SegmentedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                            ),
                            segments: const [
                              ButtonSegment(
                                value: ActiveDepartment.store,
                                label: Text(HomeStrings.store, style: TextStyle(fontSize: 10.5)),
                              ),
                              ButtonSegment(
                                value: ActiveDepartment.safety,
                                label: Text(HomeStrings.safety, style: TextStyle(fontSize: 10.5)),
                              ),
                              ButtonSegment(
                                value: ActiveDepartment.machinery,
                                label: Text(HomeStrings.machinery, style: TextStyle(fontSize: 10.5)),
                              ),
                            ],
                            selected: {effectiveDept},
                            onSelectionChanged: (Set<ActiveDepartment> newSelection) {
                              if (widget.onDepartmentChanged != null) {
                                widget.onDepartmentChanged!(newSelection.first);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (hasMfaCubit) ...[
                const SizedBox(height: 14),
                const AppSectionHeader(title: 'Account Security'),
                const SizedBox(height: 6),
                const SecuritySettingsCard(),
              ],

              const SizedBox(height: 14),

              AppSectionHeader(
                title: isMachinery
                    ? 'Machinery Department Hub'
                    : (isStore ? AppStrings.storeHubTitle : AppStrings.safetyHubTitle),
                badge: isMachinery
                    ? 'MACH-001 - 071'
                    : (isStore ? HomeStrings.store001064 : HomeStrings.modules519),
              ),
              const SizedBox(height: 8),

              _buildCategoryFilterPills(theme, effectiveDept),

              const SizedBox(height: 10),

              _buildDepartmentGrid(context, theme, effectiveDept),

              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.15),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatusBadge(label: HomeStrings.success, color: AppPalette.success),
                    _StatusBadge(label: HomeStrings.danger, color: AppPalette.danger),
                    _StatusBadge(label: HomeStrings.warning, color: AppPalette.warning),
                    _StatusBadge(label: HomeStrings.info, color: AppPalette.info),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              AppButton(
                text: HomeStrings.signOut,
                isOutlined: true,
                icon: Icons.logout_rounded,
                onPressed: () {
                  context.read<AuthBloc>().add(const LogoutSubmitted());
                  context.go('/login');
                },
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategoryFilterPills(ThemeData theme, ActiveDepartment dept) {
    final List<String> categories;
    if (dept == ActiveDepartment.machinery) {
      categories = ['All', 'Fleet', 'Operations', 'Maintenance', 'Fuel'];
    } else if (dept == ActiveDepartment.store) {
      categories = ['All', 'Stock', 'Dispatches', 'Governance'];
    } else {
      categories = ['All', 'Training', 'Operations', 'Compliance'];
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text(cat, style: const TextStyle(fontSize: 11.5)),
              selected: isSelected,
              onSelected: (_) {
                setState(() => _selectedCategory = cat);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDepartmentGrid(BuildContext context, ThemeData theme, ActiveDepartment dept) {
    final List<_ModuleItemData> items;
    if (dept == ActiveDepartment.machinery) {
      items = _machineryModuleItems(context);
    } else if (dept == ActiveDepartment.store) {
      items = _storeModuleItems(context);
    } else {
      items = _safetyModuleItems(context);
    }

    final filtered = items.where((item) {
      if (_selectedCategory == 'All') return true;
      return item.category == _selectedCategory;
    }).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filtered.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.48,
      ),
      itemBuilder: (context, index) {
        final item = filtered[index];
        return AppModuleGridCard(
          badge: item.badge,
          title: item.title,
          subtitle: item.subtitle,
          icon: item.icon,
          iconColor: item.iconColor,
          onTap: item.onTap,
        );
      },
    );
  }

  List<_ModuleItemData> _machineryModuleItems(BuildContext context) {
    return [
      _ModuleItemData(
        badge: HomeStrings.mach007,
        title: HomeStrings.machineryRegister,
        subtitle: HomeStrings.fleetSpecsAssets,
        category: 'Fleet',
        icon: Icons.precision_manufacturing_rounded,
        iconColor: const Color(0xFF2563EB),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MachineryRegisterScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach021,
        title: HomeStrings.bookingRequests,
        subtitle: HomeStrings.siteRequisitionsFcfs,
        category: 'Operations',
        icon: Icons.move_to_inbox_rounded,
        iconColor: const Color(0xFF059669),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MachineBookingInboxScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach031,
        title: HomeStrings.startCloseLogs,
        subtitle: HomeStrings.hourMeterOutput,
        category: 'Operations',
        icon: Icons.timer_outlined,
        iconColor: const Color(0xFFD97706),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MachineOperationsScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach037,
        title: HomeStrings.dieselOperations,
        subtitle: HomeStrings.fuelRequestsVouchers,
        category: 'Fuel',
        icon: Icons.local_gas_station_rounded,
        iconColor: const Color(0xFFCA8A04),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const DieselRequestIssueScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach017,
        title: HomeStrings.dailyPreOpChecklist,
        subtitle: HomeStrings.fitnessSafetyLockout,
        category: 'Maintenance',
        icon: Icons.checklist_rounded,
        iconColor: const Color(0xFF10B981),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const DailyInspectionScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach044,
        title: HomeStrings.reportBreakdown,
        subtitle: HomeStrings.urgentStoppageTickets,
        category: 'Maintenance',
        icon: Icons.car_crash_rounded,
        iconColor: const Color(0xFFDC2626),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ReportBreakdownScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach046,
        title: HomeStrings.maintenanceRegister,
        subtitle: HomeStrings.serviceJobsRepairs,
        category: 'Maintenance',
        icon: Icons.build_circle_outlined,
        iconColor: const Color(0xFF7C3AED),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MachineryMaintenanceScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach059,
        title: HomeStrings.feedbackComplaintSos,
        subtitle: HomeStrings.grievanceSiteEmergency,
        category: 'Fleet',
        icon: Icons.emergency_rounded,
        iconColor: const Color(0xFFEF4444),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MachineryFeedbackScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach005,
        title: HomeStrings.txtOperatorRegister,
        subtitle: HomeStrings.driverLicensesSkills,
        category: 'Fleet',
        icon: Icons.badge_rounded,
        iconColor: const Color(0xFF0284C7),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const OperatorRegisterScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach024,
        title: HomeStrings.scheduleCalendar,
        subtitle: HomeStrings.txt14DayFleetTimeline,
        category: 'Operations',
        icon: Icons.calendar_month_rounded,
        iconColor: const Color(0xFF9333EA),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MachineCalendarScheduleScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach014,
        title: HomeStrings.rentedFleetOffHire,
        subtitle: HomeStrings.vendorLeasesReturns,
        category: 'Fleet',
        icon: Icons.handshake_outlined,
        iconColor: const Color(0xFF0D9488),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RentedMachineryManagementScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach051,
        title: HomeStrings.interSiteTransfers,
        subtitle: HomeStrings.dispatchArrivalTracking,
        category: 'Operations',
        icon: Icons.swap_horiz_rounded,
        iconColor: const Color(0xFF0891B2),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MachineryTransferScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach057,
        title: HomeStrings.documentCompliance,
        subtitle: HomeStrings.fitnessInsurancePuc,
        category: 'Maintenance',
        icon: Icons.verified_outlined,
        iconColor: const Color(0xFFEA580C),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MachineryDocumentComplianceScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach062,
        title: HomeStrings.machineryReports,
        subtitle: HomeStrings.utilizationFuelAudits,
        category: 'Fleet',
        icon: Icons.bar_chart_rounded,
        iconColor: const Color(0xFF4F46E5),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MachineryReportsScreen()),
        ),
      ),
    ];
  }

  List<_ModuleItemData> _safetyModuleItems(BuildContext context) {
    return [
      _ModuleItemData(
        badge: HomeStrings.safety016,
        title: HomeStrings.safetyInduction,
        subtitle: HomeStrings.sessionsQuizTbts,
        category: 'Training',
        icon: Icons.school_rounded,
        iconColor: const Color(0xFF2563EB),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const InductionRegisterScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety038,
        title: HomeStrings.safetyDocuments,
        subtitle: HomeStrings.policyRegisterUploadLog,
        category: 'Compliance',
        icon: Icons.folder_shared_rounded,
        iconColor: const Color(0xFF059669),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const DocumentRegisterScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety044,
        title: HomeStrings.emergencySos,
        subtitle: HomeStrings.hotlineIncidentDispatch,
        category: 'Operations',
        icon: Icons.emergency_rounded,
        iconColor: const Color(0xFFDC2626),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const EmergencyDashboardScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety055,
        title: HomeStrings.safetyAudits,
        subtitle: HomeStrings.siteInspectionsFindings,
        category: 'Operations',
        icon: Icons.fact_check_rounded,
        iconColor: const Color(0xFF7C3AED),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AuditRegisterScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety061,
        title: HomeStrings.safetyMeetings,
        subtitle: HomeStrings.minutesMomFollowUps,
        category: 'Compliance',
        icon: Icons.forum_rounded,
        iconColor: const Color(0xFFD97706),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MeetingRegisterScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety058,
        title: HomeStrings.contractorSafety,
        subtitle: HomeStrings.subcontractorCompliance,
        category: 'Compliance',
        icon: Icons.handshake_rounded,
        iconColor: const Color(0xFF0891B2),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ContractorProfileScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety047,
        title: HomeStrings.equipmentChecks,
        subtitle: HomeStrings.cranesHoistsMachinery,
        category: 'Operations',
        icon: Icons.precision_manufacturing_rounded,
        iconColor: const Color(0xFF4F46E5),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const EquipmentRegisterScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety064,
        title: HomeStrings.safetyAnalytics,
        subtitle: HomeStrings.kpisPdfExcelExport,
        category: 'Compliance',
        icon: Icons.bar_chart_rounded,
        iconColor: const Color(0xFFDB2777),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ReportsDashboardScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety039,
        title: HomeStrings.materialIndent,
        subtitle: HomeStrings.ppeSiteGearRequests,
        category: 'Operations',
        icon: Icons.inventory_2_rounded,
        iconColor: const Color(0xFF65A30D),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const SafetyMaterialRequestScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety050,
        title: HomeStrings.housekeeping,
        subtitle: HomeStrings.dailySiteZoneChecklists,
        category: 'Operations',
        icon: Icons.cleaning_services_rounded,
        iconColor: const Color(0xFFEA580C),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const HousekeepingScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety052,
        title: HomeStrings.labourTransfer,
        subtitle: HomeStrings.interSiteWorkerTransfers,
        category: 'Training',
        icon: Icons.swap_horiz_rounded,
        iconColor: const Color(0xFF0284C7),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const LabourTransferScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety063,
        title: HomeStrings.alertsPush,
        subtitle: HomeStrings.criticalRemindersLogs,
        category: 'Operations',
        icon: Icons.notifications_active_rounded,
        iconColor: const Color(0xFFDC2626),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const NotificationsBottomSheet(),
        ),
      ),
    ];
  }

  List<_ModuleItemData> _storeModuleItems(BuildContext context) {
    return [
      _ModuleItemData(
        badge: HomeStrings.store013,
        title: HomeStrings.goodsReceiptGrn,
        subtitle: HomeStrings.poChallanIntakeQc,
        category: 'Stock',
        icon: Icons.receipt_long_rounded,
        iconColor: const Color(0xFF2563EB),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const GoodsReceiptScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store031,
        title: HomeStrings.directIssue,
        subtitle: HomeStrings.overTheCounterSiteIssue,
        category: 'Dispatches',
        icon: Icons.outbox_rounded,
        iconColor: const Color(0xFF059669),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const DirectIssueScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store034,
        title: HomeStrings.clientStock,
        subtitle: HomeStrings.freeIssueSteelCement,
        category: 'Stock',
        icon: Icons.domain_verification_rounded,
        iconColor: const Color(0xFF7C3AED),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ClientInventoryScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store041,
        title: HomeStrings.purchaseIndent,
        subtitle: HomeStrings.createPoIndentsStockCheck,
        category: 'Stock',
        icon: Icons.shopping_cart_checkout_rounded,
        iconColor: const Color(0xFFD97706),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PurchaseRequestScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store043,
        title: HomeStrings.emergencyIndent,
        subtitle: HomeStrings.urgentBreakdownRequests,
        category: 'Dispatches',
        icon: Icons.emergency_share_rounded,
        iconColor: const Color(0xFFDC2626),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const EmergencyMaterialRequestScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store045,
        title: HomeStrings.stockTransfer,
        subtitle: HomeStrings.interStoreDispatches,
        category: 'Dispatches',
        icon: Icons.local_shipping_rounded,
        iconColor: const Color(0xFF0891B2),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StockTransferScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store046,
        title: HomeStrings.stockAudits,
        subtitle: HomeStrings.cycleCountsVariances,
        category: 'Stock',
        icon: Icons.fact_check_rounded,
        iconColor: const Color(0xFF4F46E5),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StockAuditScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store054,
        title: HomeStrings.storeDocuments,
        subtitle: HomeStrings.millTestReportsMtc,
        category: 'Governance',
        icon: Icons.folder_zip_rounded,
        iconColor: const Color(0xFF65A30D),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StoreDocumentsScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store057,
        title: HomeStrings.storeReports,
        subtitle: HomeStrings.dailyStoreReportsMis,
        category: 'Governance',
        icon: Icons.analytics_rounded,
        iconColor: const Color(0xFFDB2777),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StoreReportsScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store058,
        title: HomeStrings.storeMasters,
        subtitle: HomeStrings.itemCatalogBinLocations,
        category: 'Governance',
        icon: Icons.category_rounded,
        iconColor: const Color(0xFF0284C7),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StoreMastersScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store001,
        title: HomeStrings.storeTeam,
        subtitle: HomeStrings.staffShiftsGatePasses,
        category: 'Governance',
        icon: Icons.group_work_rounded,
        iconColor: const Color(0xFF059669),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StoreTeamScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store005,
        title: HomeStrings.tasksApprovals,
        subtitle: HomeStrings.pendingIssuesGrnSignoffs,
        category: 'Governance',
        icon: Icons.task_alt_rounded,
        iconColor: const Color(0xFFEA580C),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StoreTasksApprovalsScreen()),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.store051052,
        title: HomeStrings.feedbackGrievances,
        subtitle: HomeStrings.storeQueriesEscalationBox,
        category: 'Governance',
        icon: Icons.rate_review_rounded,
        iconColor: const Color(0xFFD97706),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const StoreFeedbackComplaintScreen()),
        ),
      ),
    ];
  }
}

class _ModuleItemData {
  final String badge;
  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _ModuleItemData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });
}

class _CommonQuickToolButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _CommonQuickToolButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
