import 'package:shared_preferences/shared_preferences.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/services/device_info_service.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/core/services/package_info_service.dart';
import 'package:sarjan_construction/core/storage/secure_storage_service.dart';
import 'package:sarjan_construction/features/attendance/data/datasources/attendance_remote_data_source.dart';
import 'package:sarjan_construction/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:sarjan_construction/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/leave/data/datasources/leave_remote_data_source.dart';
import 'package:sarjan_construction/features/leave/data/repositories/leave_repository_impl.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_booking_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_dashboard_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_fuel_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_booking_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_dashboard_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_fuel_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_onboarding_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_dashboard_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_fuel_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/data/datasources/machinery_inspection_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery_inspection/data/repositories/machinery_inspection_repository_impl.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/labour_onboarding/data/datasources/labour_onboarding_remote_data_source.dart';
import 'package:sarjan_construction/features/labour_onboarding/data/repositories/labour_onboarding_repository_impl.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/repositories/labour_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_operator_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_operator_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:sarjan_construction/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:sarjan_construction/features/notifications/data/services/local_notification_service.dart';
import 'package:sarjan_construction/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:sarjan_construction/features/safety/data/datasources/safety_remote_data_source.dart';
import 'package:sarjan_construction/features/safety/data/repositories/safety_repository_impl.dart';
import 'package:sarjan_construction/features/safety/domain/repositories/safety_repository.dart';
import 'package:sarjan_construction/features/safety_documents/data/datasources/safety_documents_remote_data_source.dart';
import 'package:sarjan_construction/features/safety_documents/data/repositories/safety_documents_repository_impl.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/safety_hazard/data/datasources/hazard_remote_data_source.dart';
import 'package:sarjan_construction/features/safety_hazard/data/repositories/hazard_repository_impl.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/repositories/hazard_repository.dart';
import 'package:sarjan_construction/features/tvt/data/datasources/tvt_remote_data_source.dart';
import 'package:sarjan_construction/features/tvt/data/repositories/tvt_repository_impl.dart';
import 'package:sarjan_construction/features/tvt/domain/repositories/tvt_repository.dart';

class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();

  final Map<Type, Object> _singletons = <Type, Object>{};
  final Map<Type, Object Function()> _factories = <Type, Object Function()>{};

  void registerSingleton<T extends Object>(T value) {
    _singletons[T] = value;
  }

  void registerLazySingleton<T extends Object>(T Function() builder) {
    _factories[T] = builder;
  }

  T get<T extends Object>() {
    final existing = _singletons[T];
    if (existing != null) return existing as T;

    final factory = _factories[T];
    if (factory != null) {
      final created = factory() as T;
      _singletons[T] = created;
      return created;
    }

    throw StateError('ServiceLocator: $T is not registered.');
  }

  T? maybeGet<T extends Object>() {
    final existing = _singletons[T];
    if (existing != null) return existing as T;
    final factory = _factories[T];
    if (factory != null) {
      final created = factory() as T;
      _singletons[T] = created;
      return created;
    }
    return null;
  }

  void reset() {
    _singletons.clear();
    _factories.clear();
  }
}

