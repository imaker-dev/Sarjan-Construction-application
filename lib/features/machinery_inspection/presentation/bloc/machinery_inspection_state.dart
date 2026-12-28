import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';

class MachineryInspectionState extends Equatable {
  final List<InspectionTaskItem> inboxTasks;
  final String? inboxNextCursor;
  final bool isLoadingInbox;

  final List<InspectionTaskItem> myActiveTasks;
  final String? myActiveNextCursor;
  final bool isLoadingMyActive;
  final String? myStatusFilter;

  final List<InspectionTaskItem> myHistoryTasks;
  final String? myHistoryNextCursor;
  final bool isLoadingHistory;

  final List<InspectionMachineSummary> machines;
  final String? machinesNextCursor;
  final bool isLoadingMachines;

  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;

  const MachineryInspectionState({
    this.inboxTasks = const [],
    this.inboxNextCursor,
    this.isLoadingInbox = false,
    this.myActiveTasks = const [],
    this.myActiveNextCursor,
    this.isLoadingMyActive = false,
    this.myStatusFilter,
    this.myHistoryTasks = const [],
    this.myHistoryNextCursor,
    this.isLoadingHistory = false,
    this.machines = const [],
    this.machinesNextCursor,
    this.isLoadingMachines = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
  });

  MachineryInspectionState copyWith({
    List<InspectionTaskItem>? inboxTasks,
    String? inboxNextCursor,
    bool clearInboxCursor = false,
    bool? isLoadingInbox,
    List<InspectionTaskItem>? myActiveTasks,
    String? myActiveNextCursor,
    bool clearMyActiveCursor = false,
    bool? isLoadingMyActive,
    String? myStatusFilter,
    bool clearMyStatusFilter = false,
    List<InspectionTaskItem>? myHistoryTasks,
    String? myHistoryNextCursor,
    bool clearHistoryCursor = false,
    bool? isLoadingHistory,
    List<InspectionMachineSummary>? machines,
    String? machinesNextCursor,
    bool clearMachinesCursor = false,
    bool? isLoadingMachines,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    bool clearMessages = false,
  }) {
    return MachineryInspectionState(
      inboxTasks: inboxTasks ?? this.inboxTasks,
      inboxNextCursor: clearInboxCursor
          ? null
          : (inboxNextCursor ?? this.inboxNextCursor),
      isLoadingInbox: isLoadingInbox ?? this.isLoadingInbox,
      myActiveTasks: myActiveTasks ?? this.myActiveTasks,
      myActiveNextCursor: clearMyActiveCursor
          ? null
          : (myActiveNextCursor ?? this.myActiveNextCursor),
      isLoadingMyActive: isLoadingMyActive ?? this.isLoadingMyActive,
      myStatusFilter: clearMyStatusFilter
          ? null
          : (myStatusFilter ?? this.myStatusFilter),
      myHistoryTasks: myHistoryTasks ?? this.myHistoryTasks,
      myHistoryNextCursor: clearHistoryCursor
          ? null
          : (myHistoryNextCursor ?? this.myHistoryNextCursor),
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      machines: machines ?? this.machines,
      machinesNextCursor: clearMachinesCursor
          ? null
          : (machinesNextCursor ?? this.machinesNextCursor),
      isLoadingMachines: isLoadingMachines ?? this.isLoadingMachines,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearMessages
          ? null
          : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
    inboxTasks,
    inboxNextCursor,
    isLoadingInbox,
    myActiveTasks,
    myActiveNextCursor,
    isLoadingMyActive,
    myStatusFilter,
    myHistoryTasks,
    myHistoryNextCursor,
    isLoadingHistory,
    machines,
    machinesNextCursor,
    isLoadingMachines,
    isSubmitting,
    errorMessage,
    successMessage,
  ];
}
