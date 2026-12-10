import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/tvt/domain/models/tvt_models.dart';

class TvtState extends Equatable {
  final List<ScheduledTvtSession> sessions;
  final ScheduledTvtSession? selectedSession;
  final List<TvtRosterItem> roster;
  final TvtQrScanOutcome? lastQrOutcome;
  final String? statusFilter;
  final String? rosterStatusFilter;
  final bool isLoadingList;
  final bool isLoadingDetail;
  final bool isSubmittingAction;
  final bool isMarkingAttendance;
  final String? errorMessage;
  final String? successMessage;

  const TvtState({
    this.sessions = const [],
    this.selectedSession,
    this.roster = const [],
    this.lastQrOutcome,
    this.statusFilter,
    this.rosterStatusFilter,
    this.isLoadingList = false,
    this.isLoadingDetail = false,
    this.isSubmittingAction = false,
    this.isMarkingAttendance = false,
    this.errorMessage,
    this.successMessage,
  });

  TvtState copyWith({
    List<ScheduledTvtSession>? sessions,
    ScheduledTvtSession? selectedSession,
    List<TvtRosterItem>? roster,
    TvtQrScanOutcome? lastQrOutcome,
    bool clearLastQrOutcome = false,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? rosterStatusFilter,
    bool clearRosterStatusFilter = false,
    bool? isLoadingList,
    bool? isLoadingDetail,
    bool? isSubmittingAction,
    bool? isMarkingAttendance,
    String? errorMessage,
    String? successMessage,
  }) {
    return TvtState(
      sessions: sessions ?? this.sessions,
      selectedSession: selectedSession ?? this.selectedSession,
      roster: roster ?? this.roster,
      lastQrOutcome:
          clearLastQrOutcome ? null : (lastQrOutcome ?? this.lastQrOutcome),
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      rosterStatusFilter: clearRosterStatusFilter
          ? null
          : (rosterStatusFilter ?? this.rosterStatusFilter),
      isLoadingList: isLoadingList ?? this.isLoadingList,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      isSubmittingAction: isSubmittingAction ?? this.isSubmittingAction,
      isMarkingAttendance: isMarkingAttendance ?? this.isMarkingAttendance,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        sessions,
        selectedSession,
        roster,
        lastQrOutcome,
        statusFilter,
        rosterStatusFilter,
        isLoadingList,
        isLoadingDetail,
        isSubmittingAction,
        isMarkingAttendance,
        errorMessage,
        successMessage,
      ];
}
