import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/workforce/domain/repositories/workforce_repository.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';

class WorkforceBloc extends Bloc<WorkforceEvent, WorkforceState> {
  final WorkforceRepository repository;

  WorkforceBloc({required this.repository}) : super(const WorkforceState()) {
    on<LoadWorkforceEvent>(_onLoadWorkforce);
    on<SearchLabourEvent>(_onSearchLabour);
    on<FilterLabourEvent>(_onFilterLabour);
    on<RegisterNewLabourEvent>(_onRegisterNewLabour);
    on<RecordManualAttendanceEvent>(_onRecordManualAttendance);
    on<DeactivateLabourEvent>(_onDeactivateLabour);
    on<ReonboardLabourEvent>(_onReonboardLabour);
    on<VerifyQrEvent>(_onVerifyQr);
    on<ClearWorkforceMessagesEvent>(_onClearMessages);
    on<LoadAttendanceExceptionsEvent>(_onLoadAttendanceExceptions);
    on<RequestAttendanceCorrectionEvent>(_onRequestAttendanceCorrection);
    on<ReviewAttendanceCorrectionEvent>(_onReviewAttendanceCorrection);
    on<TriggerAutoCheckoutEvent>(_onTriggerAutoCheckout);
    on<RequestGeofenceExceptionEvent>(_onRequestGeofenceException);
    on<ReviewGeofenceExceptionEvent>(_onReviewGeofenceException);
  }

  Future<void> _onLoadWorkforce(
    LoadWorkforceEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    emit(state.copyWith(status: WorkforceStatus.loading));
    try {
      final labours = await repository.getLabourList();
      final attendance = await repository.getAttendanceRegister();
      final sevenDayAbsences = await repository.getSevenDayAbsenceList();
      final corrections = await repository.getAttendanceCorrections();
      final autoCheckouts = await repository.getAutoCheckoutRecords();
      final geofenceExceptions = await repository.getGeofenceExceptions();

      emit(state.copyWith(
        status: WorkforceStatus.success,
        labours: labours,
        allLabours: labours,
        attendanceEntries: attendance,
        sevenDayAbsenceList: sevenDayAbsences,
        corrections: corrections,
        autoCheckoutRecords: autoCheckouts,
        geofenceExceptions: geofenceExceptions,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkforceStatus.failure,
        errorMessage: 'Failed to load workforce data: $e',
      ));
    }
  }

  void _onSearchLabour(
    SearchLabourEvent event,
    Emitter<WorkforceState> emit,
  ) {
    final query = event.query.toLowerCase().trim();
    final filtered = state.allLabours.where((labour) {
      final matchesQuery = query.isEmpty ||
          labour.name.toLowerCase().contains(query) ||
          labour.id.toLowerCase().contains(query) ||
          labour.contractor.toLowerCase().contains(query) ||
          labour.skillCategory.toLowerCase().contains(query) ||
          labour.mobileNumber.contains(query);

      final matchesContractor = state.selectedContractor == null ||
          state.selectedContractor == 'All' ||
          labour.contractor == state.selectedContractor;

      final matchesSkill = state.selectedSkill == null ||
          state.selectedSkill == 'All' ||
          labour.skillCategory == state.selectedSkill;

      final matchesStatus = state.selectedStatus == null ||
          labour.cardStatus == state.selectedStatus;

      return matchesQuery && matchesContractor && matchesSkill && matchesStatus;
    }).toList();

    emit(state.copyWith(
      searchQuery: event.query,
      labours: filtered,
    ));
  }

  void _onFilterLabour(
    FilterLabourEvent event,
    Emitter<WorkforceState> emit,
  ) {
    final filtered = state.allLabours.where((labour) {
      final query = state.searchQuery.toLowerCase().trim();
      final matchesQuery = query.isEmpty ||
          labour.name.toLowerCase().contains(query) ||
          labour.id.toLowerCase().contains(query) ||
          labour.contractor.toLowerCase().contains(query) ||
          labour.skillCategory.toLowerCase().contains(query);

      final matchesContractor = event.contractor == null ||
          event.contractor == 'All' ||
          labour.contractor == event.contractor;

      final matchesSkill = event.skill == null ||
          event.skill == 'All' ||
          labour.skillCategory == event.skill;

      final matchesStatus =
          event.status == null || labour.cardStatus == event.status;

      return matchesQuery && matchesContractor && matchesSkill && matchesStatus;
    }).toList();

    emit(state.copyWith(
      selectedContractor: event.contractor,
      selectedSkill: event.skill,
      selectedStatus: event.status,
      clearSelectedContractor: event.contractor == 'All',
      clearSelectedSkill: event.skill == 'All',
      clearSelectedStatus: event.status == null,
      labours: filtered,
    ));
  }

  Future<void> _onRegisterNewLabour(
    RegisterNewLabourEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    emit(state.copyWith(status: WorkforceStatus.loading));
    try {
      final newLabour = await repository.registerLabour(event.labour);
      final updatedAll = [newLabour, ...state.allLabours];
      emit(state.copyWith(
        status: WorkforceStatus.success,
        allLabours: updatedAll,
        labours: updatedAll,
        successMessage:
            'Worker ${newLabour.name} (${newLabour.id}) registered successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkforceStatus.failure,
        errorMessage: 'Registration failed: $e',
      ));
    }
  }

