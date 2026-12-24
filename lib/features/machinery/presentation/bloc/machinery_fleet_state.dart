import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';

class MachineryFleetState extends Equatable {
  final bool isLoading;
  final bool isLoadingMore;
  final bool isScanning;
  final List<MachineRecord> machines;
  final List<MachineOptionItem> sites;
  final String? selectedSiteId;
  final String? selectedStatus;
  final String? selectedOwnershipType;
  final String searchQuery;
  final String? nextCursor;
  final MachineRecord? scannedMachine;
  final String? errorMessage;

  const MachineryFleetState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isScanning = false,
    this.machines = const [],
    this.sites = const [],
    this.selectedSiteId,
    this.selectedStatus,
    this.selectedOwnershipType,
    this.searchQuery = '',
    this.nextCursor,
    this.scannedMachine,
    this.errorMessage,
  });

  MachineryFleetState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    bool? isScanning,
    List<MachineRecord>? machines,
    List<MachineOptionItem>? sites,
    String? selectedSiteId,
    bool clearSiteId = false,
    String? selectedStatus,
    bool clearStatus = false,
    String? selectedOwnershipType,
    bool clearOwnershipType = false,
    String? searchQuery,
    String? nextCursor,
    bool clearNextCursor = false,
    MachineRecord? scannedMachine,
    bool clearScannedMachine = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MachineryFleetState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isScanning: isScanning ?? this.isScanning,
      machines: machines ?? this.machines,
      sites: sites ?? this.sites,
      selectedSiteId:
          clearSiteId ? null : (selectedSiteId ?? this.selectedSiteId),
      selectedStatus:
          clearStatus ? null : (selectedStatus ?? this.selectedStatus),
      selectedOwnershipType: clearOwnershipType
          ? null
          : (selectedOwnershipType ?? this.selectedOwnershipType),
      searchQuery: searchQuery ?? this.searchQuery,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      scannedMachine:
          clearScannedMachine ? null : (scannedMachine ?? this.scannedMachine),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isLoadingMore,
        isScanning,
        machines,
        sites,
        selectedSiteId,
        selectedStatus,
        selectedOwnershipType,
        searchQuery,
        nextCursor,
        scannedMachine,
        errorMessage,
      ];
}
