import 'dart:io';

import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/repositories/labour_onboarding_repository.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/workforce/domain/repositories/workforce_repository.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';

class WorkforceBloc extends Bloc<WorkforceEvent, WorkforceState> {
  final WorkforceRepository repository;
  final LabourOnboardingRepository? apiRepository;
  int _labourRequestSeq = 0;
  List<Labour> _lastUnfilteredLabours = const [];
  String? _lastUnfilteredFilterKey;
  int _lastUnfilteredPage = 1;
  int _lastUnfilteredTotalPages = 1;
  int _lastUnfilteredTotalCount = 0;
  bool _lastUnfilteredHasNextPage = false;

  String _currentFilterKey({
    String? siteId,
    String? status,
    String? source,
    String? contractor,
    List<String>? contractorIds,
    String? skill,
    bool onlyIncomplete = false,
  }) {
    final ids = List<String>.from(contractorIds ?? const [])..sort();
    return [
      siteId ?? '',
      status ?? 'ACTIVE',
      source ?? '',
      contractor ?? '',
      ids.join(','),
      skill ?? '',
      onlyIncomplete ? '1' : '0',
    ].join('|');
  }

  String? _resolveApiStatus({
    String? statusFilter,
    LabourCardStatus? status,
  }) {
    if (statusFilter == 'All') return null;
    if (statusFilter != null && statusFilter.isNotEmpty) return statusFilter;
    if (status != null) return status.name.toUpperCase();
    return 'ACTIVE';
  }

  List<Labour> _dedupeLabours(List<Labour> items) {
    final seen = <String>{};
    final result = <Labour>[];
    for (final item in items) {
      if (seen.add(item.id)) {
        result.add(item);
      }
    }
    return result;
  }

  WorkforceBloc({
    required this.repository,
    this.apiRepository,
  }) : super(const WorkforceState()) {
    on<LoadWorkforceEvent>(_onLoadWorkforce);
    on<SearchLabourEvent>(_onSearchLabour);
    on<FilterLabourEvent>(_onFilterLabour);
    on<LoadMoreLaboursEvent>(_onLoadMoreLabours);
    on<SortLaboursEvent>(_onSortLabours);
    on<RegisterNewLabourEvent>(_onRegisterNewLabour);
    on<RecordManualAttendanceEvent>(_onRecordManualAttendance);
    on<DeactivateLabourEvent>(_onDeactivateLabour);
    on<ReonboardLabourEvent>(_onReonboardLabour);
    on<VerifyQrEvent>(_onVerifyQr);
    on<ClearWorkforceMessagesEvent>(_onClearMessages);
    on<LoadAttendanceExceptionsEvent>(_onLoadAttendanceExceptions);
    on<RequestAttendanceCorrectionEvent>(_onRequestAttendanceCorrection);
    on<ReviewAttendanceCorrectionEvent>(_onReviewAttendanceCorrection);
    on<TriggerAutoCheckoutEvent>(_onTriggerAutoCheckout);
    on<RequestGeofenceExceptionEvent>(_onRequestGeofenceException);
    on<ReviewGeofenceExceptionEvent>(_onReviewGeofenceException);
    on<LoadOnboardingDependenciesEvent>(_onLoadOnboardingDependencies);
    on<LoadSiteEligibleDepartmentsEvent>(_onLoadSiteDepartments);
    on<LookupDuplicateLaboursEvent>(_onLookupDuplicates);
    on<SubmitRegisterLabourEvent>(_onSubmitRegisterLabour);
    on<CreateLabourContractorEvent>(_onCreateContractor);
    on<UpdateLabourContractorEvent>(_onUpdateContractor);
    on<LoadContractorsApiEvent>(_onLoadContractorsApi);
    on<LoadContractorDetailApiEvent>(_onLoadContractorDetail);
    on<LoadLabourDetailApiEvent>(_onLoadDetailApi);
    on<UpdateLabourProfileApiEvent>(_onUpdateProfileApi);
    on<AssignLabourEngagementEvent>(_onAssignEngagement);
    on<EndLabourEngagementEvent>(_onEndEngagement);
    on<IssueLabourCardApiEvent>(_onIssueCardApi);
    on<RevokeLabourCardApiEvent>(_onRevokeCardApi);
    on<DownloadLabourCardPdfApiEvent>(_onDownloadCardPdfApi);
    on<UploadLabourPhotoApiEvent>(_onUploadPhotoApi);
    on<LoadLabourDocumentsApiEvent>(_onLoadDocumentsApi);
    on<UploadLabourDocumentApiEvent>(_onUploadDocumentApi);
    on<LoadContractorDocumentsApiEvent>(_onLoadContractorDocumentsApi);
    on<UploadContractorDocumentApiEvent>(_onUploadContractorDocumentApi);
  }

