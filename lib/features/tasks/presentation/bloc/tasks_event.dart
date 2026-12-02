import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/tasks/domain/models/safety_task.dart';

abstract class TasksEvent extends Equatable {
  const TasksEvent();

  @override
  List<Object?> get props => [];
}

class LoadTasksEvent extends TasksEvent {
  const LoadTasksEvent();
}

class SearchTasksEvent extends TasksEvent {
  final String query;
  const SearchTasksEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterTasksEvent extends TasksEvent {
  final TaskPriority? priority;
  final TaskStatus? status;
  final TaskSourceType? sourceType;
  final String? department;

  const FilterTasksEvent({
    this.priority,
    this.status,
    this.sourceType,
    this.department,
  });

  @override
  List<Object?> get props => [priority, status, sourceType, department];
}

class CreateTaskEvent extends TasksEvent {
  final SafetyTask task;
  const CreateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class AcceptTaskEvent extends TasksEvent {
  final String taskId;
  final String assigneeName;

  const AcceptTaskEvent({
    required this.taskId,
    required this.assigneeName,
  });

  @override
  List<Object?> get props => [taskId, assigneeName];
}

class UpdateTaskProgressEvent extends TasksEvent {
  final String taskId;
  final String notes;

  const UpdateTaskProgressEvent({
    required this.taskId,
    required this.notes,
  });

  @override
  List<Object?> get props => [taskId, notes];
}

class SubmitTaskCompletionEvent extends TasksEvent {
  final String taskId;
  final String notes;
  final List<String> evidence;

  const SubmitTaskCompletionEvent({
    required this.taskId,
    required this.notes,
    required this.evidence,
  });

  @override
  List<Object?> get props => [taskId, notes, evidence];
}

class RequestTaskExtensionEvent extends TasksEvent {
  final String taskId;
  final String newTargetDate;
  final String reason;

  const RequestTaskExtensionEvent({
    required this.taskId,
    required this.newTargetDate,
    required this.reason,
  });

  @override
  List<Object?> get props => [taskId, newTargetDate, reason];
}

class VerifyTaskCompletionEvent extends TasksEvent {
  final String taskId;
  final bool isApproved;
  final String reviewerName;
  final String reviewerRole;
  final String remarks;

  const VerifyTaskCompletionEvent({
    required this.taskId,
    required this.isApproved,
    required this.reviewerName,
    required this.reviewerRole,
    required this.remarks,
  });

  @override
  List<Object?> get props => [taskId, isApproved, reviewerName, reviewerRole, remarks];
}

class EscalateTaskEvent extends TasksEvent {
  final String taskId;
  final String reason;

  const EscalateTaskEvent({
    required this.taskId,
    required this.reason,
  });

  @override
  List<Object?> get props => [taskId, reason];
}

class ClearTasksMessagesEvent extends TasksEvent {
  const ClearTasksMessagesEvent();
}
