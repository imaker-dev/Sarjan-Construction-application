import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/leave/domain/models/leave_models.dart';

class LeaveState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<LeaveRequest> requests;
  final List<LeaveBalance> balances;
  final List<LeaveTypeOption> leaveTypes;
  final String? statusFilter;
  final String? errorMessage;
  final String? successMessage;

  const LeaveState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.requests = const [],
    this.balances = const [],
    this.leaveTypes = const [],
    this.statusFilter,
    this.errorMessage,
    this.successMessage,
  });

  LeaveState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<LeaveRequest>? requests,
    List<LeaveBalance>? balances,
    List<LeaveTypeOption>? leaveTypes,
    String? statusFilter,
    bool clearStatusFilter = false,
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
        errorMessage,
        successMessage,
      ];
}
