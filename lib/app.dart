import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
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
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/repositories/labour_onboarding_repository.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';
import 'package:sarjan_construction/features/notifications/data/services/local_notification_service.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';
import 'package:sarjan_construction/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:sarjan_construction/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:sarjan_construction/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:sarjan_construction/features/notifications/presentation/utils/notification_navigator.dart';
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
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_event.dart';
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
  late final NotificationsRepository? _notificationsRepository;
  late final LocalNotificationService? _localNotificationService;
  late final LocationService _locationService;
  late final AuthBloc _authBloc;
  late final ThemeBloc _themeBloc;
  late final SafetyDashboardBloc _safetyDashboardBloc;
  late final WorkforceBloc _workforceBloc;
  late final HazardBloc _hazardBloc;
  late final SafetyOperationsBloc _safetyOperationsBloc;
  late final TasksBloc _tasksBloc;
  late final NotificationsBloc? _notificationsBloc;
  late final GoRouter _router;
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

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
    _notificationsRepository = sl.maybeGet<NotificationsRepository>();
    _localNotificationService = sl.maybeGet<LocalNotificationService>();
    _notificationsBloc = _notificationsRepository != null
        ? NotificationsBloc(
            repository: _notificationsRepository,
            localNotificationService: _localNotificationService,
          )
        : null;
    _localNotificationService?.init(onNotificationTap: _handleNotificationTap);
    _locationService =
        widget.locationService ??
        sl.maybeGet<LocationService>() ??
        GeolocatorLocationService();

    _themeBloc = ThemeBloc(prefs: prefs);
    _authBloc = AuthBloc(authRepository: _authRepository)
      ..add(const CheckAuthStatus());

    if (_authBloc.state.isAuthenticated &&
        _notificationsBloc != null &&
        !_notificationsBloc.isClosed) {
      _notificationsBloc.add(const StartNotificationsRealtime());
    }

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
    );

    _workforceBloc = WorkforceBloc(
      repository: WorkforceRepositoryImpl(),
      apiRepository: sl.maybeGet<LabourOnboardingRepository>(),
    );

    _hazardBloc = HazardBloc(
      repository: sl.maybeGet<HazardRepository>() ?? HazardRepositoryImpl(),
    );

    _safetyOperationsBloc = SafetyOperationsBloc(
      repository: sl.maybeGet<SafetyRepository>() ?? SafetyRepositoryImpl(),
    );

    _tasksBloc = TasksBloc(repository: TasksRepositoryImpl())
      ..add(const LoadTasksEvent());

    _router = AppRouter.createRouter(authBloc: _authBloc);
  }

  void _handleNotificationTap(Map<String, dynamic> payload) {
    final id = payload['id']?.toString();
    if (id != null &&
        id.isNotEmpty &&
        _notificationsBloc != null &&
        !_notificationsBloc.isClosed) {
      _notificationsBloc.add(MarkNotificationReadRequested(id));
    }

    final navigator = _router.routerDelegate.navigatorKey.currentState;
    if (navigator == null) return;

    final eventType = (payload['eventType'] ?? '').toString();
    final resourceType = payload['resourceType']?.toString();
    final resourceId = payload['resourceId']?.toString();
    final title = payload['title']?.toString();
    final body = payload['body']?.toString();

    if (eventType.isEmpty && (resourceType == null || resourceType.isEmpty)) {
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
      );
      return;
    }

    NotificationNavigator.openFromPayload(
      navigator: navigator,
      eventType: eventType,
      resourceType: resourceType,
      resourceId: resourceId,
      title: title,
      body: body,
      hasLeaveRepository: _leaveRepository != null,
    );
  }

  void _syncModulesFromSocketEvent(AppNotification notif) {
    if (!_authBloc.state.isAuthenticated) return;
    final eventType = notif.eventType.toUpperCase();
    final resourceType = (notif.resourceType ?? '').toUpperCase();
    final resourceId = (notif.resourceId ?? '').trim();
    final siteId = _authBloc.state.user?.resolveAttendanceAnchor().siteId;

    if (resourceType == 'TASK' || eventType.contains('TASK')) {
      if (!_tasksBloc.isClosed) {
        _tasksBloc.add(const LoadTasksEvent());
      }
      return;
    }

    if (!_isSafetyDepartmentUser) return;

    if (resourceType == 'SAFETY_HAZARD' ||
        eventType.startsWith('SAFETY_HAZARD_')) {
      if (!_hazardBloc.isClosed) {
        _hazardBloc.add(RefreshHazards(siteId: siteId));
        if (resourceId.isNotEmpty &&
            _hazardBloc.state.selectedHazard?.id == resourceId) {
          _hazardBloc.add(SelectHazard(resourceId));
        }
      }
      if (!_safetyDashboardBloc.isClosed) {
        _safetyDashboardBloc.add(const RefreshSafetyDashboard());
      }
      return;
    }

    if (eventType.contains('INCIDENT') ||
        eventType.contains('INSPECTION') ||
        eventType.contains('PERMIT') ||
        eventType.contains('PPE') ||
        resourceType.contains('INCIDENT')) {
      if (!_safetyOperationsBloc.isClosed) {
        _safetyOperationsBloc.add(const LoadSafetyOperationsEvent());
      }
      if (!_safetyDashboardBloc.isClosed) {
        _safetyDashboardBloc.add(const RefreshSafetyDashboard());
      }
      return;
    }

    if (resourceType == 'EMPLOYEE' ||
        resourceType == 'CONTRACTOR' ||
        resourceType == 'SITE' ||
        eventType.contains('LABOUR') ||
        eventType.contains('CONTRACTOR') ||
        eventType.contains('ONBOARDING')) {
      if (!_workforceBloc.isClosed) {
        _workforceBloc.add(
          LoadWorkforceEvent(
            includeDirectory: _authBloc.state.access.hasOperation(
              OperationKeys.employeeDirectoryView,
            ),
          ),
        );
        _workforceBloc.add(const LoadContractorsApiEvent());
        if (resourceType == 'EMPLOYEE' &&
            resourceId.isNotEmpty &&
            _workforceBloc.state.selectedLabourRecord?.id == resourceId) {
          _workforceBloc.add(LoadLabourDetailApiEvent(resourceId));
        }
        if (resourceType == 'CONTRACTOR' &&
            resourceId.isNotEmpty &&
            _workforceBloc.state.selectedContractorDetail?.id == resourceId) {
          _workforceBloc.add(LoadContractorDetailApiEvent(resourceId));
        }
      }
      if (!_safetyDashboardBloc.isClosed) {
        _safetyDashboardBloc.add(const RefreshSafetyDashboard());
      }
      return;
    }

    if (eventType.startsWith('TVT_') ||
        resourceType == 'SAFETY_TVT_SESSION' ||
        resourceType == 'TVT_REMINDER') {
      if (!_safetyDashboardBloc.isClosed) {
        _safetyDashboardBloc.add(const RefreshSafetyDashboard());
      }
    }
  }

  bool get _isSafetyDepartmentUser {
    final user = _authBloc.state.user;
    return user != null && user.resolvedModuleKey == 'SAFETY';
  }

  void _syncAllRealtimeModules() {
    if (!_authBloc.state.isAuthenticated) return;
    if (_isSafetyDepartmentUser) {
      final siteId = _authBloc.state.user?.resolveAttendanceAnchor().siteId;
      if (!_hazardBloc.isClosed) {
        _hazardBloc.add(RefreshHazards(siteId: siteId));
      }
      if (!_safetyDashboardBloc.isClosed) {
        _safetyDashboardBloc.add(const RefreshSafetyDashboard());
      }
      if (!_safetyOperationsBloc.isClosed) {
        _safetyOperationsBloc.add(const LoadSafetyOperationsEvent());
      }
      if (!_workforceBloc.isClosed) {
        _workforceBloc.add(
          LoadWorkforceEvent(
            includeDirectory: _authBloc.state.access.hasOperation(
              OperationKeys.employeeDirectoryView,
            ),
          ),
        );
      }
    }
    if (!_tasksBloc.isClosed) {
      _tasksBloc.add(const LoadTasksEvent());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !_authBloc.state.isUnauthenticated &&
        !_authBloc.isClosed) {
      _authBloc.add(const AccessContextRefreshRequested());
      if (_authBloc.state.isAuthenticated) {
        if (_notificationsBloc != null && !_notificationsBloc.isClosed) {
          _notificationsBloc.add(const StartNotificationsRealtime());
        }
        _syncAllRealtimeModules();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationsBloc?.close();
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
          RepositoryProvider<LeaveRepository>.value(value: _leaveRepository),
        if (_notificationsRepository != null)
          RepositoryProvider<NotificationsRepository>.value(
            value: _notificationsRepository,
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
          if (_notificationsBloc != null)
            BlocProvider<NotificationsBloc>.value(value: _notificationsBloc),
        ],
        child: MultiBlocListener(
          listeners: [
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) =>
                  previous.isAuthenticated != current.isAuthenticated ||
                  previous.isUnauthenticated != current.isUnauthenticated,
              listener: (context, authState) {
                final notifBloc = _notificationsBloc;
                if (notifBloc == null || notifBloc.isClosed) return;
                if (authState.isAuthenticated) {
                  notifBloc.add(const StartNotificationsRealtime());
                  if (_isSafetyDepartmentUser) {
                    if (!_safetyDashboardBloc.isClosed) {
                      _safetyDashboardBloc.add(const LoadSafetyDashboard());
                    }
                    if (!_safetyOperationsBloc.isClosed) {
                      _safetyOperationsBloc.add(
                        const LoadSafetyOperationsEvent(),
                      );
                    }
                    if (!_workforceBloc.isClosed) {
                      _workforceBloc.add(
                        LoadWorkforceEvent(
                          includeDirectory: authState.access.hasOperation(
                            OperationKeys.employeeDirectoryView,
                          ),
                        ),
                      );
                    }
                  }
                } else if (authState.isUnauthenticated) {
                  notifBloc.add(const StopNotificationsRealtime());
                }
              },
            ),
            if (_notificationsBloc != null)
              BlocListener<NotificationsBloc, NotificationsState>(
                bloc: _notificationsBloc,
                listenWhen: (previous, current) =>
                    current.latestIncoming != null &&
                    previous.latestIncoming != current.latestIncoming,
                listener: (_, state) =>
                    _syncModulesFromSocketEvent(state.latestIncoming!),
              ),
            if (_notificationsBloc != null)
              BlocListener<NotificationsBloc, NotificationsState>(
                bloc: _notificationsBloc,
                listenWhen: (previous, current) =>
                    !previous.isSocketConnected && current.isSocketConnected,
                listener: (_, __) => _syncAllRealtimeModules(),
              ),
          ],
          child: BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp.router(
                scaffoldMessengerKey: _scaffoldMessengerKey,
                title: AppConfig.instance.appTitle,
                debugShowCheckedModeBanner: /*!AppConfig.instance.isProd*/
                    false,
                scrollBehavior: const AppScrollBehavior(),
                theme: themeState.lightTheme,
                darkTheme: themeState.darkTheme,
                themeMode: themeState.themeMode,
                routerConfig: _router,
              );
            },
          ),
        ),
      ),
    );
  }
}
