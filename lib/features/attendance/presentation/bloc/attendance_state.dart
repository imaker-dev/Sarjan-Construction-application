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
  final List<AttendanceSession> sessions;
  final DailySummary? dailySummary;
  final List<TvtSession> tvtSessions;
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
    this.sessions = const [],
    this.dailySummary,
    this.tvtSessions = const [],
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
    List<AttendanceSession>? sessions,
    DailySummary? dailySummary,
    List<TvtSession>? tvtSessions,
    String? errorMessage,
    String? successMessage,
    bool clearActiveSession = false,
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
      sessions: sessions ?? this.sessions,
      dailySummary: dailySummary ?? this.dailySummary,
      tvtSessions: tvtSessions ?? this.tvtSessions,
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
        sessions,
        dailySummary,
        tvtSessions,
        errorMessage,
        successMessage,
      ];
}
