import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';

abstract class MachineryInspectionRepository {
  Future<({List<InspectionTaskItem> items, String? nextCursor})>
  getDepartmentInbox({String? cursor, int limit = 50});

  Future<({List<InspectionTaskItem> items, String? nextCursor})> getMyTasks({
    String view = 'active',
    String? status,
    String? cursor,
    int limit = 50,
  });

  Future<InspectionTaskItem> getTaskDetail(String taskId);
  Future<List<Map<String, dynamic>>> getTaskHistory(String taskId);
  Future<List<Map<String, dynamic>>> getTaskReminders(String taskId);

  Future<InspectionTaskItem> claimTask(
    String taskId, {
    required int expectedVersion,
  });

  Future<
    ({
      InspectionTaskItem task,
      InspectionReportDetail report,
      bool alreadyStarted,
    })
  >
  startTask(String taskId, {required int expectedVersion});

  Future<InspectionReportDetail> saveReportDraft(
    String reportId,
    Map<String, dynamic> payload,
  );

  Future<Map<String, dynamic>> submitReport(
    String reportId, {
    required int expectedVersion,
    required String declarationText,
    String? observedAt,
  });

  Future<InspectionReportDetail> getReportDetail(String reportId);

  Future<({List<InspectionMachineSummary> items, String? nextCursor})>
  listMachines({
    String? siteId,
    String? status,
    String? q,
    String? cursor,
    int limit = 50,
  });

  Future<List<InspectionMachineSummary>> lookupMachines({
    String? serial,
    String? manufacturer,
    String? model,
    String? q,
    int limit = 50,
  });

  Future<Map<String, dynamic>> scanMachineQr(String qrValue);

  Future<Map<String, dynamic>> getMachineDetail(String machineId);

  Future<({List<Map<String, dynamic>> reports, String? nextCursor})>
  getMachineHealthReports(
    String machineId, {
    String? purpose,
    String? status,
    String? cursor,
    int limit = 50,
  });

  Future<List<Map<String, dynamic>>> getMachineInspectionHistory(
    String machineId,
  );

  Future<List<Map<String, dynamic>>> getMachineHealthHistory(
    String machineId, {
    List<String> kinds = const ['INSPECTION', 'HOLD'],
  });

  Future<Map<String, dynamic>> getMachineReadiness(String machineId);
  Future<Map<String, dynamic>> getMachineReadinessPreview(String machineId);

  Future<MachineDamageReportItem> reportMachineDamage(
    String machineId,
    Map<String, dynamic> payload,
  );

  Future<({List<MachineDamageReportItem> items, String? nextCursor})>
  listMachineDamageReports(
    String machineId, {
    String? status,
    String? cursor,
    int limit = 50,
  });

  Future<MachineSafetyHoldItem> applyMachineHold(
    String machineId, {
    required String reason,
    required String idempotencyKey,
  });

  Future<List<MachineSafetyHoldItem>> listMachineHolds(String machineId);

  Future<UploadedMediaFile> uploadPhoto({
    required String filePath,
    String? siteId,
  });
}