Future<void> configureDependencies({
  SharedPreferences? prefsOverride,
}) async {
  final sl = ServiceLocator.instance;
  sl.reset();

  final prefs = prefsOverride ?? await SharedPreferences.getInstance();
  final packageInfoService = PackageInfoService();
  await packageInfoService.init();

  final deviceInfoService = DeviceInfoService(prefs: prefs);
  final secureStorage = SecureStorageService();

  final apiClient = ApiClient(
    secureStorage: secureStorage,
    deviceInfoService: deviceInfoService,
    packageInfoService: packageInfoService,
  );

  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerSingleton<PackageInfoService>(packageInfoService);
  sl.registerSingleton<DeviceInfoService>(deviceInfoService);
  sl.registerSingleton<SecureStorageService>(secureStorage);
  sl.registerSingleton<ApiClient>(apiClient);
  sl.registerLazySingleton<LocationService>(() => GeolocatorLocationService());

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: AuthRemoteDataSourceImpl(apiClient: sl.get<ApiClient>()),
      secureStorage: sl.get<SecureStorageService>(),
      prefs: sl.get<SharedPreferences>(),
    ),
  );

  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(
      remoteDataSource:
          AttendanceRemoteDataSourceImpl(apiClient: sl.get<ApiClient>()),
    ),
  );

  sl.registerLazySingleton<HazardRemoteDataSource>(
    () => HazardRemoteDataSourceImpl(apiClient: sl.get<ApiClient>()),
  );

  sl.registerLazySingleton<HazardRepository>(
    () => HazardRepositoryImpl(
      remoteDataSource: sl.get<HazardRemoteDataSource>(),
    ),
  );

  sl.registerLazySingleton<SafetyRepository>(
    () => SafetyRepositoryImpl(
      remoteDataSource:
          SafetyRemoteDataSourceImpl(apiClient: sl.get<ApiClient>()),
    ),
  );

  sl.registerLazySingleton<LeaveRepository>(
    () => LeaveRepositoryImpl(
      remoteDataSource:
          LeaveRemoteDataSourceImpl(apiClient: sl.get<ApiClient>()),
    ),
  );
  sl.registerLazySingleton<LabourOnboardingRepository>(
    () => LabourOnboardingRepositoryImpl(
      remoteDataSource: LabourOnboardingRemoteDataSourceImpl(
        apiClient: sl.get<ApiClient>(),
      ),
    ),
  );
  sl.registerLazySingleton<LocalNotificationService>(
    () => LocalNotificationService(),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(
      remoteDataSource: NotificationsRemoteDataSourceImpl(
        apiClient: sl.get<ApiClient>(),
        secureStorage: sl.get<SecureStorageService>(),
      ),
    ),
  );
  sl.registerLazySingleton<TvtRepository>(
    () => TvtRepositoryImpl(
      remoteDataSource: TvtRemoteDataSourceImpl(
        apiClient: sl.get<ApiClient>(),
      ),
    ),
  );
  sl.registerLazySingleton<SafetyDocumentsRepository>(
    () => SafetyDocumentsRepositoryImpl(
      remoteDataSource: SafetyDocumentsRemoteDataSourceImpl(
        apiClient: sl.get<ApiClient>(),
      ),
    ),
  );
  sl.registerLazySingleton<MachineryRemoteDataSource>(
    () => MachineryRemoteDataSourceImpl(
      apiClient: sl.get<ApiClient>(),
    ),
  );
  sl.registerLazySingleton<MachineryOnboardingRepository>(
    () => MachineryOnboardingRepositoryImpl(
      remoteDataSource: sl.get<MachineryRemoteDataSource>(),
    ),
  );
  sl.registerLazySingleton<MachineryInspectionRemoteDataSource>(
    () => MachineryInspectionRemoteDataSourceImpl(
      apiClient: sl.get<ApiClient>(),
    ),
  );
  sl.registerLazySingleton<MachineryInspectionRepository>(
    () => MachineryInspectionRepositoryImpl(
      remoteDataSource: sl.get<MachineryInspectionRemoteDataSource>(),
    ),
  );
  sl.registerLazySingleton<MachineryBookingRemoteDataSource>(
    () => MachineryBookingRemoteDataSourceImpl(
      apiClient: sl.get<ApiClient>(),
    ),
  );
  sl.registerLazySingleton<MachineryBookingRepository>(
    () => MachineryBookingRepositoryImpl(
      remoteDataSource: sl.get<MachineryBookingRemoteDataSource>(),
    ),
  );
  sl.registerLazySingleton<MachineryOperatorRemoteDataSource>(
    () => MachineryOperatorRemoteDataSourceImpl(
      apiClient: sl.get<ApiClient>(),
    ),
  );
  sl.registerLazySingleton<MachineryOperatorRepository>(
    () => MachineryOperatorRepositoryImpl(
      remoteDataSource: sl.get<MachineryOperatorRemoteDataSource>(),
    ),
  );
  sl.registerLazySingleton<MachineryFuelRemoteDataSource>(
    () => MachineryFuelRemoteDataSourceImpl(
      apiClient: sl.get<ApiClient>(),
    ),
  );
  sl.registerLazySingleton<MachineryFuelRepository>(
    () => MachineryFuelRepositoryImpl(
      remoteDataSource: sl.get<MachineryFuelRemoteDataSource>(),
    ),
  );
  sl.registerLazySingleton<MachineryDashboardRemoteDataSource>(
    () => MachineryDashboardRemoteDataSourceImpl(
      apiClient: sl.get<ApiClient>(),
    ),
  );
  sl.registerLazySingleton<MachineryDashboardRepository>(
    () => MachineryDashboardRepositoryImpl(
      remoteDataSource: sl.get<MachineryDashboardRemoteDataSource>(),
    ),
  );
}