  Future<void> _onRecordManualAttendance(
    RecordManualAttendanceEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      await repository.recordManualAttendance(
        labourId: event.labourId,
        eventType: event.eventType,
        reason: event.reason,
        time: event.time,
      );
      final updatedAttendance = await repository.getAttendanceRegister();
      final updatedLabours = await repository.getLabourList();
      emit(state.copyWith(
        status: WorkforceStatus.success,
        attendanceEntries: updatedAttendance,
        allLabours: updatedLabours,
        labours: updatedLabours,
        successMessage: 'Attendance entry logged for ${event.labourId}!',
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to record attendance: $e',
      ));
    }
  }

  Future<void> _onDeactivateLabour(
    DeactivateLabourEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      await repository.deactivateLabour(event.labourId, event.reason);
      final updatedLabours = await repository.getLabourList();
      emit(state.copyWith(
        allLabours: updatedLabours,
        labours: updatedLabours,
        successMessage:
            'Labour ID ${event.labourId} card deactivated (${event.reason})',
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Deactivation failed: $e',
      ));
    }
  }

  Future<void> _onReonboardLabour(
    ReonboardLabourEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      await repository.reonboardLabour(event.labour);
      final updatedLabours = await repository.getLabourList();
      final sevenDayAbsences = await repository.getSevenDayAbsenceList();
      emit(state.copyWith(
        allLabours: updatedLabours,
        labours: updatedLabours,
        sevenDayAbsenceList: sevenDayAbsences,
        successMessage:
            'Worker ${event.labour.id} successfully re-onboarded to site!',
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Re-onboarding failed: $e',
      ));
    }
  }

  Future<void> _onVerifyQr(
    VerifyQrEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      final res = await repository.verifyQrToken(event.qrToken);
      emit(state.copyWith(qrVerificationResult: res));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Verification failed: $e',
      ));
    }
  }

  void _onClearMessages(
    ClearWorkforceMessagesEvent event,
    Emitter<WorkforceState> emit,
  ) {
    emit(state.copyWith(
      errorMessage: null,
      successMessage: null,
    ));
  }

  Future<void> _onLoadAttendanceExceptions(
    LoadAttendanceExceptionsEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      final corrections = await repository.getAttendanceCorrections();
      final autoCheckouts = await repository.getAutoCheckoutRecords();
      final geofenceExceptions = await repository.getGeofenceExceptions();
      emit(state.copyWith(
        corrections: corrections,
        autoCheckoutRecords: autoCheckouts,
        geofenceExceptions: geofenceExceptions,
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to load exceptions: $e'));
    }
  }

  Future<void> _onRequestAttendanceCorrection(
    RequestAttendanceCorrectionEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      await repository.requestAttendanceCorrection(event.request);
      final updated = await repository.getAttendanceCorrections();
      emit(state.copyWith(
        corrections: updated,
        successMessage: 'Attendance correction request ${event.request.id} submitted for review.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to submit correction: $e'));
    }
  }

  Future<void> _onReviewAttendanceCorrection(
    ReviewAttendanceCorrectionEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      await repository.reviewAttendanceCorrection(
        requestId: event.requestId,
        isApproved: event.isApproved,
        reviewerName: event.reviewerName,
        remarks: event.remarks,
      );
      final updatedCorrections = await repository.getAttendanceCorrections();
      final updatedAttendance = await repository.getAttendanceRegister();
      emit(state.copyWith(
        corrections: updatedCorrections,
        attendanceEntries: updatedAttendance,
        successMessage: 'Correction ${event.requestId} ${event.isApproved ? WorkforceStrings.approved : WorkforceStrings.rejected}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Review decision failed: $e'));
    }
  }

  Future<void> _onTriggerAutoCheckout(
    TriggerAutoCheckoutEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      await repository.triggerSimulatedAutoCheckout();
      final updated = await repository.getAutoCheckoutRecords();
      emit(state.copyWith(
        autoCheckoutRecords: updated,
        successMessage: 'Automated checkout schedule batch processed successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Auto-checkout trigger failed: $e'));
    }
  }

  Future<void> _onRequestGeofenceException(
    RequestGeofenceExceptionEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      await repository.requestGeofenceException(event.request);
      final updated = await repository.getGeofenceExceptions();
      emit(state.copyWith(
        geofenceExceptions: updated,
        successMessage: 'Geofence exception requested for ${event.request.labourName}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to request geofence exception: $e'));
    }
  }

  Future<void> _onReviewGeofenceException(
    ReviewGeofenceExceptionEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    try {
      await repository.reviewGeofenceException(
        requestId: event.requestId,
        isApproved: event.isApproved,
        piName: event.piName,
        remarks: event.remarks,
      );
      final updated = await repository.getGeofenceExceptions();
      emit(state.copyWith(
        geofenceExceptions: updated,
        successMessage: 'Geofence exception ${event.requestId} ${event.isApproved ? WorkforceStrings.approvedByPi : WorkforceStrings.rejected}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Geofence review failed: $e'));
    }
  }
}
