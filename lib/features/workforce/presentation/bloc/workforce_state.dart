import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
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
  final List<LabourSiteOption> sites;
  final List<LabourDepartmentOption> eligibleDepartments;
  final List<LabourContractor> contractors;
  final List<LabourRecord> lookupMatches;
  final bool hasRunLookup;
  final bool isLookingUp;
  final bool isLoadingDetail;
  final bool isSubmittingOnboarding;
  final LabourRecord? selectedLabourRecord;
  final LabourRecord? lastRegisteredRecord;
  final List<LabourEngagement> engagements;
  final LabourCard? activeCard;
  final String? lastDownloadedPdfPath;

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
    this.sites = const [],
    this.eligibleDepartments = const [],
    this.contractors = const [],
    this.lookupMatches = const [],
    this.hasRunLookup = false,
    this.isLookingUp = false,
    this.isLoadingDetail = false,
    this.isSubmittingOnboarding = false,
    this.selectedLabourRecord,
    this.lastRegisteredRecord,
    this.engagements = const [],
    this.activeCard,
    this.lastDownloadedPdfPath,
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
    List<LabourSiteOption>? sites,
    List<LabourDepartmentOption>? eligibleDepartments,
    List<LabourContractor>? contractors,
    List<LabourRecord>? lookupMatches,
    bool? hasRunLookup,
    bool? isLookingUp,
    bool? isLoadingDetail,
    bool? isSubmittingOnboarding,
    LabourRecord? selectedLabourRecord,
    LabourRecord? lastRegisteredRecord,
    bool clearLastRegisteredRecord = false,
    List<LabourEngagement>? engagements,
    LabourCard? activeCard,
    bool clearActiveCard = false,
    String? lastDownloadedPdfPath,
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
      sites: sites ?? this.sites,
      eligibleDepartments: eligibleDepartments ?? this.eligibleDepartments,
      contractors: contractors ?? this.contractors,
      lookupMatches: lookupMatches ?? this.lookupMatches,
      hasRunLookup: hasRunLookup ?? this.hasRunLookup,
      isLookingUp: isLookingUp ?? this.isLookingUp,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      isSubmittingOnboarding:
          isSubmittingOnboarding ?? this.isSubmittingOnboarding,
      selectedLabourRecord: selectedLabourRecord ?? this.selectedLabourRecord,
      lastRegisteredRecord: clearLastRegisteredRecord
          ? null
          : (lastRegisteredRecord ?? this.lastRegisteredRecord),
      engagements: engagements ?? this.engagements,
      activeCard: clearActiveCard ? null : (activeCard ?? this.activeCard),
      lastDownloadedPdfPath:
          lastDownloadedPdfPath ?? this.lastDownloadedPdfPath,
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
        sites,
        eligibleDepartments,
        contractors,
        lookupMatches,
        hasRunLookup,
        isLookingUp,
        isLoadingDetail,
        isSubmittingOnboarding,
        selectedLabourRecord,
        lastRegisteredRecord,
        engagements,
        activeCard,
        lastDownloadedPdfPath,
      ];
}
