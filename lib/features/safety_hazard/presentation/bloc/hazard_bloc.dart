import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard_filter.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/repositories/hazard_repository.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_state.dart';

class HazardBloc extends Bloc<HazardEvent, HazardState> {
  final HazardRepository _repository;

  HazardBloc({required HazardRepository repository})
    : _repository = repository,
      super(const HazardState()) {
    on<LoadHazards>(_onLoadHazards);
    on<LoadMoreHazards>(_onLoadMoreHazards);
    on<RefreshHazards>(_onRefreshHazards);
    on<SearchHazards>(_onSearchHazards);
    on<ApplyHazardFilter>(_onApplyHazardFilter);
    on<ResetHazardFilter>(_onResetHazardFilter);
    on<SelectHazard>(_onSelectHazard);
    on<ReportHazardEvent>(_onReportHazard);
    on<ReviewHazardEvent>(_onReviewHazard);
    on<CloseHazardEvent>(_onCloseHazard);
    on<SaveDraftEvent>(_onSaveDraft);
    on<AssignEngineerEvent>(_onAssignEngineer);
    on<SubmitResolutionEvent>(_onSubmitResolution);
    on<VerifyResolutionEvent>(_onVerifyResolution);
    on<EscalateHazardEvent>(_onEscalateHazard);
    on<RequestMoreInfoEvent>(_onRequestMoreInfo);
    on<ReturnToWorkEvent>(_onReturnToWork);
    on<AcceptHazardEvent>(_onAcceptHazard);
    on<StartHazardProgressEvent>(_onStartProgress);
    on<SubmitHazardResolutionApiEvent>(_onSubmitResolutionApi);
    on<VerifyHazardApiEvent>(_onVerifyHazardApi);
    on<ReopenHazardEvent>(_onReopenHazard);
    on<UpdateHazardEvent>(_onUpdateHazard);
    on<LoadHazardsLifecycle>(_onLoadHazardsLifecycle);
    on<LoadMoreHazardsLifecycle>(_onLoadMoreHazardsLifecycle);
    on<LoadDetailHazardLifecycle>(_onLoadDetailHazardLifecycle);
    on<LoadMoreDetailHazardLifecycle>(_onLoadMoreDetailHazardLifecycle);
    on<ClearHazardMessages>(_onClearHazardMessages);
  }

  String _formatError(Object e) {
    if (e is ForbiddenException) return e.message;
    if (e is UnauthorizedException) return e.message;
    if (e is RateLimitException) return e.message;
    if (e is NetworkException) return e.message;
    if (e is ServerException) return e.message;
    return e.toString();
  }

