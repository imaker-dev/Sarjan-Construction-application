import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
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

  Future<Map<String, dynamic>> createExternalExamination(
    String machineId,
    Map<String, dynamic> payload,
  );

  Future<List<Map<String, dynamic>>> listExternalExaminations(
    String machineId,
  );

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

  Future<List<MachineSafetyHoldItem>> listMachineHolds(
    String machineId, {
    int? limit,
  });

  Future<UploadedMediaFile> uploadPhoto({
    required String filePath,
    String? siteId,
  });

  Future<({List<MachineAvailabilityItem> items, String? nextCursor})>
  listMachinesAvailability({
    String? siteId,
    String? projectId,
    String? categoryId,
    String? ownership,
    String? condition,
    bool? availableOnly,
    DateTime? from,
    DateTime? to,
    String? q,
    String? cursor,
    int limit = 50,
  });

  Future<MachineAvailabilityDetail> getMachineAvailability(
    String machineId, {
    DateTime? from,
    DateTime? to,
  });

  Future<MachineScheduleResponse> getMachineSchedule(
    String machineId, {
    DateTime? from,
    DateTime? to,
    String? cursor,
    int limit = 50,
  });

  Future<ScheduleSearchResponse> searchMachinerySchedule({
    required String siteId,
    String? categoryId,
    String? q,
    required DateTime from,
    required DateTime to,
    int limit = 50,
  });

  Future<MachineryScheduleWeekResponse> getMachineryScheduleWeek({
    String? machineId,
    String? categoryId,
    String? siteId,
    required DateTime from,
  });

  Future<({List<MachineryRequestItem> items, String? nextCursor})>
  listMachineryRequests({
    String? status,
    String? siteId,
    String? departmentId,
    String? cursor,
    int limit = 50,
  });

  Future<MachineryRequestItem> getMachineryRequestDetail(String requestId);

  Future<List<MachineryRequestHistoryEvent>> getMachineryRequestHistory(
    String requestId,
  );

  Future<MachineryRequestItem> createMachineryRequest(
    Map<String, dynamic> payload,
  );

  Future<MachineryRequestItem> updateMachineryRequest(
    String requestId,
    Map<String, dynamic> payload,
  );

  Future<MachineryRequestItem> submitMachineryRequest(
    String requestId, {
    required int expectedVersion,
  });

  Future<MachineryRequestItem> respondClarification(
    String requestId, {
    required int expectedVersion,
    required String answer,
    required String idempotencyKey,
    List<String>? attachmentDocumentIds,
  });

  Future<List<NamedEntityRef>> listMachineCategories();
  Future<List<NamedEntityRef>> listSiteDepartments(String siteId);
  Future<List<NamedEntityRef>> listSiteTeam(String siteId);
}
