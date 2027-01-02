import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_dashboard_models.dart';

abstract class MachineryDashboardRepository {
  Future<Result<MachineryDashboardFilters>> getFilters({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<Result<MachineryDashboardOverview>> getOverview({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<Result<MachineryFleetSummary>> getFleet({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<Result<MachineryFleetMachinePage>> getFleetMachines({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<Result<MachineryBookingsSummary>> getBookings({
    required MachineryDashboardQuery query,
  });

  Future<Result<MachineryOperatorsSummary>> getOperators({
    required MachineryDashboardQuery query,
  });

  Future<Result<MachineryInspectionsSummary>> getInspections({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<Result<MachineryFuelSummary>> getFuel({
    required MachineryDashboardQuery query,
  });

  Future<Result<MachineryActionRequiredPage>> getActionRequired({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<Result<MachineryActivityPage>> getActivity({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });
}
