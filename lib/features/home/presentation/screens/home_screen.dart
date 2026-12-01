import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/operation_gate.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';

class HomeScreen extends StatefulWidget {
  final bool showAppBar;

  const HomeScreen({super.key, this.showAppBar = true});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _demoController = TextEditingController();

  @override
  void dispose() {
    _demoController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    try {
      context
          .read<AuthBloc>()
          .add(const AccessContextRefreshRequested(force: true));
    } catch (_) {
      // AuthBloc may not be mounted in isolated widget tests
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    AuthBloc? authBloc;
    try {
      authBloc = context.watch<AuthBloc>();
    } catch (_) {
      authBloc = null;
    }

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: const Text('Home Dashboard'),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.pAll(4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Padding(
                    padding: context.pSymmetric(v: 2),
                    child: const Text(
                      'Sarjan Construction',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (authBloc != null)
                  _AccessSummaryCard(state: authBloc.state),
                const SizedBox(height: 16),
                if (authBloc != null) ...[
                  Text(
                    'Enabled Field Operations',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      const OperationGate(
                        operation: OperationKeys.dailySiteReportSubmit,
                        child: _QuickActionChip(
                          icon: Icons.assignment_outlined,
                          label: 'Daily Site Report',
                        ),
                      ),
                      const OperationGate(
                        anyOf: [
                          OperationKeys.selfAttendancePunch,
                          OperationKeys.selfAttendanceView,
                          OperationKeys.siteAttendanceView,
                        ],
                        child: _QuickActionChip(
                          icon: Icons.access_time_rounded,
                          label: 'Attendance',
                        ),
                      ),
                      const OperationGate(
                        anyOf: [
                          OperationKeys.pettyCashRequestSubmit,
                          OperationKeys.pettyCashRequestView,
                        ],
                        child: _QuickActionChip(
                          icon: Icons.account_balance_wallet_outlined,
                          label: 'Petty Cash',
                        ),
                      ),
                      const OperationGate(
                        anyOf: [
                          OperationKeys.safetyDashboardView,
                          OperationKeys.safetyHazardReport,
                        ],
                        child: _QuickActionChip(
                          icon: Icons.health_and_safety_outlined,
                          label: 'Safety',
                        ),
                      ),
                      const OperationGate(
                        operation: OperationKeys.qualityInspectionView,
                        child: _QuickActionChip(
                          icon: Icons.verified_outlined,
                          label: 'Quality',
                        ),
                      ),
                      OperationGate(
                        customCheck: (access) => access.canOnboardEmployee(),
                        child: _QuickActionChip(
                          icon: Icons.person_add_outlined,
                          label: 'Onboard Employee',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                Text(
                  'Quick Site Note',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _demoController,
                  labelText: 'Quick Site Note',
                  hintText: 'Enter notes or material specs...',
                  prefixIcon: Icons.edit_note_rounded,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: 'Submit Note',
                        icon: Icons.check,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                _demoController.text.isEmpty
                                    ? 'Please type something in the note field'
                                    : 'Note saved: ${_demoController.text}',
                              ),
                              backgroundColor: theme.colorScheme.primary,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        text: 'Clear',
                        isOutlined: true,
                        onPressed: () {
                          _demoController.clear();
                        },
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

class _AccessSummaryCard extends StatelessWidget {
  final AuthState state;

  const _AccessSummaryCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = state.user;
    final access = state.access;

    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.dashboard_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    user?.companyName ?? 'Active Field Workspace',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${user?.operations.length ?? 0} operations enabled · '
              '${access.assignedProjectIds.length} projects · '
              '${access.assignedSiteIds.length} sites',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _QuickActionChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ActionChip(
      avatar: Icon(icon, size: 18, color: theme.colorScheme.primary),
      label: Text(label),
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label is enabled for your account')),
        );
      },
    );
  }
}
