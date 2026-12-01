import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/safety/domain/repositories/safety_repository.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_state.dart';

class SafetyOperationsBloc extends Bloc<SafetyOperationsEvent, SafetyOperationsState> {
  final SafetyRepository repository;

  SafetyOperationsBloc({required this.repository}) : super(const SafetyOperationsState()) {
    on<LoadSafetyOperationsEvent>(_onLoadSafetyOperations);
    on<ReportIncidentEvent>(_onReportIncident);
    on<UpdateInvestigationEvent>(_onUpdateInvestigation);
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
      final incidents = await repository.getIncidents();
      final inspections = await repository.getInspections();
      final ppeItems = await repository.getPpeInventory();
      final ppeIssuances = await repository.getPpeIssuances();
      final permits = await repository.getPermits();

      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: incidents,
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

  Future<void> _onReportIncident(
    ReportIncidentEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      await repository.reportIncident(event.incident);
      final incidents = await repository.getIncidents();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: incidents,
        successMessage: 'Incident ${event.incident.id} reported successfully.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to report incident: $e'));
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
      final incidents = await repository.getIncidents();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: incidents,
        successMessage: 'Investigation for ${event.incidentId} updated.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update investigation: $e'));
    }
  }

  Future<void> _onCloseIncident(
    CloseIncidentEvent event,
    Emitter<SafetyOperationsState> emit,
  ) async {
    try {
      await repository.closeIncident(
        incidentId: event.incidentId,
        closedBy: event.closedBy,
        remarks: event.remarks,
      );
      final incidents = await repository.getIncidents();
      emit(state.copyWith(
        status: SafetyOperationsStatus.success,
        incidents: incidents,
        successMessage: 'Incident ${event.incidentId} closed & approved.',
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
