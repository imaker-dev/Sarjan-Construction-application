import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';

class MachineryFuelState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final bool isLoadingFills;
  final List<MachineOptionItem> sites;
  final String? selectedSiteId;
  final String? machineryDepartmentId;
  final List<FuelStorage> storages;
  final String? selectedStorageId;
  final List<MachineRecord> machines;
  final List<MachineOptionItem> employees;
  final List<MachineryOperatorRecord> operators;
  final List<FuelFillRecord> storageIssues;
  final List<FuelRequestRecord> requests;
  final List<FuelReceiptRecord> receipts;
  final List<FuelFillRecord> machineFills;
  final String? successMessage;
  final String? errorMessage;

  const MachineryFuelState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.isLoadingFills = false,
    this.sites = const [],
    this.selectedSiteId,
    this.machineryDepartmentId,
    this.storages = const [],
    this.selectedStorageId,
    this.machines = const [],
    this.employees = const [],
    this.operators = const [],
    this.storageIssues = const [],
    this.requests = const [],
    this.receipts = const [],
    this.machineFills = const [],
    this.successMessage,
    this.errorMessage,
  });

  FuelStorage? get selectedStorage {
    if (selectedStorageId == null) return storages.firstOrNull;
    return storages.where((s) => s.id == selectedStorageId).firstOrNull ??
        storages.firstOrNull;
  }

  MachineryFuelState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    bool? isLoadingFills,
    List<MachineOptionItem>? sites,
    String? selectedSiteId,
    String? machineryDepartmentId,
    List<FuelStorage>? storages,
    String? selectedStorageId,
    bool clearSelectedStorage = false,
    List<MachineRecord>? machines,
    List<MachineOptionItem>? employees,
    List<MachineryOperatorRecord>? operators,
    List<FuelFillRecord>? storageIssues,
    List<FuelRequestRecord>? requests,
    List<FuelReceiptRecord>? receipts,
    List<FuelFillRecord>? machineFills,
    String? successMessage,
    bool clearSuccess = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MachineryFuelState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoadingFills: isLoadingFills ?? this.isLoadingFills,
      sites: sites ?? this.sites,
      selectedSiteId: selectedSiteId ?? this.selectedSiteId,
      machineryDepartmentId:
          machineryDepartmentId ?? this.machineryDepartmentId,
      storages: storages ?? this.storages,
      selectedStorageId: clearSelectedStorage
          ? null
          : (selectedStorageId ?? this.selectedStorageId),
      machines: machines ?? this.machines,
      employees: employees ?? this.employees,
      operators: operators ?? this.operators,
      storageIssues: storageIssues ?? this.storageIssues,
      requests: requests ?? this.requests,
      receipts: receipts ?? this.receipts,
      machineFills: machineFills ?? this.machineFills,
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        isLoadingFills,
        sites,
        selectedSiteId,
        machineryDepartmentId,
        storages,
        selectedStorageId,
        machines,
        employees,
        operators,
        storageIssues,
        requests,
        receipts,
        machineFills,
        successMessage,
        errorMessage,
      ];
}
