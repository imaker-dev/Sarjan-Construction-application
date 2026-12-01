import 'package:equatable/equatable.dart';

enum CorrectionStatus {
  pending('Pending Review'),
  approved('Approved & Updated'),
  rejected('Rejected');

  final String label;
  const CorrectionStatus(this.label);
}

class AttendanceCorrectionRequest extends Equatable {
  final String id;
  final String attendanceId;
  final String labourId;
  final String labourName;
  final String contractor;
  final String originalTimestamp;
  final String proposedTimestamp;
  final String originalEvent;
  final String proposedEvent;
  final String reason;
  final String evidenceNotes;
  final String requestedBy;
  final String requestedAt;
  final CorrectionStatus status;
  final String? reviewedBy;
  final String? reviewRemarks;
  final String? decisionTimestamp;

  const AttendanceCorrectionRequest({
    required this.id,
    required this.attendanceId,
    required this.labourId,
    required this.labourName,
    required this.contractor,
    required this.originalTimestamp,
    required this.proposedTimestamp,
    required this.originalEvent,
    required this.proposedEvent,
    required this.reason,
    required this.evidenceNotes,
    required this.requestedBy,
    required this.requestedAt,
    this.status = CorrectionStatus.pending,
    this.reviewedBy,
    this.reviewRemarks,
    this.decisionTimestamp,
  });

  AttendanceCorrectionRequest copyWith({
    String? id,
    String? attendanceId,
    String? labourId,
    String? labourName,
    String? contractor,
    String? originalTimestamp,
    String? proposedTimestamp,
    String? originalEvent,
    String? proposedEvent,
    String? reason,
    String? evidenceNotes,
    String? requestedBy,
    String? requestedAt,
    CorrectionStatus? status,
    String? reviewedBy,
    String? reviewRemarks,
    String? decisionTimestamp,
  }) {
    return AttendanceCorrectionRequest(
      id: id ?? this.id,
      attendanceId: attendanceId ?? this.attendanceId,
      labourId: labourId ?? this.labourId,
      labourName: labourName ?? this.labourName,
      contractor: contractor ?? this.contractor,
      originalTimestamp: originalTimestamp ?? this.originalTimestamp,
      proposedTimestamp: proposedTimestamp ?? this.proposedTimestamp,
      originalEvent: originalEvent ?? this.originalEvent,
      proposedEvent: proposedEvent ?? this.proposedEvent,
      reason: reason ?? this.reason,
      evidenceNotes: evidenceNotes ?? this.evidenceNotes,
      requestedBy: requestedBy ?? this.requestedBy,
      requestedAt: requestedAt ?? this.requestedAt,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewRemarks: reviewRemarks ?? this.reviewRemarks,
      decisionTimestamp: decisionTimestamp ?? this.decisionTimestamp,
    );
  }

  @override
  List<Object?> get props => [
        id,
        attendanceId,
        labourId,
        labourName,
        contractor,
        originalTimestamp,
        proposedTimestamp,
        originalEvent,
        proposedEvent,
        reason,
        evidenceNotes,
        requestedBy,
        requestedAt,
        status,
        reviewedBy,
        reviewRemarks,
        decisionTimestamp,
      ];
}

enum AutoCheckoutStatus {
  checkedOut('Auto Checked-Out'),
  pending('Checkout Pending'),
  exception('Checkout Exception');

  final String label;
  const AutoCheckoutStatus(this.label);
}

enum CheckoutSession {
  morning('Morning (08:00 AM - 05:00 PM)'),
  evening('Evening (05:00 PM - 09:00 PM)'),
  night('Night (09:00 PM - 12:00 AM)'),
  dawn('Dawn / Overtime (After 12:00 AM)');

  final String label;
  const CheckoutSession(this.label);
}

class AutoCheckoutRecord extends Equatable {
  final String id;
  final String labourId;
  final String labourName;
  final String contractor;
  final String checkInTime;
  final String expectedCheckoutTime;
  final String? actualCheckoutTime;
  final AutoCheckoutStatus status;
  final CheckoutSession session;
  final String? exceptionReason;
  final String systemRuleDescription;

  const AutoCheckoutRecord({
    required this.id,
    required this.labourId,
    required this.labourName,
    required this.contractor,
    required this.checkInTime,
    required this.expectedCheckoutTime,
    this.actualCheckoutTime,
    required this.status,
    required this.session,
    this.exceptionReason,
    required this.systemRuleDescription,
  });

