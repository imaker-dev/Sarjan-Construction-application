import 'dart:convert';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/leave/domain/models/leave_models.dart';

abstract class LeaveRemoteDataSource {
  Future<List<LeaveRequest>> listRequests({
    String? employeeId,
    String? leaveType,
    String? status,
    String? from,
    String? to,
    int limit = 50,
  });

  Future<LeaveRequest> getRequestDetail(String id);

  Future<LeaveRequest> applyLeave({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
    bool isHalfDay = false,
    String? halfDayPortion,
    String? documentId,
  });

  Future<LeaveRequest> cancelRequest({
    required String id,
    String? reason,
    required int expectedVersion,
  });

  Future<LeaveRequest> resubmitRequest({
    required String id,
    String? startDate,
    String? endDate,
    String? reason,
    required int expectedVersion,
  });

  Future<LeaveRequest> reviewRequest({
    required String id,
    required String action,
    String? remarks,
    required int expectedVersion,
  });

  Future<List<LeaveTypeOption>> getLeaveTypes({String status = 'ACTIVE'});

  Future<List<LeaveBalance>> getBalances({
    String? employeeId,
    String? leaveType,
    int? year,
  });
}

class LeaveRemoteDataSourceImpl implements LeaveRemoteDataSource {
  final ApiClient _apiClient;

  LeaveRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<List<LeaveRequest>> listRequests({
    String? employeeId,
    String? leaveType,
    String? status,
    String? from,
    String? to,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.leaveRequests,
      queryParameters: {
        if (employeeId != null && employeeId.isNotEmpty)
          'employeeId': employeeId,
        if (leaveType != null && leaveType.isNotEmpty) 'leaveType': leaveType,
        if (status != null && status.isNotEmpty) 'status': status,
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    final rawList = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['items'] ?? decoded['requests'] ?? decoded['data'])
            : null);
    if (rawList is! List) return const [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(LeaveRequest.fromJson)
        .toList();
  }

  @override
  Future<LeaveRequest> getRequestDetail(String id) async {
    final res = await _apiClient.get('${AppUrls.leaveRequests}/$id');
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final map = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return LeaveRequest.fromJson(map);
  }

  @override
  Future<LeaveRequest> applyLeave({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
    bool isHalfDay = false,
    String? halfDayPortion,
    String? documentId,
  }) async {
    final res = await _apiClient.post(
      AppUrls.leaveRequests,
      body: {
        'leaveType': leaveType,
        'startDate': startDate,
        'endDate': endDate,
        'reason': reason,
        if (isHalfDay) 'isHalfDay': true,
        if (isHalfDay && halfDayPortion != null)
          'halfDayPortion': halfDayPortion,
        if (documentId != null && documentId.isNotEmpty)
          'documentId': documentId,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final map = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return LeaveRequest.fromJson(map);
  }

  @override
  Future<LeaveRequest> cancelRequest({
    required String id,
    String? reason,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.leaveRequests}/$id/cancel',
      body: {
        if (reason != null && reason.isNotEmpty) 'reason': reason,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final map = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return LeaveRequest.fromJson(map);
  }

  @override
  Future<LeaveRequest> resubmitRequest({
    required String id,
    String? startDate,
    String? endDate,
    String? reason,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.leaveRequests}/$id/resubmit',
      body: {
        if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
        if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final map = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return LeaveRequest.fromJson(map);
  }

  @override
  Future<LeaveRequest> reviewRequest({
    required String id,
    required String action,
    String? remarks,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.leaveRequests}/$id/review',
      body: {
        'action': action,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final map = decoded['request'] is Map<String, dynamic>
        ? decoded['request'] as Map<String, dynamic>
        : decoded;
    return LeaveRequest.fromJson(map);
  }

  @override
  Future<List<LeaveTypeOption>> getLeaveTypes({
    String status = 'ACTIVE',
  }) async {
    final res = await _apiClient.get(
      AppUrls.leaveTypes,
      queryParameters: {
        if (status.isNotEmpty) 'status': status,
      },
    );
    final decoded = jsonDecode(res.body);
    final rawList = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['items'] ?? decoded['types'] ?? decoded['data'])
            : null);
    if (rawList is! List) return const [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(LeaveTypeOption.fromJson)
        .where((t) => t.status == 'ACTIVE' && t.leaveType.isNotEmpty)
        .toList();
  }

  @override
  Future<List<LeaveBalance>> getBalances({
    String? employeeId,
    String? leaveType,
    int? year,
  }) async {
    final hasEmployeeId = employeeId != null && employeeId.trim().isNotEmpty;
    final hasLeaveType = leaveType != null && leaveType.trim().isNotEmpty;
    final trimmedEmployeeId = employeeId?.trim();
    final trimmedLeaveType = leaveType?.trim();
    final resolvedYear = year ?? DateTime.now().toUtc().year;

    // Endpoint 1: GET /api/v1/leave/balances/<employeeId>?year=2026
    // Endpoint 2: GET /api/v1/leave/balances?year=2026 (own balances)
    // Endpoint 3: GET /api/v1/leave/balances/<employeeId>?leaveType=CASUAL&year=2026
    final path = hasEmployeeId
        ? '${AppUrls.leaveBalances}/$trimmedEmployeeId'
        : AppUrls.leaveBalances;
    final res = await _apiClient.get(
      path,
      queryParameters: {
        if (hasLeaveType) 'leaveType': trimmedLeaveType,
        'year': resolvedYear,
      },
    );

    final body = res.body.trim();
    if (body.isEmpty || body == 'null') return const [];

    final decoded = jsonDecode(body);
    if (decoded == null) return const [];
    if (decoded is Map<String, dynamic>) {
      final rawList =
          decoded['items'] ?? decoded['balances'] ?? decoded['data'];
      if (rawList is List) {
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(LeaveBalance.fromJson)
            .toList();
      }
      if (decoded.containsKey('leaveType') || decoded.containsKey('id')) {
        return [LeaveBalance.fromJson(decoded)];
      }
      return const [];
    }
    if (decoded is List) {
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(LeaveBalance.fromJson)
          .toList();
    }
    return const [];
  }
}
