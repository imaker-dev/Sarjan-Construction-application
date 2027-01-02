import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery_inspection/data/datasources/machinery_inspection_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';

class MachineryInspectionRepositoryImpl
    implements MachineryInspectionRepository {
  final MachineryInspectionRemoteDataSource _remoteDataSource;

  MachineryInspectionRepositoryImpl({
    required MachineryInspectionRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<({List<InspectionTaskItem> items, String? nextCursor})>
  getDepartmentInbox({String? cursor, int limit = 50}) =>
      _remoteDataSource.getDepartmentInbox(cursor: cursor, limit: limit);

  @override
  Future<({List<InspectionTaskItem> items, String? nextCursor})> getMyTasks({
    String view = 'active',
    String? status,
    String? cursor,
    int limit = 50,
  }) => _remoteDataSource.getMyTasks(
    view: view,
    status: status,
    cursor: cursor,
    limit: limit,
  );

  @override
  Future<InspectionTaskItem> getTaskDetail(String taskId) =>
      _remoteDataSource.getTaskDetail(taskId);

  @override
  Future<List<Map<String, dynamic>>> getTaskHistory(String taskId) =>
      _remoteDataSource.getTaskHistory(taskId);

  @override
  Future<List<Map<String, dynamic>>> getTaskReminders(String taskId) =>
      _remoteDataSource.getTaskReminders(taskId);

  @override
  Future<InspectionTaskItem> claimTask(
    String taskId, {
    required int expectedVersion,
  }) => _remoteDataSource.claimTask(taskId, expectedVersion: expectedVersion);

  @override
  Future<
    ({
      InspectionTaskItem task,
      InspectionReportDetail report,
      bool alreadyStarted,
    })
  >
  startTask(String taskId, {required int expectedVersion}) =>
      _remoteDataSource.startTask(taskId, expectedVersion: expectedVersion);

  @override
  Future<InspectionReportDetail> saveReportDraft(
    String reportId,
    Map<String, dynamic> payload,
  ) => _remoteDataSource.saveReportDraft(reportId, payload);

  @override
  Future<Map<String, dynamic>> submitReport(
    String reportId, {
    required int expectedVersion,
    required String declarationText,
    String? observedAt,
  }) => _remoteDataSource.submitReport(
    reportId,
    expectedVersion: expectedVersion,
    declarationText: declarationText,
    observedAt: observedAt,
  );

  @override
  Future<InspectionReportDetail> getReportDetail(String reportId) =>
      _remoteDataSource.getReportDetail(reportId);

  @override
  Future<({List<InspectionMachineSummary> items, String? nextCursor})>
  listMachines({
    String? siteId,
    String? status,
    String? q,
    String? cursor,
    int limit = 50,
  }) => _remoteDataSource.listMachines(
    siteId: siteId,
    status: status,
    q: q,
    cursor: cursor,
    limit: limit,
  );

  @override
  Future<List<InspectionMachineSummary>> lookupMachines({
    String? serial,
    String? manufacturer,
    String? model,
    String? q,
    int limit = 50,
  }) => _remoteDataSource.lookupMachines(
    serial: serial,
    manufacturer: manufacturer,
    model: model,
    q: q,
    limit: limit,
  );

  @override
  Future<Map<String, dynamic>> scanMachineQr(String qrValue) =>
      _remoteDataSource.scanMachineQr(qrValue);

  @override
  Future<Map<String, dynamic>> getMachineDetail(String machineId) =>
      _remoteDataSource.getMachineDetail(machineId);

  @override
  Future<({List<Map<String, dynamic>> reports, String? nextCursor})>
  getMachineHealthReports(
    String machineId, {
    String? purpose,
    String? status,
    String? cursor,
    int limit = 50,
  }) => _remoteDataSource.getMachineHealthReports(
    machineId,
    purpose: purpose,
    status: status,
    cursor: cursor,
    limit: limit,
  );

  @override
  Future<List<Map<String, dynamic>>> getMachineInspectionHistory(
    String machineId,
  ) => _remoteDataSource.getMachineInspectionHistory(machineId);

  @override
  Future<List<Map<String, dynamic>>> getMachineHealthHistory(
    String machineId, {
    List<String> kinds = const ['INSPECTION', 'HOLD'],
  }) => _remoteDataSource.getMachineHealthHistory(machineId, kinds: kinds);

  @override
  Future<Map<String, dynamic>> getMachineReadiness(String machineId) =>
      _remoteDataSource.getMachineReadiness(machineId);

  @override
  Future<Map<String, dynamic>> getMachineReadinessPreview(String machineId) =>
      _remoteDataSource.getMachineReadinessPreview(machineId);

  @override
  Future<Map<String, dynamic>> createExternalExamination(
    String machineId,
    Map<String, dynamic> payload,
  ) =>
      _remoteDataSource.createExternalExamination(machineId, payload);

  @override
  Future<List<Map<String, dynamic>>> listExternalExaminations(
    String machineId,
  ) =>
      _remoteDataSource.listExternalExaminations(machineId);

  @override
  Future<MachineDamageReportItem> reportMachineDamage(
    String machineId,
    Map<String, dynamic> payload,
  ) => _remoteDataSource.reportMachineDamage(machineId, payload);

  @override
  Future<({List<MachineDamageReportItem> items, String? nextCursor})>
  listMachineDamageReports(
    String machineId, {
    String? status,
    String? cursor,
    int limit = 50,
  }) => _remoteDataSource.listMachineDamageReports(
    machineId,
    status: status,
    cursor: cursor,
    limit: limit,
  );

  @override
  Future<MachineSafetyHoldItem> applyMachineHold(
    String machineId, {
    required String reason,
    required String idempotencyKey,
  }) => _remoteDataSource.applyMachineHold(
    machineId,
    reason: reason,
    idempotencyKey: idempotencyKey,
  );

  @override
  Future<List<MachineSafetyHoldItem>> listMachineHolds(
    String machineId, {
    int? limit,
  }) =>
      _remoteDataSource.listMachineHolds(machineId, limit: limit);

  @override
  Future<UploadedMediaFile> uploadPhoto({
    required String filePath,
    String? siteId,
  }) => _remoteDataSource.uploadPhoto(filePath: filePath, siteId: siteId);

  @override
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
  }) => _remoteDataSource.listMachinesAvailability(
    siteId: siteId,
    projectId: projectId,
    categoryId: categoryId,
    ownership: ownership,
    condition: condition,
    availableOnly: availableOnly,
    from: from,
    to: to,
    q: q,
    cursor: cursor,
    limit: limit,
  );

  @override
  Future<MachineAvailabilityDetail> getMachineAvailability(
    String machineId, {
    DateTime? from,
    DateTime? to,
  }) => _remoteDataSource.getMachineAvailability(machineId, from: from, to: to);

  @override
  Future<MachineScheduleResponse> getMachineSchedule(
    String machineId, {
    DateTime? from,
    DateTime? to,
    String? cursor,
    int limit = 50,
  }) => _remoteDataSource.getMachineSchedule(
    machineId,
    from: from,
    to: to,
    cursor: cursor,
    limit: limit,
  );

  @override
  Future<ScheduleSearchResponse> searchMachinerySchedule({
    required String siteId,
    String? categoryId,
    String? q,
    required DateTime from,
    required DateTime to,
    int limit = 50,
  }) => _remoteDataSource.searchMachinerySchedule(
    siteId: siteId,
    categoryId: categoryId,
    q: q,
    from: from,
    to: to,
    limit: limit,
  );

  @override
  Future<MachineryScheduleWeekResponse> getMachineryScheduleWeek({
    String? machineId,
    String? categoryId,
    String? siteId,
    required DateTime from,
  }) => _remoteDataSource.getMachineryScheduleWeek(
    machineId: machineId,
    categoryId: categoryId,
    siteId: siteId,
    from: from,
  );

  @override
  Future<({List<MachineryRequestItem> items, String? nextCursor})>
  listMachineryRequests({
    String? status,
    String? siteId,
    String? departmentId,
    String? cursor,
    int limit = 50,
  }) => _remoteDataSource.listMachineryRequests(
    status: status,
    siteId: siteId,
    departmentId: departmentId,
    cursor: cursor,
    limit: limit,
  );

  @override
  Future<MachineryRequestItem> getMachineryRequestDetail(String requestId) =>
      _remoteDataSource.getMachineryRequestDetail(requestId);

  @override
  Future<List<MachineryRequestHistoryEvent>> getMachineryRequestHistory(
    String requestId,
  ) => _remoteDataSource.getMachineryRequestHistory(requestId);

  @override
  Future<MachineryRequestItem> createMachineryRequest(
    Map<String, dynamic> payload,
  ) => _remoteDataSource.createMachineryRequest(payload);

  @override
  Future<MachineryRequestItem> updateMachineryRequest(
    String requestId,
    Map<String, dynamic> payload,
  ) => _remoteDataSource.updateMachineryRequest(requestId, payload);

  @override
  Future<MachineryRequestItem> submitMachineryRequest(
    String requestId, {
    required int expectedVersion,
  }) => _remoteDataSource.submitMachineryRequest(
    requestId,
    expectedVersion: expectedVersion,
  );

  @override
  Future<MachineryRequestItem> respondClarification(
    String requestId, {
    required int expectedVersion,
    required String answer,
    required String idempotencyKey,
    List<String>? attachmentDocumentIds,
  }) => _remoteDataSource.respondClarification(
    requestId,
    expectedVersion: expectedVersion,
    answer: answer,
    idempotencyKey: idempotencyKey,
    attachmentDocumentIds: attachmentDocumentIds,
  );

  @override
  Future<List<NamedEntityRef>> listMachineCategories() =>
      _remoteDataSource.listMachineCategories();

  @override
  Future<List<NamedEntityRef>> listSiteDepartments(String siteId) =>
      _remoteDataSource.listSiteDepartments(siteId);

  @override
  Future<List<NamedEntityRef>> listSiteTeam(String siteId) =>
      _remoteDataSource.listSiteTeam(siteId);
}
