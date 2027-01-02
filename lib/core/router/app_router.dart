import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/daily_reports_screen.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/login_screen.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/mfa_otp_screen.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/verify_employee_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/theme_selection_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/engineer_resolution_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_details_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_register_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/report_hazard_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/safety_verification_screen.dart';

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
      initialLocation: '/splash',
      debugLogDiagnostics: false,
      refreshListenable: refreshListenable,
      redirect: (context, state) {
        final authState = authBloc.state;
        final location = state.uri.path;

        final isSplashRoute = location == '/splash';
        final isPublicAuthRoute = location == '/login' ||
            location == '/mfa-verify' ||
            location == '/verify-employee';

        // While persisted session is being restored on app restart, stay on
        // the splash screen instead of flashing the login page.
        if (authState.status == AuthStatus.initial) {
          if (location == '/verify-employee') return null;
          return isSplashRoute ? null : '/splash';
        }

        if (authState.isMfaRequired) {
          return location == '/mfa-verify' ? null : '/mfa-verify';
        }

        if (authState.isAuthenticated) {
          if (isSplashRoute || isPublicAuthRoute) {
            return '/main';
          }
          return null;
        }

        if (isSplashRoute || !isPublicAuthRoute) {
          return '/login';
        }

        if (location == '/mfa-verify') {
          return '/login';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const _AuthSplashScreen(),
        ),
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
          builder: (context, state) => const MainNavScreen(),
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
          path: '/theme-selection',
          builder: (context, state) => const ThemeSelectionScreen(),
        ),
        GoRoute(
          path: '/hazards',
          builder: (context, state) => const HazardRegisterScreen(),
        ),
        GoRoute(
          path: '/hazards/report',
          builder: (context, state) => const ReportHazardScreen(),
        ),
        GoRoute(
          path: '/hazards/details/:id',
          builder: (context, state) => HazardDetailsScreen(
            hazardId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/hazards/resolve/:id',
          builder: (context, state) => EngineerResolutionScreen(
            hazardId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/hazards/verify/:id',
          builder: (context, state) => SafetyVerificationScreen(
            hazardId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/unauthorized',
          builder: (context, state) => Scaffold(
            appBar: AppBar(title: const Text(AppStrings.accessRestricted)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline_rounded, size: 56),
                    const SizedBox(height: 16),
                    const Text(
                      AppStrings.noPageAccess,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.go('/main'),
                      child: const Text(AppStrings.backToHome),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Text(AppStrings.routeNotFound(state.uri.path)),
        ),
      ),
    );
  }
}

class _AuthSplashScreen extends StatelessWidget {
  const _AuthSplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF191234),
      body: SizedBox.expand(
        child: Image.asset(
          'assets/images/splash_screen.jpg',
          fit: BoxFit.cover,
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
