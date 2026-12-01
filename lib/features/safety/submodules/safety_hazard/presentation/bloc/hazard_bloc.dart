import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard_filter.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/repositories/hazard_repository.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/bloc/hazard_state.dart';

class HazardBloc extends Bloc<HazardEvent, HazardState> {
  final HazardRepository _repository;

  HazardBloc({required HazardRepository repository})
      : _repository = repository,
        super(const HazardState()) {
    on<LoadHazards>(_onLoadHazards);
    on<RefreshHazards>(_onRefreshHazards);
    on<SearchHazards>(_onSearchHazards);
    on<ApplyHazardFilter>(_onApplyHazardFilter);
    on<ResetHazardFilter>(_onResetHazardFilter);
    on<SelectHazard>(_onSelectHazard);
    on<ReportHazardEvent>(_onReportHazard);
    on<SaveDraftEvent>(_onSaveDraft);
    on<AssignEngineerEvent>(_onAssignEngineer);
    on<SubmitResolutionEvent>(_onSubmitResolution);
    on<VerifyResolutionEvent>(_onVerifyResolution);
    on<EscalateHazardEvent>(_onEscalateHazard);
    on<RequestMoreInfoEvent>(_onRequestMoreInfo);
    on<ReturnToWorkEvent>(_onReturnToWork);
    on<ClearHazardMessages>(_onClearHazardMessages);
  }

  Future<void> _onLoadHazards(
    LoadHazards event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(status: HazardStatus.loading));
    try {
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);
      emit(state.copyWith(
        status: HazardStatus.success,
        allHazards: all,
        filteredHazards: filtered,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HazardStatus.failure,
        errorMessage: 'Failed to load hazards: ${e.toString()}',
      ));
    }
  }

  Future<void> _onRefreshHazards(
    RefreshHazards event,
    Emitter<HazardState> emit,
  ) async {
    try {
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);
      Hazard? updatedSelected = state.selectedHazard;
      if (updatedSelected != null) {
        updatedSelected = await _repository.getHazardById(updatedSelected.id) ??
            updatedSelected;
      }
      emit(state.copyWith(
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: updatedSelected,
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Refresh failed: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSearchHazards(
    SearchHazards event,
    Emitter<HazardState> emit,
  ) async {
    final newFilter = state.filter.copyWith(searchQuery: event.query);
    final filtered = await _repository.getHazards(filter: newFilter);
    emit(state.copyWith(
      filter: newFilter,
      filteredHazards: filtered,
    ));
  }

  Future<void> _onApplyHazardFilter(
    ApplyHazardFilter event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(status: HazardStatus.loading));
    try {
      final filtered = await _repository.getHazards(filter: event.filter);
      emit(state.copyWith(
        status: HazardStatus.success,
        filter: event.filter,
        filteredHazards: filtered,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HazardStatus.failure,
        errorMessage: 'Failed to apply filter: ${e.toString()}',
      ));
    }
  }

  Future<void> _onResetHazardFilter(
    ResetHazardFilter event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(status: HazardStatus.loading));
    try {
      const resetFilter = HazardFilter.empty;
      final filtered = await _repository.getHazards(filter: resetFilter);
      emit(state.copyWith(
        status: HazardStatus.success,
        filter: resetFilter,
        filteredHazards: filtered,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HazardStatus.failure,
        errorMessage: 'Failed to reset filter: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSelectHazard(
    SelectHazard event,
    Emitter<HazardState> emit,
  ) async {
    final hazard = await _repository.getHazardById(event.hazardId);
    emit(state.copyWith(selectedHazard: hazard));
  }

  Future<void> _onReportHazard(
    ReportHazardEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final created = await _repository.reportHazard(event.hazard);
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);
      emit(state.copyWith(
        isSubmitting: false,
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: created,
        successMessage: 'Hazard ${created.id} reported successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to report hazard: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSaveDraft(
    SaveDraftEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final draft = await _repository.saveDraft(event.hazard);
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);
      emit(state.copyWith(
        isSubmitting: false,
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: draft,
        successMessage: 'Draft ${draft.id} saved successfully.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to save draft: ${e.toString()}',
      ));
    }
  }

  Future<void> _onAssignEngineer(
    AssignEngineerEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.assignEngineer(
        hazardId: event.hazardId,
        engineerName: event.engineerName,
        engineerId: event.engineerId,
        assignedBy: event.assignedBy,
        assignedByRole: event.assignedByRole,
      );
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);
      emit(state.copyWith(
        isSubmitting: false,
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: updated,
        successMessage:
            'Hazard ${updated.id} assigned to ${event.engineerName}.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to assign engineer: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSubmitResolution(
    SubmitResolutionEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.submitResolution(
        resolution: event.resolution,
      );
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);
      emit(state.copyWith(
        isSubmitting: false,
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: updated,
        successMessage:
            'Resolution submitted! Forwarded to Safety for Final Verification.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to submit resolution: ${e.toString()}',
      ));
    }
  }

  Future<void> _onVerifyResolution(
    VerifyResolutionEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.verifyResolution(
        verification: event.verification,
      );
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);

      final msg = event.verification.isApproved
          ? 'Hazard ${updated.id} verified and CLOSED successfully!'
          : 'Verification rejected. Hazard returned to Site Engineer for correction.';

      emit(state.copyWith(
        isSubmitting: false,
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: updated,
        successMessage: msg,
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to verify resolution: ${e.toString()}',
      ));
    }
  }

  Future<void> _onEscalateHazard(
    EscalateHazardEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.escalateHazard(
        hazardId: event.hazardId,
        reason: event.reason,
        escalatedBy: event.escalatedBy,
        escalatedByRole: event.escalatedByRole,
      );
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);
      emit(state.copyWith(
        isSubmitting: false,
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: updated,
        successMessage: 'Hazard ${updated.id} escalated to Project In-charge.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to escalate hazard: ${e.toString()}',
      ));
    }
  }

  Future<void> _onRequestMoreInfo(
    RequestMoreInfoEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.requestMoreInfo(
        hazardId: event.hazardId,
        query: event.query,
        requestedBy: event.requestedBy,
        requestedByRole: event.requestedByRole,
      );
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);
      emit(state.copyWith(
        isSubmitting: false,
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: updated,
        successMessage: 'Information request sent to reporter.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to request info: ${e.toString()}',
      ));
    }
  }

  Future<void> _onReturnToWork(
    ReturnToWorkEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.returnToWork(
        hazardId: event.hazardId,
        authorizedBy: event.authorizedBy,
        authorizedByRole: event.authorizedByRole,
      );
      final all = await _repository.getHazards();
      final filtered = await _repository.getHazards(filter: state.filter);
      emit(state.copyWith(
        isSubmitting: false,
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: updated,
        successMessage:
            'Work stoppage lifted. Return to work authorized on site.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to authorize return to work: ${e.toString()}',
      ));
    }
  }

  void _onClearHazardMessages(
    ClearHazardMessages event,
    Emitter<HazardState> emit,
  ) {
    emit(state.copyWith(successMessage: null, errorMessage: null));
  }
}
