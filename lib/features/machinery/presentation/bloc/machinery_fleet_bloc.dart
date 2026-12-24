import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_state.dart';

class MachineryFleetBloc
    extends Bloc<MachineryFleetEvent, MachineryFleetState> {
  final MachineryOnboardingRepository _repository;

  MachineryFleetBloc({required MachineryOnboardingRepository repository})
      : _repository = repository,
        super(const MachineryFleetState()) {
    on<LoadMachineryFleetRequested>(_onLoadFleet);
    on<LoadMoreMachineryFleetRequested>(_onLoadMore);
    on<LookupMachineByCodeRequested>(_onLookupByCode);
    on<SearchMachinesLookupRequested>(_onSearchLookup);
    on<ScanMachineQrRequested>(_onScanQr);
    on<ClearMachineryFleetMessage>(_onClearMessage);
  }

  Future<void> _onLoadFleet(
    LoadMachineryFleetRequested event,
    Emitter<MachineryFleetState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: true,
        clearError: true,
        selectedSiteId: event.siteId,
        clearSiteId: event.siteId == null,
        selectedStatus: event.status,
        clearStatus: event.status == null,
        selectedOwnershipType: event.ownershipType,
        clearOwnershipType: event.ownershipType == null,
        searchQuery: event.q ?? '',
        clearNextCursor: true,
      ),
    );

    final sitesFuture = state.sites.isEmpty
        ? _repository.listSites()
        : Future.value(null);
    final machinesFuture = _repository.listMachines(
      siteId: event.siteId,
      status: event.status,
      ownershipType: event.ownershipType,
      q: event.q,
      limit: 50,
    );

    final sitesResult = await sitesFuture;
    final machinesResult = await machinesFuture;

    List<MachineOptionItem> resolvedSites = state.sites;
    if (sitesResult != null) {
      sitesResult.fold((_) {}, (data) => resolvedSites = data);
    }

    machinesResult.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          sites: resolvedSites,
          errorMessage: failure.message,
        ),
      ),
      (page) => emit(
        state.copyWith(
          isLoading: false,
          sites: resolvedSites,
          machines: page.items,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null || page.nextCursor!.isEmpty,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreMachineryFleetRequested event,
    Emitter<MachineryFleetState> emit,
  ) async {
    final cursor = state.nextCursor;
    if (cursor == null || cursor.isEmpty || state.isLoadingMore) return;

    emit(state.copyWith(isLoadingMore: true, clearError: true));
    final result = await _repository.listMachines(
      siteId: state.selectedSiteId,
      status: state.selectedStatus,
      ownershipType: state.selectedOwnershipType,
      q: state.searchQuery.isEmpty ? null : state.searchQuery,
      cursor: cursor,
      limit: 50,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingMore: false, errorMessage: failure.message),
      ),
      (page) => emit(
        state.copyWith(
          isLoadingMore: false,
          machines: [...state.machines, ...page.items],
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null || page.nextCursor!.isEmpty,
        ),
      ),
    );
  }

  Future<void> _onLookupByCode(
    LookupMachineByCodeRequested event,
    Emitter<MachineryFleetState> emit,
  ) async {
    final code = event.code.trim();
    if (code.isEmpty) return;

    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _repository.lookupByCode(code);
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          machines: const [],
          clearNextCursor: true,
          errorMessage: failure.message,
        ),
      ),
      (machine) => emit(
        state.copyWith(
          isLoading: false,
          machines: [machine],
          clearNextCursor: true,
        ),
      ),
    );
  }

  Future<void> _onSearchLookup(
    SearchMachinesLookupRequested event,
    Emitter<MachineryFleetState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: true,
        clearError: true,
        searchQuery: event.q ?? '',
      ),
    );
    final result = await _repository.lookupMachines(
      q: event.q,
      serial: event.serial,
      manufacturer: event.manufacturer,
      model: event.model,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          machines: const [],
          clearNextCursor: true,
          errorMessage: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(
          isLoading: false,
          machines: items,
          clearNextCursor: true,
        ),
      ),
    );
  }

  Future<void> _onScanQr(
    ScanMachineQrRequested event,
    Emitter<MachineryFleetState> emit,
  ) async {
    emit(
      state.copyWith(
        isScanning: true,
        clearError: true,
        clearScannedMachine: true,
      ),
    );
    final result = await _repository.scanMachineQr(event.qrValue);
    result.fold(
      (failure) => emit(
        state.copyWith(isScanning: false, errorMessage: failure.message),
      ),
      (machine) => emit(
        state.copyWith(isScanning: false, scannedMachine: machine),
      ),
    );
  }

  void _onClearMessage(
    ClearMachineryFleetMessage event,
    Emitter<MachineryFleetState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearScannedMachine: true));
  }
}