  /// Maps a [LabourRecord] from the live API to the UI [Labour] model.
  Labour mapRecordToLabour(
    LabourRecord record, {
    Labour? fallback,
    LabourCard? activeCard,
  }) {
    final isActive = record.status.toUpperCase() == 'ACTIVE';
    final shortId =
        record.id.length > 8 ? record.id.substring(0, 8) : record.id;
    final resolvedName = record.displayName.trim().isNotEmpty
        ? record.displayName.trim()
        : (fallback != null && fallback.name.trim().isNotEmpty
            ? fallback.name.trim()
            : (record.employeeCode?.isNotEmpty == true
                ? record.employeeCode!
                : (shortId.isNotEmpty ? 'Worker $shortId' : 'Worker')));
    String pick(String? primary, String? secondary, [String def = '']) {
      if (primary != null && primary.trim().isNotEmpty) return primary.trim();
      if (secondary != null && secondary.trim().isNotEmpty) {
        return secondary.trim();
      }
      return def;
    }

    final resolvedCardStatus = activeCard != null
        ? (activeCard.status.toUpperCase() == 'ACTIVE'
            ? LabourCardStatus.active
            : LabourCardStatus.inactive)
        : (isActive ? LabourCardStatus.active : LabourCardStatus.inactive);

    final resolvedSiteName = record.siteName ??
        (record.siteId != null
            ? state.sites
                .where((s) => s.id == record.siteId)
                .map((s) => s.name)
                .firstOrNull
            : null);
    final resolvedDeptName = record.departmentName ??
        (record.departmentId != null
            ? state.eligibleDepartments
                .where((d) => d.id == record.departmentId)
                .map((d) => d.name)
                .firstOrNull
            : null);
    final resolvedContractorName = record.contractorName ??
        (record.contractorId != null
            ? state.contractors
                .where((c) => c.id == record.contractorId)
                .map((c) => c.name)
                .firstOrNull
            : null);

    return Labour(
      id: record.id.isNotEmpty ? record.id : (fallback?.id ?? ''),
      name: resolvedName,
      contractor: pick(
        resolvedContractorName ?? record.source,
        fallback?.contractor,
        'INDIVIDUAL',
      ),
      project: pick(resolvedSiteName, fallback?.project),
      site: pick(resolvedSiteName, fallback?.site),
      department: pick(resolvedDeptName, fallback?.department),
      skillCategory:
          pick(record.skillCategory, fallback?.skillCategory, 'SKILLED'),
      skillLevel: pick(record.skillLevel, fallback?.skillLevel),
      jobRole:
          pick(record.jobRole ?? record.tradeCategory, fallback?.jobRole),
      mobileNumber: pick(record.contactPhone, fallback?.mobileNumber),
      emergencyContactName:
          pick(record.emergencyContactName, fallback?.emergencyContactName),
      emergencyContactNumber:
          pick(record.emergencyContactPhone, fallback?.emergencyContactNumber),
      dob: pick(
        record.profile?.dateOfBirth?.split('T').first,
        fallback?.dob,
      ),
      gender: pick(record.profile?.gender, fallback?.gender),
      bloodGroup: pick(record.profile?.bloodGroup, fallback?.bloodGroup),
      currentAddress:
          pick(record.profile?.currentAddress, fallback?.currentAddress),
      permanentAddress:
          pick(record.profile?.permanentAddress, fallback?.permanentAddress),
      idDocType: fallback?.idDocType ?? '',
      idDocNumber: pick(record.employeeCode, fallback?.idDocNumber),
      joiningDate: pick(
        record.joiningDate?.split('T').first,
        fallback?.joiningDate,
      ),
      assignedSupervisor: fallback?.assignedSupervisor ?? '',
      cardStatus: resolvedCardStatus,
      inductionStatus: (record.safetyInductionAt != null &&
              record.safetyInductionAt!.trim().isNotEmpty)
          ? InductionStatus.completed
          : (fallback?.inductionStatus ?? InductionStatus.pending),
      medicalStatus: _resolveMedicalStatus(
        record.fitnessStatus,
        record.fitnessUntil,
        fallback?.medicalStatus,
      ),
      medicalValidUntil: pick(
        record.fitnessUntil?.split('T').first,
        fallback?.medicalValidUntil,
      ),
      attendanceStatus: _resolveAttendanceStatus(
        record.todayAttendanceStatus,
        fallback?.attendanceStatus,
      ),
      ppeCompliance: record.ppeIssuedAt != null
          ? record.ppeIssuedAt!.trim().isNotEmpty
          : (fallback?.ppeCompliance ?? false),
      photoDocumentId: record.photoDocumentId ??
          activeCard?.photoDocumentId ??
          fallback?.photoDocumentId,
      photoUrl: record.photoUrl ?? activeCard?.photoUrl ?? fallback?.photoUrl,
      contactEmail: record.contactEmail ?? fallback?.contactEmail,
      onboardingPendingCount:
          record.onboardingPendingCount ?? fallback?.onboardingPendingCount,
      onboardingMissing: record.onboardingMissing.isNotEmpty
          ? record.onboardingMissing
          : (fallback?.onboardingMissing ?? const []),
    );
  }

  Labour _mapRecordToLabour(LabourRecord record) => mapRecordToLabour(record);

  static MedicalStatus _resolveMedicalStatus(
    String? fitnessStatus,
    String? fitnessUntil,
    MedicalStatus? fallback,
  ) {
    final status = (fitnessStatus ?? '').trim().toUpperCase();
    if (status == 'FIT' || status == 'VALID' || status == 'CLEARED') {
      final untilRaw = (fitnessUntil ?? '').trim().split('T').first;
      if (untilRaw.isNotEmpty) {
        final until = DateTime.tryParse(untilRaw);
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        if (until != null && until.isBefore(today)) {
          return MedicalStatus.expired;
        }
      }
      return MedicalStatus.valid;
    }
    if (status == 'UNFIT' || status == 'EXPIRED') {
      return MedicalStatus.expired;
    }
    return fallback ?? MedicalStatus.pendingReview;
  }

  static LabourAttendanceStatus _resolveAttendanceStatus(
    String? rawStatus,
    LabourAttendanceStatus? fallback,
  ) {
    final upper = (rawStatus ?? '').trim().toUpperCase();
    if (upper == 'PRESENT') return LabourAttendanceStatus.present;
    if (upper == 'ABSENT') return LabourAttendanceStatus.absent;
    return fallback ?? LabourAttendanceStatus.notRecorded;
  }

  List<Labour> _applyAttendanceFilter(
    List<Labour> items,
    String? attendanceFilter,
  ) {
    final upper = (attendanceFilter ?? '').trim().toUpperCase();
    if (upper == 'PRESENT') {
      return items
          .where((l) => l.attendanceStatus == LabourAttendanceStatus.present)
          .toList();
    }
    if (upper == 'ABSENT') {
      return items
          .where((l) => l.attendanceStatus == LabourAttendanceStatus.absent)
          .toList();
    }
    return items;
  }

  Future<List<LabourRecord>> _enrichRecordsWithDetails(
    LabourOnboardingRepository api,
    List<LabourRecord> items,
  ) async {
    if (items.isEmpty) return items;
    return Future.wait(
      items.map((item) async {
        if (item.displayName.trim().isNotEmpty || item.id.isEmpty) {
          return item;
        }
        try {
          return await api.getLabourDetail(item.id);
        } catch (_) {
          return item;
        }
      }),
    );
  }

  List<Labour> _sortLaboursList(List<Labour> list, String sortBy) {
    final sorted = List<Labour>.from(list);
    switch (sortBy) {
      case 'name_desc':
        sorted.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
        break;
      case 'pending_desc':
        sorted.sort(
          (a, b) => (b.onboardingPendingCount ?? 0)
              .compareTo(a.onboardingPendingCount ?? 0),
        );
        break;
      case 'name_asc':
      default:
        sorted.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
    }
    return sorted;
  }

  List<LabourContractor> _sortContractorsList(
    List<LabourContractor> list,
    String sortBy,
  ) {
    final sorted = List<LabourContractor>.from(list);
    switch (sortBy) {
      case 'name_desc':
        sorted.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
        break;
      case 'pending_desc':
        sorted.sort(
          (a, b) => (b.onboardingPendingCount ?? 0)
              .compareTo(a.onboardingPendingCount ?? 0),
        );
        break;
      case 'name_asc':
      default:
        sorted.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
    }
    return sorted;
  }

  String? _resolveContractorIdByName(
    List<LabourContractor> contractors,
    String? name,
  ) {
    if (name == null || name == 'All' || name == 'INDIVIDUAL') return null;
    for (final c in contractors) {
      if (c.name == name) return c.id;
    }
    return null;
  }

