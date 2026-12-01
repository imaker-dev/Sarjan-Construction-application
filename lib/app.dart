  import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/core/config/app_flavor.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/router/app_router.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_bloc.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_state.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/safety_dashboard/data/repositories/safety_dashboard_repository_impl.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_bloc.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_event.dart';
import 'package:sarjan_construction/features/safety/data/repositories/safety_repository_impl.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_bloc.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';
import 'package:sarjan_construction/features/safety_hazard/data/repositories/hazard_repository_impl.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_bloc.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_bloc.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_event.dart';
import 'package:sarjan_construction/features/workforce/data/repositories/workforce_repository_impl.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SarjanApp extends StatefulWidget {
  final AuthRepository authRepository;
  final AttendanceRepository? attendanceRepository;
  final LocationService? locationService;
  final SharedPreferences prefs;
  final ApiClient? apiClient;

  const SarjanApp({
    super.key,
    required this.authRepository,
    this.attendanceRepository,
    this.locationService,
    required this.prefs,
    this.apiClient,
  });

  @override
  State<SarjanApp> createState() => _SarjanAppState();
}

class _SarjanAppState extends State<SarjanApp> with WidgetsBindingObserver {
  late final AuthBloc _authBloc;
  late final ThemeBloc _themeBloc;
  late final SafetyDashboardBloc _safetyDashboardBloc;
  late final WorkforceBloc _workforceBloc;
  late final HazardBloc _hazardBloc;
  late final SafetyOperationsBloc _safetyOperationsBloc;
  late final TasksBloc _tasksBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _themeBloc = ThemeBloc();
    _authBloc = AuthBloc(authRepository: widget.authRepository)
      ..add(const CheckAuthStatus());

    widget.apiClient?.setOnUnauthorized(() async {
      if (!_authBloc.isClosed) {
        _authBloc.add(const SessionExpired());
      }
    });

    widget.apiClient?.setOnForbidden((errorCode, message) {
      if (!_authBloc.isClosed) {
        final friendlyMessage = switch (errorCode) {
          'DELEGATION_DISABLED' =>
            'This delegation was disabled by your company admin.',
          'DELEGATION_NEVER' =>
            'This action is restricted to company or head-office admins.',
          _ => 'You no longer have access to this action.',
        };
        _authBloc.add(
          ForbiddenAccessDetected(
            errorCode: errorCode,
            message: message.isNotEmpty ? message : friendlyMessage,
          ),
        );
      }
    });

    _router = AppRouter.createRouter(
      authBloc: _authBloc,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_authBloc.isClosed) {
      _authBloc.add(const AccessContextRefreshRequested());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authBloc.close();
    _themeBloc.close();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: widget.authRepository),
        if (widget.attendanceRepository != null)
          RepositoryProvider<AttendanceRepository>.value(
            value: widget.attendanceRepository!,
          ),
        RepositoryProvider<LocationService>.value(
          value: widget.locationService ?? GeolocatorLocationService(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>.value(value: _themeBloc),
          BlocProvider<AuthBloc>.value(value: _authBloc),
        ],
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp.router(
              title: AppConfig.instance.appTitle,
              debugShowCheckedModeBanner: !AppConfig.instance.isProd,
              theme: themeState.lightTheme,
              darkTheme: themeState.darkTheme,
              themeMode: themeState.themeMode,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
