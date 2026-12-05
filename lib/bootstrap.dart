import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/app.dart';
import 'package:sarjan_construction/core/config/app_flavor.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/utils/app_bloc_observer.dart';
import 'package:sarjan_construction/features/notifications/data/services/background_notification_sync.dart';

Future<void> bootstrap({required Flavor flavor}) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      debugPrint('[FlutterError] ${details.exceptionAsString()}');
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      debugPrint('[PlatformError] $error\n$stack');
    }
    return true;
  };

  final appConfig = switch (flavor) {
    Flavor.dev => const AppConfig(
        flavor: Flavor.dev,
        appTitle: 'Sarjan Construction (Dev)',
        apiBaseUrl: AppUrls.devBaseUrl,
        enableLogging: true,
      ),
    Flavor.staging => const AppConfig(
        flavor: Flavor.staging,
        appTitle: 'Sarjan Construction (Staging)',
        apiBaseUrl: AppUrls.stagingBaseUrl,
        enableLogging: true,
      ),
    Flavor.prod => const AppConfig(
        flavor: Flavor.prod,
        appTitle: 'Sarjan Construction',
        apiBaseUrl: AppUrls.prodBaseUrl,
        enableLogging: false,
      ),
  };
  AppConfig.initialize(appConfig);

  await configureDependencies();
  await BackgroundNotificationSync.initialize(
    apiBaseUrl: appConfig.apiBaseUrl,
  );
  Bloc.observer = AppBlocObserver();

  runApp(const SarjanApp());
}