  Future<void> _onLoadHazards(
    LoadHazards event,
    Emitter<HazardState> emit,
  ) async {
    final siteId = event.siteId ?? state.activeSiteId;
    final projectId = event.projectId ?? state.activeProjectId;

    emit(
      state.copyWith(
        status: HazardStatus.loading,
        activeSiteId: siteId,
        activeProjectId: projectId,
        clearNextCursor: true,
      ),
    );
    try {
      final res = await _repository.fetchHazards(
        filter: state.filter,
        siteId: siteId,
        projectId: projectId,
      );
      final all = state.filter.hasActiveFilters
          ? await _repository.getHazards(siteId: siteId, projectId: projectId)
          : res.items;
      emit(
        state.copyWith(
          status: HazardStatus.success,
          allHazards: all,
          filteredHazards: res.items,
          nextCursor: res.nextCursor,
          clearNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HazardStatus.failure,
          errorMessage: 'Failed to load hazards: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onLoadMoreHazards(
    LoadMoreHazards event,
    Emitter<HazardState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final res = await _repository.fetchHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
        cursor: state.nextCursor,
      );
      final existingIds = state.filteredHazards.map((h) => h.id).toSet();
      final appended = [
        ...state.filteredHazards,
        ...res.items.where((h) => !existingIds.contains(h.id)),
      ];
      final existingAllIds = state.allHazards.map((h) => h.id).toSet();
      final appendedAll = [
        ...state.allHazards,
        ...res.items.where((h) => !existingAllIds.contains(h.id)),
      ];
      emit(
        state.copyWith(
          isLoadingMore: false,
          allHazards: appendedAll,
          filteredHazards: appended,
          nextCursor: res.nextCursor,
          clearNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: 'Failed to load more hazards: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onRefreshHazards(
    RefreshHazards event,
    Emitter<HazardState> emit,
  ) async {
    final siteId = event.siteId ?? state.activeSiteId;
    final projectId = event.projectId ?? state.activeProjectId;

    try {
      final res = await _repository.fetchHazards(
        filter: state.filter,
        siteId: siteId,
        projectId: projectId,
      );
      final all = state.filter.hasActiveFilters
          ? await _repository.getHazards(siteId: siteId, projectId: projectId)
          : res.items;
      Hazard? updatedSelected = state.selectedHazard;
      if (updatedSelected != null) {
        updatedSelected =
            await _repository.getHazardById(updatedSelected.id) ??
            updatedSelected;
      }
      emit(
        state.copyWith(
          status: HazardStatus.success,
          allHazards: all,
          filteredHazards: res.items,
          nextCursor: res.nextCursor,
          clearNextCursor: res.nextCursor == null,
          selectedHazard: updatedSelected,
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Refresh failed: ${_formatError(e)}'));
    }
  }

  Future<void> _onSearchHazards(
    SearchHazards event,
    Emitter<HazardState> emit,
  ) async {
    final newFilter = state.filter.copyWith(searchQuery: event.query);
    try {
      final filtered = await _repository.getHazards(
        filter: newFilter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      emit(state.copyWith(filter: newFilter, filteredHazards: filtered));
    } catch (e) {
      emit(
        state.copyWith(
          filter: newFilter,
          errorMessage: 'Search failed: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onApplyHazardFilter(
    ApplyHazardFilter event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(status: HazardStatus.loading, clearNextCursor: true));
    try {
      final res = await _repository.fetchHazards(
        filter: event.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      emit(
        state.copyWith(
          status: HazardStatus.success,
          filter: event.filter,
          filteredHazards: res.items,
          nextCursor: res.nextCursor,
          clearNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HazardStatus.failure,
          errorMessage: 'Failed to apply filter: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onResetHazardFilter(
    ResetHazardFilter event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(status: HazardStatus.loading, clearNextCursor: true));
    try {
      const resetFilter = HazardFilter.empty;
      final res = await _repository.fetchHazards(
        filter: resetFilter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      emit(
        state.copyWith(
          status: HazardStatus.success,
          filter: resetFilter,
          allHazards: res.items,
          filteredHazards: res.items,
          nextCursor: res.nextCursor,
          clearNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HazardStatus.failure,
          errorMessage: 'Failed to reset filter: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onSelectHazard(
    SelectHazard event,
    Emitter<HazardState> emit,
  ) async {
    try {
      final hazard = await _repository.getHazardById(event.hazardId);
      if (hazard != null) {
        emit(state.copyWith(selectedHazard: hazard));
      }
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: 'Failed to load hazard detail: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onReportHazard(
    ReportHazardEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final created = await _repository.reportHazard(
        event.hazard,
        idempotencyKey: event.idempotencyKey,
      );
      final res = await _repository.fetchHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final all = state.filter.hasActiveFilters
          ? await _repository.getHazards(
              siteId: state.activeSiteId,
              projectId: state.activeProjectId,
            )
          : res.items;
      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: res.items,
          nextCursor: res.nextCursor,
          clearNextCursor: res.nextCursor == null,
          selectedHazard: created,
          successMessage: 'Hazard ${created.id} reported successfully!',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Failed to report hazard: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onReviewHazard(
    ReviewHazardEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.reviewHazard(
        hazardId: event.hazardId,
        status: event.status,
        notes: event.notes,
        expectedVersion: event.expectedVersion,
      );
      final res = await _repository.fetchHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final all = state.filter.hasActiveFilters
          ? await _repository.getHazards(
              siteId: state.activeSiteId,
              projectId: state.activeProjectId,
            )
          : res.items;
      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: res.items,
          nextCursor: res.nextCursor,
          clearNextCursor: res.nextCursor == null,
          selectedHazard: updated,
          successMessage: event.status == 'MITIGATED'
              ? 'Hazard marked as MITIGATED.'
              : 'Hazard moved to UNDER REVIEW.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Review failed: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onCloseHazard(
    CloseHazardEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await _repository.closeHazard(
        hazardId: event.hazardId,
        closureNotes: event.closureNotes,
        expectedVersion: event.expectedVersion,
      );
      final res = await _repository.fetchHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final all = state.filter.hasActiveFilters
          ? await _repository.getHazards(
              siteId: state.activeSiteId,
              projectId: state.activeProjectId,
            )
          : res.items;
      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: res.items,
          nextCursor: res.nextCursor,
          clearNextCursor: res.nextCursor == null,
          selectedHazard: updated,
          successMessage: 'Hazard closed successfully.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Close failed: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onSaveDraft(
    SaveDraftEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final draft = await _repository.saveDraft(event.hazard);
      final all = await _repository.getHazards(
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final filtered = await _repository.getHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: filtered,
          selectedHazard: draft,
          successMessage: 'Draft ${draft.id} saved successfully.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Failed to save draft: ${_formatError(e)}',
        ),
      );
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
      final all = await _repository.getHazards(
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final filtered = await _repository.getHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: filtered,
          selectedHazard: updated,
          successMessage:
              'Hazard ${updated.id} assigned to ${event.engineerName}.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Failed to assign engineer: ${_formatError(e)}',
        ),
      );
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
      final all = await _repository.getHazards(
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final filtered = await _repository.getHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: filtered,
          selectedHazard: updated,
          successMessage:
              'Resolution submitted! Forwarded to Safety for Final Verification.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Failed to submit resolution: ${_formatError(e)}',
        ),
      );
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
      final all = await _repository.getHazards(
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final filtered = await _repository.getHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );

      final msg = event.verification.isApproved
          ? 'Hazard ${updated.id} verified and CLOSED successfully!'
          : 'Verification rejected. Hazard returned to Site Engineer for correction.';

      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: filtered,
          selectedHazard: updated,
          successMessage: msg,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Failed to verify resolution: ${_formatError(e)}',
        ),
      );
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
      final all = await _repository.getHazards(
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final filtered = await _repository.getHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: filtered,
          selectedHazard: updated,
          successMessage:
              'Hazard ${updated.id} escalated to Project In-charge.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Failed to escalate hazard: ${_formatError(e)}',
        ),
      );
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
      final all = await _repository.getHazards(
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final filtered = await _repository.getHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: filtered,
          selectedHazard: updated,
          successMessage: 'Information request sent to reporter.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Failed to request info: ${_formatError(e)}',
        ),
      );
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
      final all = await _repository.getHazards(
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      final filtered = await _repository.getHazards(
        filter: state.filter,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          allHazards: all,
          filteredHazards: filtered,
          selectedHazard: updated,
          successMessage:
              'Work stoppage lifted. Return to work authorized on site.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage:
              'Failed to authorize return to work: ${_formatError(e)}',
        ),
      );
    }
  }

  void _onClearHazardMessages(
    ClearHazardMessages event,
    Emitter<HazardState> emit,
  ) {
    emit(state.copyWith(successMessage: null, errorMessage: null));
  }

  Future<void> _refreshAfterMutation(
    Emitter<HazardState> emit,
    String hazardId,
    String successMessage,
  ) async {
    final refreshed = await _repository.getHazardById(hazardId);
    final all = await _repository.getHazards(
      siteId: state.activeSiteId,
      projectId: state.activeProjectId,
    );
    final filtered = await _repository.getHazards(
      filter: state.filter,
      siteId: state.activeSiteId,
      projectId: state.activeProjectId,
    );
    emit(
      state.copyWith(
        isSubmitting: false,
        allHazards: all,
        filteredHazards: filtered,
        selectedHazard: refreshed,
        successMessage: successMessage,
      ),
    );
  }

  bool _isSafetyConflict(Object e) {
    if (e is ServerException && e.statusCode == 409) return true;
    final msg = e.toString().toUpperCase();
    return msg.contains('409') || msg.contains('SAFETY_CONFLICT');
  }

  Future<T> _executeWithConflictRetry<T>(
    String hazardId,
    int expectedVersion,
    Future<T> Function(int version) action,
  ) async {
    try {
      return await action(expectedVersion);
    } catch (e) {
      if (!_isSafetyConflict(e)) rethrow;
      final fresh = await _repository.getHazardById(hazardId);
      if (fresh == null) rethrow;
      return await action(fresh.version);
    }
  }

  Future<void> _onAcceptHazard(
    AcceptHazardEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _executeWithConflictRetry(
        event.hazardId,
        event.expectedVersion,
        (v) => _repository.acceptHazard(
          hazardId: event.hazardId,
          expectedVersion: v,
        ),
      );
      await _refreshAfterMutation(emit, event.hazardId, 'Hazard claimed.');
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: _formatError(e)));
    }
  }

  Future<void> _onStartProgress(
    StartHazardProgressEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _executeWithConflictRetry(
        event.hazardId,
        event.expectedVersion,
        (v) => _repository.startProgress(
          hazardId: event.hazardId,
          note: event.note,
          expectedVersion: v,
        ),
      );
      await _refreshAfterMutation(emit, event.hazardId, 'Work started.');
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: _formatError(e)));
    }
  }

  Future<void> _onSubmitResolutionApi(
    SubmitHazardResolutionApiEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _executeWithConflictRetry(
        event.hazardId,
        event.expectedVersion,
        (v) => _repository.submitResolutionApi(
          hazardId: event.hazardId,
          notes: event.notes,
          documentIds: event.documentIds,
          expectedVersion: v,
        ),
      );
      await _refreshAfterMutation(
        emit,
        event.hazardId,
        'Resolution submitted for verification.',
      );
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: _formatError(e)));
    }
  }

  Future<void> _onVerifyHazardApi(
    VerifyHazardApiEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _executeWithConflictRetry(
        event.hazardId,
        event.expectedVersion,
        (v) => _repository.verifyHazard(
          hazardId: event.hazardId,
          decision: event.decision,
          reason: event.reason,
          notes: event.notes,
          expectedVersion: v,
        ),
      );
      await _refreshAfterMutation(
        emit,
        event.hazardId,
        event.decision == 'CLOSE'
            ? 'Hazard verified & closed.'
            : 'Hazard returned for correction.',
      );
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: _formatError(e)));
    }
  }

  Future<void> _onReopenHazard(
    ReopenHazardEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _executeWithConflictRetry(
        event.hazardId,
        event.expectedVersion,
        (v) => _repository.reopenHazard(
          hazardId: event.hazardId,
          reason: event.reason,
          expectedVersion: v,
        ),
      );
      await _refreshAfterMutation(emit, event.hazardId, 'Hazard reopened.');
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: _formatError(e)));
    }
  }

  Future<void> _onUpdateHazard(
    UpdateHazardEvent event,
    Emitter<HazardState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final initialVersion =
          (event.payload['expectedVersion'] as num?)?.toInt() ?? 0;
      await _executeWithConflictRetry(
        event.hazardId,
        initialVersion,
        (v) => _repository.updateHazard(
          hazardId: event.hazardId,
          payload: {...event.payload, 'expectedVersion': v},
        ),
      );
      await _refreshAfterMutation(emit, event.hazardId, 'Hazard updated.');
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: _formatError(e)));
    }
  }

  String? _formatFromIso(DateTime? dt) {
    if (dt == null) return null;
    return DateTime(
      dt.year,
      dt.month,
      dt.day,
      0,
      0,
      0,
    ).toUtc().toIso8601String();
  }

  String? _formatToIso(DateTime? dt) {
    if (dt == null) return null;
    return DateTime(
      dt.year,
      dt.month,
      dt.day,
      23,
      59,
      59,
      999,
    ).toUtc().toIso8601String();
  }

  Future<void> _onLoadHazardsLifecycle(
    LoadHazardsLifecycle event,
    Emitter<HazardState> emit,
  ) async {
    final siteId = event.siteId ?? state.activeSiteId;
    final projectId = event.projectId ?? state.activeProjectId;
    final eventType = event.clearEventType
        ? null
        : (event.eventType ?? state.lifecycleEventType);
    final from = event.clearDateRange
        ? null
        : (event.from ?? state.lifecycleFrom);
    final to = event.clearDateRange ? null : (event.to ?? state.lifecycleTo);

    emit(
      state.copyWith(
        isLoadingLifecycle: true,
        clearLifecycleNextCursor: true,
        lifecycleEventType: eventType,
        clearLifecycleEventType: event.clearEventType,
        lifecycleFrom: from,
        lifecycleTo: to,
        clearLifecycleDates: event.clearDateRange,
      ),
    );

    try {
      final res = await _repository.fetchHazardsLifecycle(
        siteId: siteId,
        projectId: projectId,
        hazardId: event.hazardId,
        eventType: eventType,
        from: _formatFromIso(from),
        to: _formatToIso(to),
      );
      emit(
        state.copyWith(
          isLoadingLifecycle: false,
          lifecycleItems: res.items,
          lifecycleNextCursor: res.nextCursor,
          clearLifecycleNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingLifecycle: false,
          errorMessage: 'Failed to load lifecycle: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onLoadMoreHazardsLifecycle(
    LoadMoreHazardsLifecycle event,
    Emitter<HazardState> emit,
  ) async {
    if (state.isLoadingMoreLifecycle || !state.hasMoreLifecycle) return;
    emit(state.copyWith(isLoadingMoreLifecycle: true));
    try {
      final res = await _repository.fetchHazardsLifecycle(
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
        eventType: state.lifecycleEventType,
        from: _formatFromIso(state.lifecycleFrom),
        to: _formatToIso(state.lifecycleTo),
        cursor: state.lifecycleNextCursor,
      );
      final existingIds = state.lifecycleItems.map((e) => e.id).toSet();
      final appended = [
        ...state.lifecycleItems,
        ...res.items.where((e) => !existingIds.contains(e.id)),
      ];
      emit(
        state.copyWith(
          isLoadingMoreLifecycle: false,
          lifecycleItems: appended,
          lifecycleNextCursor: res.nextCursor,
          clearLifecycleNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMoreLifecycle: false,
          errorMessage: 'Failed to load more lifecycle: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onLoadDetailHazardLifecycle(
    LoadDetailHazardLifecycle event,
    Emitter<HazardState> emit,
  ) async {
    final eventType = event.clearEventType
        ? null
        : (event.eventType ?? state.detailEventTypeFilter);
    emit(
      state.copyWith(
        isLoadingDetailLifecycle: true,
        clearDetailLifecycleNextCursor: true,
        detailEventTypeFilter: eventType,
        clearDetailEventTypeFilter: event.clearEventType,
      ),
    );
    try {
      final res = await _repository.fetchHazardLifecycleById(
        event.hazardId,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
        eventType: eventType,
        from: _formatFromIso(event.from),
        to: _formatToIso(event.to),
      );
      emit(
        state.copyWith(
          isLoadingDetailLifecycle: false,
          detailLifecycleItems: res.items,
          detailLifecycleNextCursor: res.nextCursor,
          clearDetailLifecycleNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingDetailLifecycle: false,
          errorMessage: 'Failed to load hazard lifecycle: ${_formatError(e)}',
        ),
      );
    }
  }

  Future<void> _onLoadMoreDetailHazardLifecycle(
    LoadMoreDetailHazardLifecycle event,
    Emitter<HazardState> emit,
  ) async {
    if (state.isLoadingMoreDetailLifecycle || !state.hasMoreDetailLifecycle) {
      return;
    }
    emit(state.copyWith(isLoadingMoreDetailLifecycle: true));
    try {
      final res = await _repository.fetchHazardLifecycleById(
        event.hazardId,
        siteId: state.activeSiteId,
        projectId: state.activeProjectId,
        eventType: state.detailEventTypeFilter,
        cursor: state.detailLifecycleNextCursor,
      );
      final existingIds = state.detailLifecycleItems.map((e) => e.id).toSet();
      final appended = [
        ...state.detailLifecycleItems,
        ...res.items.where((e) => !existingIds.contains(e.id)),
      ];
      emit(
        state.copyWith(
          isLoadingMoreDetailLifecycle: false,
          detailLifecycleItems: appended,
          detailLifecycleNextCursor: res.nextCursor,
          clearDetailLifecycleNextCursor: res.nextCursor == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMoreDetailLifecycle: false,
          errorMessage: 'Failed to load more lifecycle: ${_formatError(e)}',
        ),
      );
    }
  }
}
