abstract final class OperationKeys {
  static const String projectDashboardView = 'PROJECT_DASHBOARD_VIEW';
  static const String dailySiteReportView = 'DAILY_SITE_REPORT_VIEW';
  static const String dailySiteReportSubmit = 'DAILY_SITE_REPORT_SUBMIT';
  static const String projectProgressView = 'PROJECT_PROGRESS_VIEW';
  static const String projectProgressUpdate = 'PROJECT_PROGRESS_UPDATE';

  static const String selfAttendancePunch = 'SELF_ATTENDANCE_PUNCH';
  static const String selfAttendanceView = 'SELF_ATTENDANCE_VIEW';
  static const String selfLeaveRequest = 'SELF_LEAVE_REQUEST';
  static const String selfLeaveView = 'SELF_LEAVE_VIEW';
  static const String siteAttendanceView = 'SITE_ATTENDANCE_VIEW';
  static const String labourAttendanceMark = 'LABOUR_ATTENDANCE_MARK';

  static const String pettyCashRequestCreate = 'PETTY_CASH_REQUEST_CREATE';
  static const String pettyCashRequestSubmit = 'PETTY_CASH_REQUEST_SUBMIT';
  static const String pettyCashRequestView = 'PETTY_CASH_REQUEST_VIEW';
  static const String projectWalletView = 'PROJECT_WALLET_VIEW';

  static const String safetyDashboardView = 'SAFETY_DASHBOARD_VIEW';
  static const String safetyHazardReport = 'SAFETY_HAZARD_REPORT';
  static const String safetyIncidentReport = 'SAFETY_INCIDENT_REPORT';
  static const String safetyNearMissReport = 'SAFETY_NEAR_MISS_REPORT';
  static const String safetyIncidentInvestigate = 'SAFETY_INCIDENT_INVESTIGATE';
  static const String safetyIncidentReview = 'SAFETY_INCIDENT_REVIEW';
  static const String safetyIncidentClose = 'SAFETY_INCIDENT_CLOSE';
  static const String safetyReportView = 'SAFETY_REPORT_VIEW';
  static const String projectSafetyReportView = 'PROJECT_SAFETY_REPORT_VIEW';
  static const String qualityInspectionView = 'QUALITY_INSPECTION_VIEW';
  static const String qualityInspectionCreate = 'QUALITY_INSPECTION_CREATE';

  static const String taskView = 'TASK_VIEW';
  static const String taskCreate = 'TASK_CREATE';
  static const String siteLogCreate = 'SITE_LOG_CREATE';

  static const String employeeDirectoryView = 'EMPLOYEE_DIRECTORY_VIEW';
  static const String labourRecordCreate = 'LABOUR_RECORD_CREATE';
  static const String labourProjectAssign = 'LABOUR_PROJECT_ASSIGN';
  static const String labourContractorLink = 'LABOUR_CONTRACTOR_LINK';
  static const String labourContractorManage = 'LABOUR_CONTRACTOR_MANAGE';
  static const String labourCardIssue = 'LABOUR_CARD_ISSUE';
  static const String labourQrScan = 'LABOUR_QR_SCAN';
  static const String employeeProfileUpdate = 'EMPLOYEE_PROFILE_UPDATE';
  static const String labourSensitiveView = 'LABOUR_SENSITIVE_VIEW';
  static const String documentUpload = 'DOCUMENT_UPLOAD';
  static const String documentRead = 'DOCUMENT_READ';
  static const String documentLink = 'DOCUMENT_LINK';
  static const String documentReview = 'DOCUMENT_REVIEW';

  static const String machineryAssetRegister = 'MACHINERY_ASSET_REGISTER';
  static const String machineryAssetActivate = 'MACHINERY_ASSET_ACTIVATE';
  static const String machineryAssetDeactivate = 'MACHINERY_ASSET_DEACTIVATE';
  static const String machineryQrGenerate = 'MACHINERY_QR_GENERATE';
  static const String machineryQrPrint = 'MACHINERY_QR_PRINT';
  static const String machineryQrReissue = 'MACHINERY_QR_REISSUE';
  static const String machineryQrRevoke = 'MACHINERY_QR_REVOKE';
  static const String machineryQrScan = 'MACHINERY_QR_SCAN';
  static const String machineryRequestReview = 'MACHINERY_REQUEST_REVIEW';
  static const String machineryAllocationApprove =
      'MACHINERY_ALLOCATION_APPROVE';
  static const String machineryAllocationReject = 'MACHINERY_ALLOCATION_REJECT';
  static const String machineryArrivalConfirm = 'MACHINERY_ARRIVAL_CONFIRM';
  static const String machineryOperationStart = 'MACHINERY_OPERATION_START';
  static const String machineryOperationExtensionApprove =
      'MACHINERY_OPERATION_EXTENSION_APPROVE';
  static const String machineryOperatorRegister = 'MACHINERY_OPERATOR_REGISTER';
  static const String machineryOperatorView = 'MACHINERY_OPERATOR_VIEW';
  static const String machineryOperatorUpdate = 'MACHINERY_OPERATOR_UPDATE';
  static const String machineryOperatorHistoryView =
      'MACHINERY_OPERATOR_HISTORY_VIEW';
  static const String machineryOperatorSensitiveDocumentView =
      'MACHINERY_OPERATOR_SENSITIVE_DOCUMENT_VIEW';
  static const String machineryOperatorSiteSuspend =
      'MACHINERY_OPERATOR_SITE_SUSPEND';
  static const String machineryOperatorSiteReinstate =
      'MACHINERY_OPERATOR_SITE_REINSTATE';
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
  static const String machineryMachineCreate = 'MACHINERY_MACHINE_CREATE';
  static const String machineryMachineRead = 'MACHINERY_MACHINE_READ';
}
