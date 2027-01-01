import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/errors/failures.dart';
import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_operator_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';

class MachineryOperatorRepositoryImpl implements MachineryOperatorRepository {
  final MachineryOperatorRemoteDataSource _remoteDataSource;

  MachineryOperatorRepositoryImpl({
    required MachineryOperatorRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  Future<Result<T>> _guard<T>(Future<T> Function() fn) async {
    try {
      return Success(await fn());
    } on UnauthorizedException catch (e) {
      return Err(AuthFailure(e.message));
    } on ForbiddenException catch (e) {
      return Err(ServerFailure(e.message, statusCode: 403));
    } on RateLimitException catch (e) {
      return Err(ServerFailure(e.message, statusCode: 429));
    } on NetworkException catch (e) {
      return Err(ServerFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<MachineryOperatorPage>> listOperators({
    String? q,
    String? eligibility,
    String? workerClass,
    String? sourceKind,
    String? siteId,
    String? cursor,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.listOperators(
          q: q,
          eligibility: eligibility,
          workerClass: workerClass,
          sourceKind: sourceKind,
          siteId: siteId,
          cursor: cursor,
          limit: limit,
        ),
      );

  @override
  Future<Result<MachineryOperatorRecord>> getOperatorDetail(
    String employeeId,
  ) =>
      _guard(() => _remoteDataSource.getOperatorDetail(employeeId));

  @override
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
  }) =>
      _guard(
        () => _remoteDataSource.createManagedOperator(
          displayName: displayName,
          engagementType: engagementType,
          managingDepartmentId: managingDepartmentId,
          siteId: siteId,
          sourceKind: sourceKind,
          idempotencyKey: idempotencyKey,
          employeeCode: employeeCode,
          designation: designation,
          tradeCategory: tradeCategory,
          joiningDate: joiningDate,
          contactPhone: contactPhone,
          contactEmail: contactEmail,
          emergencyContactName: emergencyContactName,
          emergencyContactPhone: emergencyContactPhone,
          dateOfBirth: dateOfBirth,
          currentAddress: currentAddress,
          permanentAddress: permanentAddress,
          experienceStartDate: experienceStartDate,
          contractorId: contractorId,
          providerId: providerId,
          machineId: machineId,
          engagementStartDate: engagementStartDate,
          engagementEndDate: engagementEndDate,
          remarks: remarks,
          profilePhotoDocumentId: profilePhotoDocumentId,
          documents: documents,
          notes: notes,
        ),
      );

  @override
  Future<Result<MachineryOperatorRecord>> createOperator({
    required String employeeId,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  }) =>
      _guard(
        () => _remoteDataSource.createOperator(
          employeeId: employeeId,
          dateOfBirth: dateOfBirth,
          currentAddress: currentAddress,
          permanentAddress: permanentAddress,
          profilePhotoDocumentId: profilePhotoDocumentId,
          experienceStartDate: experienceStartDate,
          notes: notes,
        ),
      );

  @override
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
  }) =>
      _guard(
        () => _remoteDataSource.updateOperator(
          employeeId,
          expectedVersion: expectedVersion,
          displayName: displayName,
          engagementType: engagementType,
          designation: designation,
          tradeCategory: tradeCategory,
          joiningDate: joiningDate,
          contactPhone: contactPhone,
          contactEmail: contactEmail,
          emergencyContactName: emergencyContactName,
          emergencyContactPhone: emergencyContactPhone,
          dateOfBirth: dateOfBirth,
          currentAddress: currentAddress,
          permanentAddress: permanentAddress,
          experienceStartDate: experienceStartDate,
          profilePhotoDocumentId: profilePhotoDocumentId,
          notes: notes,
        ),
      );

  @override
  Future<Result<MachineryOperatorRecord>> setOperatorEligibility(
    String employeeId, {
    required String eligibility,
    required String reason,
    required int expectedVersion,
  }) =>
      _guard(
        () => _remoteDataSource.setOperatorEligibility(
          employeeId,
          eligibility: eligibility,
          reason: reason,
          expectedVersion: expectedVersion,
        ),
      );

  @override
  Future<Result<OperatorSiteSuspension>> suspendAtSite(
    String employeeId, {
    required String siteId,
    required String reason,
  }) =>
      _guard(
        () => _remoteDataSource.suspendAtSite(
          employeeId,
          siteId: siteId,
          reason: reason,
        ),
      );

  @override
  Future<Result<void>> reinstateAtSite(
    String employeeId, {
    required String siteId,
    required String reason,
  }) =>
      _guard(
        () => _remoteDataSource.reinstateAtSite(
          employeeId,
          siteId: siteId,
          reason: reason,
        ),
      );

  @override
  Future<Result<List<OperatorEngagementRecord>>> listEngagements(
    String employeeId, {
    String? cursor,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.listEngagements(
          employeeId,
          cursor: cursor,
          limit: limit,
        ),
      );

  @override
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
  }) =>
      _guard(
        () => _remoteDataSource.createEngagement(
          employeeId,
          sourceKind: sourceKind,
          managingDepartmentId: managingDepartmentId,
          siteId: siteId,
          contractorId: contractorId,
          providerId: providerId,
          machineId: machineId,
          engagementStartDate: engagementStartDate,
          engagementEndDate: engagementEndDate,
          supersedeReason: supersedeReason,
          remarks: remarks,
        ),
      );

  @override
  Future<Result<void>> closeEngagement(
    String employeeId,
    String engagementId, {
    required String closeReason,
  }) =>
      _guard(
        () => _remoteDataSource.closeEngagement(
          employeeId,
          engagementId,
          closeReason: closeReason,
        ),
      );

  @override
  Future<Result<List<MachineryOperatorHistoryEvent>>> getOperatorHistory(
    String employeeId, {
    String? cursor,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.getOperatorHistory(
          employeeId,
          cursor: cursor,
          limit: limit,
        ),
      );

  @override
  Future<Result<List<OperatorWorkHistoryItem>>> getWorkHistory(
    String employeeId, {
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.getWorkHistory(
          employeeId,
          from: from,
          to: to,
          cursor: cursor,
          limit: limit,
        ),
      );

  @override
  Future<Result<OperatorWorkSummary>> getWorkSummary(
    String employeeId, {
    required String from,
    required String to,
  }) =>
      _guard(
        () => _remoteDataSource.getWorkSummary(
          employeeId,
          from: from,
          to: to,
        ),
      );
}
