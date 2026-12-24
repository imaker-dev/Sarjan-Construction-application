import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/errors/failures.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_state.dart';

class MachineOnboardingBloc
    extends Bloc<MachineOnboardingEvent, MachineOnboardingState> {
  final MachineryOnboardingRepository _repository;

  MachineOnboardingBloc({required MachineryOnboardingRepository repository})
      : _repository = repository,
        super(const MachineOnboardingState()) {
    on<LoadMachineFormLookupsRequested>(_onLoadLookups);
    on<LoadProvidersForOwnershipRequested>(_onLoadProvidersForOwnership);
    on<LoadDepartmentsForSiteRequested>(_onLoadDepartmentsForSite);
    on<LoadContractorsRequested>(_onLoadContractors);
    on<LoadMachineDetailRequested>(_onLoadDetail);
    on<CreateMachineDraftRequested>(_onCreateDraft);
    on<UpdateMachineDraftRequested>(_onUpdateDraft);
    on<UploadAndAttachPhotoRequested>(_onUploadAndAttachPhoto);
    on<SetPrimaryPhotoRequested>(_onSetPrimaryPhoto);
    on<UploadAndAttachDocumentRequested>(_onUploadAndAttachDocument);
    on<SubmitMachineRequested>(_onSubmit);
    on<ResubmitMachineRequested>(_onResubmit);
    on<UpdateMachineRegisterStateRequested>(_onUpdateRegisterState);
    on<LoadMachineQrCardRequested>(_onLoadQrCard);
    on<IssueMachineQrRequested>(_onIssueQr);
    on<ReissueMachineQrRequested>(_onReissueQr);
    on<RevokeMachineQrRequested>(_onRevokeQr);
    on<ClearMachineOnboardingMessages>(_onClearMessages);
  }

  int? _statusCodeOf(Failure failure) =>
      failure is ServerFailure ? failure.statusCode : null;

  Future<void> _onLoadLookups(
    LoadMachineFormLookupsRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(state.copyWith(isLoadingLookups: true, clearError: true));

    final sitesFuture = _repository.listSites();
    final deptsFuture = _repository.listDepartments(
      siteId: event.siteId,
      category: 'MACHINERY',
    );
    final catsFuture = _repository.listCategories();
    final providersFuture = _fetchProvidersForOwnership(event.ownershipType);
    final docTypesFuture = _repository.listDocumentTypes();

    final sitesRes = await sitesFuture;
    final deptsRes = await deptsFuture;
    final catsRes = await catsFuture;
    final providers = await providersFuture;
    final docTypesRes = await docTypesFuture;

    List<MachineOptionItem> sites = state.sites;
    List<MachineOptionItem> depts = state.departments;
    List<MachineOptionItem> cats = state.categories;
    List<MachineOptionItem> docTypes = state.documentTypes;

    sitesRes.fold((_) {}, (d) => sites = d);
    deptsRes.fold((_) {}, (d) => depts = d);
    catsRes.fold((_) {}, (d) => cats = d);
    docTypesRes.fold((_) {}, (d) => docTypes = d);

    emit(
      state.copyWith(
        isLoadingLookups: false,
        sites: sites,
        departments: depts,
        categories: cats,
        providers: providers,
        documentTypes: docTypes,
      ),
    );
  }

  Future<List<MachineryProviderItem>> _fetchProvidersForOwnership(
    MachineOwnershipType ownershipType,
  ) async {
    switch (ownershipType) {
      case MachineOwnershipType.companyOwned:
        final res = await _repository.listProviders(role: 'SUPPLIER');
        return res.fold((_) => const [], (d) => d);
      case MachineOwnershipType.rented:
        final res = await _repository.listProviders(role: 'RENTAL_VENDOR');
        return res.fold((_) => const [], (d) => d);
      case MachineOwnershipType.clientProvided:
      case MachineOwnershipType.subcontractorProvided:
        final results = await Future.wait([
          _repository.listProviders(role: 'CLIENT'),
          _repository.listProviders(role: 'OTHER_PROVIDER'),
        ]);
        final byId = <String, MachineryProviderItem>{};
        for (final res in results) {
          res.fold((_) {}, (items) {
            for (final item in items) {
              byId[item.id] = item;
            }
          });
        }
        return byId.values.toList();
    }
  }

  Future<void> _onLoadProvidersForOwnership(
    LoadProvidersForOwnershipRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    final providers = await _fetchProvidersForOwnership(event.ownershipType);
    emit(state.copyWith(providers: providers));
  }

  Future<void> _onLoadContractors(
    LoadContractorsRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    if (state.contractors.isNotEmpty) return;
    final res = await _repository.listContractors();
    res.fold((_) {}, (d) => emit(state.copyWith(contractors: d)));
  }

  Future<void> _onLoadDepartmentsForSite(
    LoadDepartmentsForSiteRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    final res = await _repository.listDepartments(
      siteId: event.siteId,
      category: 'MACHINERY',
    );
    res.fold(
      (_) {},
      (depts) => emit(state.copyWith(departments: depts)),
    );
  }

  Future<void> _onLoadDetail(
    LoadMachineDetailRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(state.copyWith(isLoadingDetail: true, clearError: true));

    final detailRes = await _repository.getMachineDetail(event.machineId);
    final subsRes = await _repository.getSubmissions(event.machineId);
    final eventsRes = await _repository.getEvents(event.machineId);

    List<MachineSubmission> submissions = state.submissions;
    List<MachineLifecycleEvent> events = state.events;
    subsRes.fold((_) {}, (d) => submissions = d);
    eventsRes.fold((_) {}, (d) => events = d);

    MachineRecord? loadedMachine;
    detailRes.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingDetail: false,
          submissions: submissions,
          events: events,
          errorMessage: failure.message,
          errorStatusCode: _statusCodeOf(failure),
        ),
      ),
      (machine) {
        loadedMachine = machine;
        emit(
          state.copyWith(
            isLoadingDetail: false,
            machine: machine,
            submissions: submissions,
            events: events,
          ),
        );
      },
    );

    if (loadedMachine != null &&
        loadedMachine!.status == MachineStatus.registered) {
      final qrRes = await _repository.getPrintableQr(loadedMachine!.id);
      qrRes.fold((_) {}, (card) => emit(state.copyWith(qrCard: card)));
    }
  }

  Future<void> _onCreateDraft(
    CreateMachineDraftRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, clearError: true, clearSuccess: true));
    final res = await _repository.createMachineDraft(event.payload);
    res.fold(
      (failure) => emit(
        state.copyWith(
          isSaving: false,
          errorMessage: failure.message,
          errorStatusCode: _statusCodeOf(failure),
        ),
      ),
      (machine) => emit(
        state.copyWith(
          isSaving: false,
          machine: machine,
          successMessage: 'Draft created: ${machine.code}',
        ),
      ),
    );
  }

  Future<void> _onUpdateDraft(
    UpdateMachineDraftRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, clearError: true, clearSuccess: true));
    final res = await _repository.updateMachineDraft(
      event.machineId,
      event.payload,
    );
    res.fold(
      (failure) => emit(
        state.copyWith(
          isSaving: false,
          errorMessage: failure.message,
          errorStatusCode: _statusCodeOf(failure),
        ),
      ),
      (machine) => emit(
        state.copyWith(
          isSaving: false,
          machine: machine,
          successMessage: 'Draft updated (v${machine.version})',
        ),
      ),
    );
  }

  Future<void> _onUploadAndAttachPhoto(
    UploadAndAttachPhotoRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isUploadingEvidence: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final uploadRes = await _repository.uploadEvidenceFile(
      filePath: event.filePath,
      siteId: event.siteId,
    );

    await uploadRes.fold(
      (failure) async {
        emit(
          state.copyWith(
            isUploadingEvidence: false,
            errorMessage: failure.message,
            errorStatusCode: _statusCodeOf(failure),
          ),
        );
      },
      (uploaded) async {
        final attachRes = await _repository.attachPhoto(
          event.machineId,
          documentId: uploaded.documentId,
          caption: event.caption,
          sortOrder: event.sortOrder,
        );

        await attachRes.fold(
          (failure) async {
            emit(
              state.copyWith(
                isUploadingEvidence: false,
                errorMessage: failure.message,
                errorStatusCode: _statusCodeOf(failure),
              ),
            );
          },
          (photo) async {
            if (event.markPrimary && photo.id.isNotEmpty) {
              await _repository.setPrimaryPhoto(event.machineId, photo.id);
            }
            final detailRes =
                await _repository.getMachineDetail(event.machineId);
            detailRes.fold(
              (failure) => emit(
                state.copyWith(
                  isUploadingEvidence: false,
                  errorMessage: failure.message,
                  errorStatusCode: _statusCodeOf(failure),
                ),
              ),
              (machine) => emit(
                state.copyWith(
                  isUploadingEvidence: false,
                  machine: machine,
                  successMessage: 'Photo attached',
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onSetPrimaryPhoto(
    SetPrimaryPhotoRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isUploadingEvidence: true,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _repository.setPrimaryPhoto(
      event.machineId,
      event.photoId,
    );
    await res.fold(
      (failure) async => emit(
        state.copyWith(
          isUploadingEvidence: false,
          errorMessage: failure.message,
          errorStatusCode: _statusCodeOf(failure),
        ),
      ),
      (_) async {
        final detailRes = await _repository.getMachineDetail(event.machineId);
        detailRes.fold(
          (failure) => emit(
            state.copyWith(
              isUploadingEvidence: false,
              errorMessage: failure.message,
              errorStatusCode: _statusCodeOf(failure),
            ),
          ),
          (machine) => emit(
            state.copyWith(
              isUploadingEvidence: false,
              machine: machine,
              successMessage: 'Primary photo updated',
            ),
          ),
        );
      },
    );
  }

  Future<void> _onUploadAndAttachDocument(
    UploadAndAttachDocumentRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isUploadingEvidence: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final uploadRes = (event.siteId != null && event.siteId!.isNotEmpty)
        ? await _repository.uploadSiteDocument(
            siteId: event.siteId!,
            filePath: event.filePath,
            documentType: 'OTHER',
            documentNumber: event.documentNumber,
            issueDate: event.issueDate,
          )
        : await _repository.uploadEvidenceFile(
            filePath: event.filePath,
            siteId: event.siteId,
          );

    await uploadRes.fold(
      (failure) async => emit(
        state.copyWith(
          isUploadingEvidence: false,
          errorMessage: failure.message,
          errorStatusCode: _statusCodeOf(failure),
        ),
      ),
      (uploaded) async {
        final attachRes = await _repository.attachDocument(
          event.machineId,
          documentId: uploaded.documentId,
          documentTypeId: event.documentTypeId ?? uploaded.documentTypeId,
          documentNumber: event.documentNumber,
          issueDate: event.issueDate,
          expiryDate: event.expiryDate,
          remarks: event.remarks,
        );

        await attachRes.fold(
          (failure) async => emit(
            state.copyWith(
              isUploadingEvidence: false,
              errorMessage: failure.message,
              errorStatusCode: _statusCodeOf(failure),
            ),
          ),
          (attachedDoc) async {
            final detailRes =
                await _repository.getMachineDetail(event.machineId);
            detailRes.fold(
              (failure) => emit(
                state.copyWith(
                  isUploadingEvidence: false,
                  errorMessage: failure.message,
                  errorStatusCode: _statusCodeOf(failure),
                ),
              ),
              (machine) {
                final hasDoc = machine.documents.any(
                  (d) =>
                      d.id == attachedDoc.id ||
                      d.documentId == attachedDoc.documentId,
                );
                final updatedMachine = hasDoc
                    ? machine
                    : machine.copyWith(
                        documents: [...machine.documents, attachedDoc],
                      );
                emit(
                  state.copyWith(
                    isUploadingEvidence: false,
                    machine: updatedMachine,
                    successMessage: 'Document attached',
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _onSubmit(
    SubmitMachineRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _repository.submitMachine(
      event.machineId,
      expectedVersion: event.expectedVersion,
    );
    res.fold(
      (failure) => emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: failure.message,
          errorStatusCode: _statusCodeOf(failure),
        ),
      ),
      (machine) => emit(
        state.copyWith(
          isSubmitting: false,
          machine: machine,
          successMessage: 'Machine ${machine.code} submitted for review',
        ),
      ),
    );
  }

  Future<void> _onResubmit(
    ResubmitMachineRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _repository.resubmitMachine(
      event.machineId,
      expectedVersion: event.expectedVersion,
    );
    res.fold(
      (failure) => emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: failure.message,
          errorStatusCode: _statusCodeOf(failure),
        ),
      ),
      (machine) => emit(
        state.copyWith(
          isSubmitting: false,
          machine: machine,
          successMessage: 'Machine ${machine.code} resubmitted for review',
        ),
      ),
    );
  }

  Future<void> _onUpdateRegisterState(
    UpdateMachineRegisterStateRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final res = await _repository.updateRegisterState(
      event.machineId,
      expectedVersion: event.expectedVersion,
      registerState: event.registerState,
      reason: event.reason,
    );
    await res.fold(
      (failure) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            errorMessage: failure.message,
            errorStatusCode: _statusCodeOf(failure),
          ),
        );
      },
      (machine) async {
        final eventsRes = await _repository.getEvents(machine.id);
        final events = eventsRes.fold((_) => state.events, (d) => d);
        emit(
          state.copyWith(
            isSubmitting: false,
            machine: machine,
            events: events,
            successMessage:
                'Register state updated to ${machine.registerState?.label ?? event.registerState}',
          ),
        );
      },
    );
  }

  Future<void> _onLoadQrCard(
    LoadMachineQrCardRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(state.copyWith(isQrBusy: true, clearError: true));
    final res = await _repository.getPrintableQr(event.machineId);
    res.fold(
      (failure) => emit(
        state.copyWith(
          isQrBusy: false,
          errorMessage: failure.message,
          errorStatusCode: _statusCodeOf(failure),
        ),
      ),
      (card) => emit(state.copyWith(isQrBusy: false, qrCard: card)),
    );
  }

  Future<void> _onIssueQr(
    IssueMachineQrRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(state.copyWith(isQrBusy: true, clearError: true, clearSuccess: true));
    final res = await _repository.issueQr(event.machineId);
    await res.fold(
      (failure) async {
        emit(
          state.copyWith(
            isQrBusy: false,
            errorMessage: failure.message,
            errorStatusCode: _statusCodeOf(failure),
          ),
        );
      },
      (issuedCard) async {
        final printRes = await _repository.getPrintableQr(event.machineId);
        final resolvedCard = printRes.fold((_) => issuedCard, (c) => c);
        final eventsRes = await _repository.getEvents(event.machineId);
        final events = eventsRes.fold((_) => state.events, (d) => d);
        emit(
          state.copyWith(
            isQrBusy: false,
            qrCard: resolvedCard,
            events: events,
            successMessage: 'QR card issued',
          ),
        );
      },
    );
  }

  Future<void> _onReissueQr(
    ReissueMachineQrRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(state.copyWith(isQrBusy: true, clearError: true, clearSuccess: true));
    final res = await _repository.reissueQr(
      event.machineId,
      reason: event.reason,
    );
    await res.fold(
      (failure) async {
        emit(
          state.copyWith(
            isQrBusy: false,
            errorMessage: failure.message,
            errorStatusCode: _statusCodeOf(failure),
          ),
        );
      },
      (reissuedCard) async {
        final printRes = await _repository.getPrintableQr(event.machineId);
        final resolvedCard = printRes.fold((_) => reissuedCard, (c) => c);
        final eventsRes = await _repository.getEvents(event.machineId);
        final events = eventsRes.fold((_) => state.events, (d) => d);
        emit(
          state.copyWith(
            isQrBusy: false,
            qrCard: resolvedCard,
            events: events,
            successMessage: 'QR card reissued',
          ),
        );
      },
    );
  }

  Future<void> _onRevokeQr(
    RevokeMachineQrRequested event,
    Emitter<MachineOnboardingState> emit,
  ) async {
    emit(state.copyWith(isQrBusy: true, clearError: true, clearSuccess: true));
    final res = await _repository.revokeQr(
      event.machineId,
      reason: event.reason,
    );
    await res.fold(
      (failure) async {
        emit(
          state.copyWith(
            isQrBusy: false,
            errorMessage: failure.message,
            errorStatusCode: _statusCodeOf(failure),
          ),
        );
      },
      (revokedCard) async {
        final eventsRes = await _repository.getEvents(event.machineId);
        final events = eventsRes.fold((_) => state.events, (d) => d);
        emit(
          state.copyWith(
            isQrBusy: false,
            qrCard: revokedCard,
            events: events,
            successMessage: 'QR card revoked',
          ),
        );
      },
    );
  }

  void _onClearMessages(
    ClearMachineOnboardingMessages event,
    Emitter<MachineOnboardingState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
