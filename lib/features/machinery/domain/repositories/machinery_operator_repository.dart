import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';

abstract class MachineryOperatorRepository {
  Future<Result<MachineryOperatorPage>> listOperators({
    String? q,
    String? eligibility,
    String? siteId,
    String? cursor,
    int limit = 50,
  });

  Future<Result<MachineryOperatorRecord>> getOperatorDetail(String employeeId);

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
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  });

  Future<Result<MachineryOperatorRecord>> setOperatorEligibility(
    String employeeId, {
    required String eligibility,
    required String reason,
    required int expectedVersion,
  });

  Future<Result<List<MachineryOperatorHistoryEvent>>> getOperatorHistory(
    String employeeId,
  );
}
