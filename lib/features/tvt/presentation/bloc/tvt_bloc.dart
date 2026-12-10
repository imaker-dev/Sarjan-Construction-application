import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/tvt/domain/models/tvt_models.dart';
import 'package:sarjan_construction/features/tvt/domain/repositories/tvt_repository.dart';
import 'package:sarjan_construction/features/tvt/presentation/bloc/tvt_event.dart';
import 'package:sarjan_construction/features/tvt/presentation/bloc/tvt_state.dart';
import 'package:uuid/uuid.dart';

class TvtBloc extends Bloc<TvtEvent, TvtState> {
  TvtBloc({TvtRepository? repository})
      : _repository = repository,
        super(const TvtState()) {
    on<LoadTvtSessionsListEvent>(_onLoadList);
    on<LoadTvtSessionDetailEvent>(_onLoadDetail);
    on<StartTvtSessionEvent>(_onStartSession);
    on<CloseTvtSessionEvent>(_onCloseSession);
    on<MarkTvtManualBatchEvent>(_onMarkManualBatch);
    on<ScanTvtQrEvent>(_onScanQr);
    on<ClearTvtMessagesEvent>(_onClearMessages);
  }

  final TvtRepository? _repository;

  Future<void> _onLoadList(
    LoadTvtSessionsListEvent event,
    Emitter<TvtState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    emit(state.copyWith(
      isLoadingList: true,
      statusFilter: event.status,
      clearStatusFilter: event.status == null || event.status == 'All',
    ));
    try {
      final res = await repo.listSessions(
        siteId: event.siteId,
        status: (event.status == null || event.status == 'All')
            ? null
            : event.status,
        dateFrom: event.dateFrom,
        dateTo: event.dateTo,
      );
      emit(state.copyWith(
        sessions: res.items,
        isLoadingList: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingList: false,
        errorMessage: '$e',
      ));
    }
  }

  Future<void> _onLoadDetail(
    LoadTvtSessionDetailEvent event,
    Emitter<TvtState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    final rosterFilter = event.rosterStatusFilter == 'All'
        ? null
        : (event.rosterStatusFilter ?? state.rosterStatusFilter);
    emit(state.copyWith(
      isLoadingDetail: true,
      rosterStatusFilter: event.rosterStatusFilter,
      clearRosterStatusFilter: event.rosterStatusFilter == 'All',
    ));
    try {
      final detail = await repo.getSessionDetail(event.sessionId);
      final rosterRes = await repo.getSessionRoster(
        event.sessionId,
        status: rosterFilter,
      );
      final updatedSessions = state.sessions
          .map((s) => s.id == detail.id ? detail : s)
          .toList();
      emit(state.copyWith(
        sessions: updatedSessions,
        selectedSession: detail,
        roster: rosterRes.items,
        isLoadingDetail: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingDetail: false,
        errorMessage: '$e',
      ));
    }
  }

  Future<void> _refreshSessionAfterAction(
    TvtRepository repo,
    String sessionId,
    Emitter<TvtState> emit, {
    String? successMessage,
    TvtQrScanOutcome? qrOutcome,
  }) async {
    final detail = await repo.getSessionDetail(sessionId);
    final rosterRes = await repo.getSessionRoster(
      sessionId,
      status: state.rosterStatusFilter,
    );
    final updatedSessions = state.sessions
        .map((s) => s.id == detail.id ? detail : s)
        .toList();
    emit(state.copyWith(
      sessions: updatedSessions,
      selectedSession: detail,
      roster: rosterRes.items,
      lastQrOutcome: qrOutcome,
      isSubmittingAction: false,
      isMarkingAttendance: false,
      successMessage: successMessage,
    ));
  }

  Future<void> _onStartSession(
    StartTvtSessionEvent event,
    Emitter<TvtState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    emit(state.copyWith(isSubmittingAction: true));
    try {
      await repo.startSession(
        event.sessionId,
        expectedVersion: event.expectedVersion,
      );
      await _refreshSessionAfterAction(
        repo,
        event.sessionId,
        emit,
        successMessage: 'TVT session started.',
      );
    } catch (e) {
      emit(state.copyWith(
        isSubmittingAction: false,
        errorMessage: '$e',
      ));
    }
  }

  Future<void> _onCloseSession(
    CloseTvtSessionEvent event,
    Emitter<TvtState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    emit(state.copyWith(isSubmittingAction: true));
    try {
      await repo.closeSession(
        event.sessionId,
        expectedVersion: event.expectedVersion,
      );
      await _refreshSessionAfterAction(
        repo,
        event.sessionId,
        emit,
        successMessage: 'TVT session closed.',
      );
    } catch (e) {
      emit(state.copyWith(
        isSubmittingAction: false,
        errorMessage: '$e',
      ));
    }
  }

  Future<void> _onMarkManualBatch(
    MarkTvtManualBatchEvent event,
    Emitter<TvtState> emit,
  ) async {
    final repo = _repository;
    if (repo == null || event.employeeIds.isEmpty) return;
    emit(state.copyWith(isMarkingAttendance: true));
    try {
      final results = await repo.markManualAttendance(
        event.sessionId,
        employeeIds: event.employeeIds,
        idempotencyKey: const Uuid().v4(),
      );
      await _refreshSessionAfterAction(
        repo,
        event.sessionId,
        emit,
        successMessage: 'Marked ${results.length} worker(s) present.',
      );
    } catch (e) {
      emit(state.copyWith(
        isMarkingAttendance: false,
        errorMessage: '$e',
      ));
    }
  }

  Future<void> _onScanQr(
    ScanTvtQrEvent event,
    Emitter<TvtState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    emit(state.copyWith(isMarkingAttendance: true, clearLastQrOutcome: true));
    try {
      final outcome = await repo.scanQrAttendance(
        event.sessionId,
        qrValue: event.qrValue,
        idempotencyKey: const Uuid().v4(),
      );
      final name = outcome.displayName ?? outcome.employeeCode ?? 'Worker';
      final msg = outcome.outcome == 'ALREADY_MARKED'
          ? '$name already marked present.'
          : outcome.outcome == 'WALK_IN_MARKED'
              ? '$name marked present (Walk-in).'
              : '$name marked present.';
      await _refreshSessionAfterAction(
        repo,
        event.sessionId,
        emit,
        qrOutcome: outcome,
        successMessage: msg,
      );
    } catch (e) {
      emit(state.copyWith(
        isMarkingAttendance: false,
        errorMessage: '$e',
      ));
    }
  }

  void _onClearMessages(
    ClearTvtMessagesEvent event,
    Emitter<TvtState> emit,
  ) {
    emit(state.copyWith(errorMessage: null, successMessage: null));
  }
}
