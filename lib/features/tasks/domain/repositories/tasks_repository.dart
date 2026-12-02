import 'package:sarjan_construction/features/tasks/domain/models/safety_task.dart';

abstract class TasksRepository {
  Future<List<SafetyTask>> getTasks();

  Future<void> createTask(SafetyTask task);

  Future<void> acceptTask(String taskId, String assigneeName);

  Future<void> updateTaskProgress(String taskId, String progressNotes);

  Future<void> submitTaskCompletion(
      String taskId, String notes, List<String> evidence);

  Future<void> requestExtension(
      String taskId, String newTargetDate, String reason);

  Future<void> verifyTaskCompletion({
    required String taskId,
    required bool isApproved,
    required String reviewerName,
    required String reviewerRole,
    required String remarks,
  });

  Future<void> escalateTask(String taskId, String reason);
}
