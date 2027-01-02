import 'package:sarjan_construction/features/home/presentation/constants/home_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_bloc.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_event.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_state.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/core/widgets/user_avatar.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/mfa_settings_cubit.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/profile_screen.dart';
// Temporarily hidden: Change Password & 2FA section is disabled for now.
// import 'package:sarjan_construction/features/auth/presentation/widgets/security_settings_card.dart';
// Temporarily hidden: SOS / Emergency module is disabled for now.
// import 'package:sarjan_construction/features/emergency/presentation/screens/emergency_dashboard_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/home_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/theme_selection_screen.dart';
import 'package:sarjan_construction/features/home/presentation/widgets/app_user_drawer.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_dashboard_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_fuel_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_register_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_availability_home_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_inbox_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_qr_scanner_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/operator_register_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_inspection_home_screen.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/widgets/notifications_bottom_sheet.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_register_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_register_screen.dart';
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
// import 'package:sarjan_construction/features/tasks/presentation/screens/tasks_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/qr_attendance_scanner_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/workforce_screen.dart';

enum ActiveDepartment { safety, store, machinery }

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  static bool openUserDrawer(BuildContext context) {
    final state = context.findAncestorStateOfType<_MainNavScreenState>();
    if (state == null) return false;
    state.openDrawer();
    return true;
  }

  static bool openWorkforce(BuildContext context, {int tabIndex = 0}) {
    final state = context.findAncestorStateOfType<_MainNavScreenState>();
    if (state == null) return false;
    state.openWorkforceTab(tabIndex);
    return true;
  }

  static bool openWorkforceTbt(BuildContext context) {
    return openWorkforce(context, tabIndex: 1);
  }

  static bool openSafetyHazards(BuildContext context) {
    final state = context.findAncestorStateOfType<_MainNavScreenState>();
    if (state == null) return false;
    state.openSafetyTab(2);
    return true;
  }

  static bool openMachineryTab(BuildContext context, int tabIndex) {
    final state = context.findAncestorStateOfType<_MainNavScreenState>();
    if (state == null) return false;
    state.openMachineryTab(tabIndex);
    return true;
  }

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;
  final Set<int> _visitedIndices = <int>{0};
  ActiveDepartment? _lastDepartment;
  int _workforceInitialTab = 0;
  int _workforceTabSwitchToken = 0;

  void openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void openWorkforceTab(int tabIndex) {
    setState(() {
      _currentIndex = 1;
      _visitedIndices.add(1);
      _workforceInitialTab = tabIndex.clamp(0, 1);
      _workforceTabSwitchToken++;
    });
  }

  void openSafetyTab(int index) {
    setState(() {
      _currentIndex = index;
      _visitedIndices.add(index);
    });
  }

  void openMachineryTab(int index) {
    final safe = index.clamp(0, 5);
    setState(() {
      _currentIndex = safe;
      _visitedIndices.add(safe);
    });
  }

  ActiveDepartment _resolveDepartment(AuthUser? user) {
    if (user != null) {
      if (user.isMachineryUser) return ActiveDepartment.machinery;
      if (user.isSafetyUser) return ActiveDepartment.safety;
    }
    return ActiveDepartment.store;
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final currentUser = authState.user;

    final effectiveDept = _resolveDepartment(currentUser);

    final isSafety = effectiveDept == ActiveDepartment.safety;
    final isMachinery = effectiveDept == ActiveDepartment.machinery;

    final List<Widget> pages;
    if (isMachinery) {
      pages = const [
        MachineryDashboardScreen(),
        MachineryRegisterScreen(),
        MachineBookingInboxScreen(),
        OperatorRegisterScreen(),
        MachineryFuelScreen(),
        SettingsTab(),
      ];
    } else if (isSafety) {
      pages = [
        const HomeScreen(),
        WorkforceScreen(
          initialTab: _workforceInitialTab,
          tabSwitchToken: _workforceTabSwitchToken,
        ),
        const HazardRegisterScreen(),
        // TasksScreen(),
        const DocumentRegisterScreen(),
        const MachineryAvailabilityHomeScreen(),
        const SettingsTab(),
      ];
    } else {
      pages = const [
        StoreDashboardScreen(),
        InventoryRegisterScreen(),
        DepartmentRequestInboxScreen(),
        RetainableRegisterScreen(),
        MachineryAvailabilityHomeScreen(),
        SettingsTab(),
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
          icon: Icon(Icons.badge_outlined),
          label: 'Operators',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_gas_station_outlined),
          label: 'Fuel',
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
        // BottomNavigationBarItem(
        //   icon: Icon(Icons.assignment_outlined),
        //   label: AppStrings.navTasks,
        // ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment_outlined),
          activeIcon: Icon(Icons.assignment_rounded),
          label: AppStrings.navRecords,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.event_available_outlined),
          activeIcon: Icon(Icons.event_available_rounded),
          label: AppStrings.navAvailability,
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
          icon: Icon(Icons.event_available_outlined),
          activeIcon: Icon(Icons.event_available_rounded),
          label: AppStrings.navAvailability,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_rounded),
          label: AppStrings.navMore,
        ),
      ];
    }

    final safeIndex = _currentIndex.clamp(0, pages.length - 1);
    if (_lastDepartment != effectiveDept) {
      _lastDepartment = effectiveDept;
      _visitedIndices
        ..clear()
        ..add(safeIndex);
    } else {
      _visitedIndices.add(safeIndex);
    }

    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final bottomClearance = 68 + MediaQuery.paddingOf(context).bottom + 10;

    return Scaffold(
      key: _scaffoldKey,
      extendBody: !keyboardOpen,
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const AppUserDrawer(),
      body: Padding(
        padding: EdgeInsets.only(bottom: keyboardOpen ? 0 : bottomClearance),
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: !keyboardOpen,
          child: IndexedStack(
            index: safeIndex,
            children: [
              for (var i = 0; i < pages.length; i++)
                _visitedIndices.contains(i) ? pages[i] : const SizedBox.shrink(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: keyboardOpen
          ? null
          : _FloatingBottomNavBar(
        currentIndex: safeIndex,
        items: navItems,
        onTap: (index) {
          if (index == _currentIndex) return;
          setState(() {
            _currentIndex = index;
            _visitedIndices.add(index);
          });
        },
      ),
    );
  }
}

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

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

    final ActiveDepartment effectiveDept;
    if (currentUser != null && currentUser.isMachineryUser) {
      effectiveDept = ActiveDepartment.machinery;
    } else if (currentUser != null && currentUser.isSafetyUser) {
      effectiveDept = ActiveDepartment.safety;
    } else {
      effectiveDept = ActiveDepartment.store;
    }

    final isStore = effectiveDept == ActiveDepartment.store;
    final isSafety = effectiveDept == ActiveDepartment.safety;
    final isMachinery = effectiveDept == ActiveDepartment.machinery;
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: Column(
        children: [
          Container(height: topPad, color: primary),
          Expanded(
            child: BlocBuilder<ThemeBloc, ThemeState>(
              builder: (context, themeState) {
                final currentTheme = themeState.colorTheme;
                final deptBadgeLabel = isMachinery
                    ? HomeStrings.machineryBadge
                    : (isSafety
                          ? HomeStrings.safetyBadge
                          : HomeStrings.storeBadge);

                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // Curved primary header
                    Container(
                      width: double.infinity,
                      color: primary,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'More',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Department hub',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Overlapping profile card
                    Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: 34,
                          child: Container(
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(22),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                          child: currentUser == null
                              ? Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: theme.cardColor,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: theme.colorScheme.outlineVariant
                                          .withValues(
                                            alpha: isDark ? 0.38 : 0.42,
                                          ),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: isDark ? 0.22 : 0.06,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: primary.withValues(
                                            alpha: isDark ? 0.24 : 0.12,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Icon(
                                          Icons.person_outline_rounded,
                                          color: primary,
                                          size: 26,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              AppStrings.notSignedIn,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: theme
                                                        .colorScheme.onSurface,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              AppStrings.notSignedInSubtitle,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: theme.colorScheme
                                                        .onSurfaceVariant,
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
                              : Container(
                                  decoration: BoxDecoration(
                                    color: theme.cardColor,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: theme.colorScheme.outlineVariant
                                          .withValues(
                                            alpha: isDark ? 0.38 : 0.42,
                                          ),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: isDark ? 0.22 : 0.06,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => const ProfileScreen(),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(11),
                                        child: Row(
                                          children: [
                                            UserAvatar(
                                              photoUrl: currentUser.photoUrl,
                                              name: currentUser.name,
                                              radius: 22,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              backgroundColor: primary
                                                  .withValues(
                                                    alpha: isDark ? 0.24 : 0.12,
                                                  ),
                                              textColor: primary,
                                              fontSize: 18,
                                            ),
                                            const SizedBox(width: 11),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Flexible(
                                                        child: Text(
                                                          currentUser.name,
                                                          style: TextStyle(
                                                            fontSize: 14.5,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            color: theme
                                                                .colorScheme
                                                                .onSurface,
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 8,
                                                              vertical: 2,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: primary
                                                              .withValues(
                                                                alpha: isDark
                                                                    ? 0.26
                                                                    : 0.12,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                16,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          (currentUser
                                                                      .primaryDepartment
                                                                      ?.departmentName
                                                                      .isNotEmpty ??
                                                                  false)
                                                              ? currentUser
                                                                    .primaryDepartment!
                                                                    .departmentName
                                                              : deptBadgeLabel,
                                                          style: TextStyle(
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: primary,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 1),
                                                  Text(
                                                    currentUser.email,
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      color: theme.colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 1),
                                                  Text(
                                                    '${(currentUser.designation?.isNotEmpty ?? false) ? currentUser.designation! : ((currentUser.roleName?.isNotEmpty ?? false) ? currentUser.roleName! : currentUser.role)} • ${currentUser.department}',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: primary,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  Text(
                                                    currentUser
                                                            .companyName
                                                            .isNotEmpty
                                                        ? currentUser
                                                              .companyName
                                                        : 'Sarjan Construction Pvt. Ltd.',
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      color: theme.colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.chevron_right_rounded,
                                              size: 20,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),

                    // Body content
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Quick tools card (QR scanner & Notifications)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: isDark ? 0.35 : 0.42),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.22 : 0.045,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _CommonQuickToolButton(
                                    icon: Icons.qr_code_scanner_rounded,
                                    color: primary,
                                    label: AppStrings.qrScanner,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => isMachinery
                                              ? const MachineQrScannerScreen()
                                              : const QrAttendanceScannerScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: _CommonQuickToolButton(
                                    icon: Icons.notifications_none_rounded,
                                    color: AppPalette.warning,
                                    label: AppStrings.notifications,
                                    onTap: () {
                                      AppBottomSheet.show<void>(
                                        context,
                                        builder: (_) =>
                                            const NotificationsBottomSheet(),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            AppStrings.appearanceAndTheme,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),

                          Container(
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: isDark ? 0.35 : 0.42),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: isDark ? 0.22 : 0.045,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                InkWell(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const ThemeSelectionScreen(),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                AppStrings.colorTheme,
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: theme
                                                      .colorScheme.onSurface,
                                                ),
                                              ),
                                              Text(
                                                'Active: ${currentTheme.label}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: currentTheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  indent: 14,
                                  endIndent: 14,
                                  color: theme.colorScheme.outline.withValues(
                                    alpha: 0.12,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              AppStrings.darkMode,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: theme
                                                    .colorScheme.onSurface,
                                              ),
                                            ),
                                            Text(
                                              themeState.isDarkMode
                                                  ? AppStrings.darkThemeActive
                                                  : AppStrings.lightThemeActive,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Transform.scale(
                                        scale: 0.88,
                                        child: Switch(
                                          value: themeState.isDarkMode,
                                          onChanged: (_) {
                                            context.read<ThemeBloc>().add(
                                              const ToggleThemeMode(),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          AppSectionHeader(
                            title: isMachinery
                                ? HomeStrings.machineryHubTitle
                                : (isStore
                                      ? AppStrings.storeHubTitle
                                      : AppStrings.safetyHubTitle),
                            badge: isMachinery
                                ? HomeStrings.machinery001071
                                : (isStore
                                      ? HomeStrings.store001064
                                      : HomeStrings.modules519),
                          ),
                          const SizedBox(height: 8),

                          _buildCategoryFilterPills(theme, effectiveDept),

                          const SizedBox(height: 10),

                          _buildDepartmentGrid(context, theme, effectiveDept),

                          const SizedBox(height: 18),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: theme.colorScheme.outline.withValues(
                                  alpha: 0.15,
                                ),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _StatusBadge(
                                  label: HomeStrings.success,
                                  color: AppPalette.success,
                                ),
                                _StatusBadge(
                                  label: HomeStrings.danger,
                                  color: AppPalette.danger,
                                ),
                                _StatusBadge(
                                  label: HomeStrings.warning,
                                  color: AppPalette.warning,
                                ),
                                _StatusBadge(
                                  label: HomeStrings.info,
                                  color: AppPalette.info,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          AppButton(
                            text: HomeStrings.signOut,
                            isOutlined: true,
                            icon: Icons.logout_rounded,
                            onPressed: () {
                              context.read<AuthBloc>().add(
                                const LogoutSubmitted(),
                              );
                              context.go('/login');
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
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
      categories = ['All', 'Operations'];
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

  Widget _buildDepartmentGrid(
    BuildContext context,
    ThemeData theme,
    ActiveDepartment dept,
  ) {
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
    void openTabOrPush(int tabIndex, Widget fallback) {
      if (MainNavScreen.openMachineryTab(context, tabIndex)) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => fallback),
      );
    }

    return [
      _ModuleItemData(
        badge: HomeStrings.mach007,
        title: HomeStrings.machineryRegister,
        subtitle: HomeStrings.fleetSpecsAssets,
        category: 'Fleet',
        icon: Icons.precision_manufacturing_rounded,
        iconColor: const Color(0xFF2563EB),
        onTap: () => openTabOrPush(1, const MachineryRegisterScreen()),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach021,
        title: HomeStrings.bookingRequests,
        subtitle: HomeStrings.siteRequisitionsFcfs,
        category: 'Operations',
        icon: Icons.move_to_inbox_rounded,
        iconColor: const Color(0xFF059669),
        onTap: () => openTabOrPush(2, const MachineBookingInboxScreen()),
      ),
      _ModuleItemData(
        badge: HomeStrings.mach005,
        title: HomeStrings.txtOperatorRegister,
        subtitle: HomeStrings.driverLicensesSkills,
        category: 'Fleet',
        icon: Icons.badge_rounded,
        iconColor: const Color(0xFF0284C7),
        onTap: () => openTabOrPush(3, const OperatorRegisterScreen()),
      ),
      _ModuleItemData(
        badge: 'MACH-FUEL',
        title: 'Fuel Management',
        subtitle: 'Direct issue, tanks & fills',
        category: 'Operations',
        icon: Icons.local_gas_station_rounded,
        iconColor: const Color(0xFFD97706),
        onTap: () => openTabOrPush(4, const MachineryFuelScreen()),
      ),
    ];
  }

  List<_ModuleItemData> _safetyModuleItems(BuildContext context) {
    return [
      _ModuleItemData(
        badge: HomeStrings.safety047,
        title: HomeStrings.equipmentChecks,
        subtitle: HomeStrings.cranesHoistsMachinery,
        category: 'Operations',
        icon: Icons.precision_manufacturing_rounded,
        iconColor: const Color(0xFF4F46E5),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const MachineryInspectionHomeScreen(),
          ),
        ),
      ),
      _ModuleItemData(
        badge: HomeStrings.safety063,
        title: HomeStrings.alertsPush,
        subtitle: HomeStrings.criticalRemindersLogs,
        category: 'Operations',
        icon: Icons.notifications_active_rounded,
        iconColor: const Color(0xFFDC2626),
        onTap: () => AppBottomSheet.show<void>(
          context,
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
          MaterialPageRoute<void>(
            builder: (_) => const ClientInventoryScreen(),
          ),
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
          MaterialPageRoute<void>(
            builder: (_) => const PurchaseRequestScreen(),
          ),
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
          MaterialPageRoute<void>(
            builder: (_) => const EmergencyMaterialRequestScreen(),
          ),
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
          MaterialPageRoute<void>(
            builder: (_) => const StoreTasksApprovalsScreen(),
          ),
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
          MaterialPageRoute<void>(
            builder: (_) => const StoreFeedbackComplaintScreen(),
          ),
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
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.24 : 0.13,
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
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

class _FloatingBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final List<BottomNavigationBarItem> items;
  final ValueChanged<int> onTap;

  const _FloatingBottomNavBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final barBg = primary;
    final inactiveColor = Colors.white.withValues(alpha: 0.72);
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final ringColor = theme.scaffoldBackgroundColor;

    return ColoredBox(
      color: Colors.transparent,
      child: SizedBox(
        height: 68 + bottomPad + 18,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
          Container(
            height: 68 + bottomPad,
            padding: EdgeInsets.fromLTRB(6, 0, 6, bottomPad),
            decoration: BoxDecoration(
              color: barBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (i != currentIndex) ...[
                            IconTheme(
                              data: IconThemeData(
                                color: inactiveColor,
                                size: 22,
                              ),
                              child: items[i].icon,
                            ),
                            const SizedBox(height: 5),
                          ] else
                            const SizedBox(height: 27),
                          Text(
                            items[i].label ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: i == currentIndex
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: i == currentIndex
                                  ? Colors.white
                                  : inactiveColor,
                            ),
                          ),
                          const SizedBox(height: 11),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Raised white circular active bubble with theme-colored icon
          Positioned(
            left: 6,
            right: 6,
            top: 0,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: Center(
                      child: i == currentIndex
                          ? GestureDetector(
                              onTap: () => onTap(i),
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: ringColor,
                                    width: 4.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.14),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: IconTheme(
                                  data: IconThemeData(
                                    color: primary,
                                    size: 24,
                                  ),
                                  child: items[i].activeIcon,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
              ],
            ),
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
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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
