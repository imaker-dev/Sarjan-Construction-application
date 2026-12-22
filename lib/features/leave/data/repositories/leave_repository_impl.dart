import 'package:sarjan_construction/features/leave/data/datasources/leave_remote_data_source.dart';
import 'package:sarjan_construction/features/leave/domain/models/leave_models.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  final LeaveRemoteDataSource _remoteDataSource;

  LeaveRepositoryImpl({required LeaveRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<List<LeaveRequest>> listRequests({
    String? employeeId,
    String? leaveType,
    String? status,
    String? from,
    String? to,
    int limit = 50,
  }) =>
      _remoteDataSource.listRequests(
        employeeId: employeeId,
        leaveType: leaveType,
        status: status,
        from: from,
        to: to,
        limit: limit,
      );

  @override
  Future<LeaveRequest> getRequestDetail(String id) =>
      _remoteDataSource.getRequestDetail(id);

  @override
  Future<LeaveRequest> applyLeave({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
    bool isHalfDay = false,
    String? halfDayPortion,
    String? documentId,
  }) =>
      _remoteDataSource.applyLeave(
        leaveType: leaveType,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        isHalfDay: isHalfDay,
        halfDayPortion: halfDayPortion,
        documentId: documentId,
      );

  @override
  Future<LeaveRequest> cancelRequest({
    required String id,
    String? reason,
    required int expectedVersion,
  }) =>
      _remoteDataSource.cancelRequest(
        id: id,
        reason: reason,
        expectedVersion: expectedVersion,
      );

  @override
  Future<LeaveRequest> resubmitRequest({
    required String id,
    String? startDate,
    String? endDate,
    String? reason,
    required int expectedVersion,
  }) =>
      _remoteDataSource.resubmitRequest(
        id: id,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        expectedVersion: expectedVersion,
      );

  @override
  Future<LeaveRequest> reviewRequest({
    required String id,
    required String action,
    String? remarks,
    required int expectedVersion,
  }) =>
      _remoteDataSource.reviewRequest(
        id: id,
        action: action,
        remarks: remarks,
        expectedVersion: expectedVersion,
      );

  @override
  Future<List<LeaveTypeOption>> getLeaveTypes({String status = 'ACTIVE'}) =>
      _remoteDataSource.getLeaveTypes(status: status);

  @override
  Future<List<LeaveBalance>> getBalances({
    String? employeeId,
    String? leaveType,
    int? year,
  }) =>
      _remoteDataSource.getBalances(
        employeeId: employeeId,
        leaveType: leaveType,
        year: year,
      );
}
