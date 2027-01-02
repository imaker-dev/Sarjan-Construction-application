import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/errors/failures.dart';
import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_dashboard_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_dashboard_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_dashboard_repository.dart';

class MachineryDashboardRepositoryImpl implements MachineryDashboardRepository {
  final MachineryDashboardRemoteDataSource _remoteDataSource;

  MachineryDashboardRepositoryImpl({
    required MachineryDashboardRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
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
  Future<Result<MachineryDashboardFilters>> getFilters({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) =>
      _guard(() => _remoteDataSource.getFilters(query: query));

  @override
  Future<Result<MachineryDashboardOverview>> getOverview({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) =>
      _guard(() => _remoteDataSource.getOverview(query: query));

  @override
  Future<Result<MachineryFleetSummary>> getFleet({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) =>
      _guard(() => _remoteDataSource.getFleet(query: query));

  @override
  Future<Result<MachineryFleetMachinePage>> getFleetMachines({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) =>
      _guard(() => _remoteDataSource.getFleetMachines(query: query));

  @override
  Future<Result<MachineryBookingsSummary>> getBookings({
    required MachineryDashboardQuery query,
  }) =>
      _guard(() => _remoteDataSource.getBookings(query: query));

  @override
  Future<Result<MachineryOperatorsSummary>> getOperators({
    required MachineryDashboardQuery query,
  }) =>
      _guard(() => _remoteDataSource.getOperators(query: query));

  @override
  Future<Result<MachineryInspectionsSummary>> getInspections({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) =>
      _guard(() => _remoteDataSource.getInspections(query: query));

  @override
  Future<Result<MachineryFuelSummary>> getFuel({
    required MachineryDashboardQuery query,
  }) =>
      _guard(() => _remoteDataSource.getFuel(query: query));

  @override
  Future<Result<MachineryActionRequiredPage>> getActionRequired({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) =>
      _guard(() => _remoteDataSource.getActionRequired(query: query));

  @override
  Future<Result<MachineryActivityPage>> getActivity({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) =>
      _guard(() => _remoteDataSource.getActivity(query: query));
}
