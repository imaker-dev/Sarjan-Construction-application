import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/theme/app_spacing.dart';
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
              title: const Text('Dashboard'),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Welcome back 👋',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Sarjan Construction',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (authBloc != null) ...[
                  _CompanyBannerCard(state: authBloc.state),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Quick Access',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _OperationsGrid(),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompanyBannerCard extends StatelessWidget {
  final AuthState state;

  const _CompanyBannerCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = state.user;
    final access = state.access;
    final primary = theme.colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.surface,
            primary.withValues(alpha: 0.08),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -6,
            bottom: -10,
            child: Icon(
              Icons.apartment_rounded,
              size: 76,
              color: primary.withValues(alpha: 0.14),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(
                    Icons.business_rounded,
                    color: primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.companyName ?? 'Workspace',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${access.assignedProjectIds.length} projects',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: context.semanticColors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Active',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: context.semanticColors.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = <Widget>[
      OperationGate(
        customCheck: (access) =>
            access.hasPermission('ATTENDANCE_RECORD') ||
            access.hasAnyOperation(const [
              OperationKeys.selfAttendancePunch,
              OperationKeys.selfAttendanceView,
              OperationKeys.siteAttendanceView,
            ]),
        child: _OperationTileCard(
          icon: Icons.access_time_rounded,
          title: 'Attendance',
          tint: theme.colorScheme.primary,
          onTap: () => context.go('/attendance'),
        ),
      ),
      OperationGate(
        anyOf: const [
          OperationKeys.dailySiteReportSubmit,
          OperationKeys.dailySiteReportView,
        ],
        child: _OperationTileCard(
          icon: Icons.assignment_outlined,
          title: 'Daily Reports',
          tint: theme.colorScheme.secondary,
          onTap: () => context.go('/daily-reports'),
        ),
      ),
      OperationGate(
        anyOf: const [
          OperationKeys.pettyCashRequestSubmit,
          OperationKeys.pettyCashRequestView,
        ],
        child: _OperationTileCard(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Site Wallet',
          tint: context.semanticColors.info,
          onTap: () => context.go('/wallet/site'),
        ),
      ),
      OperationGate(
        anyOf: const [
          OperationKeys.safetyDashboardView,
          OperationKeys.safetyHazardReport,
        ],
        child: _OperationTileCard(
          icon: Icons.health_and_safety_outlined,
          title: 'Safety',
          tint: context.semanticColors.warning,
          onTap: () => context.go('/safety'),
        ),
      ),
      _OperationTileCard(
        icon: Icons.precision_manufacturing_outlined,
        title: 'Machinery',
        tint: theme.colorScheme.primary,
        onTap: () => context.go('/machinery'),
      ),
      _OperationTileCard(
        icon: Icons.groups_outlined,
        title: 'Workforce',
        tint: theme.colorScheme.secondary,
        onTap: () => context.go('/workforce'),
      ),
      _OperationTileCard(
        icon: Icons.cleaning_services_outlined,
        title: 'Housekeeping',
        tint: context.semanticColors.info,
        onTap: () => context.go('/housekeeping'),
      ),
      _OperationTileCard(
        icon: Icons.swap_horiz_rounded,
        title: 'Labour Transfer',
        tint: context.semanticColors.warning,
        onTap: () => context.go('/labour-transfer'),
      ),
      OperationGate(
        operation: OperationKeys.qualityInspectionView,
        child: _OperationTileCard(
          icon: Icons.verified_outlined,
          title: 'Quality',
          tint: context.semanticColors.success,
          onTap: () => context.go('/home'),
        ),
      ),
      OperationGate(
        customCheck: (access) => access.canOnboardEmployee(),
        child: _OperationTileCard(
          icon: Icons.groups_outlined,
          title: 'Onboard Employees',
          tint: const Color(0xFF7C3AED),
          onTap: () => context.go('/employees'),
        ),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 700 ? 3 : 2;
        final itemWidth =
            (constraints.maxWidth - AppSpacing.sm * (columns - 1)) / columns;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: cards
              .map(
                (card) => SizedBox(
                  width: itemWidth,
                  child: card,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _OperationTileCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color tint;
  final VoidCallback onTap;

  const _OperationTileCard({
    required this.icon,
    required this.title,
    required this.tint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: tint.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: tint.withValues(alpha: 0.16),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Icon(icon, size: 18, color: tint),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
