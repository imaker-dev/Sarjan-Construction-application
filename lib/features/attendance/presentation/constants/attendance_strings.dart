class AttendanceStrings {
  AttendanceStrings._();

  static const String attendanceAndTime = 'Attendance & Time';
  static const String dailySiteReports = 'Daily Site Reports';

  static const String tabPunch = 'Punch';
  static const String tabHistory = 'History';
  static const String tabSummary = 'Summary';
  static const String tabSafetyTalk = 'Safety Talk';

  static const String punchIn = 'Punch In';
  static const String punchOut = 'Punch Out';
  static const String startBreak = 'Start Break';
  static const String endBreak = 'End Break';
  static const String loadMore = 'Load More';
  static const String regularizeSession = 'Regularize Session';
  static const String remarksRequiredLabel = 'Remarks (required)';
  static const String remarksCorrectionHint =
      'Reason for correction (min 3 chars)';
  static const String cancel = 'Cancel';
  static const String submit = 'Submit';
  static const String noAttendanceSessions = 'No attendance sessions found.';
  static const String selectSiteFirst =
      'Select a site on the Punch tab first.';
  static const String tapRefreshSummary =
      'Tap Refresh Summary to load today’s site stats.';
  static String refreshSummary(String date) => 'Refresh Summary ($date)';

  static const String recordSafetyTalk = 'Record Safety Talk (TVT)';
  static const String safetyTopicLabel = 'Safety Topic';
  static const String safetyTopicHint =
      'e.g. Working at heights — harness check';
  static const String remarksOptionalLabel = 'Remarks (optional)';
  static const String create = 'Create';
  static const String loadTvts = 'Load TVTs';
  static const String newTvt = 'New TVT';
  static const String noTvtBriefings = 'No TVT briefings loaded for today.';

  static const String rejectDailyReport = 'Reject Daily Report';
  static const String rejectionReasonLabel = 'Rejection Reason';
  static const String rejectionReasonHint = 'e.g. Headcount mismatch';
  static const String reasonRequiredError = 'Reason required';
  static const String reject = 'Reject';
  static const String editDraftDsr = 'Edit Draft DSR';
  static const String workProgressNotesLabel = 'Work Progress Notes';
  static const String siteObstaclesRemarksLabel = 'Site Obstacles Remarks';
  static const String save = 'Save';
  static const String noDailyReportsFound = 'No daily site reports found.';
  static const String edit = 'Edit';
  static const String approve = 'Approve';
  static const String lock = 'Lock';
  static String calculateTodaysDsr(String date) =>
      'Calculate Today’s DSR ($date)';

  static const String weeklyProgressTitle = 'Weekly Progress';
  static const String todaysActivityLogTitle = 'Today’s Activity Log';
  static const String monthlyCalendarTitle = 'Monthly Attendance Calendar';
  static const String sessionDetailsTitle = 'Session Details';
  static const String noSessionForDay = 'No attendance session recorded for this day.';
  static const String delayedClockInBadge = 'Delayed Clock-In';
  static const String earlyLeaveBadge = 'Early Leave';
  static const String lateBadge = 'Late';
  static const String overtimeBadge = 'OT';
  static const String statusPresent = 'Present';
  static const String statusLeave = 'Leave';
  static const String statusHoliday = 'Holiday';
  static const String statusWeeklyOff = 'Off';
  static const String statusAbsent = 'Absent';
}
