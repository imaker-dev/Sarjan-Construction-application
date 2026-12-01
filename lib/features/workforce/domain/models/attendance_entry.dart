import 'package:equatable/equatable.dart';

enum AttendanceSource {
  qrScan('QR Verified'),
  manual('Manual Entry'),
  biometric('Biometric'),
  autoCheckout('System Auto-Checkout');

  final String label;
  const AttendanceSource(this.label);
}

enum GeofenceResult {
  inside('Inside Geofence'),
  outside('Outside Geofence'),
  exceptionApproved('Exception Approved'),
  notApplicable('N/A');

  final String label;
  const GeofenceResult(this.label);
}

class AttendanceEntry extends Equatable {
  final String id;
  final String labourId;
  final String labourName;
  final String contractor;
  final String skillCategory;
  final String date;
  final String tvtTime;
  final String checkInTime;
  final String? checkOutTime;
  final AttendanceSource source;
  final GeofenceResult geofenceResult;
  final bool isException;
  final String? exceptionReason;
  final String status;

  const AttendanceEntry({
    required this.id,
    required this.labourId,
    required this.labourName,
    required this.contractor,
    required this.skillCategory,
    required this.date,
    required this.tvtTime,
    required this.checkInTime,
    this.checkOutTime,
    this.source = AttendanceSource.qrScan,
    this.geofenceResult = GeofenceResult.inside,
    this.isException = false,
    this.exceptionReason,
    this.status = 'Present',
  });

  @override
  List<Object?> get props => [
        id,
        labourId,
        labourName,
        contractor,
        skillCategory,
        date,
        tvtTime,
        checkInTime,
        checkOutTime,
        source,
        geofenceResult,
        isException,
        exceptionReason,
        status,
      ];
}
