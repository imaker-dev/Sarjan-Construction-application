import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/repositories/labour_onboarding_repository.dart';

part 'labour_onboarding_event.dart';
part 'labour_onboarding_state.dart';

class LabourOnboardingBloc
    extends Bloc<LabourOnboardingEvent, LabourOnboardingState> {
  LabourOnboardingBloc({
    required LabourOnboardingRepository repository,
  })  : _repository = repository,
        super(const LabourOnboardingState()) {
    on<LoadLabourDirectoryRequested>(_onLoadDirectory);
    on<LoadMoreLaboursRequested>(_onLoadMore);
    on<LoadOnboardingFormDependenciesRequested>(_onLoadDependencies);
    on<LoadEligibleDepartmentsRequested>(_onLoadDepartments);
    on<LookupLabourDuplicatesRequested>(_onLookupDuplicates);
    on<RegisterLabourRequested>(_onRegisterLabour);
    on<CreateContractorRequested>(_onCreateContractor);
    on<LoadLabourDetailRequested>(_onLoadDetail);
    on<UpdateLabourProfileRequested>(_onUpdateProfile);
    on<CreateEngagementRequested>(_onCreateEngagement);
    on<EndEngagementRequested>(_onEndEngagement);
    on<IssueLabourCardRequested>(_onIssueCard);
    on<RevokeLabourCardRequested>(_onRevokeCard);
    on<DownloadLabourCardPdfRequested>(_onDownloadPdf);
    on<ScanLabourQrRequested>(_onScanQr);
    on<ClearLabourFeedbackRequested>(_onClearFeedback);
  }

  final LabourOnboardingRepository _repository;

  Future<void> _onLoadDirectory(
    LoadLabourDirectoryRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoadingList: true,
        statusFilter: event.status,
        queryFilter: event.query,
        skillFilter: event.skillCategory,
        contractorFilter: event.contractorId,
        clearError: true,
      ),
    );
    try {
      final page = await _repository.listLabours(
        status: event.status,
        q: event.query,
        skillCategory: event.skillCategory,
        contractorId: event.contractorId,
      );
      emit(
        state.copyWith(
          labours: page.items,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          hasMore: page.nextCursor != null && page.nextCursor!.isNotEmpty,
          isLoadingList: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoadingList: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    LoadMoreLaboursRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    if (state.isLoadingList ||
        state.isLoadingMore ||
        !state.hasMore ||
        state.nextCursor == null ||
        state.nextCursor!.isEmpty) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true, clearError: true));
    try {
      final page = await _repository.listLabours(
        status: state.statusFilter,
        q: state.queryFilter,
        skillCategory: state.skillFilter,
        contractorId: state.contractorFilter,
        cursor: state.nextCursor,
      );
      final seen = state.labours.map((e) => e.id).toSet();
      final merged = List<LabourRecord>.from(state.labours);
      for (final item in page.items) {
        if (seen.add(item.id)) merged.add(item);
      }
      emit(
        state.copyWith(
          labours: merged,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          hasMore: page.nextCursor != null && page.nextCursor!.isNotEmpty,
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadDependencies(
    LoadOnboardingFormDependenciesRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    try {
      final sites = await _repository.listSites();
      var contractors = state.contractors;
      try {
        final contractorPage = await _repository.listContractors(
          status: 'ACTIVE',
        );
        contractors = contractorPage.items;
      } catch (_) {}

      List<LabourDepartmentOption> departments = state.departments;
      if (sites.isNotEmpty) {
        try {
          departments = await _repository.listEligibleDepartments(sites.first.id);
        } catch (_) {}
      }

      emit(
        state.copyWith(
          sites: sites,
          contractors: contractors,
          departments: departments,
        ),
      );
    } catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  Future<void> _onLoadDepartments(
    LoadEligibleDepartmentsRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    try {
      final departments = await _repository.listEligibleDepartments(event.siteId);
      emit(state.copyWith(departments: departments));
    } catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  Future<void> _onLookupDuplicates(
    LookupLabourDuplicatesRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(state.copyWith(isLookingUp: true, clearError: true));
    try {
      final matches = await _repository.lookupLabours(
        displayName: event.displayName,
        contactPhone: event.contactPhone,
      );
      emit(
        state.copyWith(
          lookupMatches: matches,
          hasRunLookup: true,
          isLookingUp: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLookingUp: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onRegisterLabour(
    RegisterLabourRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
        clearLastCreatedLabour: true,
      ),
    );
    try {
      final created = await _repository.registerLabour(event.request);
      final updated = [created, ...state.labours];
      emit(
        state.copyWith(
          labours: updated,
          lastCreatedLabour: created,
          isSubmitting: false,
          successMessage: 'Labour ${created.displayName} onboarded successfully.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateContractor(
    CreateContractorRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    try {
      final created = await _repository.createContractor(event.request);
      emit(
        state.copyWith(
          contractors: [created, ...state.contractors],
          isSubmitting: false,
          successMessage: 'Contractor ${created.name} created.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadDetail(
    LoadLabourDetailRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(state.copyWith(isLoadingDetail: true, clearError: true));
    try {
      final detail = await _repository.getLabourDetail(event.labourId);
      final engPage = await _repository.listEngagements(event.labourId);
      final card = await _repository.getActiveCard(event.labourId);
      emit(
        state.copyWith(
          selectedLabour: detail,
          engagements: engPage.items,
          activeCard: card,
          clearActiveCard: card == null,
          isLoadingDetail: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoadingDetail: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateProfile(
    UpdateLabourProfileRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    try {
      final updated =
          await _repository.updateLabourProfile(event.labourId, event.payload);
      emit(
        state.copyWith(
          selectedLabour: updated,
          isSubmitting: false,
          successMessage: 'Labour profile updated.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateEngagement(
    CreateEngagementRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    try {
      await _repository.createEngagement(event.labourId, event.request);
      final engPage = await _repository.listEngagements(event.labourId);
      emit(
        state.copyWith(
          engagements: engPage.items,
          isSubmitting: false,
          successMessage: 'Site engagement assigned.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onEndEngagement(
    EndEngagementRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    try {
      await _repository.endEngagement(
        event.labourId,
        event.engagementId,
        note: event.note,
        expectedVersion: event.expectedVersion,
      );
      final engPage = await _repository.listEngagements(event.labourId);
      emit(
        state.copyWith(
          engagements: engPage.items,
          isSubmitting: false,
          successMessage: 'Engagement ended.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onIssueCard(
    IssueLabourCardRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    try {
      final card = await _repository.issueCard(
        event.labourId,
        reason: event.reason,
      );
      emit(
        state.copyWith(
          activeCard: card,
          isSubmitting: false,
          successMessage: 'QR ID card issued.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onRevokeCard(
    RevokeLabourCardRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    try {
      await _repository.revokeCard(
        event.labourId,
        reason: event.reason,
        expectedVersion: event.expectedVersion,
      );
      emit(
        state.copyWith(
          clearActiveCard: true,
          isSubmitting: false,
          successMessage: 'QR ID card revoked.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onDownloadPdf(
    DownloadLabourCardPdfRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
        clearLastDownloadedPdfPath: true,
      ),
    );
    try {
      final bytes = await _repository.downloadCardPdfBytes(
        event.labourId,
        includeContact: event.includeContact,
        includeAddress: event.includeAddress,
      );
      final dir = Directory.systemTemp;
      final file = File('${dir.path}/labour_card_${event.labourId}.pdf');
      await file.writeAsBytes(bytes, flush: true);
      emit(
        state.copyWith(
          isSubmitting: false,
          lastDownloadedPdfPath: file.path,
          successMessage: 'Card PDF saved (${bytes.length} bytes).',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onScanQr(
    ScanLabourQrRequested event,
    Emitter<LabourOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearLastScanResult: true,
      ),
    );
    try {
      final result = await _repository.scanQr(event.qrValue);
      emit(
        state.copyWith(
          isSubmitting: false,
          lastScanResult: result,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _onClearFeedback(
    ClearLabourFeedbackRequested event,
    Emitter<LabourOnboardingState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
