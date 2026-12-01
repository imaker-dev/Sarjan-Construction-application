import 'package:sarjan_construction/core/config/app_flavor.dart';

/// Centralized file for managing environment base URLs and API endpoints.
class AppUrls {
  AppUrls._();

  // ===========================================================================
  // 1. ENVIRONMENT BASE URLS
  // ===========================================================================

  static const String devBaseUrl = 'https://cricket-compatible-hour-relying.trycloudflare.com/api/v1';
  static const String stagingBaseUrl =
      'https://staging-api.sarjanconstruction.com/v1';
  static const String prodBaseUrl = 'https://api.sarjanconstruction.com/v1';

  static String get baseUrl => AppConfig.instance.apiBaseUrl;

  // ===========================================================================
  // 2. API ENDPOINTS
  // ===========================================================================

  // Authentication & Session
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String changePassword = '/auth/change-password';
  static const String userProfile = '/auth/me';

  // External Links (Policies, Support, Website)
  static const String privacyPolicy = 'https://sarjanconstruction.com/privacy';
  static const String termsOfService = 'https://sarjanconstruction.com/terms';
  static const String supportHelpdesk =
      'https://sarjanconstruction.com/support';
}
