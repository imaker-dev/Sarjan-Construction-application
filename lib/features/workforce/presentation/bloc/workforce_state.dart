import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_entry.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_exception_models.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';

enum WorkforceStatus { initial, loading, success, failure }

class WorkforceState extends Equatable {
  final WorkforceStatus status;
  final List<Labour> labours;
  final List<Labour> allLabours;
  final List<AttendanceEntry> attendanceEntries;
  final List<Labour> sevenDayAbsenceList;
  final List<AttendanceCorrectionRequest> corrections;
  final List<AutoCheckoutRecord> autoCheckoutRecords;
  final List<GeofenceExceptionRequest> geofenceExceptions;
  final Labour? selectedLabour;
  final String searchQuery;
  final String? selectedContractor;
  final String? selectedSkill;
  final LabourCardStatus? selectedStatus;
  final Map<String, dynamic>? qrVerificationResult;
  final String? errorMessage;
  final String? successMessage;

  const WorkforceState({
    this.status = WorkforceStatus.initial,
    this.labours = const [],
    this.allLabours = const [],
    this.attendanceEntries = const [],
    this.sevenDayAbsenceList = const [],
    this.corrections = const [],
    this.autoCheckoutRecords = const [],
    this.geofenceExceptions = const [],
    this.selectedLabour,
    this.searchQuery = '',
    this.selectedContractor,
    this.selectedSkill,
    this.selectedStatus,
    this.qrVerificationResult,
    this.errorMessage,
    this.successMessage,
  });

  int get totalLabourCount => allLabours.length;
  int get presentLabourCount =>
      allLabours.where((l) => l.attendanceStatus == LabourAttendanceStatus.present).length;
  int get absentLabourCount =>
      allLabours.where((l) => l.attendanceStatus == LabourAttendanceStatus.absent).length;
  int get pendingOnboardingCount =>
      allLabours.where((l) => l.inductionStatus == InductionStatus.pending).length;
  int get blockedOrExpiredCount =>
      allLabours.where((l) => l.cardStatus != LabourCardStatus.active).length;

  WorkforceState copyWith({
    WorkforceStatus? status,
    List<Labour>? labours,
    List<Labour>? allLabours,
    List<AttendanceEntry>? attendanceEntries,
    List<Labour>? sevenDayAbsenceList,
    List<AttendanceCorrectionRequest>? corrections,
    List<AutoCheckoutRecord>? autoCheckoutRecords,
    List<GeofenceExceptionRequest>? geofenceExceptions,
    Labour? selectedLabour,
    String? searchQuery,
    String? selectedContractor,
    String? selectedSkill,
    LabourCardStatus? selectedStatus,
    Map<String, dynamic>? qrVerificationResult,
    String? errorMessage,
    String? successMessage,
    bool clearSelectedContractor = false,
    bool clearSelectedSkill = false,
    bool clearSelectedStatus = false,
  }) {
    return WorkforceState(
      status: status ?? this.status,
      labours: labours ?? this.labours,
      allLabours: allLabours ?? this.allLabours,
      attendanceEntries: attendanceEntries ?? this.attendanceEntries,
      sevenDayAbsenceList: sevenDayAbsenceList ?? this.sevenDayAbsenceList,
      corrections: corrections ?? this.corrections,
      autoCheckoutRecords: autoCheckoutRecords ?? this.autoCheckoutRecords,
      geofenceExceptions: geofenceExceptions ?? this.geofenceExceptions,
      selectedLabour: selectedLabour ?? this.selectedLabour,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedContractor: clearSelectedContractor
          ? null
          : (selectedContractor ?? this.selectedContractor),
      selectedSkill:
          clearSelectedSkill ? null : (selectedSkill ?? this.selectedSkill),
      selectedStatus:
          clearSelectedStatus ? null : (selectedStatus ?? this.selectedStatus),
      qrVerificationResult: qrVerificationResult ?? this.qrVerificationResult,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        labours,
        allLabours,
        attendanceEntries,
        sevenDayAbsenceList,
        corrections,
        autoCheckoutRecords,
        geofenceExceptions,
        selectedLabour,
        searchQuery,
        selectedContractor,
        selectedSkill,
        selectedStatus,
        qrVerificationResult,
        errorMessage,
        successMessage,
      ];
}
