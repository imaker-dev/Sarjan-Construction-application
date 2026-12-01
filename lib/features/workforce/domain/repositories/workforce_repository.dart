import 'package:sarjan_construction/features/workforce/domain/models/attendance_entry.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_exception_models.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';

abstract class WorkforceRepository {
  Future<List<Labour>> getLabourList({
    String? searchQuery,
    String? contractor,
    String? skill,
    LabourCardStatus? status,
  });

  Future<Labour?> getLabourById(String id);

  Future<Labour> registerLabour(Labour labour);

  Future<void> updateLabour(Labour labour);

  Future<void> deactivateLabour(String id, String reason);

  Future<void> reonboardLabour(Labour labour);

  Future<List<AttendanceEntry>> getAttendanceRegister({String? date});

  Future<void> recordManualAttendance({
    required String labourId,
    required String eventType,
    required String reason,
    required String time,
  });

  Future<Map<String, dynamic>> verifyQrToken(String token);

  Future<List<Labour>> getSevenDayAbsenceList();

  Future<void> notifySevenDayAbsence(String labourId);

  Future<List<AttendanceCorrectionRequest>> getAttendanceCorrections();
  Future<void> requestAttendanceCorrection(AttendanceCorrectionRequest request);
  Future<void> reviewAttendanceCorrection({
    required String requestId,
    required bool isApproved,
    required String reviewerName,
    required String remarks,
  });

  Future<List<AutoCheckoutRecord>> getAutoCheckoutRecords();
  Future<void> triggerSimulatedAutoCheckout();

  Future<List<GeofenceExceptionRequest>> getGeofenceExceptions();
  Future<void> requestGeofenceException(GeofenceExceptionRequest request);
  Future<void> reviewGeofenceException({
    required String requestId,
    required bool isApproved,
    required String piName,
    required String remarks,
  });
}
