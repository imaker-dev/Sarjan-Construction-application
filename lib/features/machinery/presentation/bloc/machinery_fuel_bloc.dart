import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_fuel_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_state.dart';
import 'package:uuid/uuid.dart';

class MachineryFuelBloc extends Bloc<MachineryFuelEvent, MachineryFuelState> {
  final MachineryFuelRepository _fuelRepo;
  final MachineryOnboardingRepository _onboardingRepo;
  final MachineryOperatorRepository _operatorRepo;

  MachineryFuelBloc({
    required MachineryFuelRepository fuelRepository,
    required MachineryOnboardingRepository onboardingRepository,
    required MachineryOperatorRepository operatorRepository,
  })  : _fuelRepo = fuelRepository,
        _onboardingRepo = onboardingRepository,
        _operatorRepo = operatorRepository,
        super(const MachineryFuelState()) {
    on<LoadFuelWorkspaceRequested>(_onLoadWorkspace);
    on<SelectFuelStorageRequested>(_onSelectStorage);
    on<SubmitDirectFuelIssueRequested>(_onSubmitDirectIssue);
    on<AcknowledgeFuelIssueRequested>(_onAcknowledgeIssue);
    on<CreateFuelStorageRequested>(_onCreateStorage);
    on<PostFuelOpeningBalanceRequested>(_onPostOpeningBalance);
    on<CreateFuelReceiptRequested>(_onCreateReceipt);
    on<UpdateFuelReceiptRequested>(_onUpdateReceipt);
    on<PostFuelReceiptRequested>(_onPostReceipt);
    on<DiscardFuelReceiptRequested>(_onDiscardReceipt);
    on<SubmitFuelCountRequested>(_onSubmitCount);
    on<CreateFuelAdjustmentRequested>(_onCreateAdjustment);
    on<CreateFuelTransferRequested>(_onCreateTransfer);
    on<CreateFuelRequestRequested>(_onCreateRequest);
    on<UpdateFuelRequestRequested>(_onUpdateRequest);
    on<DecideFuelRequestRequested>(_onDecideRequest);
    on<CloseFuelRequestRemainderRequested>(_onCloseRequestRemainder);
    on<CreateFuelReturnRequested>(_onCreateReturn);
    on<LoadMachineFuelHistoryRequested>(_onLoadMachineFills);
    on<ClearMachineryFuelMessages>(
      (_, emit) => emit(state.copyWith(clearSuccess: true, clearError: true)),
    );
  }

