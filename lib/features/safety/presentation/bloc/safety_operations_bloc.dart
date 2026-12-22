import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/safety/domain/repositories/safety_repository.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_state.dart';

class SafetyOperationsBloc extends Bloc<SafetyOperationsEvent, SafetyOperationsState> {
  final SafetyRepository repository;

  SafetyOperationsBloc({required this.repository}) : super(const SafetyOperationsState()) {
    on<LoadSafetyOperationsEvent>(_onLoadSafetyOperations);
    on<LoadIncidentsEvent>(_onLoadIncidents);
    on<LoadMoreIncidentsEvent>(_onLoadMoreIncidents);
    on<LoadIncidentDetailEvent>(_onLoadIncidentDetail);
    on<ReportIncidentEvent>(_onReportIncident);
    on<InvestigateIncidentEvent>(_onInvestigateIncident);
    on<UpdateInvestigationEvent>(_onUpdateInvestigation);
    on<ReviewIncidentEvent>(_onReviewIncident);
    on<CloseIncidentEvent>(_onCloseIncident);
    on<SubmitInspectionEvent>(_onSubmitInspection);
    on<IssuePpeEvent>(_onIssuePpe);
    on<CreatePermitEvent>(_onCreatePermit);
    on<ReviewPermitEvent>(_onReviewPermit);
    on<ClearSafetyMessagesEvent>(_onClearMessages);
  }

