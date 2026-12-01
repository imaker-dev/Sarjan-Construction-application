/// Centralized operation and permission key constants from FLUTTER-OPERATION-ACCESS-GUIDE.md.
abstract final class OperationKeys {
  // Project Reports & Dashboard
  static const String projectDashboardView = 'PROJECT_DASHBOARD_VIEW';
  static const String dailySiteReportView = 'DAILY_SITE_REPORT_VIEW';
  static const String dailySiteReportSubmit = 'DAILY_SITE_REPORT_SUBMIT';
  static const String projectProgressView = 'PROJECT_PROGRESS_VIEW';
  static const String projectProgressUpdate = 'PROJECT_PROGRESS_UPDATE';

  // Labour & Attendance
  static const String selfAttendancePunch = 'SELF_ATTENDANCE_PUNCH';
  static const String selfAttendanceView = 'SELF_ATTENDANCE_VIEW';
  static const String selfLeaveRequest = 'SELF_LEAVE_REQUEST';
  static const String selfLeaveView = 'SELF_LEAVE_VIEW';
  static const String siteAttendanceView = 'SITE_ATTENDANCE_VIEW';
  static const String labourAttendanceMark = 'LABOUR_ATTENDANCE_MARK';

  // Project Finance & Petty Cash
  static const String pettyCashRequestCreate = 'PETTY_CASH_REQUEST_CREATE';
  static const String pettyCashRequestSubmit = 'PETTY_CASH_REQUEST_SUBMIT';
  static const String pettyCashRequestView = 'PETTY_CASH_REQUEST_VIEW';
  static const String projectWalletView = 'PROJECT_WALLET_VIEW';

  // Safety & Quality
  static const String safetyDashboardView = 'SAFETY_DASHBOARD_VIEW';
  static const String safetyHazardReport = 'SAFETY_HAZARD_REPORT';
  static const String safetyIncidentReport = 'SAFETY_INCIDENT_REPORT';
  static const String qualityInspectionView = 'QUALITY_INSPECTION_VIEW';
  static const String qualityInspectionCreate = 'QUALITY_INSPECTION_CREATE';

  // Work Execution & Tasks
  static const String taskView = 'TASK_VIEW';
  static const String taskCreate = 'TASK_CREATE';
  static const String siteLogCreate = 'SITE_LOG_CREATE';
}

abstract final class PermissionKeys {
  static const String employeeRead = 'EMPLOYEE_READ';
  static const String employeeOnboard = 'EMPLOYEE_ONBOARD';
  static const String employeeManage = 'EMPLOYEE_MANAGE';
  static const String orgProjectRead = 'ORG_PROJECT_READ';
  static const String orgSiteRead = 'ORG_SITE_READ';
  static const String orgSiteCreate = 'ORG_SITE_CREATE';
  static const String orgSiteUpdate = 'ORG_SITE_UPDATE';
  static const String departmentRead = 'DEPARTMENT_READ';
  static const String departmentManage = 'DEPARTMENT_MANAGE';
  static const String operationRead = 'OPERATION_READ';
}