  Future<void> _onLoadWorkspace(
    LoadFuelWorkspaceRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    List<MachineOptionItem> sites = state.sites;
    if (sites.isEmpty) {
      final sitesRes = await _fuelRepo.listSites();
      sitesRes.fold((_) {}, (list) => sites = list);
    }

    final siteId = event.siteId ?? state.selectedSiteId ?? sites.firstOrNull?.id;

    String? deptId = state.machineryDepartmentId;
    if (deptId == null) {
      final deptRes = await _onboardingRepo.listDepartments(
        siteId: siteId,
        category: 'MACHINERY',
      );
      deptRes.fold((_) {}, (list) {
        if (list.isNotEmpty) deptId = list.first.id;
      });
    }

    final storagesFuture = _fuelRepo.listStorages(siteId: siteId, activeOnly: true);
    final machinesFuture = _onboardingRepo.listMachines(siteId: siteId, limit: 50);
    final employeesFuture = _fuelRepo.listRecipients(siteId: siteId);
    final operatorsFuture = _operatorRepo.listOperators(siteId: siteId, limit: 50);
    final requestsFuture = _fuelRepo.listRequests(siteId: siteId, limit: 50);

    final storagesRes = await storagesFuture;
    final machinesRes = await machinesFuture;
    final employeesRes = await employeesFuture;
    final operatorsRes = await operatorsFuture;
    final requestsRes = await requestsFuture;

    String? err;
    List<FuelStorage> storages = const [];
    storagesRes.fold((f) => err = f.message, (list) => storages = list);

    List<MachineRecord> machines = const [];
    machinesRes.fold(
      (_) {},
      (page) => machines = page.items
          .where((m) => m.energyType == MachineEnergyType.diesel)
          .toList(),
    );

    List<MachineOptionItem> employees = const [];
    employeesRes.fold((_) {}, (list) => employees = list);

    List<MachineryOperatorRecord> operators = const [];
    operatorsRes.fold((_) {}, (page) => operators = page.items);

    List<FuelRequestRecord> requests = const [];
    requestsRes.fold((_) {}, (list) => requests = list);

    final chosenStorageId =
        (event.storageId != null &&
                storages.any((s) => s.id == event.storageId))
            ? event.storageId
            : (state.selectedStorageId != null &&
                    storages.any((s) => s.id == state.selectedStorageId))
                ? state.selectedStorageId
                : storages.firstOrNull?.id;

    List<FuelReceiptRecord> receipts = const [];
    List<FuelFillRecord> storageIssues = const [];
    if (chosenStorageId != null) {
      final recFuture = _fuelRepo.listReceipts(chosenStorageId);
      final issFuture = _fuelRepo.listStorageIssues(chosenStorageId);
      final recRes = await recFuture;
      final issRes = await issFuture;
      recRes.fold((_) {}, (list) => receipts = list);
      issRes.fold((_) {}, (list) => storageIssues = list);
    }

    emit(
      state.copyWith(
        isLoading: false,
        sites: sites,
        selectedSiteId: siteId,
        machineryDepartmentId: deptId,
        storages: storages,
        selectedStorageId: chosenStorageId,
        clearSelectedStorage: chosenStorageId == null,
        machines: machines,
        employees: employees,
        operators: operators,
        storageIssues: storageIssues,
        requests: requests,
        receipts: receipts,
        errorMessage: storages.isEmpty ? err : null,
      ),
    );
  }

