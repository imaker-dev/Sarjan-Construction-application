import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_booking_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_booking_state.dart';
import 'package:uuid/uuid.dart';

class MachineryBookingBloc
    extends Bloc<MachineryBookingEvent, MachineryBookingState> {
  final MachineryBookingRepository _bookingRepository;
  final MachineryOnboardingRepository _onboardingRepository;
  static const _uuid = Uuid();

  MachineryBookingBloc({
    required MachineryBookingRepository bookingRepository,
    required MachineryOnboardingRepository onboardingRepository,
  })  : _bookingRepository = bookingRepository,
        _onboardingRepository = onboardingRepository,
        super(const MachineryBookingState()) {
    on<LoadMachineryBookingInboxRequested>(_onLoadInbox);
    on<LoadMoreMachineryBookingInboxRequested>(_onLoadMore);
    on<LoadMachineryBookingDetailRequested>(_onLoadDetail);
    on<StartBookingReviewRequested>(_onStartReview);
    on<AcceptBookingRequestRequested>(_onAccept);
    on<RejectBookingRequestRequested>(_onReject);
    on<HoldBookingRequestRequested>(_onHold);
    on<ResumeBookingRequestRequested>(_onResume);
    on<AskBookingClarificationRequested>(_onClarification);
    on<ProposeBookingAlternativeRequested>(_onAlternative);
    on<HandoverAllocationRequested>(_onHandover);
    on<RescheduleAllocationRequested>(_onReschedule);
    on<StartAllocationWorkRequested>(_onStartWork);
    on<DecideAllocationExtensionRequested>(_onDecideExtension);
    on<FinishAllocationWorkRequested>(_onFinishWork);
    on<SubmitAllocationReturnRequested>(_onSubmitReturn);
    on<ConfirmAllocationReturnRequested>(_onConfirmReturn);
    on<ResolveCompletionDisputeRequested>(_onResolveDispute);
    on<ReleaseAllocationRequested>(_onRelease);
    on<MarkAllocationNoShowRequested>(_onNoShow);
    on<ClearMachineryBookingMessages>(_onClearMessages);
  }

  Future<void> _onLoadInbox(
    LoadMachineryBookingInboxRequested event,
    Emitter<MachineryBookingState> emit,
  ) async {
    final filtersChanged = event.departmentId != state.selectedDepartmentId ||
        event.siteId != state.selectedSiteId ||
        event.status != state.selectedStatus ||
        event.priority != state.selectedPriority;
    emit(
      state.copyWith(
        isLoadingInbox: state.items.isEmpty || filtersChanged,
        clearError: true,
        selectedDepartmentId: event.departmentId,
        clearDepartmentId: event.departmentId == null,
        selectedSiteId: event.siteId,
        clearSiteId: event.siteId == null,
        selectedStatus: event.status,
        clearStatus: event.status == null,
        selectedPriority: event.priority,
        clearPriority: event.priority == null,
        clearNextCursor: true,
      ),
    );

    final sitesFuture = state.sites.isEmpty
        ? _onboardingRepository.listSites()
        : Future.value(null);
    String? deptId = event.departmentId;
    if (deptId == null || deptId.isEmpty) {
      final deptsRes = await _onboardingRepository.listDepartments(
        siteId: event.siteId,
        category: 'MACHINERY',
      );
      deptsRes.fold((_) {}, (depts) {
        if (depts.isNotEmpty) deptId = depts.first.id;
      });
    }

    final inboxFuture = _bookingRepository.getInbox(
      departmentId: deptId,
      siteId: event.siteId,
      status: event.status,
      priority: event.priority,
      limit: 50,
    );

    final sitesRes = await sitesFuture;
    final inboxRes = await inboxFuture;

    List<MachineOptionItem> resolvedSites = state.sites;
    if (sitesRes != null) {
      sitesRes.fold((_) {}, (data) => resolvedSites = data);
    }

    inboxRes.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingInbox: false,
          sites: resolvedSites,
          selectedDepartmentId: deptId,
          errorMessage: failure.message,
        ),
      ),
      (page) => emit(
        state.copyWith(
          isLoadingInbox: false,
          sites: resolvedSites,
          selectedDepartmentId: deptId,
          items: page.items,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null || page.nextCursor!.isEmpty,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreMachineryBookingInboxRequested event,
    Emitter<MachineryBookingState> emit,
  ) async {
    final cursor = state.nextCursor;
    if (cursor == null || cursor.isEmpty || state.isLoadingMore) return;

    emit(state.copyWith(isLoadingMore: true, clearError: true));
    final res = await _bookingRepository.getInbox(
      departmentId: state.selectedDepartmentId,
      siteId: state.selectedSiteId,
      status: state.selectedStatus,
      priority: state.selectedPriority,
      cursor: cursor,
      limit: 50,
    );
    res.fold(
      (failure) => emit(
        state.copyWith(isLoadingMore: false, errorMessage: failure.message),
      ),
      (page) => emit(
        state.copyWith(
          isLoadingMore: false,
          items: [...state.items, ...page.items],
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null || page.nextCursor!.isEmpty,
        ),
      ),
    );
  }

  Future<void> _onLoadDetail(
    LoadMachineryBookingDetailRequested event,
    Emitter<MachineryBookingState> emit,
  ) async {
    emit(state.copyWith(isLoadingDetail: true, clearError: true));
    final detailFuture = _bookingRepository.getRequestDetail(event.requestId);
    final historyFuture = _bookingRepository.getRequestHistory(event.requestId);

    final detailRes = await detailFuture;
    final historyRes = await historyFuture;

    final history = historyRes.fold((_) => state.history, (d) => d);
    await detailRes.fold(
      (failure) async => emit(
        state.copyWith(
          isLoadingDetail: false,
          history: history,
          errorMessage: failure.message,
        ),
      ),
      (req) async {
        var resolvedReq = req;
        var allocHistory = const <MachineryBookingHistoryEvent>[];
        final allocId = req.allocation?.id;
        if (allocId != null && allocId.isNotEmpty) {
          final allocDetailRes =
              await _bookingRepository.getAllocationDetail(allocId);
          allocDetailRes.fold((_) {}, (alloc) {
            resolvedReq = req.copyWithAllocation(alloc);
          });
          final allocHistRes =
              await _bookingRepository.getAllocationHistory(allocId);
          allocHistRes.fold((_) {}, (events) {
            allocHistory = events;
          });
        }
        emit(
          state.copyWith(
            isLoadingDetail: false,
            selectedRequest: resolvedReq,
            history: history,
            allocationHistory: allocHistory,
          ),
        );
      },
    );
  }

  Future<void> _runRequestMutation(
    Emitter<MachineryBookingState> emit,
    Future<Result<MachineryBookingRequestItem>> Function(String idempotencyKey)
        call,
    String successMessage,
  ) async {
    emit(state.copyWith(isActing: true, clearError: true, clearSuccess: true));
    final res = await call(_uuid.v4());
    await res.fold(
      (failure) async => emit(
        state.copyWith(isActing: false, errorMessage: failure.message),
      ),
      (req) async {
        final historyRes = await _bookingRepository.getRequestHistory(req.id);
        final history = historyRes.fold((_) => state.history, (d) => d);
        emit(
          state.copyWith(
            isActing: false,
            selectedRequest: req,
            history: history,
            successMessage: successMessage,
          ),
        );
      },
    );
  }

  Future<void> _runAllocationMutation(
    Emitter<MachineryBookingState> emit,
    String requestId,
    Future<Result<MachineryAllocationRecord>> Function(String idempotencyKey)
        call,
    String successMessage,
  ) async {
    emit(state.copyWith(isActing: true, clearError: true, clearSuccess: true));
    final res = await call(_uuid.v4());
    await res.fold(
      (failure) async => emit(
        state.copyWith(isActing: false, errorMessage: failure.message),
      ),
      (_) async {
        final detailRes = await _bookingRepository.getRequestDetail(requestId);
        final historyRes =
            await _bookingRepository.getRequestHistory(requestId);
        final history = historyRes.fold((_) => state.history, (d) => d);
        await detailRes.fold(
          (failure) async => emit(
            state.copyWith(
              isActing: false,
              history: history,
              successMessage: successMessage,
            ),
          ),
          (req) async {
            var resolvedReq = req;
            var allocHistory = state.allocationHistory;
            final allocId = req.allocation?.id;
            if (allocId != null && allocId.isNotEmpty) {
              final allocDetailRes =
                  await _bookingRepository.getAllocationDetail(allocId);
              allocDetailRes.fold((_) {}, (alloc) {
                resolvedReq = req.copyWithAllocation(alloc);
              });
              final allocHistRes =
                  await _bookingRepository.getAllocationHistory(allocId);
              allocHistRes.fold((_) {}, (events) {
                allocHistory = events;
              });
            }
            emit(
              state.copyWith(
                isActing: false,
                selectedRequest: resolvedReq,
                history: history,
                allocationHistory: allocHistory,
                successMessage: successMessage,
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onStartReview(
    StartBookingReviewRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runRequestMutation(
        emit,
        (k) => _bookingRepository.startReview(
          event.requestId,
          expectedVersion: event.expectedVersion,
          idempotencyKey: k,
        ),
        'Request moved to Under Review',
      );

  Future<void> _onAccept(
    AcceptBookingRequestRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runRequestMutation(
        emit,
        (k) => _bookingRepository.acceptRequest(
          event.requestId,
          expectedVersion: event.expectedVersion,
          idempotencyKey: k,
          machineId: event.machineId,
          approvedStartAt: event.approvedStartAt,
          approvedEndAt: event.approvedEndAt,
          operatorEmployeeId: event.operatorEmployeeId,
          bufferBeforeMinutes: event.bufferBeforeMinutes,
          bufferAfterMinutes: event.bufferAfterMinutes,
          note: event.note,
        ),
        'Request accepted and allocation reserved',
      );

  Future<void> _onReject(
    RejectBookingRequestRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runRequestMutation(
        emit,
        (k) => _bookingRepository.rejectRequest(
          event.requestId,
          expectedVersion: event.expectedVersion,
          reason: event.reason,
          idempotencyKey: k,
        ),
        'Request rejected',
      );

  Future<void> _onHold(
    HoldBookingRequestRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runRequestMutation(
        emit,
        (k) => _bookingRepository.holdRequest(
          event.requestId,
          expectedVersion: event.expectedVersion,
          reason: event.reason,
          reviewAt: event.reviewAt,
          idempotencyKey: k,
        ),
        'Request placed on hold',
      );

  Future<void> _onResume(
    ResumeBookingRequestRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runRequestMutation(
        emit,
        (k) => _bookingRepository.resumeRequest(
          event.requestId,
          expectedVersion: event.expectedVersion,
          idempotencyKey: k,
        ),
        'Request resumed to Under Review',
      );

  Future<void> _onClarification(
    AskBookingClarificationRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runRequestMutation(
        emit,
        (k) => _bookingRepository.askClarification(
          event.requestId,
          expectedVersion: event.expectedVersion,
          question: event.question,
          idempotencyKey: k,
        ),
        'Clarification requested',
      );

  Future<void> _onAlternative(
    ProposeBookingAlternativeRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runRequestMutation(
        emit,
        (k) => _bookingRepository.proposeAlternative(
          event.requestId,
          expectedVersion: event.expectedVersion,
          proposedStartAt: event.proposedStartAt,
          proposedEndAt: event.proposedEndAt,
          note: event.note,
          idempotencyKey: k,
          machineId: event.machineId,
        ),
        'Alternative proposed to requester',
      );

  Future<void> _onHandover(
    HandoverAllocationRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runAllocationMutation(
        emit,
        event.requestId,
        (k) => _bookingRepository.handoverAllocation(
          event.allocationId,
          expectedVersion: event.expectedVersion,
          handoverToEmployeeId: event.handoverToEmployeeId,
          idempotencyKey: k,
          conditionObservations: event.conditionObservations,
          notes: event.notes,
        ),
        'Machine handed over — custody open',
      );

  Future<void> _onStartWork(
    StartAllocationWorkRequested event,
    Emitter<MachineryBookingState> emit,
  ) async {
    var version = event.expectedVersion;
    if (event.operatorEmployeeId != null &&
        event.operatorEmployeeId!.trim().isNotEmpty) {
      emit(state.copyWith(isActing: true, clearSuccess: true, clearError: true));
      final assignRes = await _bookingRepository.assignAllocationOperator(
        event.allocationId,
        expectedVersion: version,
        action: 'ASSIGN',
        operatorEmployeeId: event.operatorEmployeeId!.trim(),
        idempotencyKey: const Uuid().v4(),
        reason: 'Assigned before starting work.',
      );
      String? assignErr;
      assignRes.fold(
        (f) => assignErr = f.message,
        (updated) => version = updated.version,
      );
      if (assignErr != null) {
        emit(state.copyWith(isActing: false, errorMessage: assignErr));
        return;
      }
    }

    await _runAllocationMutation(
      emit,
      event.requestId,
      (k) => _bookingRepository.startAllocationWork(
        event.allocationId,
        expectedVersion: version,
        idempotencyKey: k,
        remarks: event.remarks,
      ),
      'Work started (IN_USE)',
    );
  }

  Future<void> _onReschedule(
    RescheduleAllocationRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runAllocationMutation(
        emit,
        event.requestId,
        (k) => _bookingRepository.rescheduleAllocation(
          event.allocationId,
          expectedVersion: event.expectedVersion,
          newStartAt: event.newStartAt,
          newEndAt: event.newEndAt,
          reason: event.reason,
          idempotencyKey: k,
        ),
        'Allocation rescheduled',
      );

  Future<void> _onDecideExtension(
    DecideAllocationExtensionRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runAllocationMutation(
        emit,
        event.requestId,
        (k) => _bookingRepository.decideExtension(
          event.allocationId,
          expectedVersion: event.expectedVersion,
          decision: event.decision,
          approvedEndAt: event.approvedEndAt,
          reason: event.reason,
          idempotencyKey: k,
        ),
        event.decision == 'APPROVED'
            ? 'Extension approved'
            : 'Extension rejected',
      );

  Future<void> _onFinishWork(
    FinishAllocationWorkRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runAllocationMutation(
        emit,
        event.requestId,
        (k) => _bookingRepository.finishAllocationWork(
          event.allocationId,
          expectedVersion: event.expectedVersion,
          idempotencyKey: k,
          workFinishedAt: event.workFinishedAt,
          description: event.description,
          workQuantity: event.workQuantity,
          workQuantityUnit: event.workQuantityUnit,
          photoDocumentIds: event.photoDocumentIds,
          remarks: event.remarks,
        ),
        'Work marked finished',
      );

  Future<void> _onSubmitReturn(
    SubmitAllocationReturnRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runAllocationMutation(
        emit,
        event.requestId,
        (k) => _bookingRepository.submitAllocationReturn(
          event.allocationId,
          expectedVersion: event.expectedVersion,
          idempotencyKey: k,
          returnedAt: event.returnedAt,
          returnLocation: event.returnLocation,
          conditionObservations: event.conditionObservations,
          damage: event.damage,
          photoDocumentIds: event.photoDocumentIds,
          remarks: event.remarks,
        ),
        'Physical return submitted for confirmation',
      );

  Future<void> _onConfirmReturn(
    ConfirmAllocationReturnRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runAllocationMutation(
        emit,
        event.requestId,
        (k) => _bookingRepository.confirmReturn(
          event.allocationId,
          expectedVersion: event.expectedVersion,
          idempotencyKey: k,
          conditionObservations: event.conditionObservations,
          damage: event.damage,
          photoDocumentIds: event.photoDocumentIds,
          remarks: event.remarks,
        ),
        'Return confirmed — custody released',
      );

  Future<void> _onResolveDispute(
    ResolveCompletionDisputeRequested event,
    Emitter<MachineryBookingState> emit,
  ) async {
    emit(state.copyWith(isActing: true, clearError: true, clearSuccess: true));
    final res = await _bookingRepository.resolveCompletionDispute(
      event.allocationId,
      decision: event.decision,
      remarks: event.remarks,
      idempotencyKey: _uuid.v4(),
    );
    await res.fold(
      (failure) async => emit(
        state.copyWith(isActing: false, errorMessage: failure.message),
      ),
      (_) async {
        final detailRes =
            await _bookingRepository.getRequestDetail(event.requestId);
        final historyRes =
            await _bookingRepository.getRequestHistory(event.requestId);
        final history = historyRes.fold((_) => state.history, (d) => d);
        var allocHistory = state.allocationHistory;
        MachineryBookingRequestItem? resolvedReq;
        await detailRes.fold((_) async {}, (req) async {
          resolvedReq = req;
          final allocId = req.allocation?.id;
          if (allocId != null && allocId.isNotEmpty) {
            final allocRes =
                await _bookingRepository.getAllocationDetail(allocId);
            allocRes.fold((_) {}, (alloc) {
              resolvedReq = req.copyWithAllocation(alloc);
            });
            final allocHistRes =
                await _bookingRepository.getAllocationHistory(allocId);
            allocHistRes.fold((_) {}, (events) {
              allocHistory = events;
            });
          }
        });
        emit(
          state.copyWith(
            isActing: false,
            selectedRequest: resolvedReq ?? state.selectedRequest,
            history: history,
            allocationHistory: allocHistory,
            successMessage: event.decision == 'DISPUTE_ACCEPT'
                ? 'Dispute resolved — work accepted'
                : 'Dispute resolved — correction requested',
          ),
        );
      },
    );
  }

  Future<void> _onRelease(
    ReleaseAllocationRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runAllocationMutation(
        emit,
        event.requestId,
        (k) => _bookingRepository.releaseAllocation(
          event.allocationId,
          expectedVersion: event.expectedVersion,
          reason: event.reason,
          idempotencyKey: k,
        ),
        'Reservation released',
      );

  Future<void> _onNoShow(
    MarkAllocationNoShowRequested event,
    Emitter<MachineryBookingState> emit,
  ) =>
      _runAllocationMutation(
        emit,
        event.requestId,
        (k) => _bookingRepository.markNoShow(
          event.allocationId,
          expectedVersion: event.expectedVersion,
          reason: event.reason,
          idempotencyKey: k,
        ),
        'Marked as No-Show',
      );

  void _onClearMessages(
    ClearMachineryBookingMessages event,
    Emitter<MachineryBookingState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
