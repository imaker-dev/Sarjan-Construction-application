import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';

abstract class MachineryOperatorRepository {
  Future<Result<MachineryOperatorPage>> listOperators({
    String? q,
    String? eligibility,
    String? workerClass,
    String? sourceKind,
    String? siteId,
    String? cursor,
    int limit = 50,
  });

  Future<Result<MachineryOperatorRecord>> getOperatorDetail(String employeeId);

  Future<Result<MachineryOperatorRecord>> createManagedOperator({
    required String displayName,
    required String engagementType,
    required String managingDepartmentId,
    required String siteId,
    required String sourceKind,
    required String idempotencyKey,
    String? employeeCode,
    String? designation,
    String? tradeCategory,
    String? joiningDate,
    String? contactPhone,
    String? contactEmail,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? experienceStartDate,
    String? contractorId,
    String? providerId,
    String? machineId,
    String? engagementStartDate,
    String? engagementEndDate,
    String? remarks,
    String? profilePhotoDocumentId,
    List<Map<String, dynamic>>? documents,
    String? notes,
  });

  Future<Result<MachineryOperatorRecord>> createOperator({
    required String employeeId,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  });

  Future<Result<MachineryOperatorRecord>> updateOperator(
    String employeeId, {
    required int expectedVersion,
    String? displayName,
    String? engagementType,
    String? designation,
    String? tradeCategory,
    String? joiningDate,
    String? contactPhone,
    String? contactEmail,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? experienceStartDate,
    String? profilePhotoDocumentId,
    String? notes,
  });

  Future<Result<MachineryOperatorRecord>> setOperatorEligibility(
    String employeeId, {
    required String eligibility,
    required String reason,
    required int expectedVersion,
  });

  Future<Result<OperatorSiteSuspension>> suspendAtSite(
    String employeeId, {
    required String siteId,
    required String reason,
  });

  Future<Result<void>> reinstateAtSite(
    String employeeId, {
    required String siteId,
    required String reason,
  });

  Future<Result<List<OperatorEngagementRecord>>> listEngagements(
    String employeeId, {
    String? cursor,
    int limit = 50,
  });

  Future<Result<OperatorEngagementRecord>> createEngagement(
    String employeeId, {
    required String sourceKind,
    required String managingDepartmentId,
    required String siteId,
    String? contractorId,
    String? providerId,
    String? machineId,
    String? engagementStartDate,
    String? engagementEndDate,
    String? supersedeReason,
    String? remarks,
  });

  Future<Result<void>> closeEngagement(
    String employeeId,
    String engagementId, {
    required String closeReason,
  });

  Future<Result<List<MachineryOperatorHistoryEvent>>> getOperatorHistory(
    String employeeId, {
    String? cursor,
    int limit = 50,
  });

  Future<Result<List<OperatorWorkHistoryItem>>> getWorkHistory(
    String employeeId, {
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  });

  Future<Result<OperatorWorkSummary>> getWorkSummary(
    String employeeId, {
    required String from,
    required String to,
  });
}