  AutoCheckoutRecord copyWith({
    String? id,
    String? labourId,
    String? labourName,
    String? contractor,
    String? checkInTime,
    String? expectedCheckoutTime,
    String? actualCheckoutTime,
    AutoCheckoutStatus? status,
    CheckoutSession? session,
    String? exceptionReason,
    String? systemRuleDescription,
  }) {
    return AutoCheckoutRecord(
      id: id ?? this.id,
      labourId: labourId ?? this.labourId,
      labourName: labourName ?? this.labourName,
      contractor: contractor ?? this.contractor,
      checkInTime: checkInTime ?? this.checkInTime,
      expectedCheckoutTime: expectedCheckoutTime ?? this.expectedCheckoutTime,
      actualCheckoutTime: actualCheckoutTime ?? this.actualCheckoutTime,
      status: status ?? this.status,
      session: session ?? this.session,
      exceptionReason: exceptionReason ?? this.exceptionReason,
      systemRuleDescription: systemRuleDescription ?? this.systemRuleDescription,
    );
  }

  @override
  List<Object?> get props => [
        id,
        labourId,
        labourName,
        contractor,
        checkInTime,
        expectedCheckoutTime,
        actualCheckoutTime,
        status,
        session,
        exceptionReason,
        systemRuleDescription,
      ];
}

enum GeofenceExceptionStatus {
  pending('Pending PI Approval'),
  approved('Approved by PI'),
  rejected('Rejected');

  final String label;
  const GeofenceExceptionStatus(this.label);
}

class GeofenceExceptionRequest extends Equatable {
  final String id;
  final String labourId;
  final String labourName;
  final String contractor;
  final String site;
  final String currentCoordinates;
  final double distanceFromPerimeterMeters;
  final double allowedRadiusMeters;
  final String reason;
  final String supportingEvidence;
  final String requestedBy;
  final String requestedAt;
  final GeofenceExceptionStatus status;
  final String? piReviewerName;
  final String? piReviewRemarks;
  final String? decisionTimestamp;

  const GeofenceExceptionRequest({
    required this.id,
    required this.labourId,
    required this.labourName,
    required this.contractor,
    required this.site,
    required this.currentCoordinates,
    required this.distanceFromPerimeterMeters,
    required this.allowedRadiusMeters,
    required this.reason,
    required this.supportingEvidence,
    required this.requestedBy,
    required this.requestedAt,
    this.status = GeofenceExceptionStatus.pending,
    this.piReviewerName,
    this.piReviewRemarks,
    this.decisionTimestamp,
  });

  GeofenceExceptionRequest copyWith({
    String? id,
    String? labourId,
    String? labourName,
    String? contractor,
    String? site,
    String? currentCoordinates,
    double? distanceFromPerimeterMeters,
    double? allowedRadiusMeters,
    String? reason,
    String? supportingEvidence,
    String? requestedBy,
    String? requestedAt,
    GeofenceExceptionStatus? status,
    String? piReviewerName,
    String? piReviewRemarks,
    String? decisionTimestamp,
  }) {
    return GeofenceExceptionRequest(
      id: id ?? this.id,
      labourId: labourId ?? this.labourId,
      labourName: labourName ?? this.labourName,
      contractor: contractor ?? this.contractor,
      site: site ?? this.site,
      currentCoordinates: currentCoordinates ?? this.currentCoordinates,
      distanceFromPerimeterMeters:
          distanceFromPerimeterMeters ?? this.distanceFromPerimeterMeters,
      allowedRadiusMeters: allowedRadiusMeters ?? this.allowedRadiusMeters,
      reason: reason ?? this.reason,
      supportingEvidence: supportingEvidence ?? this.supportingEvidence,
      requestedBy: requestedBy ?? this.requestedBy,
      requestedAt: requestedAt ?? this.requestedAt,
      status: status ?? this.status,
      piReviewerName: piReviewerName ?? this.piReviewerName,
      piReviewRemarks: piReviewRemarks ?? this.piReviewRemarks,
      decisionTimestamp: decisionTimestamp ?? this.decisionTimestamp,
    );
  }

  @override
  List<Object?> get props => [
        id,
        labourId,
        labourName,
        contractor,
        site,
        currentCoordinates,
        distanceFromPerimeterMeters,
        allowedRadiusMeters,
        reason,
        supportingEvidence,
        requestedBy,
        requestedAt,
        status,
        piReviewerName,
        piReviewRemarks,
        decisionTimestamp,
      ];
}
