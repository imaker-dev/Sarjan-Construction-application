import 'package:sarjan_construction/features/workforce/domain/models/attendance_entry.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_exception_models.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/domain/repositories/workforce_repository.dart';

/// Legacy [WorkforceRepository] stub without static/mock datasets.
/// All live workforce operations use [LabourOnboardingRepository] via [WorkforceBloc].
class WorkforceRepositoryImpl implements WorkforceRepository {
  @override
  Future<List<Labour>> getLabourList({
    String? searchQuery,
    String? contractor,
    String? skill,
    LabourCardStatus? status,
  }) async =>
      const [];

  @override
  Future<Labour?> getLabourById(String id) async => null;

  @override
  Future<Labour> registerLabour(Labour labour) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<void> updateLabour(Labour labour) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<void> deactivateLabour(String id, String reason) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<void> reonboardLabour(Labour labour) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<List<AttendanceEntry>> getAttendanceRegister({String? date}) async =>
      const [];

  @override
  Future<void> recordManualAttendance({
    required String labourId,
    required String eventType,
    required String reason,
    required String time,
  }) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<List<Labour>> getSevenDayAbsenceList() async => const [];

  @override
  Future<void> notifySevenDayAbsence(String labourId) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<Map<String, dynamic>> verifyQrToken(String token) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<List<AttendanceCorrectionRequest>> getAttendanceCorrections() async =>
      const [];

  @override
  Future<void> requestAttendanceCorrection(
      AttendanceCorrectionRequest request) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<void> reviewAttendanceCorrection({
    required String requestId,
    required bool isApproved,
    required String reviewerName,
    required String remarks,
  }) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<List<AutoCheckoutRecord>> getAutoCheckoutRecords() async => const [];

  @override
  Future<void> triggerSimulatedAutoCheckout() async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<List<GeofenceExceptionRequest>> getGeofenceExceptions() async =>
      const [];

  @override
  Future<void> requestGeofenceException(
      GeofenceExceptionRequest request) async {
    throw UnsupportedError('Live API repository is required.');
  }

  @override
  Future<void> reviewGeofenceException({
    required String requestId,
    required bool isApproved,
    required String piName,
    required String remarks,
  }) async {
    throw UnsupportedError('Live API repository is required.');
  }
}
