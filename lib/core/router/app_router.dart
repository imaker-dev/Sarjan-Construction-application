import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/login_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/theme_selection_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/engineer_resolution_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_details_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_register_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/report_hazard_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/safety_verification_screen.dart';

class AppRouter {
  AppRouter._();

  static GoRouter createRouter({
    required AuthBloc authBloc,
  }) {
    return GoRouter(
      initialLocation: '/login',
      debugLogDiagnostics: false,
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/main',
          builder: (context, state) => const MainNavScreen(),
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
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Text('Route not found: ${state.uri.path}'),
        ),
      ),
    );
  }
}
