import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_booking_event.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_booking_state.dart';

class MachineryBookingBloc
    extends Bloc<MachineryBookingEvent, MachineryBookingState> {
  final MachineryInspectionRepository _repo;

  MachineryBookingBloc({MachineryInspectionRepository? repository})
    : _repo =
          repository ??
          ServiceLocator.instance.get<MachineryInspectionRepository>(),
      super(const MachineryBookingState()) {
    on<LoadMachinesAvailabilityEvent>(_onLoadAvailability);
    on<SearchMachineryScheduleEvent>(_onSearchSchedule);
    on<LoadMachineryRequestsEvent>(_onLoadRequests);
    on<CreateMachineryRequestDraftEvent>(_onCreateDraft);
    on<UpdateMachineryRequestDraftEvent>(_onUpdateDraft);
    on<SubmitMachineryRequestEvent>(_onSubmitRequest);
    on<ClearBookingMessagesEvent>((event, emit) {
      emit(state.copyWith(clearError: true, clearSuccess: true));
    });
  }

  Future<void> _onLoadAvailability(
    LoadMachinesAvailabilityEvent event,
    Emitter<MachineryBookingState> emit,
  ) async {
    if (event.loadMore && state.availabilityNextCursor == null) return;
    emit(
      state.copyWith(
        isLoadingAvailability: true,
        availableOnlyFilter: event.availableOnly ?? state.availableOnlyFilter,
        filterFrom: event.from,
        clearFilterFrom: event.from == null && !event.loadMore,
        filterTo: event.to,
        clearFilterTo: event.to == null && !event.loadMore,
        filterCategoryId: event.categoryId,
        clearFilterCategoryId: event.categoryId == null && !event.loadMore,
        filterQuery: event.query,
        clearError: true,
      ),
    );
    try {
      final res = await _repo.listMachinesAvailability(
        siteId: event.siteId,
        categoryId: event.categoryId,
        availableOnly: event.availableOnly,
        from: event.from,
        to: event.to,
        q: event.query?.trim().isNotEmpty == true ? event.query!.trim() : null,
        cursor: event.loadMore ? state.availabilityNextCursor : null,
      );
      emit(
        state.copyWith(
          isLoadingAvailability: false,
          availabilityItems: event.loadMore
              ? [...state.availabilityItems, ...res.items]
              : res.items,
          availabilityNextCursor: res.nextCursor,
          clearAvailabilityNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingAvailability: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSearchSchedule(
    SearchMachineryScheduleEvent event,
    Emitter<MachineryBookingState> emit,
  ) async {
    emit(state.copyWith(isSearchingSchedule: true, clearError: true));
    try {
      final res = await _repo.searchMachinerySchedule(
        siteId: event.siteId,
        categoryId: event.categoryId,
        q: event.query?.trim().isNotEmpty == true ? event.query!.trim() : null,
        from: event.from,
        to: event.to,
      );
      emit(
        state.copyWith(isSearchingSchedule: false, scheduleSearchResult: res),
      );
    } catch (e) {
      emit(
        state.copyWith(isSearchingSchedule: false, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onLoadRequests(
    LoadMachineryRequestsEvent event,
    Emitter<MachineryBookingState> emit,
  ) async {
    if (event.loadMore && state.requestsNextCursor == null) return;
    emit(
      state.copyWith(
        isLoadingRequests: true,
        requestStatusFilter: event.status,
        clearRequestStatusFilter: event.status == null && !event.loadMore,
        requestDepartmentId: event.departmentId,
        clearRequestDepartmentId: event.departmentId == null && !event.loadMore,
        clearError: true,
      ),
    );
    try {
      final res = await _repo.listMachineryRequests(
        siteId: event.siteId,
        departmentId: event.departmentId,
        status: event.status,
        cursor: event.loadMore ? state.requestsNextCursor : null,
      );
      emit(
        state.copyWith(
          isLoadingRequests: false,
          requests: event.loadMore
              ? [...state.requests, ...res.items]
              : res.items,
          requestsNextCursor: res.nextCursor,
          clearRequestsNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(isLoadingRequests: false, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onCreateDraft(
    CreateMachineryRequestDraftEvent event,
    Emitter<MachineryBookingState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
        clearLastMutatedRequest: true,
      ),
    );
    try {
      final created = await _repo.createMachineryRequest(event.payload);
      emit(
        state.copyWith(
          isSubmitting: false,
          lastMutatedRequest: created,
          requests: [created, ...state.requests],
          successMessage: 'Draft ${created.code} created.',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdateDraft(
    UpdateMachineryRequestDraftEvent event,
    Emitter<MachineryBookingState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
        clearLastMutatedRequest: true,
      ),
    );
    try {
      final updated = await _repo.updateMachineryRequest(
        event.requestId,
        event.payload,
      );
      final updatedList = state.requests
          .map((r) => r.id == updated.id ? updated : r)
          .toList();
      emit(
        state.copyWith(
          isSubmitting: false,
          lastMutatedRequest: updated,
          requests: updatedList,
          successMessage: 'Draft ${updated.code} updated.',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onSubmitRequest(
    SubmitMachineryRequestEvent event,
    Emitter<MachineryBookingState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
        clearLastMutatedRequest: true,
      ),
    );
    try {
      final submitted = await _repo.submitMachineryRequest(
        event.requestId,
        expectedVersion: event.expectedVersion,
      );
      final updatedList = state.requests
          .map((r) => r.id == submitted.id ? submitted : r)
          .toList();
      emit(
        state.copyWith(
          isSubmitting: false,
          lastMutatedRequest: submitted,
          requests: updatedList,
          successMessage:
              'Request ${submitted.code} submitted to Machinery queue.',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }
}
