import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/tasks/domain/models/safety_task.dart';

enum TasksStatus { initial, loading, success, failure }

class TasksState extends Equatable {
  final TasksStatus status;
  final List<SafetyTask> tasks;
  final List<SafetyTask> allTasks;
  final String searchQuery;
  final TaskPriority? selectedPriority;
  final TaskStatus? selectedStatus;
  final TaskSourceType? selectedSourceType;
  final String? selectedDepartment;
  final String? errorMessage;
  final String? successMessage;

  const TasksState({
    this.status = TasksStatus.initial,
    this.tasks = const [],
    this.allTasks = const [],
    this.searchQuery = '',
    this.selectedPriority,
    this.selectedStatus,
    this.selectedSourceType,
    this.selectedDepartment,
    this.errorMessage,
    this.successMessage,
  });

  int get totalCount => allTasks.length;
  int get openCount =>
      allTasks.where((t) => t.status == TaskStatus.open || t.status == TaskStatus.inProgress).length;
  int get submittedCount =>
      allTasks.where((t) => t.status == TaskStatus.submitted).length;
  int get overdueCount =>
      allTasks.where((t) => t.status == TaskStatus.overdue).length;
  int get verifiedCount =>
      allTasks.where((t) => t.status == TaskStatus.verified).length;

  TasksState copyWith({
    TasksStatus? status,
    List<SafetyTask>? tasks,
    List<SafetyTask>? allTasks,
    String? searchQuery,
    TaskPriority? selectedPriority,
    TaskStatus? selectedStatus,
    TaskSourceType? selectedSourceType,
    String? selectedDepartment,
    String? errorMessage,
    String? successMessage,
    bool clearPriority = false,
    bool clearStatus = false,
    bool clearSourceType = false,
    bool clearDepartment = false,
  }) {
    return TasksState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      allTasks: allTasks ?? this.allTasks,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedPriority:
          clearPriority ? null : (selectedPriority ?? this.selectedPriority),
      selectedStatus:
          clearStatus ? null : (selectedStatus ?? this.selectedStatus),
      selectedSourceType: clearSourceType
          ? null
          : (selectedSourceType ?? this.selectedSourceType),
      selectedDepartment: clearDepartment
          ? null
          : (selectedDepartment ?? this.selectedDepartment),
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        tasks,
        allTasks,
        searchQuery,
        selectedPriority,
        selectedStatus,
        selectedSourceType,
        selectedDepartment,
        errorMessage,
        successMessage,
      ];
}
