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
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/mfa_settings_cubit.dart';
import 'package:sarjan_construction/features/auth/presentation/widgets/security_settings_card.dart';
import 'package:sarjan_construction/features/home/presentation/screens/home_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/theme_selection_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_dashboard_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_register_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_inbox_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_operations_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/screens/hazard_register_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/department_request_inbox_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/inventory_register_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/retainable_register_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/store_dashboard_screen.dart';
import 'package:sarjan_construction/features/tasks/presentation/screens/tasks_screen.dart';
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

class SettingsTab extends StatelessWidget {
  final bool showAppBar;
  final ActiveDepartment? activeDepartment;
  final ValueChanged<ActiveDepartment>? onDepartmentChanged;

  const SettingsTab({
    super.key,
    this.showAppBar = true,
    this.activeDepartment,
    this.onDepartmentChanged,
  });

  @override
  Widget build(BuildContext context) {
    final authRepository = RepositoryProvider.of<AuthRepository?>(
      context,
      listen: false,
    );

    if (authRepository == null) {
      return _SettingsTabContent(
        hasMfaCubit: false,
        showAppBar: showAppBar,
        activeDepartment: activeDepartment,
        onDepartmentChanged: onDepartmentChanged,
      );
    }

    return BlocProvider(
      create: (_) =>
          MfaSettingsCubit(authRepository: authRepository)..loadStatus(),
      child: _SettingsTabContent(
        hasMfaCubit: true,
        showAppBar: showAppBar,
        activeDepartment: activeDepartment,
        onDepartmentChanged: onDepartmentChanged,
      ),
    );
  }
}

class _SettingsTabContent extends StatelessWidget {
  final bool hasMfaCubit;
  final bool showAppBar;
  final ActiveDepartment? activeDepartment;
  final ValueChanged<ActiveDepartment>? onDepartmentChanged;

  const _SettingsTabContent({
    required this.hasMfaCubit,
    required this.showAppBar,
    this.activeDepartment,
    this.onDepartmentChanged,
  });

  Widget _buildDepartmentGrid(
    BuildContext context,
    ThemeData theme,
    ActiveDepartment effectiveDept,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ActiveDepartment.values.map((dept) {
        final selected = dept == effectiveDept;
        return ChoiceChip(
          label: Text(dept.name.toUpperCase()),
          selected: selected,
          onSelected: onDepartmentChanged == null
              ? null
              : (_) => onDepartmentChanged!(dept),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthBloc>().state;
    final currentUser = authState.user;

    final ActiveDepartment effectiveDept;
    if (activeDepartment != null) {
      effectiveDept = activeDepartment!;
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
      appBar: showAppBar
          ? AppBar(
              title: const Text('Settings'),
              centerTitle: true,
            )
          : null,
      body: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          final currentTheme = themeState.colorTheme;

          return ListView(
            padding: context.pAll(4),
            children: [
              Text(
                'Appearance & Theme',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ThemeSelectionScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: currentTheme.primary.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: currentTheme.primary.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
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
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Color Theme',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Active: ${currentTheme.label}',
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: currentTheme.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: currentTheme.secondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 0,
                color: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: SwitchListTile(
                  title: const Text(
                    'Dark Mode',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    themeState.isDarkMode
                        ? 'Dark mode enabled'
                        : 'Light mode enabled',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  secondary: Icon(
                    themeState.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                    color: theme.colorScheme.primary,
                  ),
                  value: themeState.isDarkMode,
                  onChanged: (_) {
                    context.read<ThemeBloc>().add(const ToggleThemeMode());
                  },
                ),
              ),
              if (hasMfaCubit) ...[
                const SizedBox(height: 24),
                Text(
                  'Security',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                const SecuritySettingsCard(),
              ],
              const SizedBox(height: 24),
              Text(
                'System Color Tokens',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),

              _buildDepartmentGrid(context, theme, effectiveDept),

              const SizedBox(height: 18),

              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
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
              const SizedBox(height: 32),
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
