import 'package:sarjan_construction/core/config/app_flavor.dart';

class AppUrls {
  AppUrls._();

  static const String devBaseUrl =
      'https://erp-backend-dev.imaker.in/api/v1';

  static const String stagingBaseUrl =
      'https://erp-backend-dev.imaker.in/api/v1';

  static const String prodBaseUrl =
      'https://erp-backend-dev.imaker.in/api/v1';

  static String get baseUrl => AppConfig.instance.apiBaseUrl;

  static const String login = '/auth/login';
  static const String logout = '/x/logout';
  static const String refreshToken = '/auth/refresh';
  static const String changePassword = '/auth/change-password';
  static const String userProfile = '/auth/me';
  static const String myDocuments = '/me/documents';

  static const String mfaVerify = '/auth/mfa/verify';
  static const String mfaSendOtp = '/auth/mfa/send-otp';
  static const String mfaStatus = '/auth/mfa/status';
  static const String mfaSetup = '/auth/mfa/setup';
  static const String mfaEnable = '/auth/mfa/enable';
  static const String mfaDisable = '/auth/mfa/disable';

  static const String claimVerify = '/auth/claim/verify';
  static const String claimAccept = '/auth/claim';

  static const String sites = '/org/sites';
  static const String projects = '/org/projects';
  static const String employees = '/employees';
  static const String safetyRecords = '/safety/records';
  static const String safetyRecordTypes = '/safety/record-types';
  static const String safetyRecordTypesSubmittable =
      '/safety/record-types/submittable';
  static const String departments = '/departments';
  static const String labours = '/labours';
  static const String laboursLookup = '/labours/lookup';
  static const String labourContractors = '/labour-contractors';
  static const String labourScan = '/labour/scan';

  static const String attendanceEffectivePolicy =
      '/attendance/policies/effective';
  static const String attendanceTvt = '/attendance/tvt';
  static const String tvtSessions = '/tvt/sessions';
  static const String attendancePunchIn = '/attendance/punch-in';
  static const String attendancePunchOut = '/attendance/punch-out';
  static const String attendanceBreaksStart = '/attendance/breaks/start';
  static const String attendanceBreaksEnd = '/attendance/breaks/end';
  static const String attendanceActiveSession = '/attendance/sessions/active';
  static const String attendanceSessions = '/attendance/sessions';
  static const String attendanceDailySummary = '/attendance/daily-summary';
  static const String attendanceDailyReports = '/attendance/daily-reports';
  static const String attendanceMusterRoll = '/attendance/muster-roll';
  static const String leaveRequests = '/leave/requests';
  static const String leaveBalances = '/leave/balances';
  static const String leaveEffectivePolicy = '/leave/policies/effective';
  static const String leaveTypes = '/leave/types';
  static const String notifications = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationsTicket = '/notifications/ticket';
  static const String notificationsStream = '/notifications/stream';

  static const String safetyHazards = '/safety/hazards';
  static const String safetyIncidents = '/safety/incidents';
  static const String safetyDashboardOverview = '/safety/dashboard/overview';
  static const String safetyDashboardWorkforce = '/safety/dashboard/workforce';
  static const String safetyDashboardLabour = '/safety/dashboard/labour';
  static const String safetyDashboardTvt = '/safety/dashboard/tvt';
  static const String safetyDashboardHazards = '/safety/dashboard/hazards';
  static const String safetyDashboardRecords = '/safety/dashboard/records';
  static const String safetyDashboardDocuments = '/safety/dashboard/documents';
  static const String safetyDashboardInspections =
      '/safety/dashboard/inspections';
  static const String safetyDashboardActions = '/safety/dashboard/actions';
  static const String safetyDashboardActivity = '/safety/dashboard/activity';
  static const String safetyDashboardUpcoming = '/safety/dashboard/upcoming';
  static const String safetyDashboardFilterOptions =
      '/safety/dashboard/filter-options';
  static const String mediaUpload = '/media/upload';

  static const String machines = '/machines';
  static const String machinesAvailability = '/machines/availability';
  static const String machinesScan = '/machines/scan';
  static const String machinesLookup = '/machines/lookup';
  static const String machineCategories = '/machinery-categories';
  static const String machineryProviders = '/machinery-providers';
  static const String machineDocumentTypes = '/machinery-document-types';
  static const String machineryInspection = '/machinery/inspection';
  static const String machineryRequests = '/machinery-requests';
  static const String machineryRequestsInbox = '/machinery-requests/inbox';
  static const String machineryAllocations = '/machinery-allocations';
  static const String machineryCompletionReviews =
      '/machinery-completion-reviews';
  static const String machineryOperators = '/machinery-operators';
  static const String machineryFuel = '/machinery/fuel';
  static const String machineryScheduleSearch = '/machinery/schedule/search';
  static const String machineryScheduleWeek = '/machinery/schedule/week';
  static const String machineryDashboardOverview =
      '/machinery/dashboard/overview';
  static const String machineryDashboardFleet = '/machinery/dashboard/fleet';
  static const String machineryDashboardFleetMachines =
      '/machinery/dashboard/fleet/machines';
  static const String machineryDashboardBookings =
      '/machinery/dashboard/bookings';
  static const String machineryDashboardOperators =
      '/machinery/dashboard/operators';
  static const String machineryDashboardInspections =
      '/machinery/dashboard/inspections';
  static const String machineryDashboardFuel = '/machinery/dashboard/fuel';
  static const String machineryDashboardActionRequired =
      '/machinery/dashboard/action-required';
  static const String machineryDashboardActivity =
      '/machinery/dashboard/activity';
  static const String machineryDashboardFilters =
      '/machinery/dashboard/filters';

  static const String privacyPolicy = 'https://sarjanconstruction.com/privacy';
  static const String termsOfService = 'https://sarjanconstruction.com/terms';
  static const String supportHelpdesk =
      'https://sarjanconstruction.com/support';
}
