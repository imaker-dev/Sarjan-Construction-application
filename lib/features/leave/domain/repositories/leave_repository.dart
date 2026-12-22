import 'package:sarjan_construction/features/leave/domain/models/leave_models.dart';

abstract class LeaveRepository {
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
