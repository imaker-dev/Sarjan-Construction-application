import 'dart:convert';

import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_dashboard_models.dart';

abstract class MachineryDashboardRemoteDataSource {
  Future<MachineryDashboardFilters> getFilters({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<MachineryDashboardOverview> getOverview({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<MachineryFleetSummary> getFleet({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<MachineryFleetMachinePage> getFleetMachines({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<MachineryBookingsSummary> getBookings({
    required MachineryDashboardQuery query,
  });

  Future<MachineryOperatorsSummary> getOperators({
    required MachineryDashboardQuery query,
  });

  Future<MachineryInspectionsSummary> getInspections({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<MachineryFuelSummary> getFuel({
    required MachineryDashboardQuery query,
  });

  Future<MachineryActionRequiredPage> getActionRequired({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });

  Future<MachineryActivityPage> getActivity({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  });
}

class MachineryDashboardRemoteDataSourceImpl
    implements MachineryDashboardRemoteDataSource {
  final ApiClient _apiClient;

  MachineryDashboardRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  Map<String, dynamic> _decodeMap(String body) {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return decoded.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }

  @override
  Future<MachineryDashboardFilters> getFilters({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardFilters,
      queryParameters: query.toScopeParams(),
    );
    return MachineryDashboardFilters.fromJson(_decodeMap(res.body));
  }

  @override
  Future<MachineryDashboardOverview> getOverview({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardOverview,
      queryParameters: query.toScopeParams(),
    );
    return MachineryDashboardOverview.fromJson(_decodeMap(res.body));
  }

  @override
  Future<MachineryFleetSummary> getFleet({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardFleet,
      queryParameters: query.toScopeParams(),
    );
    return MachineryFleetSummary.fromJson(_decodeMap(res.body));
  }

  @override
  Future<MachineryFleetMachinePage> getFleetMachines({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardFleetMachines,
      queryParameters: query.toFleetMachinesParams(),
    );
    return MachineryFleetMachinePage.fromJson(_decodeMap(res.body));
  }

  @override
  Future<MachineryBookingsSummary> getBookings({
    required MachineryDashboardQuery query,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardBookings,
      queryParameters: query.toBookingsParams(),
    );
    return MachineryBookingsSummary.fromJson(_decodeMap(res.body));
  }

  @override
  Future<MachineryOperatorsSummary> getOperators({
    required MachineryDashboardQuery query,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardOperators,
      queryParameters: query.toOperatorsParams(),
    );
    return MachineryOperatorsSummary.fromJson(_decodeMap(res.body));
  }

  @override
  Future<MachineryInspectionsSummary> getInspections({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardInspections,
      queryParameters: query.toInspectionsParams(),
    );
    return MachineryInspectionsSummary.fromJson(_decodeMap(res.body));
  }

  @override
  Future<MachineryFuelSummary> getFuel({
    required MachineryDashboardQuery query,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardFuel,
      queryParameters: query.toFuelParams(),
    );
    return MachineryFuelSummary.fromJson(_decodeMap(res.body));
  }

  @override
  Future<MachineryActionRequiredPage> getActionRequired({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardActionRequired,
      queryParameters: query.toActionRequiredParams(),
    );
    return MachineryActionRequiredPage.fromJson(_decodeMap(res.body));
  }

  @override
  Future<MachineryActivityPage> getActivity({
    MachineryDashboardQuery query = const MachineryDashboardQuery(),
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryDashboardActivity,
      queryParameters: query.toActivityParams(),
    );
    return MachineryActivityPage.fromJson(_decodeMap(res.body));
  }
}
