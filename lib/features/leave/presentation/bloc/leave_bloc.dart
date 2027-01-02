import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';
import 'package:sarjan_construction/features/leave/presentation/bloc/leave_event.dart';
import 'package:sarjan_construction/features/leave/presentation/bloc/leave_state.dart';

class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  final LeaveRepository _repository;
  String? _lastEmployeeId;

  LeaveBloc({required LeaveRepository repository})
      : _repository = repository,
        super(LeaveState.initial()) {
    on<LoadLeaveDataRequested>(_onLoadLeaveData);
    on<ApplyLeaveRequested>(_onApplyLeave);
    on<CancelLeaveRequested>(_onCancelLeave);
    on<ResubmitLeaveRequested>(_onResubmitLeave);
  }

  String _formatError(Object e) {
    if (e is ServerException) {
      if (e.message.isNotEmpty) return e.message;
      return switch (e.errorCode) {
        'LEAVE_PERIOD_BOUNDARY' =>
          'Leave window crosses a policy boundary. Split the request.',
        'LEAVE_DATE_CONFLICT' =>
          'You already have a leave request overlapping these dates.',
        'LEAVE_NOTICE_INSUFFICIENT' =>
          'Insufficient advance notice for this leave type.',
        'MAX_CONSECUTIVE_DAYS_EXCEEDED' =>
          'Exceeds maximum consecutive days allowed.',
        'LEAVE_DOCUMENT_REQUIRED' =>
          'Supporting document is required for this duration.',
        'INSUFFICIENT_LEAVE_BALANCE' => 'Insufficient leave balance.',
        'NO_EFFECTIVE_LEAVE_POLICY' =>
          'No active leave policy configured for your scope.',
        _ => e.message,
      };
    }
    if (e is ForbiddenException) return e.message;
    if (e is UnauthorizedException) return e.message;
    if (e is NetworkException) return e.message;
    return 'Something went wrong. Try again.';
  }

  Future<void> _onLoadLeaveData(
    LoadLeaveDataRequested event,
    Emitter<LeaveState> emit,
  ) async {
    _lastEmployeeId = event.employeeId ?? _lastEmployeeId;
    final year = event.year ?? state.selectedYear;
    final hasCachedData =
        state.requests.isNotEmpty || state.balances.isNotEmpty;
    final filterChanged = event.statusFilter != state.statusFilter ||
        year != state.selectedYear;
    emit(state.copyWith(
      isLoading: !hasCachedData || filterChanged,
      statusFilter: event.statusFilter,
      clearStatusFilter: event.statusFilter == null,
      selectedYear: year,
    ));
    try {
      final requestsFuture = _repository.listRequests(
        employeeId: _lastEmployeeId,
        status: event.statusFilter,
        limit: 50,
      );
      final balancesFuture = _repository.getBalances(
        employeeId: _lastEmployeeId,
        year: year,
      );
      final typesFuture = _repository
          .getLeaveTypes(status: 'ACTIVE')
          .catchError((_) => state.leaveTypes);
      final requests = await requestsFuture;
      final balances = await balancesFuture;
      final leaveTypes = await typesFuture;
      emit(state.copyWith(
        isLoading: false,
        requests: requests,
        balances: balances,
        leaveTypes: leaveTypes,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onApplyLeave(
    ApplyLeaveRequested event,
    Emitter<LeaveState> emit,
  ) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true));
    try {
      final created = await _repository.applyLeave(
        leaveType: event.leaveType,
        startDate: event.startDate,
        endDate: event.endDate,
        reason: event.reason,
        isHalfDay: event.isHalfDay,
        halfDayPortion: event.halfDayPortion,
        documentId: event.documentId,
      );
      final balances = await _repository.getBalances(
        employeeId: _lastEmployeeId,
        year: state.selectedYear,
      );
      emit(state.copyWith(
        isSubmitting: false,
        requests: [created, ...state.requests.where((r) => r.id != created.id)],
        balances: balances,
        successMessage: 'Leave request submitted.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onCancelLeave(
    CancelLeaveRequested event,
    Emitter<LeaveState> emit,
  ) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.cancelRequest(
        id: event.requestId,
        reason: event.reason,
        expectedVersion: event.expectedVersion,
      );
      final balances = await _repository.getBalances(
        employeeId: _lastEmployeeId,
        year: state.selectedYear,
      );
      emit(state.copyWith(
        isSubmitting: false,
        requests: state.requests
            .map((r) => r.id == updated.id ? updated : r)
            .toList(),
        balances: balances,
        successMessage: 'Leave request cancelled.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _onResubmitLeave(
    ResubmitLeaveRequested event,
    Emitter<LeaveState> emit,
  ) async {
    if (state.isSubmitting) return;
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.resubmitRequest(
        id: event.requestId,
        startDate: event.startDate,
        endDate: event.endDate,
        reason: event.reason,
        expectedVersion: event.expectedVersion,
      );
      final balances = await _repository.getBalances(
        employeeId: _lastEmployeeId,
        year: state.selectedYear,
      );
      emit(state.copyWith(
        isSubmitting: false,
        requests: state.requests
            .map((r) => r.id == updated.id ? updated : r)
            .toList(),
        balances: balances,
        successMessage: 'Leave request resubmitted.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }
}
