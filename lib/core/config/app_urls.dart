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

  // MFA
  static const String mfaVerify = '/auth/mfa/verify';
  static const String mfaSendOtp = '/auth/mfa/send-otp';
  static const String mfaStatus = '/auth/mfa/status';
  static const String mfaSetup = '/auth/mfa/setup';
  static const String mfaEnable = '/auth/mfa/enable';
  static const String mfaDisable = '/auth/mfa/disable';

  // Employee Invitation Claim
  static const String claimVerify = '/auth/claim/verify';
  static const String claimAccept = '/auth/claim';

  // Organization
  static const String sites = '/org/sites';

  // Attendance & Daily Site Reports
  static const String attendanceEffectivePolicy =
      '/attendance/policies/effective';
  static const String attendanceTvt = '/attendance/tvt';
  static const String attendancePunchIn = '/attendance/punch-in';
  static const String attendancePunchOut = '/attendance/punch-out';
  static const String attendanceBreaksStart = '/attendance/breaks/start';
  static const String attendanceBreaksEnd = '/attendance/breaks/end';
  static const String attendanceActiveSession = '/attendance/sessions/active';
  static const String attendanceSessions = '/attendance/sessions';
  static const String attendanceDailySummary = '/attendance/daily-summary';
  static const String attendanceDailyReports = '/attendance/daily-reports';

  // External Links (Policies, Support, Website)
  static const String privacyPolicy = 'https://sarjanconstruction.com/privacy';
  static const String termsOfService = 'https://sarjanconstruction.com/terms';
  static const String supportHelpdesk =
      'https://sarjanconstruction.com/support';
}
