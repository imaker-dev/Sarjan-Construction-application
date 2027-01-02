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
  final List<String> selectedContractorIds;
  final String? selectedSkill;
  final LabourCardStatus? selectedStatus;
  final String? selectedStatusFilter;
  final String? selectedAttendanceFilter;
  final String? selectedSource;
  final String? selectedSiteId;
  final bool onlyIncompleteLabours;
  final LabourListFiltersMeta? labourFiltersMeta;
  final LabourListSummary? labourSummary;
  final String labourSortBy;
  final int labourPage;
  final int labourTotalPages;
  final int labourTotalCount;
  final bool labourHasNextPage;
  final bool isLoadingMoreLabours;
  final int contractorPage;
  final int contractorTotalPages;
  final int contractorTotalCount;
  final bool contractorHasNextPage;
  final bool isLoadingMoreContractors;
  final String contractorSearchQuery;
  final String? contractorStatusFilter;
  final String? contractorTypeFilter;
  final bool contractorOnlyIncomplete;
  final String contractorSortBy;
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
  final bool isLoadingContractorDetail;
  final bool isSubmittingOnboarding;
  final LabourRecord? selectedLabourRecord;
  final LabourContractor? selectedContractorDetail;
  final LabourRecord? lastRegisteredRecord;
  final List<LabourEngagement> engagements;
  final List<LabourDocument> labourDocuments;
  final List<LabourDocument> labourDocumentHistory;
  final bool isLoadingDocuments;
  final bool isUploadingDocument;
  final List<ContractorDocument> contractorDocuments;
  final List<ContractorDocument> contractorDocumentHistory;
  final bool isLoadingContractorDocuments;
  final bool isUploadingContractorDocument;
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
    this.selectedContractorIds = const [],
    this.selectedSkill,
    this.selectedStatus,
    this.selectedStatusFilter,
    this.selectedAttendanceFilter,
    this.selectedSource,
    this.selectedSiteId,
    this.onlyIncompleteLabours = false,
    this.labourFiltersMeta,
    this.labourSummary,
    this.labourSortBy = 'name_asc',
    this.labourPage = 1,
    this.labourTotalPages = 1,
    this.labourTotalCount = 0,
    this.labourHasNextPage = false,
    this.isLoadingMoreLabours = false,
    this.contractorPage = 1,
    this.contractorTotalPages = 1,
    this.contractorTotalCount = 0,
    this.contractorHasNextPage = false,
    this.isLoadingMoreContractors = false,
    this.contractorSearchQuery = '',
    this.contractorStatusFilter,
    this.contractorTypeFilter,
    this.contractorOnlyIncomplete = false,
    this.contractorSortBy = 'name_asc',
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
    this.isLoadingContractorDetail = false,
    this.isSubmittingOnboarding = false,
    this.selectedLabourRecord,
    this.selectedContractorDetail,
    this.lastRegisteredRecord,
    this.engagements = const [],
    this.labourDocuments = const [],
    this.labourDocumentHistory = const [],
    this.isLoadingDocuments = false,
    this.isUploadingDocument = false,
    this.contractorDocuments = const [],
    this.contractorDocumentHistory = const [],
    this.isLoadingContractorDocuments = false,
    this.isUploadingContractorDocument = false,
    this.activeCard,
    this.lastDownloadedPdfPath,
  });

  int get totalLabourCount =>
      labourSummary?.totalLabour ??
      (labourTotalCount > 0 ? labourTotalCount : allLabours.length);
  int get activeLabourCount =>
      labourSummary?.activeLabour ??
      allLabours.where((l) => l.cardStatus == LabourCardStatus.active).length;
  int get endedLabourCount =>
      labourSummary?.endedLabour ??
      allLabours.where((l) => l.cardStatus != LabourCardStatus.active).length;
  int get presentLabourCount =>
      labourSummary?.presentToday ??
      allLabours
          .where((l) => l.attendanceStatus == LabourAttendanceStatus.present)
          .length;
  int get absentLabourCount =>
      labourSummary?.absentToday ??
      allLabours
          .where((l) => l.attendanceStatus == LabourAttendanceStatus.absent)
          .length;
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
    List<String>? selectedContractorIds,
    String? selectedSkill,
    LabourCardStatus? selectedStatus,
    String? selectedStatusFilter,
    String? selectedAttendanceFilter,
    String? selectedSource,
    String? selectedSiteId,
    bool? onlyIncompleteLabours,
    LabourListFiltersMeta? labourFiltersMeta,
    LabourListSummary? labourSummary,
    String? labourSortBy,
    int? labourPage,
    int? labourTotalPages,
    int? labourTotalCount,
    bool? labourHasNextPage,
    bool? isLoadingMoreLabours,
    int? contractorPage,
    int? contractorTotalPages,
    int? contractorTotalCount,
    bool? contractorHasNextPage,
    bool? isLoadingMoreContractors,
    String? contractorSearchQuery,
    String? contractorStatusFilter,
    String? contractorTypeFilter,
    bool? contractorOnlyIncomplete,
    String? contractorSortBy,
    Map<String, dynamic>? qrVerificationResult,
    String? errorMessage,
    String? successMessage,
    bool clearSelectedContractor = false,
    bool clearSelectedSkill = false,
    bool clearSelectedStatus = false,
    bool clearSelectedStatusFilter = false,
    bool clearSelectedAttendanceFilter = false,
    bool clearSelectedSource = false,
    bool clearSelectedSiteId = false,
    bool clearContractorStatusFilter = false,
    bool clearContractorTypeFilter = false,
    List<LabourSiteOption>? sites,
    List<LabourDepartmentOption>? eligibleDepartments,
    List<LabourContractor>? contractors,
    List<LabourRecord>? lookupMatches,
    bool? hasRunLookup,
    bool? isLookingUp,
    bool? isLoadingDetail,
    bool? isLoadingContractorDetail,
    bool? isSubmittingOnboarding,
    LabourRecord? selectedLabourRecord,
    LabourContractor? selectedContractorDetail,
    LabourRecord? lastRegisteredRecord,
    bool clearLastRegisteredRecord = false,
    List<LabourEngagement>? engagements,
    List<LabourDocument>? labourDocuments,
    List<LabourDocument>? labourDocumentHistory,
    bool? isLoadingDocuments,
    bool? isUploadingDocument,
    List<ContractorDocument>? contractorDocuments,
    List<ContractorDocument>? contractorDocumentHistory,
    bool? isLoadingContractorDocuments,
    bool? isUploadingContractorDocument,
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
      selectedContractorIds:
          selectedContractorIds ?? this.selectedContractorIds,
      selectedSkill:
          clearSelectedSkill ? null : (selectedSkill ?? this.selectedSkill),
      selectedStatus:
          clearSelectedStatus ? null : (selectedStatus ?? this.selectedStatus),
      selectedStatusFilter: clearSelectedStatusFilter
          ? null
          : (selectedStatusFilter ?? this.selectedStatusFilter),
      selectedAttendanceFilter: clearSelectedAttendanceFilter
          ? null
          : (selectedAttendanceFilter ?? this.selectedAttendanceFilter),
      selectedSource:
          clearSelectedSource ? null : (selectedSource ?? this.selectedSource),
      selectedSiteId:
          clearSelectedSiteId ? null : (selectedSiteId ?? this.selectedSiteId),
      onlyIncompleteLabours:
          onlyIncompleteLabours ?? this.onlyIncompleteLabours,
      labourFiltersMeta: labourFiltersMeta ?? this.labourFiltersMeta,
      labourSummary: labourSummary ?? this.labourSummary,
      labourSortBy: labourSortBy ?? this.labourSortBy,
      labourPage: labourPage ?? this.labourPage,
      labourTotalPages: labourTotalPages ?? this.labourTotalPages,
      labourTotalCount: labourTotalCount ?? this.labourTotalCount,
      labourHasNextPage: labourHasNextPage ?? this.labourHasNextPage,
      isLoadingMoreLabours: isLoadingMoreLabours ?? this.isLoadingMoreLabours,
      contractorPage: contractorPage ?? this.contractorPage,
      contractorTotalPages: contractorTotalPages ?? this.contractorTotalPages,
      contractorTotalCount: contractorTotalCount ?? this.contractorTotalCount,
      contractorHasNextPage:
          contractorHasNextPage ?? this.contractorHasNextPage,
      isLoadingMoreContractors:
          isLoadingMoreContractors ?? this.isLoadingMoreContractors,
      contractorSearchQuery:
          contractorSearchQuery ?? this.contractorSearchQuery,
      contractorStatusFilter: clearContractorStatusFilter
          ? null
          : (contractorStatusFilter ?? this.contractorStatusFilter),
      contractorTypeFilter: clearContractorTypeFilter
          ? null
          : (contractorTypeFilter ?? this.contractorTypeFilter),
      contractorOnlyIncomplete:
          contractorOnlyIncomplete ?? this.contractorOnlyIncomplete,
      contractorSortBy: contractorSortBy ?? this.contractorSortBy,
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
      isLoadingContractorDetail:
          isLoadingContractorDetail ?? this.isLoadingContractorDetail,
      isSubmittingOnboarding:
          isSubmittingOnboarding ?? this.isSubmittingOnboarding,
      selectedLabourRecord: selectedLabourRecord ?? this.selectedLabourRecord,
      selectedContractorDetail:
          selectedContractorDetail ?? this.selectedContractorDetail,
      lastRegisteredRecord: clearLastRegisteredRecord
          ? null
          : (lastRegisteredRecord ?? this.lastRegisteredRecord),
      engagements: engagements ?? this.engagements,
      labourDocuments: labourDocuments ?? this.labourDocuments,
      labourDocumentHistory:
          labourDocumentHistory ?? this.labourDocumentHistory,
      isLoadingDocuments: isLoadingDocuments ?? this.isLoadingDocuments,
      isUploadingDocument: isUploadingDocument ?? this.isUploadingDocument,
      contractorDocuments:
          contractorDocuments ?? this.contractorDocuments,
      contractorDocumentHistory:
          contractorDocumentHistory ?? this.contractorDocumentHistory,
      isLoadingContractorDocuments:
          isLoadingContractorDocuments ?? this.isLoadingContractorDocuments,
      isUploadingContractorDocument:
          isUploadingContractorDocument ?? this.isUploadingContractorDocument,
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
        selectedContractorIds,
        selectedSkill,
        selectedStatus,
        selectedStatusFilter,
        selectedAttendanceFilter,
        selectedSource,
        selectedSiteId,
        onlyIncompleteLabours,
        labourFiltersMeta,
        labourSummary,
        labourSortBy,
        labourPage,
        labourTotalPages,
        labourTotalCount,
        labourHasNextPage,
        isLoadingMoreLabours,
        contractorPage,
        contractorTotalPages,
        contractorTotalCount,
        contractorHasNextPage,
        isLoadingMoreContractors,
        contractorSearchQuery,
        contractorStatusFilter,
        contractorTypeFilter,
        contractorOnlyIncomplete,
        contractorSortBy,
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
        isLoadingContractorDetail,
        isSubmittingOnboarding,
        selectedLabourRecord,
        selectedContractorDetail,
        lastRegisteredRecord,
        engagements,
        labourDocuments,
        labourDocumentHistory,
        isLoadingDocuments,
        isUploadingDocument,
        contractorDocuments,
        contractorDocumentHistory,
        isLoadingContractorDocuments,
        isUploadingContractorDocument,
        activeCard,
        lastDownloadedPdfPath,
      ];
}
