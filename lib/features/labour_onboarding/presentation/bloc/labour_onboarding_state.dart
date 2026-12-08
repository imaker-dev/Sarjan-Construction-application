part of 'labour_onboarding_bloc.dart';

class LabourOnboardingState extends Equatable {
  const LabourOnboardingState({
    this.labours = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingList = false,
    this.isLoadingMore = false,
    this.isSubmitting = false,
    this.isLookingUp = false,
    this.isLoadingDetail = false,
    this.sites = const [],
    this.departments = const [],
    this.contractors = const [],
    this.lookupMatches = const [],
    this.hasRunLookup = false,
    this.selectedLabour,
    this.engagements = const [],
    this.activeCard,
    this.lastCreatedLabour,
    this.lastScanResult,
    this.lastDownloadedPdfPath,
    this.statusFilter = 'ACTIVE',
    this.queryFilter,
    this.skillFilter,
    this.contractorFilter,
    this.successMessage,
    this.errorMessage,
  });

  final List<LabourRecord> labours;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingList;
  final bool isLoadingMore;
  final bool isSubmitting;
  final bool isLookingUp;
  final bool isLoadingDetail;
  final List<LabourSiteOption> sites;
  final List<LabourDepartmentOption> departments;
  final List<LabourContractor> contractors;
  final List<LabourRecord> lookupMatches;
  final bool hasRunLookup;
  final LabourRecord? selectedLabour;
  final List<LabourEngagement> engagements;
  final LabourCard? activeCard;
  final LabourRecord? lastCreatedLabour;
  final LabourScanResult? lastScanResult;
  final String? lastDownloadedPdfPath;
  final String? statusFilter;
  final String? queryFilter;
  final String? skillFilter;
  final String? contractorFilter;
  final String? successMessage;
  final String? errorMessage;

  LabourOnboardingState copyWith({
    List<LabourRecord>? labours,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? hasMore,
    bool? isLoadingList,
    bool? isLoadingMore,
    bool? isSubmitting,
    bool? isLookingUp,
    bool? isLoadingDetail,
    List<LabourSiteOption>? sites,
    List<LabourDepartmentOption>? departments,
    List<LabourContractor>? contractors,
    List<LabourRecord>? lookupMatches,
    bool? hasRunLookup,
    LabourRecord? selectedLabour,
    List<LabourEngagement>? engagements,
    LabourCard? activeCard,
    bool clearActiveCard = false,
    LabourRecord? lastCreatedLabour,
    bool clearLastCreatedLabour = false,
    LabourScanResult? lastScanResult,
    bool clearLastScanResult = false,
    String? lastDownloadedPdfPath,
    bool clearLastDownloadedPdfPath = false,
    String? statusFilter,
    String? queryFilter,
    String? skillFilter,
    String? contractorFilter,
    String? successMessage,
    bool clearSuccess = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LabourOnboardingState(
      labours: labours ?? this.labours,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingList: isLoadingList ?? this.isLoadingList,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLookingUp: isLookingUp ?? this.isLookingUp,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      sites: sites ?? this.sites,
      departments: departments ?? this.departments,
      contractors: contractors ?? this.contractors,
      lookupMatches: lookupMatches ?? this.lookupMatches,
      hasRunLookup: hasRunLookup ?? this.hasRunLookup,
      selectedLabour: selectedLabour ?? this.selectedLabour,
      engagements: engagements ?? this.engagements,
      activeCard: clearActiveCard ? null : (activeCard ?? this.activeCard),
      lastCreatedLabour: clearLastCreatedLabour
          ? null
          : (lastCreatedLabour ?? this.lastCreatedLabour),
      lastScanResult: clearLastScanResult
          ? null
          : (lastScanResult ?? this.lastScanResult),
      lastDownloadedPdfPath: clearLastDownloadedPdfPath
          ? null
          : (lastDownloadedPdfPath ?? this.lastDownloadedPdfPath),
      statusFilter: statusFilter ?? this.statusFilter,
      queryFilter: queryFilter ?? this.queryFilter,
      skillFilter: skillFilter ?? this.skillFilter,
      contractorFilter: contractorFilter ?? this.contractorFilter,
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        labours,
        nextCursor,
        hasMore,
        isLoadingList,
        isLoadingMore,
        isSubmitting,
        isLookingUp,
        isLoadingDetail,
        sites,
        departments,
        contractors,
        lookupMatches,
        hasRunLookup,
        selectedLabour,
        engagements,
        activeCard,
        lastCreatedLabour,
        lastScanResult,
        lastDownloadedPdfPath,
        statusFilter,
        queryFilter,
        skillFilter,
        contractorFilter,
        successMessage,
        errorMessage,
      ];
}
