import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_inspection_event.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_inspection_state.dart';

class MachineryInspectionBloc
    extends Bloc<MachineryInspectionEvent, MachineryInspectionState> {
  final MachineryInspectionRepository _repository;

  MachineryInspectionBloc({MachineryInspectionRepository? repository})
    : _repository =
          repository ??
          ServiceLocator.instance.get<MachineryInspectionRepository>(),
      super(const MachineryInspectionState()) {
    on<LoadDepartmentInboxEvent>(_onLoadInbox);
    on<LoadMyTasksEvent>(_onLoadMyTasks);
    on<LoadMachinesListEvent>(_onLoadMachines);
    on<ClaimInspectionTaskEvent>(_onClaimTask);
    on<ClearInspectionMessagesEvent>(_onClearMessages);
  }

  String _formatError(Object e) {
    if (e is ForbiddenException) return e.message;
    if (e is UnauthorizedException) return e.message;
    if (e is ServerException) return e.message;
    if (e is NetworkException) return e.message;
    return e.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _onLoadInbox(
    LoadDepartmentInboxEvent event,
    Emitter<MachineryInspectionState> emit,
  ) async {
    if (event.loadMore && state.inboxNextCursor == null) return;
    emit(state.copyWith(isLoadingInbox: true, clearMessages: true));
    try {
      final res = await _repository.getDepartmentInbox(
        cursor: event.loadMore ? state.inboxNextCursor : null,
      );
      final items = event.loadMore
          ? [...state.inboxTasks, ...res.items]
          : res.items;
      emit(
        state.copyWith(
          isLoadingInbox: false,
          inboxTasks: items,
          inboxNextCursor: res.nextCursor,
          clearInboxCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(isLoadingInbox: false, errorMessage: _formatError(e)),
      );
    }
  }

  Future<void> _onLoadMyTasks(
    LoadMyTasksEvent event,
    Emitter<MachineryInspectionState> emit,
  ) async {
    final isHistory = event.view == 'history';
    if (event.loadMore) {
      final cursor = isHistory
          ? state.myHistoryNextCursor
          : state.myActiveNextCursor;
      if (cursor == null) return;
    }

    if (isHistory) {
      emit(state.copyWith(isLoadingHistory: true, clearMessages: true));
    } else {
      emit(
        state.copyWith(
          isLoadingMyActive: true,
          myStatusFilter: event.status,
          clearMyStatusFilter: event.status == null,
          clearMessages: true,
        ),
      );
    }

    try {
      final res = await _repository.getMyTasks(
        view: event.view,
        status: event.status,
        cursor: event.loadMore
            ? (isHistory ? state.myHistoryNextCursor : state.myActiveNextCursor)
            : null,
      );
      if (isHistory) {
        final items = event.loadMore
            ? [...state.myHistoryTasks, ...res.items]
            : res.items;
        emit(
          state.copyWith(
            isLoadingHistory: false,
            myHistoryTasks: items,
            myHistoryNextCursor: res.nextCursor,
            clearHistoryCursor: res.nextCursor == null,
          ),
        );
      } else {
        final items = event.loadMore
            ? [...state.myActiveTasks, ...res.items]
            : res.items;
        emit(
          state.copyWith(
            isLoadingMyActive: false,
            myActiveTasks: items,
            myActiveNextCursor: res.nextCursor,
            clearMyActiveCursor: res.nextCursor == null,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingHistory: isHistory ? false : null,
          isLoadingMyActive: isHistory ? null : false,
          errorMessage: _formatError(e),
        ),
      );
    }
  }

  Future<void> _onLoadMachines(
    LoadMachinesListEvent event,
    Emitter<MachineryInspectionState> emit,
  ) async {
    if (event.loadMore && state.machinesNextCursor == null) return;
    emit(state.copyWith(isLoadingMachines: true, clearMessages: true));
    try {
      final q = event.query?.trim();
      final res = await _repository.listMachines(
        siteId: event.siteId,
        q: (q != null && q.isNotEmpty) ? q : null,
        cursor: event.loadMore ? state.machinesNextCursor : null,
      );
      final items = event.loadMore
          ? [...state.machines, ...res.items]
          : res.items;
      emit(
        state.copyWith(
          isLoadingMachines: false,
          machines: items,
          machinesNextCursor: res.nextCursor,
          clearMachinesCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(isLoadingMachines: false, errorMessage: _formatError(e)),
      );
    }
  }

  Future<void> _onClaimTask(
    ClaimInspectionTaskEvent event,
    Emitter<MachineryInspectionState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearMessages: true));
    try {
      await _repository.claimTask(
        event.taskId,
        expectedVersion: event.expectedVersion,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          successMessage: 'Task claimed! Moved to My Tasks.',
        ),
      );
      add(const LoadDepartmentInboxEvent());
      add(LoadMyTasksEvent(view: 'active', status: state.myStatusFilter));
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: _formatError(e)));
      add(const LoadDepartmentInboxEvent());
    }
  }

  void _onClearMessages(
    ClearInspectionMessagesEvent event,
    Emitter<MachineryInspectionState> emit,
  ) {
    emit(state.copyWith(clearMessages: true));
  }
}
