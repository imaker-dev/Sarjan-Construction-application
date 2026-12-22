import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';

class AttendanceState extends Equatable {
  final bool isLoading;
  final bool isLoadingSites;
  final bool hasLoaded;
  final bool isSubmitting;
  final bool isLoadingMore;
  final bool hasMoreSessions;
  final String? selectedSiteId;
  final String? selectedHeadOfficeId;
  final List<SiteOption> availableSites;
  final AttendancePolicy? effectivePolicy;
  final AttendanceSession? activeSession;
  final AttendanceSession? lastCompletedSession;
  final List<AttendanceActivityItem> activityLog;
  final WeeklyProgress? weeklyProgress;
  final bool isDelayedClockIn;
  final DateTime? scheduledClockInAt;
  final int? targetWorkDurationMins;
  final List<AttendanceSession> sessions;
  final DailySummary? dailySummary;
  final List<TvtSession> tvtSessions;
  final MusterRollResponse? musterRoll;
  final List<LeaveRequestItem> approvedLeaves;
  final bool isLoadingMusterRoll;
  final AttendanceSession? selectedSessionDetail;
  final bool isLoadingSessionDetail;
  final String? errorMessage;
  final String? successMessage;

  const AttendanceState({
    this.isLoading = false,
    this.isLoadingSites = false,
    this.hasLoaded = false,
    this.isSubmitting = false,
    this.isLoadingMore = false,
    this.hasMoreSessions = true,
    this.selectedSiteId,
    this.selectedHeadOfficeId,
    this.availableSites = const [],
    this.effectivePolicy,
    this.activeSession,
    this.lastCompletedSession,
    this.activityLog = const [],
    this.weeklyProgress,
    this.isDelayedClockIn = false,
    this.scheduledClockInAt,
    this.targetWorkDurationMins,
    this.sessions = const [],
    this.dailySummary,
    this.tvtSessions = const [],
    this.musterRoll,
    this.approvedLeaves = const [],
    this.isLoadingMusterRoll = false,
    this.selectedSessionDetail,
    this.isLoadingSessionDetail = false,
    this.errorMessage,
    this.successMessage,
  });

  AttendanceState copyWith({
    bool? isLoading,
    bool? isLoadingSites,
    bool? hasLoaded,
    bool? isSubmitting,
    bool? isLoadingMore,
    bool? hasMoreSessions,
    String? selectedSiteId,
    String? selectedHeadOfficeId,
    List<SiteOption>? availableSites,
    AttendancePolicy? effectivePolicy,
    AttendanceSession? activeSession,
    AttendanceSession? lastCompletedSession,
    List<AttendanceActivityItem>? activityLog,
    WeeklyProgress? weeklyProgress,
    bool? isDelayedClockIn,
    DateTime? scheduledClockInAt,
    int? targetWorkDurationMins,
    List<AttendanceSession>? sessions,
    DailySummary? dailySummary,
    List<TvtSession>? tvtSessions,
    MusterRollResponse? musterRoll,
    List<LeaveRequestItem>? approvedLeaves,
    bool? isLoadingMusterRoll,
    AttendanceSession? selectedSessionDetail,
    bool? isLoadingSessionDetail,
    String? errorMessage,
    String? successMessage,
    bool clearActiveSession = false,
    bool clearSelectedSessionDetail = false,
    bool clearSiteId = false,
    bool clearHeadOfficeId = false,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingSites: isLoadingSites ?? this.isLoadingSites,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMoreSessions: hasMoreSessions ?? this.hasMoreSessions,
      selectedSiteId:
          clearSiteId ? null : (selectedSiteId ?? this.selectedSiteId),
      selectedHeadOfficeId: clearHeadOfficeId
          ? null
          : (selectedHeadOfficeId ?? this.selectedHeadOfficeId),
      availableSites: availableSites ?? this.availableSites,
      effectivePolicy: effectivePolicy ?? this.effectivePolicy,
      activeSession:
          clearActiveSession ? null : (activeSession ?? this.activeSession),
      lastCompletedSession: lastCompletedSession ?? this.lastCompletedSession,
      activityLog: activityLog ?? this.activityLog,
      weeklyProgress: weeklyProgress ?? this.weeklyProgress,
      isDelayedClockIn: isDelayedClockIn ?? this.isDelayedClockIn,
      scheduledClockInAt: scheduledClockInAt ?? this.scheduledClockInAt,
      targetWorkDurationMins:
          targetWorkDurationMins ?? this.targetWorkDurationMins,
      sessions: sessions ?? this.sessions,
      dailySummary: dailySummary ?? this.dailySummary,
      tvtSessions: tvtSessions ?? this.tvtSessions,
      musterRoll: musterRoll ?? this.musterRoll,
      approvedLeaves: approvedLeaves ?? this.approvedLeaves,
      isLoadingMusterRoll: isLoadingMusterRoll ?? this.isLoadingMusterRoll,
      selectedSessionDetail: clearSelectedSessionDetail
          ? null
          : (selectedSessionDetail ?? this.selectedSessionDetail),
      isLoadingSessionDetail:
          isLoadingSessionDetail ?? this.isLoadingSessionDetail,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isLoadingSites,
        hasLoaded,
        isSubmitting,
        isLoadingMore,
        hasMoreSessions,
        selectedSiteId,
        selectedHeadOfficeId,
        availableSites,
        effectivePolicy,
        activeSession,
        lastCompletedSession,
        activityLog,
        weeklyProgress,
        isDelayedClockIn,
        scheduledClockInAt,
        targetWorkDurationMins,
        sessions,
        dailySummary,
        tvtSessions,
        musterRoll,
        approvedLeaves,
        isLoadingMusterRoll,
        selectedSessionDetail,
        isLoadingSessionDetail,
        errorMessage,
        successMessage,
      ];
}
