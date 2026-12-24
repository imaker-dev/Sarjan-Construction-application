import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery_inspection/data/datasources/machinery_inspection_remote_data_source.dart';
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
  Future<List<MachineSafetyHoldItem>> listMachineHolds(String machineId) =>
      _remoteDataSource.listMachineHolds(machineId);

  @override
  Future<UploadedMediaFile> uploadPhoto({
    required String filePath,
    String? siteId,
  }) => _remoteDataSource.uploadPhoto(filePath: filePath, siteId: siteId);
}
