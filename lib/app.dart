import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sarjan_construction/core/config/app_flavor.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/router/app_router.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_bloc.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_state.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';
import 'package:sarjan_construction/features/safety/data/repositories/safety_repository_impl.dart';
import 'package:sarjan_construction/features/safety/domain/repositories/safety_repository.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_bloc.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';
import 'package:sarjan_construction/features/safety_dashboard/data/repositories/safety_dashboard_repository_impl.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_bloc.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_event.dart';
import 'package:sarjan_construction/features/safety_hazard/data/repositories/hazard_repository_impl.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/repositories/hazard_repository.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_bloc.dart';
import 'package:sarjan_construction/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_bloc.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_event.dart';
import 'package:sarjan_construction/features/workforce/data/repositories/workforce_repository_impl.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';

class SarjanApp extends StatefulWidget {
  final AuthRepository? authRepository;
  final AttendanceRepository? attendanceRepository;
  final LocationService? locationService;
  final SharedPreferences? prefs;
  final ApiClient? apiClient;

  const SarjanApp({
    super.key,
    this.authRepository,
    this.attendanceRepository,
    this.locationService,
    this.prefs,
    this.apiClient,
  });

  @override
  State<SarjanApp> createState() => _SarjanAppState();
}

class _SarjanAppState extends State<SarjanApp> with WidgetsBindingObserver {
  late final AuthRepository _authRepository;
  late final AttendanceRepository? _attendanceRepository;
  late final LeaveRepository? _leaveRepository;
  late final LocationService _locationService;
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

    final sl = ServiceLocator.instance;
    final prefs = widget.prefs ?? sl.maybeGet<SharedPreferences>();
    final apiClient = widget.apiClient ?? sl.maybeGet<ApiClient>();
    _authRepository = widget.authRepository ?? sl.get<AuthRepository>();
    _attendanceRepository =
        widget.attendanceRepository ?? sl.maybeGet<AttendanceRepository>();
    _leaveRepository = sl.maybeGet<LeaveRepository>();
    _locationService = widget.locationService ??
        sl.maybeGet<LocationService>() ??
        GeolocatorLocationService();

    _themeBloc = ThemeBloc(prefs: prefs);
    _authBloc = AuthBloc(authRepository: _authRepository)
      ..add(const CheckAuthStatus());

    apiClient?.setOnUnauthorized(() async {
      if (!_authBloc.isClosed) {
        _authBloc.add(const SessionExpired());
      }
    });

    apiClient?.setOnForbidden((errorCode, message) {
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

    _safetyDashboardBloc = SafetyDashboardBloc(
      repository: SafetyDashboardRepositoryImpl(),
    )..add(const LoadSafetyDashboard());

    _workforceBloc = WorkforceBloc(
      repository: WorkforceRepositoryImpl(),
    )..add(const LoadWorkforceEvent());

    _hazardBloc = HazardBloc(
      repository: sl.maybeGet<HazardRepository>() ?? HazardRepositoryImpl(),
    );

    _safetyOperationsBloc = SafetyOperationsBloc(
      repository: sl.maybeGet<SafetyRepository>() ?? SafetyRepositoryImpl(),
    )..add(const LoadSafetyOperationsEvent());

    _tasksBloc = TasksBloc(
      repository: TasksRepositoryImpl(),
    )..add(const LoadTasksEvent());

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
    _safetyOperationsBloc.close();
    _tasksBloc.close();
    _hazardBloc.close();
    _workforceBloc.close();
    _safetyDashboardBloc.close();
    _authBloc.close();
    _themeBloc.close();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: _authRepository),
        if (_attendanceRepository != null)
          RepositoryProvider<AttendanceRepository>.value(
            value: _attendanceRepository,
          ),
        if (_leaveRepository != null)
          RepositoryProvider<LeaveRepository>.value(
            value: _leaveRepository,
          ),
        RepositoryProvider<LocationService>.value(value: _locationService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>.value(value: _themeBloc),
          BlocProvider<AuthBloc>.value(value: _authBloc),
          BlocProvider<SafetyDashboardBloc>.value(value: _safetyDashboardBloc),
          BlocProvider<WorkforceBloc>.value(value: _workforceBloc),
          BlocProvider<HazardBloc>.value(value: _hazardBloc),
          BlocProvider<SafetyOperationsBloc>.value(
            value: _safetyOperationsBloc,
          ),
          BlocProvider<TasksBloc>.value(value: _tasksBloc),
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
