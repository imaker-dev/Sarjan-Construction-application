import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/leave/domain/models/leave_models.dart';

class LeaveState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<LeaveRequest> requests;
  final List<LeaveBalance> balances;
  final List<LeaveTypeOption> leaveTypes;
  final String? statusFilter;
  final int selectedYear;
  final String? errorMessage;
  final String? successMessage;

  const LeaveState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.requests = const [],
    this.balances = const [],
    this.leaveTypes = const [],
    this.statusFilter,
    required this.selectedYear,
    this.errorMessage,
    this.successMessage,
  });

  factory LeaveState.initial() =>
      LeaveState(selectedYear: DateTime.now().toUtc().year);

  LeaveState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<LeaveRequest>? requests,
    List<LeaveBalance>? balances,
    List<LeaveTypeOption>? leaveTypes,
    String? statusFilter,
    bool clearStatusFilter = false,
    int? selectedYear,
    String? errorMessage,
    String? successMessage,
  }) {
    return LeaveState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      requests: requests ?? this.requests,
      balances: balances ?? this.balances,
      leaveTypes: leaveTypes ?? this.leaveTypes,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      selectedYear: selectedYear ?? this.selectedYear,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        requests,
        balances,
        leaveTypes,
        statusFilter,
        selectedYear,
        errorMessage,
        successMessage,
      ];
}