  Future<void> _onLoadSafetyOperations(
    LoadSafetyOperationsEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    emit(state.copyWith(status: SafetyOperationsStatus.loading));
    try {
      final incidentPage = await repository.listIncidents(
        siteId: state.incidentSiteFilter,
        projectId: state.incidentProjectFilter,
        type: state.incidentTypeFilter,
        status: state.incidentStatusFilter,
        severity: state.incidentSeverityFilter,
      );
      final inspections = await repository.getInspections();
      final ppeItems = await repository.getPpeInventory();
      final ppeIssuances = await repository.getPpeIssuances();
      final permits = await repository.getPermits();

      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: incidentPage.items,
        incidentsNextCursor: incidentPage.nextCursor,
        clearIncidentsNextCursor: incidentPage.nextCursor == null,
        inspections: inspections,
        ppeItems: ppeItems,
        ppeIssuances: ppeIssuances,
        permits: permits,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SafetyOperationsStatus.failure,
        errorMessage: 'Failed to load safety operations: $e',
      ));
    }
  }

  Future<void> _onLoadIncidents(
    LoadIncidentsEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    emit(state.copyWith(status: SafetyOperationsStatus.loading));
    try {
      final page = await repository.listIncidents(
        siteId: event.siteId,
        projectId: event.projectId,
        type: event.type,
        status: event.status,
        severity: event.severity,
      );
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: page.items,
        incidentsNextCursor: page.nextCursor,
        clearIncidentsNextCursor: page.nextCursor == null,
        incidentSiteFilter: event.siteId,
        incidentProjectFilter: event.projectId,
        incidentTypeFilter: event.type,
        incidentStatusFilter: event.status,
        incidentSeverityFilter: event.severity,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SafetyOperationsStatus.failure,
        errorMessage: 'Failed to load incidents: $e',
      ));
    }
  }

  Future<void> _onLoadMoreIncidents(
    LoadMoreIncidentsEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    if (!state.hasMoreIncidents || state.isLoadingMoreIncidents) return;
    emit(state.copyWith(isLoadingMoreIncidents: true));
    try {
      final page = await repository.listIncidents(
        siteId: state.incidentSiteFilter,
        projectId: state.incidentProjectFilter,
        type: state.incidentTypeFilter,
        status: state.incidentStatusFilter,
        severity: state.incidentSeverityFilter,
        cursor: state.incidentsNextCursor,
      );
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: [...state.incidents, ...page.items],
        incidentsNextCursor: page.nextCursor,
        clearIncidentsNextCursor: page.nextCursor == null,
        isLoadingMoreIncidents: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingMoreIncidents: false,
        errorMessage: 'Failed to load more incidents: $e',
      ));
    }
  }

  Future<void> _onLoadIncidentDetail(
    LoadIncidentDetailEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      final detail = await repository.getIncidentDetail(event.incidentId);
      final idx = state.incidents.indexWhere((i) => i.id == detail.id);
      final updatedList = List.of(state.incidents);
      if (idx != -1) {
        updatedList[idx] = detail;
      } else {
        updatedList.insert(0, detail);
      }
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: updatedList,
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to load incident detail: $e'));
    }
  }

  Future<void> _onReportIncident(
    ReportIncidentEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      final created = await repository.reportIncident(event.incident);
      final updatedList = [
        created,
        ...state.incidents.where((i) => i.id != created.id),
      ];
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: updatedList,
        successMessage: 'Incident ${created.id} reported successfully.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to report incident: $e'));
    }
  }

  Future<void> _onInvestigateIncident(
    InvestigateIncidentEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      final updated = await repository.investigateIncident(
        incidentId: event.incidentId,
        rootCause: event.rootCause,
        immediateAction: event.immediateAction,
        expectedVersion: event.expectedVersion,
      );
      final updatedList = state.incidents
          .map((i) => i.id == updated.id ? updated : i)
          .toList();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: updatedList,
        successMessage: 'Investigation for ${updated.id} updated.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to investigate incident: $e'));
    }
  }

  Future<void> _onUpdateInvestigation(
    UpdateInvestigationEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      await repository.updateInvestigation(
        incidentId: event.incidentId,
        owner: event.owner,
        rootCause: event.rootCause,
        contributingFactors: event.contributingFactors,
        correctiveActions: event.correctiveActions,
      );
      final page = await repository.listIncidents(
        siteId: state.incidentSiteFilter,
        projectId: state.incidentProjectFilter,
        type: state.incidentTypeFilter,
        status: state.incidentStatusFilter,
        severity: state.incidentSeverityFilter,
      );
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: page.items,
        incidentsNextCursor: page.nextCursor,
        clearIncidentsNextCursor: page.nextCursor == null,
        successMessage: 'Investigation for ${event.incidentId} updated.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update investigation: $e'));
    }
  }

  Future<void> _onReviewIncident(
    ReviewIncidentEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      final updated = await repository.reviewIncident(
        incidentId: event.incidentId,
        reviewNotes: event.reviewNotes,
        expectedVersion: event.expectedVersion,
      );
      final updatedList = state.incidents
          .map((i) => i.id == updated.id ? updated : i)
          .toList();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: updatedList,
        successMessage: 'Incident ${updated.id} moved to review.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to review incident: $e'));
    }
  }

  Future<void> _onCloseIncident(
    CloseIncidentEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      final updated = await repository.closeIncident(
        incidentId: event.incidentId,
        closedBy: event.closedBy,
        remarks: event.remarks,
        expectedVersion: event.expectedVersion,
      );
      final updatedList = state.incidents
          .map((i) => i.id == updated.id ? updated : i)
          .toList();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: updatedList,
        successMessage: 'Incident ${updated.id} closed & approved.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to close incident: $e'));
    }
  }

  Future<void> _onSubmitInspection(
    SubmitInspectionEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      await repository.submitInspection(event.inspection);
      final inspections = await repository.getInspections();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        inspections: inspections,
        successMessage: 'Inspection ${event.inspection.id} submitted.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to submit inspection: $e'));
    }
  }

  Future<void> _onIssuePpe(
    IssuePpeEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      await repository.issuePpe(event.record);
      final ppeItems = await repository.getPpeInventory();
      final ppeIssuances = await repository.getPpeIssuances();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        ppeItems: ppeItems,
        ppeIssuances: ppeIssuances,
        successMessage: 'PPE ${event.record.ppeItemName} issued to ${event.record.labourName}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to issue PPE: $e'));
    }
  }

  Future<void> _onCreatePermit(
    CreatePermitEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      await repository.createPermit(event.permit);
      final permits = await repository.getPermits();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        permits: permits,
        successMessage: 'Permit ${event.permit.id} requested for approval.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to create permit: $e'));
    }
  }

  Future<void> _onReviewPermit(
    ReviewPermitEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      await repository.reviewPermit(
        permitId: event.permitId,
        isApproved: event.isApproved,
        reviewerName: event.reviewerName,
        remarks: event.remarks,
      );
      final permits = await repository.getPermits();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        permits: permits,
        successMessage: event.isApproved
            ? 'Permit ${event.permitId} approved & active.'
            : 'Permit ${event.permitId} closed/revoked.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to review permit: $e'));
    }
  }

  void _onClearMessages(
    ClearSafetyMessagesEvent event,
    Emitter<SafetyOperationsState> emit,
  ) {
    emit(state.copyWith(
      successMessage: null,
      errorMessage: null,
    ));
  }
}
