import 'package:equatable/equatable.dart';

abstract class MachineryInspectionEvent extends Equatable {
  const MachineryInspectionEvent();

  @override
  List<Object?> get props => [];
}

class LoadDepartmentInboxEvent extends MachineryInspectionEvent {
  final bool loadMore;
  const LoadDepartmentInboxEvent({this.loadMore = false});

  @override
  List<Object?> get props => [loadMore];
}

class LoadMyTasksEvent extends MachineryInspectionEvent {
  final String view; // active | history
  final String? status;
  final bool loadMore;

  const LoadMyTasksEvent({
    this.view = 'active',
    this.status,
    this.loadMore = false,
  });

  @override
  List<Object?> get props => [view, status, loadMore];
}

class LoadMachinesListEvent extends MachineryInspectionEvent {
  final String? siteId;
  final String? query;
  final bool loadMore;

  const LoadMachinesListEvent({this.siteId, this.query, this.loadMore = false});

  @override
  List<Object?> get props => [siteId, query, loadMore];
}

class ClaimInspectionTaskEvent extends MachineryInspectionEvent {
  final String taskId;
  final int expectedVersion;

  const ClaimInspectionTaskEvent({
    required this.taskId,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [taskId, expectedVersion];
}

class ClearInspectionMessagesEvent extends MachineryInspectionEvent {
  const ClearInspectionMessagesEvent();
}