  Future<void> _onLoadWorkforce(
    LoadWorkforceEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) {
      emit(state.copyWith(
        status: WorkforceStatus.failure,
        labours: const [],
        allLabours: const [],
        attendanceEntries: const [],
        sevenDayAbsenceList: const [],
        corrections: const [],
        autoCheckoutRecords: const [],
        geofenceExceptions: const [],
        errorMessage: 'API repository unavailable',
      ));
      return;
    }
    final seq = ++_labourRequestSeq;
    emit(state.copyWith(
      status: WorkforceStatus.loading,
      isLoadingMoreLabours: false,
    ));
    try {
      var sites = state.sites;
      var departments = state.eligibleDepartments;
      var contractors = state.contractors;
      if (event.includeDirectory &&
          (sites.isEmpty || departments.isEmpty || contractors.isEmpty)) {
        try {
          if (sites.isEmpty) {
            sites = await api.listSites();
          }
        } catch (_) {}
        try {
          if (departments.isEmpty && sites.isNotEmpty) {
            departments = await api.listEligibleDepartments(sites.first.id);
          }
        } catch (_) {}
        try {
          if (contractors.isEmpty) {
            final cPage = await api.listContractors(status: 'ACTIVE');
            contractors = cPage.items;
          }
        } catch (_) {}
      }

      final List<Labour> labours;
      int pageNo = 1;
      int totalPages = 1;
      int totalCount = 0;
      bool hasNext = false;
      LabourListFiltersMeta? filtersMeta = state.labourFiltersMeta;
      LabourListSummary? labourSummary = state.labourSummary;
      if (event.includeDirectory) {
        final contractorId = _resolveContractorIdByName(
          contractors,
          state.selectedContractor,
        );
        final apiStatus = _resolveApiStatus(
          statusFilter: state.selectedStatusFilter,
          status: state.selectedStatus,
        );
        final apiSource = state.selectedContractor == 'INDIVIDUAL'
            ? 'INDIVIDUAL'
            : (state.selectedSource == 'All' ? null : state.selectedSource);
        final trimmedQuery = state.searchQuery.trim();
        final page = await api.listLabours(
          siteId: state.selectedSiteId == 'All' ? null : state.selectedSiteId,
          status: apiStatus,
          source: apiSource,
          contractorId: contractorId,
          contractorIds: state.selectedContractorIds,
          q: trimmedQuery.isEmpty ? null : trimmedQuery,
          skillCategory:
              state.selectedSkill == 'All' ? null : state.selectedSkill,
          onlyIncomplete: state.onlyIncompleteLabours ? true : null,
          page: 1,
          limit: 5,
        );
        if (seq != _labourRequestSeq || emit.isDone) return;
        final enriched = await _enrichRecordsWithDetails(api, page.items);
        if (seq != _labourRequestSeq || emit.isDone) return;
        labours = _dedupeLabours(
          _sortLaboursList(
            enriched.map(_mapRecordToLabour).toList(),
            state.labourSortBy,
          ),
        );
        pageNo = page.pagination?.page ?? 1;
        totalPages = page.pagination?.totalPages ?? 1;
        totalCount = page.pagination?.total ?? labours.length;
        hasNext = page.pagination?.hasNextPage ?? false;
        filtersMeta = page.filters ?? filtersMeta;
        labourSummary = page.summary ?? labourSummary;
        if (trimmedQuery.isEmpty) {
          _lastUnfilteredLabours = labours;
          _lastUnfilteredFilterKey = _currentFilterKey(
            siteId: state.selectedSiteId == 'All' ? null : state.selectedSiteId,
            status: apiStatus,
            source: apiSource,
            contractor: state.selectedContractor,
            contractorIds: state.selectedContractorIds,
            skill: state.selectedSkill == 'All' ? null : state.selectedSkill,
            onlyIncomplete: state.onlyIncompleteLabours,
          );
          _lastUnfilteredPage = pageNo;
          _lastUnfilteredTotalPages = totalPages;
          _lastUnfilteredTotalCount = totalCount;
          _lastUnfilteredHasNextPage = hasNext;
        }
      } else {
        labours = const [];
      }
      if (seq != _labourRequestSeq || emit.isDone) return;
      emit(state.copyWith(
        status: WorkforceStatus.success,
        labours: labours,
        allLabours: labours,
        labourPage: pageNo,
        labourTotalPages: totalPages,
        labourTotalCount: totalCount,
        labourHasNextPage: hasNext,
        isLoadingMoreLabours: false,
        labourFiltersMeta: filtersMeta,
        labourSummary: labourSummary,
        sites: sites,
        eligibleDepartments: departments,
        contractors: contractors,
        attendanceEntries: const [],
        sevenDayAbsenceList: const [],
        corrections: const [],
        autoCheckoutRecords: const [],
        geofenceExceptions: const [],
      ));
    } on ForbiddenException catch (_) {
      if (seq != _labourRequestSeq || emit.isDone) return;
      emit(state.copyWith(
        status: WorkforceStatus.success,
        labours: const [],
        allLabours: const [],
        isLoadingMoreLabours: false,
        attendanceEntries: const [],
        sevenDayAbsenceList: const [],
        corrections: const [],
        autoCheckoutRecords: const [],
        geofenceExceptions: const [],
        errorMessage: WorkforceStrings.directoryPermissionDenied,
      ));
    } catch (e) {
      if (seq != _labourRequestSeq || emit.isDone) return;
      emit(state.copyWith(
        status: WorkforceStatus.failure,
        isLoadingMoreLabours: false,
        attendanceEntries: const [],
        sevenDayAbsenceList: const [],
        corrections: const [],
        autoCheckoutRecords: const [],
        geofenceExceptions: const [],
        errorMessage: 'Failed to load workforce data: $e',
      ));
    }
  }

  Future<void> _onSearchLabour(
    SearchLabourEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) {
      final seq = ++_labourRequestSeq;
      final trimmed = event.query.trim();
      final apiStatus = _resolveApiStatus(
        statusFilter: state.selectedStatusFilter,
        status: state.selectedStatus,
      );
      final apiSource = state.selectedContractor == 'INDIVIDUAL'
          ? 'INDIVIDUAL'
          : (state.selectedSource == 'All' ? null : state.selectedSource);
      final filterKey = _currentFilterKey(
        siteId: state.selectedSiteId == 'All' ? null : state.selectedSiteId,
        status: apiStatus,
        source: apiSource,
        contractor: state.selectedContractor,
        contractorIds: state.selectedContractorIds,
        skill: state.selectedSkill == 'All' ? null : state.selectedSkill,
        onlyIncomplete: state.onlyIncompleteLabours,
      );

      // Immediately restore cached unfiltered list when query is cleared so
      // stale search results never linger on screen.
      if (trimmed.isEmpty &&
          _lastUnfilteredFilterKey == filterKey &&
          _lastUnfilteredLabours.isNotEmpty) {
        emit(state.copyWith(
          searchQuery: '',
          labours: _lastUnfilteredLabours,
          allLabours: _lastUnfilteredLabours,
          labourPage: _lastUnfilteredPage,
          labourTotalPages: _lastUnfilteredTotalPages,
          labourTotalCount: _lastUnfilteredTotalCount,
          labourHasNextPage: _lastUnfilteredHasNextPage,
          isLoadingMoreLabours: false,
        ));
      } else {
        emit(state.copyWith(
          searchQuery: event.query,
          isLoadingMoreLabours: false,
        ));
      }
      try {
        final contractorId = _resolveContractorIdByName(
          state.contractors,
          state.selectedContractor,
        );
        final page = await apiRepository!.listLabours(
          siteId: state.selectedSiteId == 'All' ? null : state.selectedSiteId,
          status: apiStatus,
          source: apiSource,
          contractorId: contractorId,
          contractorIds: state.selectedContractorIds,
          q: trimmed.isEmpty ? null : trimmed,
          skillCategory:
              state.selectedSkill == 'All' ? null : state.selectedSkill,
          onlyIncomplete: state.onlyIncompleteLabours ? true : null,
          page: 1,
          limit: 5,
        );
        if (seq != _labourRequestSeq || emit.isDone) return;
        final enriched =
            await _enrichRecordsWithDetails(apiRepository!, page.items);
        if (seq != _labourRequestSeq || emit.isDone) return;
        final mapped = _dedupeLabours(
          _sortLaboursList(
            enriched.map(_mapRecordToLabour).toList(),
            state.labourSortBy,
          ),
        );
        final pageNo = page.pagination?.page ?? 1;
        final totalPages = page.pagination?.totalPages ?? 1;
        final totalCount = page.pagination?.total ?? mapped.length;
        final hasNext = page.pagination?.hasNextPage ?? false;
        if (trimmed.isEmpty) {
          _lastUnfilteredLabours = mapped;
          _lastUnfilteredFilterKey = filterKey;
          _lastUnfilteredPage = pageNo;
          _lastUnfilteredTotalPages = totalPages;
          _lastUnfilteredTotalCount = totalCount;
          _lastUnfilteredHasNextPage = hasNext;
        }
        emit(state.copyWith(
          searchQuery: event.query,
          labours: mapped,
          allLabours: mapped,
          labourPage: pageNo,
          labourTotalPages: totalPages,
          labourTotalCount: totalCount,
          labourHasNextPage: hasNext,
          isLoadingMoreLabours: false,
          labourFiltersMeta: page.filters ?? state.labourFiltersMeta,
          labourSummary: state.labourSummary ?? page.summary,
        ));
      } catch (e) {
        if (seq != _labourRequestSeq || emit.isDone) return;
        emit(state.copyWith(
          isLoadingMoreLabours: false,
          errorMessage: '$e',
        ));
      }
      return;
    }

    final query = event.query.toLowerCase().trim();
    final filtered = state.allLabours.where((labour) {
      final matchesQuery = query.isEmpty ||
          labour.name.toLowerCase().contains(query) ||
          labour.id.toLowerCase().contains(query) ||
          labour.contractor.toLowerCase().contains(query) ||
          labour.skillCategory.toLowerCase().contains(query) ||
          labour.mobileNumber.contains(query);

      final matchesContractor = state.selectedContractor == null ||
          state.selectedContractor == 'All' ||
          labour.contractor == state.selectedContractor;

      final matchesSkill = state.selectedSkill == null ||
          state.selectedSkill == 'All' ||
          labour.skillCategory == state.selectedSkill;

      final matchesStatus = state.selectedStatus == null ||
          labour.cardStatus == state.selectedStatus;

      return matchesQuery && matchesContractor && matchesSkill && matchesStatus;
    }).toList();

    emit(state.copyWith(
      searchQuery: event.query,
      labours: filtered,
    ));
  }

  Future<void> _onFilterLabour(
    FilterLabourEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) {
      final seq = ++_labourRequestSeq;
      final effectiveContractorIds =
          event.contractorIds ?? state.selectedContractorIds;
      final effectiveSource = event.source ?? state.selectedSource;
      final effectiveSiteId = event.siteId ?? state.selectedSiteId;
      final effectiveIncomplete =
          event.onlyIncomplete ?? state.onlyIncompleteLabours;
      final effectiveSort = event.sortBy ?? state.labourSortBy;
      final effectiveStatusFilter =
          event.statusFilter ?? state.selectedStatusFilter;
      final effectiveAttendanceFilter = event.attendanceFilter == 'All'
          ? null
          : (event.attendanceFilter ?? state.selectedAttendanceFilter);
      final apiStatusParam = _resolveApiStatus(
        statusFilter: effectiveStatusFilter,
        status: event.status,
      );

      emit(state.copyWith(
        selectedContractor: event.contractor,
        selectedContractorIds: effectiveContractorIds,
        selectedSkill: event.skill,
        selectedStatus: event.status,
        selectedStatusFilter: effectiveStatusFilter,
        selectedAttendanceFilter: event.attendanceFilter,
        selectedSource: event.source,
        selectedSiteId: event.siteId,
        onlyIncompleteLabours: effectiveIncomplete,
        labourSortBy: effectiveSort,
        isLoadingMoreLabours: false,
        clearSelectedContractor: event.contractor == 'All',
        clearSelectedSkill: event.skill == 'All',
        clearSelectedStatus: event.status == null,
        clearSelectedAttendanceFilter: event.attendanceFilter == 'All',
        clearSelectedSource: event.source == 'All',
        clearSelectedSiteId: event.siteId == 'All',
      ));
      try {
        final contractorId = _resolveContractorIdByName(
          state.contractors,
          event.contractor,
        );
        final apiSource = event.contractor == 'INDIVIDUAL'
            ? 'INDIVIDUAL'
            : (effectiveSource == 'All' ? null : effectiveSource);
        final trimmedQuery = state.searchQuery.trim();
        final page = await apiRepository!.listLabours(
          siteId: effectiveSiteId == 'All' ? null : effectiveSiteId,
          status: apiStatusParam,
          source: apiSource,
          contractorId: contractorId,
          contractorIds: effectiveContractorIds,
          tradeCategory: event.tradeCategory,
          q: trimmedQuery.isEmpty ? null : trimmedQuery,
          skillCategory:
              (event.skill == null || event.skill == 'All') ? null : event.skill,
          onlyIncomplete: effectiveIncomplete ? true : null,
          page: 1,
          limit: effectiveAttendanceFilter != null ? 50 : 5,
        );
        if (seq != _labourRequestSeq || emit.isDone) return;
        final enriched =
            await _enrichRecordsWithDetails(apiRepository!, page.items);
        if (seq != _labourRequestSeq || emit.isDone) return;
        final mappedAll = _dedupeLabours(
          _sortLaboursList(
            enriched.map(_mapRecordToLabour).toList(),
            effectiveSort,
          ),
        );
        final filtered =
            _applyAttendanceFilter(mappedAll, effectiveAttendanceFilter);
        final pageNo = page.pagination?.page ?? 1;
        final totalPages = page.pagination?.totalPages ?? 1;
        final totalCount = page.pagination?.total ?? mappedAll.length;
        final hasNext = page.pagination?.hasNextPage ?? false;
        if (trimmedQuery.isEmpty && effectiveAttendanceFilter == null) {
          _lastUnfilteredLabours = mappedAll;
          _lastUnfilteredFilterKey = _currentFilterKey(
            siteId: effectiveSiteId == 'All' ? null : effectiveSiteId,
            status: apiStatusParam,
            source: apiSource,
            contractor: event.contractor,
            contractorIds: effectiveContractorIds,
            skill: (event.skill == null || event.skill == 'All')
                ? null
                : event.skill,
            onlyIncomplete: effectiveIncomplete,
          );
          _lastUnfilteredPage = pageNo;
          _lastUnfilteredTotalPages = totalPages;
          _lastUnfilteredTotalCount = totalCount;
          _lastUnfilteredHasNextPage = hasNext;
        }
        emit(state.copyWith(
          allLabours: mappedAll,
          labours: filtered,
          labourPage: pageNo,
          labourTotalPages: totalPages,
          labourTotalCount: totalCount,
          labourHasNextPage: hasNext,
          isLoadingMoreLabours: false,
          labourFiltersMeta: page.filters ?? state.labourFiltersMeta,
          labourSummary: state.labourSummary ?? page.summary,
        ));
      } catch (e) {
        if (seq != _labourRequestSeq || emit.isDone) return;
        emit(state.copyWith(
          isLoadingMoreLabours: false,
          errorMessage: '$e',
        ));
      }
      return;
    }

    final filtered = state.allLabours.where((labour) {
      final query = state.searchQuery.toLowerCase().trim();
      final matchesQuery = query.isEmpty ||
          labour.name.toLowerCase().contains(query) ||
          labour.id.toLowerCase().contains(query) ||
          labour.contractor.toLowerCase().contains(query) ||
          labour.skillCategory.toLowerCase().contains(query);

      final matchesContractor = event.contractor == null ||
          event.contractor == 'All' ||
          labour.contractor == event.contractor;

      final matchesSkill = event.skill == null ||
          event.skill == 'All' ||
          labour.skillCategory == event.skill;

      final matchesStatus =
          event.status == null || labour.cardStatus == event.status;

      return matchesQuery && matchesContractor && matchesSkill && matchesStatus;
    }).toList();

    emit(state.copyWith(
      selectedContractor: event.contractor,
      selectedSkill: event.skill,
      selectedStatus: event.status,
      clearSelectedContractor: event.contractor == 'All',
      clearSelectedSkill: event.skill == 'All',
      clearSelectedStatus: event.status == null,
      labours: _sortLaboursList(filtered, state.labourSortBy),
    ));
  }

  Future<void> _onLoadMoreLabours(
    LoadMoreLaboursEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null ||
        state.isLoadingMoreLabours ||
        !state.labourHasNextPage ||
        state.status == WorkforceStatus.loading) {
      return;
    }
    final seq = _labourRequestSeq;
    emit(state.copyWith(isLoadingMoreLabours: true));
    try {
      final nextPage = state.labourPage + 1;
      final contractorId = _resolveContractorIdByName(
        state.contractors,
        state.selectedContractor,
      );
      final apiStatus = _resolveApiStatus(
        statusFilter: state.selectedStatusFilter,
        status: state.selectedStatus,
      );
      final apiSource = state.selectedContractor == 'INDIVIDUAL'
          ? 'INDIVIDUAL'
          : (state.selectedSource == 'All' ? null : state.selectedSource);
      final trimmedQuery = state.searchQuery.trim();
      final page = await api.listLabours(
        siteId: state.selectedSiteId == 'All' ? null : state.selectedSiteId,
        status: apiStatus,
        source: apiSource,
        contractorId: contractorId,
        contractorIds: state.selectedContractorIds,
        q: trimmedQuery.isEmpty ? null : trimmedQuery,
        skillCategory:
            state.selectedSkill == 'All' ? null : state.selectedSkill,
        onlyIncomplete: state.onlyIncompleteLabours ? true : null,
        page: nextPage,
        limit: 5,
      );
      if (seq != _labourRequestSeq || emit.isDone) return;
      final enriched = await _enrichRecordsWithDetails(api, page.items);
      if (seq != _labourRequestSeq || emit.isDone) return;
      final appendedAll = _dedupeLabours([
        ...state.allLabours,
        ...enriched.map(_mapRecordToLabour),
      ]);
      final filtered = _applyAttendanceFilter(
        appendedAll,
        state.selectedAttendanceFilter,
      );
      final pageNo = page.pagination?.page ?? nextPage;
      final totalPages = page.pagination?.totalPages ?? state.labourTotalPages;
      final totalCount = page.pagination?.total ?? appendedAll.length;
      final hasNext = page.pagination?.hasNextPage ?? false;
      if (trimmedQuery.isEmpty && state.selectedAttendanceFilter == null) {
        _lastUnfilteredLabours = appendedAll;
        _lastUnfilteredFilterKey = _currentFilterKey(
          siteId: state.selectedSiteId == 'All' ? null : state.selectedSiteId,
          status: apiStatus,
          source: apiSource,
          contractor: state.selectedContractor,
          contractorIds: state.selectedContractorIds,
          skill: state.selectedSkill == 'All' ? null : state.selectedSkill,
          onlyIncomplete: state.onlyIncompleteLabours,
        );
        _lastUnfilteredPage = pageNo;
        _lastUnfilteredTotalPages = totalPages;
        _lastUnfilteredTotalCount = totalCount;
        _lastUnfilteredHasNextPage = hasNext;
      }
      emit(state.copyWith(
        labours: filtered,
        allLabours: appendedAll,
        labourPage: pageNo,
        labourTotalPages: totalPages,
        labourTotalCount: totalCount,
        labourHasNextPage: hasNext,
        labourSummary: state.labourSummary ?? page.summary,
        isLoadingMoreLabours: false,
      ));
    } catch (e) {
      if (seq != _labourRequestSeq || emit.isDone) return;
      emit(state.copyWith(
        isLoadingMoreLabours: false,
        errorMessage: '$e',
      ));
    }
  }

  void _onSortLabours(
    SortLaboursEvent event,
    Emitter<WorkforceState> emit,
  ) {
    emit(state.copyWith(
      labourSortBy: event.sortBy,
      labours: _sortLaboursList(state.labours, event.sortBy),
    ));
  }

  Future<void> _onRegisterNewLabour(
    RegisterNewLabourEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) return;
    emit(state.copyWith(status: WorkforceStatus.loading));
    try {
      final newLabour = await repository.registerLabour(event.labour);
      final updatedAll = [newLabour, ...state.allLabours];
      emit(state.copyWith(
        status: WorkforceStatus.success,
        allLabours: updatedAll,
        labours: updatedAll,
        successMessage:
            'Worker ${newLabour.name} (${newLabour.id}) registered successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: WorkforceStatus.failure,
        errorMessage: 'Registration failed: $e',
      ));
    }
  }

  Future<void> _onRecordManualAttendance(
    RecordManualAttendanceEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) return;
    try {
      await repository.recordManualAttendance(
        labourId: event.labourId,
        eventType: event.eventType,
        reason: event.reason,
        time: event.time,
      );
      final updatedAttendance = await repository.getAttendanceRegister();
      final updatedLabours = await repository.getLabourList();
      emit(state.copyWith(
        status: WorkforceStatus.success,
        attendanceEntries: updatedAttendance,
        allLabours: updatedLabours,
        labours: updatedLabours,
        successMessage: 'Attendance entry logged for ${event.labourId}!',
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to record attendance: $e',
      ));
    }
  }

  Future<void> _onDeactivateLabour(
    DeactivateLabourEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) return;
    try {
      await repository.deactivateLabour(event.labourId, event.reason);
      final updatedLabours = await repository.getLabourList();
      emit(state.copyWith(
        allLabours: updatedLabours,
        labours: updatedLabours,
        successMessage:
            'Labour ID ${event.labourId} card deactivated (${event.reason})',
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Deactivation failed: $e',
      ));
    }
  }

  Future<void> _onReonboardLabour(
    ReonboardLabourEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) return;
    try {
      await repository.reonboardLabour(event.labour);
      final updatedLabours = await repository.getLabourList();
      final sevenDayAbsences = await repository.getSevenDayAbsenceList();
      emit(state.copyWith(
        allLabours: updatedLabours,
        labours: updatedLabours,
        sevenDayAbsenceList: sevenDayAbsences,
        successMessage:
            'Worker ${event.labour.id} successfully re-onboarded to site!',
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Re-onboarding failed: $e',
      ));
    }
  }

  Future<void> _onVerifyQr(
    VerifyQrEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) {
      emit(state.copyWith(errorMessage: 'API repository unavailable'));
      return;
    }
    try {
      final scan = await api.scanQr(event.qrToken);
      emit(
        state.copyWith(
          qrVerificationResult: {
            'valid': scan.valid,
            'name': scan.displayName ?? '',
            'code': scan.employeeCode ?? '',
            'site': scan.siteName ?? '',
            'contractor': scan.contractorName ?? '',
            'skillCategory': scan.skillCategory ?? '',
            'skillLevel': scan.skillLevel ?? '',
            'tradeCategory': scan.tradeCategory ?? '',
            'jobRole': scan.jobRole ?? '',
            'fitnessStatus': scan.fitnessStatus ?? '',
            'fitnessUntil': scan.fitnessUntil ?? '',
            'status': scan.cardStatus ?? '',
            'photoUrl': scan.photoUrl ?? '',
            'allowedActions': scan.allowedActions,
            'message': scan.message ??
                (scan.valid ? 'Verified Worker' : 'Invalid Card'),
          },
        ),
      );
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Verification failed: $e',
      ));
    }
  }

  void _onClearMessages(
    ClearWorkforceMessagesEvent event,
    Emitter<WorkforceState> emit,
  ) {
    emit(state.copyWith(
      errorMessage: null,
      successMessage: null,
    ));
  }

  Future<void> _onLoadAttendanceExceptions(
    LoadAttendanceExceptionsEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) {
      emit(state.copyWith(
        corrections: const [],
        autoCheckoutRecords: const [],
        geofenceExceptions: const [],
      ));
      return;
    }
    try {
      final corrections = await repository.getAttendanceCorrections();
      final autoCheckouts = await repository.getAutoCheckoutRecords();
      final geofenceExceptions = await repository.getGeofenceExceptions();
      emit(state.copyWith(
        corrections: corrections,
        autoCheckoutRecords: autoCheckouts,
        geofenceExceptions: geofenceExceptions,
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to load exceptions: $e'));
    }
  }

  Future<void> _onRequestAttendanceCorrection(
    RequestAttendanceCorrectionEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) return;
    try {
      await repository.requestAttendanceCorrection(event.request);
      final updated = await repository.getAttendanceCorrections();
      emit(state.copyWith(
        corrections: updated,
        successMessage: 'Attendance correction request ${event.request.id} submitted for review.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to submit correction: $e'));
    }
  }

  Future<void> _onReviewAttendanceCorrection(
    ReviewAttendanceCorrectionEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) return;
    try {
      await repository.reviewAttendanceCorrection(
        requestId: event.requestId,
        isApproved: event.isApproved,
        reviewerName: event.reviewerName,
        remarks: event.remarks,
      );
      final updatedCorrections = await repository.getAttendanceCorrections();
      final updatedAttendance = await repository.getAttendanceRegister();
      emit(state.copyWith(
        corrections: updatedCorrections,
        attendanceEntries: updatedAttendance,
        successMessage: 'Correction ${event.requestId} ${event.isApproved ? WorkforceStrings.approved : WorkforceStrings.rejected}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Review decision failed: $e'));
    }
  }

  Future<void> _onTriggerAutoCheckout(
    TriggerAutoCheckoutEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) return;
    try {
      await repository.triggerSimulatedAutoCheckout();
      final updated = await repository.getAutoCheckoutRecords();
      emit(state.copyWith(
        autoCheckoutRecords: updated,
        successMessage: 'Automated checkout schedule batch processed successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Auto-checkout trigger failed: $e'));
    }
  }

  Future<void> _onRequestGeofenceException(
    RequestGeofenceExceptionEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) return;
    try {
      await repository.requestGeofenceException(event.request);
      final updated = await repository.getGeofenceExceptions();
      emit(state.copyWith(
        geofenceExceptions: updated,
        successMessage: 'Geofence exception requested for ${event.request.labourName}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Failed to request geofence exception: $e'));
    }
  }

  Future<void> _onReviewGeofenceException(
    ReviewGeofenceExceptionEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    if (apiRepository != null) return;
    try {
      await repository.reviewGeofenceException(
        requestId: event.requestId,
        isApproved: event.isApproved,
        piName: event.piName,
        remarks: event.remarks,
      );
      final updated = await repository.getGeofenceExceptions();
      emit(state.copyWith(
        geofenceExceptions: updated,
        successMessage: 'Geofence exception ${event.requestId} ${event.isApproved ? WorkforceStrings.approvedByPi : WorkforceStrings.rejected}.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Geofence review failed: $e'));
    }
  }

  Future<void> _onLoadOnboardingDependencies(
    LoadOnboardingDependenciesEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isLoadingDetail: true));
    try {
      final sites = await api.listSites();
      var contractors = state.contractors;
      try {
        final contractorPage = await api.listContractors(status: 'ACTIVE');
        contractors = contractorPage.items;
      } catch (_) {}

      var departments = state.eligibleDepartments;
      if (sites.isNotEmpty) {
        try {
          departments = await api.listEligibleDepartments(sites.first.id);
        } catch (_) {}
      }

      emit(
        state.copyWith(
          sites: sites,
          contractors: contractors,
          eligibleDepartments: departments,
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: '$e'));
    }
  }

  Future<void> _onLoadSiteDepartments(
    LoadSiteEligibleDepartmentsEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isLoadingDetail: true));
    try {
      final departments = await api.listEligibleDepartments(event.siteId);
      emit(state.copyWith(eligibleDepartments: departments));
    } catch (e) {
      emit(state.copyWith(errorMessage: '$e'));
    }
  }

  Future<void> _onLookupDuplicates(
    LookupDuplicateLaboursEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isLookingUp: true));
    try {
      final matches = await api.lookupLabours(
        displayName: event.displayName,
        contactPhone: event.contactPhone,
      );
      emit(
        state.copyWith(
          lookupMatches: matches,
          hasRunLookup: true,
          isLookingUp: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLookingUp: false, errorMessage: '$e'));
    }
  }

  Future<void> _onSubmitRegisterLabour(
    SubmitRegisterLabourEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(
      state.copyWith(
        isSubmittingOnboarding: true,
        clearLastRegisteredRecord: true,
      ),
    );
    try {
      var created = await api.registerLabour(event.request);
      String? photoNote;
      if (event.photoFilePath != null &&
          event.photoFilePath!.isNotEmpty &&
          created.id.isNotEmpty) {
        try {
          await api.uploadEmployeePhoto(
            employeeId: created.id,
            filePath: event.photoFilePath!,
          );
          created = await api.getLabourDetail(created.id);
        } catch (photoErr) {
          photoNote = ' (Photo upload skipped: $photoErr)';
        }
      }
      final mapped = _mapRecordToLabour(created);
      final updatedAll = [mapped, ...state.allLabours];
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          lastRegisteredRecord: created,
          allLabours: updatedAll,
          labours: updatedAll,
          successMessage:
              'Worker ${created.displayName} registered successfully.${photoNote ?? ''}',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onCreateContractor(
    CreateLabourContractorEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isSubmittingOnboarding: true));
    try {
      final created = await api.createContractor(event.request);
      emit(
        state.copyWith(
          contractors: [created, ...state.contractors],
          isSubmittingOnboarding: false,
          successMessage: 'Contractor ${created.name} created.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onUpdateContractor(
    UpdateLabourContractorEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isSubmittingOnboarding: true));
    try {
      final updated =
          await api.updateContractor(event.contractorId, event.payload);
      final list = state.contractors
          .map((c) => c.id == updated.id ? updated : c)
          .toList();
      emit(
        state.copyWith(
          contractors: list,
          selectedContractorDetail: updated,
          isSubmittingOnboarding: false,
          successMessage: 'Contractor ${updated.name} updated.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onLoadContractorsApi(
    LoadContractorsApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    final sortBy = event.sortBy ?? state.contractorSortBy;
    emit(state.copyWith(
      isLoadingContractorDetail: !event.loadMore,
      isLoadingMoreContractors: event.loadMore,
      contractorSearchQuery: event.q ?? state.contractorSearchQuery,
      contractorStatusFilter: event.status,
      contractorTypeFilter: event.type,
      clearContractorStatusFilter: event.status == 'All',
      clearContractorTypeFilter: event.type == 'All',
      contractorOnlyIncomplete:
          event.onlyIncomplete ?? state.contractorOnlyIncomplete,
      contractorSortBy: sortBy,
    ));
    try {
      final page = await api.listContractors(
        status: event.status == 'All' ? null : event.status,
        type: event.type == 'All' ? null : event.type,
        siteId: event.siteId,
        projectId: event.projectId,
        tradeCategory: event.tradeCategory,
        city: event.city,
        state: event.state,
        q: event.q,
        onlyIncomplete: event.onlyIncomplete == true ? true : null,
        page: event.page,
        limit: event.limit,
      );
      final combined = event.loadMore
          ? [...state.contractors, ...page.items]
          : page.items;
      emit(
        state.copyWith(
          contractors: _sortContractorsList(combined, sortBy),
          contractorPage: page.pagination?.page ?? event.page,
          contractorTotalPages: page.pagination?.totalPages ?? 1,
          contractorTotalCount: page.pagination?.total ?? combined.length,
          contractorHasNextPage: page.pagination?.hasNextPage ?? false,
          isLoadingContractorDetail: false,
          isLoadingMoreContractors: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingContractorDetail: false,
          isLoadingMoreContractors: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onLoadContractorDetail(
    LoadContractorDetailApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isLoadingContractorDetail: true));
    try {
      final detail = await api.getContractorDetail(event.contractorId);
      List<ContractorDocument> docs = const [];
      List<ContractorDocument> history = const [];
      try {
        final docRes = await api.listContractorDocuments(event.contractorId);
        docs = docRes.items;
        history = docRes.history;
      } catch (_) {}
      final list = state.contractors
          .map((c) => c.id == detail.id ? detail : c)
          .toList();
      emit(
        state.copyWith(
          contractors: list,
          selectedContractorDetail: detail,
          contractorDocuments: docs,
          contractorDocumentHistory: history,
          isLoadingContractorDetail: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingContractorDetail: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onLoadDetailApi(
    LoadLabourDetailApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isLoadingDetail: true));
    try {
      final detail = await api.getLabourDetail(event.labourId);
      final engPage = await api.listEngagements(event.labourId);
      final card = await api.getActiveCard(event.labourId);
      List<LabourDocument> docs = const [];
      List<LabourDocument> history = const [];
      try {
        final docRes = await api.listLabourDocuments(event.labourId);
        docs = docRes.items;
        history = docRes.history;
      } catch (_) {
        // Keep detail view functional if document listing fails or is restricted.
      }
      List<Labour> replaceDetail(List<Labour> list) => list
          .map((item) => item.id == detail.id
              ? mapRecordToLabour(detail, fallback: item, activeCard: card)
              : item)
          .toList();
      emit(
        state.copyWith(
          selectedLabourRecord: detail,
          engagements: engPage.items,
          labourDocuments: docs,
          labourDocumentHistory: history,
          activeCard: card,
          clearActiveCard: card == null,
          allLabours: replaceDetail(state.allLabours),
          labours: replaceDetail(state.labours),
          isLoadingDetail: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoadingDetail: false, errorMessage: '$e'));
    }
  }

  Future<void> _onUpdateProfileApi(
    UpdateLabourProfileApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isSubmittingOnboarding: true));
    try {
      final updated = await api.updateLabourProfile(event.labourId, event.payload);
      LabourRecord refreshed = updated;
      try {
        refreshed = await api.getLabourDetail(event.labourId);
      } catch (_) {
        // Keep updated response if detail refresh fails.
      }
      List<Labour> replaceDetail(List<Labour> list) => list
          .map((item) => item.id == refreshed.id
              ? mapRecordToLabour(
                  refreshed,
                  fallback: item,
                  activeCard: state.activeCard,
                )
              : item)
          .toList();
      emit(
        state.copyWith(
          selectedLabourRecord: refreshed,
          allLabours: replaceDetail(state.allLabours),
          labours: replaceDetail(state.labours),
          isSubmittingOnboarding: false,
          successMessage: 'Labour profile updated.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onAssignEngagement(
    AssignLabourEngagementEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isSubmittingOnboarding: true));
    try {
      await api.createEngagement(event.labourId, event.request);
      final engPage = await api.listEngagements(event.labourId);
      emit(
        state.copyWith(
          engagements: engPage.items,
          isSubmittingOnboarding: false,
          successMessage: 'Site engagement assigned.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onEndEngagement(
    EndLabourEngagementEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isSubmittingOnboarding: true));
    try {
      await api.endEngagement(
        event.labourId,
        event.engagementId,
        note: event.note,
        expectedVersion: event.expectedVersion,
      );
      final engPage = await api.listEngagements(event.labourId);
      emit(
        state.copyWith(
          engagements: engPage.items,
          isSubmittingOnboarding: false,
          successMessage: 'Engagement ended.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onIssueCardApi(
    IssueLabourCardApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isSubmittingOnboarding: true));
    try {
      final card = await api.issueCard(event.labourId, reason: event.reason);
      emit(
        state.copyWith(
          activeCard: card,
          isSubmittingOnboarding: false,
          successMessage: 'QR ID card issued.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onRevokeCardApi(
    RevokeLabourCardApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isSubmittingOnboarding: true));
    try {
      await api.revokeCard(
        event.labourId,
        reason: event.reason,
        expectedVersion: event.expectedVersion,
      );
      emit(
        state.copyWith(
          clearActiveCard: true,
          isSubmittingOnboarding: false,
          successMessage: 'QR ID card revoked.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onDownloadCardPdfApi(
    DownloadLabourCardPdfApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isSubmittingOnboarding: true));
    try {
      final bytes = await api.downloadCardPdfBytes(
        event.labourId,
        includeContact: event.includeContact,
        includeAddress: event.includeAddress,
      );
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'labour_card_${event.labourId}_$timestamp.pdf';
      File? savedFile;
      if (Platform.isAndroid) {
        final downloadDir = Directory('/storage/emulated/0/Download');
        if (await downloadDir.exists()) {
          try {
            final candidate = File('${downloadDir.path}/$fileName');
            await candidate.writeAsBytes(bytes, flush: true);
            savedFile = candidate;
          } catch (_) {
            // Fall back to app temp directory if scoped storage blocks direct write.
          }
        }
      }
      if (savedFile == null) {
        final fallback = File('${Directory.systemTemp.path}/$fileName');
        await fallback.writeAsBytes(bytes, flush: true);
        savedFile = fallback;
      }
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          lastDownloadedPdfPath: savedFile.path,
          successMessage: 'Card PDF saved to ${savedFile.path}',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onUploadPhotoApi(
    UploadLabourPhotoApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isSubmittingOnboarding: true));
    try {
      await api.uploadEmployeePhoto(
        employeeId: event.employeeId,
        filePath: event.filePath,
      );
      final refreshed = await api.getLabourDetail(event.employeeId);
      List<Labour> replaceDetail(List<Labour> list) => list
          .map((item) => item.id == refreshed.id
              ? mapRecordToLabour(
                  refreshed,
                  fallback: item,
                  activeCard: state.activeCard,
                )
              : item)
          .toList();
      emit(
        state.copyWith(
          selectedLabourRecord: refreshed,
          allLabours: replaceDetail(state.allLabours),
          labours: replaceDetail(state.labours),
          isSubmittingOnboarding: false,
          successMessage: 'Worker photo uploaded successfully.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmittingOnboarding: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onLoadDocumentsApi(
    LoadLabourDocumentsApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isLoadingDocuments: true));
    try {
      final docRes = await api.listLabourDocuments(event.labourId);
      emit(
        state.copyWith(
          labourDocuments: docRes.items,
          labourDocumentHistory: docRes.history,
          isLoadingDocuments: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingDocuments: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onUploadDocumentApi(
    UploadLabourDocumentApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isUploadingDocument: true));
    try {
      await api.uploadLabourDocument(
        labourId: event.labourId,
        filePath: event.filePath,
        documentType: event.documentType,
        title: event.title,
        documentNumber: event.documentNumber,
        expiryDate: event.expiryDate,
      );
      final docRes = await api.listLabourDocuments(event.labourId);
      LabourRecord? refreshed;
      try {
        refreshed = await api.getLabourDetail(event.labourId);
      } catch (_) {}
      List<Labour> replaceDetail(List<Labour> list) => refreshed == null
          ? list
          : list
              .map((item) => item.id == refreshed!.id
                  ? mapRecordToLabour(
                      refreshed,
                      fallback: item,
                      activeCard: state.activeCard,
                    )
                  : item)
              .toList();
      emit(
        state.copyWith(
          labourDocuments: docRes.items,
          labourDocumentHistory: docRes.history,
          selectedLabourRecord: refreshed,
          allLabours: replaceDetail(state.allLabours),
          labours: replaceDetail(state.labours),
          isUploadingDocument: false,
          successMessage: 'Document uploaded successfully.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isUploadingDocument: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onLoadContractorDocumentsApi(
    LoadContractorDocumentsApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isLoadingContractorDocuments: true));
    try {
      final docRes = await api.listContractorDocuments(event.contractorId);
      emit(
        state.copyWith(
          contractorDocuments: docRes.items,
          contractorDocumentHistory: docRes.history,
          isLoadingContractorDocuments: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingContractorDocuments: false,
          errorMessage: '$e',
        ),
      );
    }
  }

  Future<void> _onUploadContractorDocumentApi(
    UploadContractorDocumentApiEvent event,
    Emitter<WorkforceState> emit,
  ) async {
    final api = apiRepository;
    if (api == null) return;
    emit(state.copyWith(isUploadingContractorDocument: true));
    try {
      await api.uploadContractorDocument(
        contractorId: event.contractorId,
        filePath: event.filePath,
        documentType: event.documentType,
        title: event.title,
        documentNumber: event.documentNumber,
        expiryDate: event.expiryDate,
      );
      final docRes = await api.listContractorDocuments(event.contractorId);
      LabourContractor? refreshed;
      try {
        refreshed = await api.getContractorDetail(event.contractorId);
      } catch (_) {}
      final updatedList = refreshed == null
          ? state.contractors
          : state.contractors
              .map((c) => c.id == refreshed!.id ? refreshed : c)
              .toList();
      emit(
        state.copyWith(
          contractorDocuments: docRes.items,
          contractorDocumentHistory: docRes.history,
          selectedContractorDetail: refreshed,
          contractors: updatedList,
          isUploadingContractorDocument: false,
          successMessage: 'Contractor document uploaded successfully.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isUploadingContractorDocument: false,
          errorMessage: '$e',
        ),
      );
    }
  }
}
