import 'package:sarjan_construction/features/home/presentation/constants/home_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/mfa_settings_cubit.dart';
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

class SettingsTab extends StatelessWidget {
  final bool showAppBar;

  const SettingsTab({super.key, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    final authRepository = RepositoryProvider.of<AuthRepository?>(
      context,
      listen: false,
    );

    if (authRepository == null) {
      return _SettingsTabContent(hasMfaCubit: false, showAppBar: showAppBar);
    }

    return BlocProvider(
      create: (_) =>
          MfaSettingsCubit(authRepository: authRepository)..loadStatus(),
      child: _SettingsTabContent(hasMfaCubit: true, showAppBar: showAppBar),
    );
  }
}

class _SettingsTabContent extends StatelessWidget {
  final bool hasMfaCubit;
  final bool showAppBar;

  const _SettingsTabContent({
    required this.hasMfaCubit,
    required this.showAppBar,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthBloc>().state;
    final currentUser = authState.user;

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
                const _SecuritySection(),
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

class _SecuritySection extends StatelessWidget {
  const _SecuritySection();

  Future<void> _handleMfaToggle(
    BuildContext context,
    MfaSettingsState state,
  ) async {
    final cubit = context.read<MfaSettingsCubit>();
    if (state.mfaEnabled) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Disable Two-Factor Auth?'),
          content: const Text(
            'Your account will no longer require an email OTP code when signing in.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Disable'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        await cubit.disableMfa();
      }
      return;
    }

    final challenge = await cubit.initiateSetup();
    if (challenge == null || !context.mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _VerifyMfaSetupDialog(maskedEmail: challenge.maskedEmail),
      ),
    );
  }

  Future<void> _openChangePasswordDialog(BuildContext context) async {
    final cubit = context.read<MfaSettingsCubit>();
    await showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const _ChangePasswordDialog(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<MfaSettingsCubit, MfaSettingsState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        } else if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: theme.colorScheme.primary,
            ),
          );
        }
      },
      builder: (context, state) {
        return Card(
          elevation: 0,
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text(
                  'Two-Factor Authentication',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  state.isLoading
                      ? 'Checking MFA status...'
                      : state.mfaEnabled
                          ? 'Enabled (${state.mfaType ?? "EMAIL_OTP"})'
                          : 'Protect your account with email OTP',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                secondary: Icon(
                  Icons.verified_user_outlined,
                  color: theme.colorScheme.primary,
                ),
                value: state.mfaEnabled,
                onChanged: (state.isLoading || state.isSubmitting)
                    ? null
                    : (_) => _handleMfaToggle(context, state),
              ),
              Divider(
                height: 1,
                color: theme.colorScheme.outline.withValues(alpha: 0.15),
              ),
              ListTile(
                leading: Icon(
                  Icons.lock_reset_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: const Text(
                  'Change Password',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: state.isSubmitting
                    ? null
                    : () => _openChangePasswordDialog(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VerifyMfaSetupDialog extends StatefulWidget {
  final String maskedEmail;

  const _VerifyMfaSetupDialog({required this.maskedEmail});

  @override
  State<_VerifyMfaSetupDialog> createState() => _VerifyMfaSetupDialogState();
}

class _VerifyMfaSetupDialogState extends State<_VerifyMfaSetupDialog> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MfaSettingsCubit, MfaSettingsState>(
      builder: (context, state) {
        return AlertDialog(
          title: const Text('Verify Email OTP'),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enter the 6-digit code sent to ${widget.maskedEmail} to enable Two-Factor Authentication.',
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _codeController,
                  labelText: '6-Digit Code',
                  hintText: '000000',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  validator: (value) {
                    if ((value?.trim() ?? '').length != 6) {
                      return 'Enter 6-digit code';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: state.isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: state.isSubmitting
                  ? null
                  : () async {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      final ok = await context
                          .read<MfaSettingsCubit>()
                          .confirmEnable(code: _codeController.text.trim());
                      if (ok && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Verify & Enable'),
            ),
          ],
        );
      },
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MfaSettingsCubit, MfaSettingsState>(
      builder: (context, state) {
        return AlertDialog(
          title: const Text('Change Password'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: _currentController,
                    labelText: 'Current Password',
                    isPassword: true,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _newController,
                    labelText: 'New Password',
                    isPassword: true,
                    validator: (v) {
                      if (v == null || v.length < 8) {
                        return 'Minimum 8 characters';
                      }
                      if (v.length > 128) return 'Maximum 128 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _confirmController,
                    labelText: 'Confirm New Password',
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) => v != _newController.text
                        ? 'Passwords do not match'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: state.isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: state.isSubmitting
                  ? null
                  : () async {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      final err =
                          await context.read<MfaSettingsCubit>().changePassword(
                                currentPassword: _currentController.text,
                                newPassword: _newController.text,
                              );
                      if (err == null && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Update'),
            ),
          ],
        );
      },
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