  Future<void> _onSelectStorage(
    SelectFuelStorageRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(selectedStorageId: event.storageId, clearError: true));
    final recFuture = _fuelRepo.listReceipts(event.storageId);
    final issFuture = _fuelRepo.listStorageIssues(event.storageId);
    final recRes = await recFuture;
    final issRes = await issFuture;
    List<FuelReceiptRecord> receipts = state.receipts;
    List<FuelFillRecord> storageIssues = state.storageIssues;
    String? err;
    recRes.fold((f) => err = f.message, (list) => receipts = list);
    issRes.fold((_) {}, (list) => storageIssues = list);
    emit(
      state.copyWith(
        receipts: receipts,
        storageIssues: storageIssues,
        errorMessage: err,
      ),
    );
  }

  Future<void> _onSubmitDirectIssue(
    SubmitDirectFuelIssueRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.postDirectIssue(event.payload);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (fill) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage:
                'Direct fuel issue posted (${fill.issueCode.isNotEmpty ? fill.issueCode : fill.quantityLitres} • ${fill.quantityLitres} L).',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: state.selectedStorageId,
          ),
        );
      },
    );
  }

  Future<void> _onAcknowledgeIssue(
    AcknowledgeFuelIssueRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.acknowledgeIssue(
      event.issueId,
      outcome: event.outcome,
      acknowledgedQuantityLitres: event.acknowledgedQuantityLitres,
      note: event.note,
      evidenceDocumentIds: event.evidenceDocumentIds,
      expectedVersion: event.expectedVersion,
      idempotencyKey: const Uuid().v4(),
    );
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (updated) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage:
                'Acknowledgement updated (${updated.acknowledgement.label}).',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: state.selectedStorageId,
          ),
        );
      },
    );
  }

  Future<void> _onCreateStorage(
    CreateFuelStorageRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.createStorage(event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (storage) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            selectedStorageId: storage.id,
            successMessage: 'Storage "${storage.name}" created.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: storage.id,
          ),
        );
      },
    );
  }

  Future<void> _onPostOpeningBalance(
    PostFuelOpeningBalanceRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.postOpeningBalance(event.storageId, event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Opening balance posted.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: event.storageId,
          ),
        );
      },
    );
  }

  Future<void> _onCreateReceipt(
    CreateFuelReceiptRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.createReceipt(event.storageId, event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Fuel delivery draft saved.',
          ),
        );
        add(SelectFuelStorageRequested(event.storageId));
      },
    );
  }

  Future<void> _onUpdateReceipt(
    UpdateFuelReceiptRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.updateReceipt(event.receiptId, event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Fuel receipt updated.',
          ),
        );
        if (state.selectedStorageId != null) {
          add(SelectFuelStorageRequested(state.selectedStorageId!));
        }
      },
    );
  }

  Future<void> _onPostReceipt(
    PostFuelReceiptRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.postReceipt(
      event.receiptId,
      expectedVersion: event.expectedVersion,
      idempotencyKey: const Uuid().v4(),
    );
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Receipt posted and storage stock replenished.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: state.selectedStorageId,
          ),
        );
      },
    );
  }

  Future<void> _onDiscardReceipt(
    DiscardFuelReceiptRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.discardReceipt(
      event.receiptId,
      expectedVersion: event.expectedVersion,
      reason: event.reason,
    );
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Draft receipt discarded.',
          ),
        );
        if (state.selectedStorageId != null) {
          add(SelectFuelStorageRequested(state.selectedStorageId!));
        }
      },
    );
  }

  Future<void> _onSubmitCount(
    SubmitFuelCountRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.submitCount(event.storageId, event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Physical count submitted.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: event.storageId,
          ),
        );
      },
    );
  }

  Future<void> _onCreateAdjustment(
    CreateFuelAdjustmentRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.createAdjustment(event.storageId, event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Stock adjustment recorded.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: event.storageId,
          ),
        );
      },
    );
  }

  Future<void> _onCreateTransfer(
    CreateFuelTransferRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.createTransfer(event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Tank transfer created.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: state.selectedStorageId,
          ),
        );
      },
    );
  }

  Future<void> _onCreateRequest(
    CreateFuelRequestRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.createRequest(event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Fuel request submitted.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: state.selectedStorageId,
          ),
        );
      },
    );
  }

  Future<void> _onUpdateRequest(
    UpdateFuelRequestRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.updateRequest(event.requestId, event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Fuel request updated.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: state.selectedStorageId,
          ),
        );
      },
    );
  }

  Future<void> _onDecideRequest(
    DecideFuelRequestRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.decideRequest(event.requestId, event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Fuel request decision recorded.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: state.selectedStorageId,
          ),
        );
      },
    );
  }

  Future<void> _onCloseRequestRemainder(
    CloseFuelRequestRemainderRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res =
        await _fuelRepo.closeRequestRemainder(event.requestId, event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Fuel request remainder closed.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: state.selectedStorageId,
          ),
        );
      },
    );
  }

  Future<void> _onCreateReturn(
    CreateFuelReturnRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));
    final res = await _fuelRepo.createReturn(event.body);
    await res.fold(
      (f) async => emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      (_) async {
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: 'Fuel return recorded.',
          ),
        );
        add(
          LoadFuelWorkspaceRequested(
            siteId: state.selectedSiteId,
            storageId: state.selectedStorageId,
          ),
        );
      },
    );
  }

  Future<void> _onLoadMachineFills(
    LoadMachineFuelHistoryRequested event,
    Emitter<MachineryFuelState> emit,
  ) async {
    emit(state.copyWith(isLoadingFills: true, clearError: true));
    final res = await _fuelRepo.getMachineFills(
      event.machineId,
      from: event.from,
      to: event.to,
    );
    res.fold(
      (f) => emit(
        state.copyWith(isLoadingFills: false, errorMessage: f.message),
      ),
      (fills) => emit(
        state.copyWith(isLoadingFills: false, machineFills: fills),
      ),
    );
  }
}
