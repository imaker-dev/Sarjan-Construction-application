import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/tasks/domain/models/safety_task.dart';
import 'package:sarjan_construction/features/tasks/domain/repositories/tasks_repository.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_event.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_state.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final TasksRepository repository;

  TasksBloc({required this.repository}) : super(const TasksState()) {
    on<LoadTasksEvent>(_onLoadTasks);
    on<SearchTasksEvent>(_onSearchTasks);
    on<FilterTasksEvent>(_onFilterTasks);
    on<CreateTaskEvent>(_onCreateTask);
    on<AcceptTaskEvent>(_onAcceptTask);
    on<UpdateTaskProgressEvent>(_onUpdateTaskProgress);
    on<SubmitTaskCompletionEvent>(_onSubmitTaskCompletion);
    on<RequestTaskExtensionEvent>(_onRequestTaskExtension);
    on<VerifyTaskCompletionEvent>(_onVerifyTaskCompletion);
    on<EscalateTaskEvent>(_onEscalateTask);
    on<ClearTasksMessagesEvent>(_onClearMessages);
  }

  Future<void> _onLoadTasks(
    LoadTasksEvent event,
    Emitter<TasksState> emit,
  ) async {
    emit(state.copyWith(status: TasksStatus.loading));
    try {
      final tasks = await repository.getTasks();
      emit(state.copyWith(
        status: TasksStatus.success,
        tasks: tasks,
        allTasks: tasks,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: TasksStatus.failure,
        errorMessage: 'Failed to load safety tasks: $e',
      ));
    }
  }

  void _onSearchTasks(
    SearchTasksEvent event,
    Emitter<TasksState> emit,
  ) {
    final query = event.query.toLowerCase().trim();
    final filtered = _filterList(
      allTasks: state.allTasks,
      query: query,
      priority: state.selectedPriority,
      status: state.selectedStatus,
      sourceType: state.selectedSourceType,
      department: state.selectedDepartment,
    );

    emit(state.copyWith(
      searchQuery: event.query,
      tasks: filtered,
    ));
  }

  void _onFilterTasks(
    FilterTasksEvent event,
    Emitter<TasksState> emit,
  ) {
    final filtered = _filterList(
      allTasks: state.allTasks,
      query: state.searchQuery.toLowerCase().trim(),
      priority: event.priority,
      status: event.status,
      sourceType: event.sourceType,
      department: event.department,
    );

    emit(state.copyWith(
      selectedPriority: event.priority,
      selectedStatus: event.status,
      selectedSourceType: event.sourceType,
      selectedDepartment: event.department,
      clearPriority: event.priority == null,
      clearStatus: event.status == null,
      clearSourceType: event.sourceType == null,
      clearDepartment: event.department == null,
      tasks: filtered,
    ));
  }

  List<SafetyTask> _filterList({
    required List<SafetyTask> allTasks,
    required String query,
    TaskPriority? priority,
    TaskStatus? status,
    TaskSourceType? sourceType,
    String? department,
  }) {
    return allTasks.where((task) {
      final matchesQuery = query.isEmpty ||
          task.id.toLowerCase().contains(query) ||
          task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query) ||
          task.sourceReference.toLowerCase().contains(query) ||
          task.assignedPerson.toLowerCase().contains(query) ||
          task.assignedDepartment.toLowerCase().contains(query);

      final matchesPriority = priority == null || task.priority == priority;
      final matchesStatus = status == null || task.status == status;
      final matchesSource = sourceType == null || task.sourceType == sourceType;
      final matchesDept = department == null ||
          department == 'All' ||
          task.assignedDepartment == department;

      return matchesQuery &&
          matchesPriority &&
          matchesStatus &&
          matchesSource &&
          matchesDept;
    }).toList();
  }

  Future<void> _onCreateTask(
    CreateTaskEvent event,
    Emitter<TasksState> emit,
  ) async {
    try {
      await repository.createTask(event.task);
      final tasks = await repository.getTasks();
      emit(state.copyWith(
        status: TasksStatus.success,
        tasks: tasks,
        allTasks: tasks,
        successMessage: 'Safety Task ${event.task.id} created & assigned.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to create task: $e'));
    }
  }

  Future<void> _onAcceptTask(
    AcceptTaskEvent event,
    Emitter<TasksState> emit,
  ) async {
    try {
      await repository.acceptTask(event.taskId, event.assigneeName);
      final tasks = await repository.getTasks();
      emit(state.copyWith(
        status: TasksStatus.success,
        tasks: tasks,
        allTasks: tasks,
        successMessage: 'Assignment accepted for ${event.taskId}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to accept task: $e'));
    }
  }

  Future<void> _onUpdateTaskProgress(
    UpdateTaskProgressEvent event,
    Emitter<TasksState> emit,
  ) async {
    try {
      await repository.updateTaskProgress(event.taskId, event.notes);
      final tasks = await repository.getTasks();
      emit(state.copyWith(
        status: TasksStatus.success,
        tasks: tasks,
        allTasks: tasks,
        successMessage: 'Progress notes updated for ${event.taskId}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to update progress: $e'));
    }
  }

  Future<void> _onSubmitTaskCompletion(
    SubmitTaskCompletionEvent event,
    Emitter<TasksState> emit,
  ) async {
    try {
      await repository.submitTaskCompletion(
          event.taskId, event.notes, event.evidence);
      final tasks = await repository.getTasks();
      emit(state.copyWith(
        status: TasksStatus.success,
        tasks: tasks,
        allTasks: tasks,
        successMessage:
            'Task ${event.taskId} submitted for Safety verification.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to submit task: $e'));
    }
  }

  Future<void> _onRequestTaskExtension(
    RequestTaskExtensionEvent event,
    Emitter<TasksState> emit,
  ) async {
    try {
      await repository.requestExtension(
          event.taskId, event.newTargetDate, event.reason);
      final tasks = await repository.getTasks();
      emit(state.copyWith(
        status: TasksStatus.success,
        tasks: tasks,
        allTasks: tasks,
        successMessage:
            'Extension requested for ${event.taskId} to ${event.newTargetDate}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to request extension: $e'));
    }
  }

  Future<void> _onVerifyTaskCompletion(
    VerifyTaskCompletionEvent event,
    Emitter<TasksState> emit,
  ) async {
    try {
      await repository.verifyTaskCompletion(
        taskId: event.taskId,
        isApproved: event.isApproved,
        reviewerName: event.reviewerName,
        reviewerRole: event.reviewerRole,
        remarks: event.remarks,
      );
      final tasks = await repository.getTasks();
      emit(state.copyWith(
        status: TasksStatus.success,
        tasks: tasks,
        allTasks: tasks,
        successMessage: event.isApproved
            ? 'Task ${event.taskId} Verified & Closed successfully!'
            : 'Task ${event.taskId} Returned for rework.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Verification decision failed: $e'));
    }
  }

  Future<void> _onEscalateTask(
    EscalateTaskEvent event,
    Emitter<TasksState> emit,
  ) async {
    try {
      await repository.escalateTask(event.taskId, event.reason);
      final tasks = await repository.getTasks();
      emit(state.copyWith(
        status: TasksStatus.success,
        tasks: tasks,
        allTasks: tasks,
        successMessage:
            'Task ${event.taskId} Escalated to Project In-charge & Safety Manager!',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Escalation failed: $e'));
    }
  }

  void _onClearMessages(
    ClearTasksMessagesEvent event,
    Emitter<TasksState> emit,
  ) {
    emit(state.copyWith(
      errorMessage: null,
      successMessage: null,
    ));
  }
}
