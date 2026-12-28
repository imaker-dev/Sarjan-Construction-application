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
    String? siteId,
    String? cursor,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.listOperators(
          q: q,
          eligibility: eligibility,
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
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  }) =>
      _guard(
        () => _remoteDataSource.updateOperator(
          employeeId,
          expectedVersion: expectedVersion,
          dateOfBirth: dateOfBirth,
          currentAddress: currentAddress,
          permanentAddress: permanentAddress,
          profilePhotoDocumentId: profilePhotoDocumentId,
          experienceStartDate: experienceStartDate,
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
  Future<Result<List<MachineryOperatorHistoryEvent>>> getOperatorHistory(
    String employeeId,
  ) =>
      _guard(() => _remoteDataSource.getOperatorHistory(employeeId));
}
