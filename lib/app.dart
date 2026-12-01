  import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/core/config/app_flavor.dart';
import 'package:sarjan_construction/core/router/app_router.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_bloc.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_state.dart';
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
  final SharedPreferences prefs;

  const SarjanApp({
    super.key,
    required this.authRepository,
    required this.prefs,
  });

  @override
  State<SarjanApp> createState() => _SarjanAppState();
}

class _SarjanAppState extends State<SarjanApp> {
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
    _themeBloc = ThemeBloc();
    _authBloc = AuthBloc(authRepository: widget.authRepository)
      ..add(const CheckAuthStatus());

    _safetyDashboardBloc = SafetyDashboardBloc(
      repository: SafetyDashboardRepositoryImpl(),
    )..add(const LoadSafetyDashboard());

    _workforceBloc = WorkforceBloc(
      repository: WorkforceRepositoryImpl(),
    )..add(const LoadWorkforceEvent());

    _hazardBloc = HazardBloc(
      repository: HazardRepositoryImpl(),
    )..add(const LoadHazards());

    _safetyOperationsBloc = SafetyOperationsBloc(
      repository: SafetyRepositoryImpl(),
    )..add(const LoadSafetyOperationsEvent());

    _tasksBloc = TasksBloc(
      repository: TasksRepositoryImpl(),
    )..add(const LoadTasksEvent());

    _router = AppRouter.createRouter(
      authBloc: _authBloc,
    );
  }

  @override
  void dispose() {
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
        RepositoryProvider<AuthRepository>.value(value: widget.authRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>.value(value: _themeBloc),
          BlocProvider<AuthBloc>.value(value: _authBloc),
          BlocProvider<SafetyDashboardBloc>.value(value: _safetyDashboardBloc),
          BlocProvider<WorkforceBloc>.value(value: _workforceBloc),
          BlocProvider<HazardBloc>.value(value: _hazardBloc),
          BlocProvider<SafetyOperationsBloc>.value(value: _safetyOperationsBloc),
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
