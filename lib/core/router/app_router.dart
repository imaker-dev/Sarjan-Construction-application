import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/router/app_navigation.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/core/widgets/adaptive_nav_shell.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/daily_reports_screen.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/login_screen.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/mfa_otp_screen.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/verify_employee_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/home_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/module_landing_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/theme_selection_screen.dart';
import 'package:sarjan_construction/features/labour_transfer/presentation/screens/labour_transfer_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_dashboard_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/housekeeping/presentation/screens/housekeeping_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_dashboard/data/repositories/safety_dashboard_repository_impl.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_dashboard/presentation/bloc/safety_dashboard_bloc.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_dashboard/presentation/screens/safety_dashboard_screen.dart';
import 'package:sarjan_construction/features/workforce/data/repositories/workforce_repository_impl.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/workforce_screen.dart';

class AppRouter {
  AppRouter._();

  static String? guardOperation({
    required AccessController access,
    required String requiredOperation,
    String fallbackRoute = '/unauthorized',
  }) {
    if (!access.isLoaded) return '/login';
    return access.hasOperation(requiredOperation) ? null : fallbackRoute;
  }

  static GoRouter createRouter({
    required AuthBloc authBloc,
  }) {
    final refreshListenable = _GoRouterRefreshStream(authBloc.stream);

    return GoRouter(
      initialLocation: '/login',
      debugLogDiagnostics: false,
      refreshListenable: refreshListenable,
      redirect: (context, state) {
        final authState = authBloc.state;
        final location = state.uri.path;

        final isPublicAuthRoute = location == '/login' ||
            location == '/mfa-verify' ||
            location == '/verify-employee';

        if (authState.isMfaRequired) {
          return location == '/mfa-verify' ? null : '/mfa-verify';
        }

        if (authState.isAuthenticated) {
          if (isPublicAuthRoute || location == '/main') {
            return '/home';
          }
          final navItem = findNavItemByRoute(location);
          if (navItem != null && !navItem.isVisible(authState.access)) {
            return '/unauthorized';
          }
          return null;
        }

        if (!isPublicAuthRoute) {
          return '/login';
        }

        if (location == '/mfa-verify') {
          return '/login';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/mfa-verify',
          builder: (context, state) => const MfaOtpScreen(),
        ),
        GoRoute(
          path: '/verify-employee',
          builder: (context, state) => VerifyEmployeeScreen(
            initialToken: state.uri.queryParameters['token'],
          ),
        ),
        GoRoute(
          path: '/main',
          redirect: (_, __) => '/home',
        ),
        ShellRoute(
          builder: (context, state, child) {
            AttendanceRepository? attendanceRepo;
            LocationService? locationService;
            try {
              attendanceRepo = context.read<AttendanceRepository>();
              locationService = context.read<LocationService>();
            } catch (_) {
              // Optional in isolated router tests without AttendanceRepository.
            }

            final shell = BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                return AdminStyleMobileShell(
                  access: authState.access,
                  currentRoute: state.uri.path,
                  userName: authState.user?.name,
                  userRole: authState.user?.role,
                  companyName: authState.user?.companyName,
                  onNavigate: (route) => context.go(route),
                  onSignOut: () =>
                      context.read<AuthBloc>().add(const LogoutSubmitted()),
                  child: child,
                );
              },
            );

            if (attendanceRepo != null && locationService != null) {
              return BlocProvider<AttendanceBloc>(
                create: (_) => AttendanceBloc(
                  repository: attendanceRepo!,
                  locationService: locationService!,
                ),
                child: shell,
              );
            }
            return shell;
          },
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(showAppBar: false),
            ),
            GoRoute(
              path: '/attendance',
              builder: (context, state) => const AttendanceScreen(),
            ),
            GoRoute(
              path: '/daily-reports',
              builder: (context, state) => const DailyReportsScreen(),
            ),
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsTab(showAppBar: false),
            ),
            GoRoute(
              path: '/safety',
              builder: (context, state) => BlocProvider(
                create: (_) => SafetyDashboardBloc(
                  repository: SafetyDashboardRepositoryImpl(),
                ),
                child: const SafetyDashboardScreen(),
              ),
            ),
            GoRoute(
              path: '/machinery',
              builder: (context, state) => const MachineryDashboardScreen(),
            ),
            GoRoute(
              path: '/workforce',
              builder: (context, state) => BlocProvider(
                create: (_) => WorkforceBloc(
                  repository: WorkforceRepositoryImpl(),
                ),
                child: const WorkforceScreen(),
              ),
            ),
            GoRoute(
              path: '/housekeeping',
              builder: (context, state) => const HousekeepingScreen(),
            ),
            GoRoute(
              path: '/labour-transfer',
              builder: (context, state) => const LabourTransferScreen(),
            ),
            for (final section in kAdminNavSections)
              for (final item in section.items)
                if (item.route != '/home' &&
                    item.route != '/attendance' &&
                    item.route != '/daily-reports' &&
                    item.route != '/safety' &&
                    item.route != '/machinery' &&
                    item.route != '/workforce' &&
                    item.route != '/housekeeping' &&
                    item.route != '/labour-transfer')
                  GoRoute(
                    path: item.route,
                    builder: (context, state) => ModuleLandingScreen(
                      title: item.title,
                      section: section.sectionTitle,
                      icon: item.icon,
                    ),
                  ),
          ],
        ),
        GoRoute(
          path: '/theme-selection',
          builder: (context, state) => const ThemeSelectionScreen(),
        ),
        GoRoute(
          path: '/unauthorized',
          builder: (context, state) => const _UnauthorizedScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Text('Route not found: ${state.uri.path}'),
        ),
      ),
    );
  }
}

class _GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class _UnauthorizedScreen extends StatelessWidget {
  const _UnauthorizedScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Access Restricted')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'You do not have access to this feature.',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Contact your project manager or company admin if you need this operation enabled.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Back to Home',
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
