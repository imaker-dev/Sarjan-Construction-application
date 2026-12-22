import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard_filter.dart';

enum HazardStatus { initial, loading, success, failure }

class HazardState extends Equatable {
  final HazardStatus status;
  final List<Hazard> allHazards;
  final List<Hazard> filteredHazards;
  final Hazard? selectedHazard;
  final HazardFilter filter;
  final String? nextCursor;
  final bool isLoadingMore;
  final String? activeSiteId;
  final String? activeProjectId;
  final String? successMessage;
  final String? errorMessage;
  final bool isSubmitting;
  final List<HazardTimelineEvent> lifecycleItems;
  final String? lifecycleNextCursor;
  final bool isLoadingLifecycle;
  final bool isLoadingMoreLifecycle;
  final String? lifecycleEventType;
  final DateTime? lifecycleFrom;
  final DateTime? lifecycleTo;
  final List<HazardTimelineEvent> detailLifecycleItems;
  final String? detailLifecycleNextCursor;
  final bool isLoadingDetailLifecycle;
  final bool isLoadingMoreDetailLifecycle;
  final String? detailEventTypeFilter;

  const HazardState({
    this.status = HazardStatus.initial,
    this.allHazards = const [],
    this.filteredHazards = const [],
    this.selectedHazard,
    this.filter = HazardFilter.empty,
    this.nextCursor,
    this.isLoadingMore = false,
    this.activeSiteId,
    this.activeProjectId,
    this.successMessage,
    this.errorMessage,
    this.isSubmitting = false,
    this.lifecycleItems = const [],
    this.lifecycleNextCursor,
    this.isLoadingLifecycle = false,
    this.isLoadingMoreLifecycle = false,
    this.lifecycleEventType,
    this.lifecycleFrom,
    this.lifecycleTo,
    this.detailLifecycleItems = const [],
    this.detailLifecycleNextCursor,
    this.isLoadingDetailLifecycle = false,
    this.isLoadingMoreDetailLifecycle = false,
    this.detailEventTypeFilter,
  });

  bool get hasMore => nextCursor != null && nextCursor!.isNotEmpty;
  bool get hasMoreLifecycle =>
      lifecycleNextCursor != null && lifecycleNextCursor!.isNotEmpty;
  bool get hasMoreDetailLifecycle =>
      detailLifecycleNextCursor != null && detailLifecycleNextCursor!.isNotEmpty;

  int get totalCount => allHazards.where((h) => !h.isDraft).length;

  int get openCount => allHazards
      .where((h) =>
          !h.isDraft &&
          (h.workflowStatus == HazardWorkflowStatus.reported ||
              h.workflowStatus == HazardWorkflowStatus.assigned ||
              h.workflowStatus == HazardWorkflowStatus.correctionRequired ||
              h.workflowStatus == HazardWorkflowStatus.escalated))
      .length;

  int get pendingResolutionCount => allHazards
      .where((h) =>
          !h.isDraft &&
          (h.workflowStatus == HazardWorkflowStatus.assigned ||
              h.workflowStatus == HazardWorkflowStatus.correctionRequired))
      .length;

  int get verificationPendingCount => allHazards
      .where((h) =>
          !h.isDraft &&
          (h.workflowStatus == HazardWorkflowStatus.resolutionSubmitted ||
              h.workflowStatus == HazardWorkflowStatus.underVerification))
      .length;

  int get closedCount => allHazards
      .where((h) => h.workflowStatus == HazardWorkflowStatus.closed)
      .length;

  int get overdueCount =>
      allHazards.where((h) => !h.isDraft && h.isOverdue).length;

  int get criticalCount => allHazards
      .where((h) =>
          !h.isDraft &&
          h.severity == HazardSeverity.critical &&
          !h.isClosed)
      .length;

  HazardState copyWith({
    HazardStatus? status,
    List<Hazard>? allHazards,
    List<Hazard>? filteredHazards,
    Hazard? selectedHazard,
    HazardFilter? filter,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? isLoadingMore,
    String? activeSiteId,
    String? activeProjectId,
    String? successMessage,
    String? errorMessage,
    bool? isSubmitting,
    bool clearSelectedHazard = false,
    List<HazardTimelineEvent>? lifecycleItems,
    String? lifecycleNextCursor,
    bool clearLifecycleNextCursor = false,
    bool? isLoadingLifecycle,
    bool? isLoadingMoreLifecycle,
    String? lifecycleEventType,
    bool clearLifecycleEventType = false,
    DateTime? lifecycleFrom,
    DateTime? lifecycleTo,
    bool clearLifecycleDates = false,
    List<HazardTimelineEvent>? detailLifecycleItems,
    String? detailLifecycleNextCursor,
    bool clearDetailLifecycleNextCursor = false,
    bool? isLoadingDetailLifecycle,
    bool? isLoadingMoreDetailLifecycle,
    String? detailEventTypeFilter,
    bool clearDetailEventTypeFilter = false,
  }) {
    return HazardState(
      status: status ?? this.status,
      allHazards: allHazards ?? this.allHazards,
      filteredHazards: filteredHazards ?? this.filteredHazards,
      selectedHazard: clearSelectedHazard
          ? null
          : (selectedHazard ?? this.selectedHazard),
      filter: filter ?? this.filter,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      activeSiteId: activeSiteId ?? this.activeSiteId,
      activeProjectId: activeProjectId ?? this.activeProjectId,
      successMessage: successMessage,
      errorMessage: errorMessage,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      lifecycleItems: lifecycleItems ?? this.lifecycleItems,
      lifecycleNextCursor: clearLifecycleNextCursor
          ? null
          : (lifecycleNextCursor ?? this.lifecycleNextCursor),
      isLoadingLifecycle: isLoadingLifecycle ?? this.isLoadingLifecycle,
      isLoadingMoreLifecycle:
          isLoadingMoreLifecycle ?? this.isLoadingMoreLifecycle,
      lifecycleEventType: clearLifecycleEventType
          ? null
          : (lifecycleEventType ?? this.lifecycleEventType),
      lifecycleFrom:
          clearLifecycleDates ? null : (lifecycleFrom ?? this.lifecycleFrom),
      lifecycleTo:
          clearLifecycleDates ? null : (lifecycleTo ?? this.lifecycleTo),
      detailLifecycleItems: detailLifecycleItems ?? this.detailLifecycleItems,
      detailLifecycleNextCursor: clearDetailLifecycleNextCursor
          ? null
          : (detailLifecycleNextCursor ?? this.detailLifecycleNextCursor),
      isLoadingDetailLifecycle:
          isLoadingDetailLifecycle ?? this.isLoadingDetailLifecycle,
      isLoadingMoreDetailLifecycle:
          isLoadingMoreDetailLifecycle ?? this.isLoadingMoreDetailLifecycle,
      detailEventTypeFilter: clearDetailEventTypeFilter
          ? null
          : (detailEventTypeFilter ?? this.detailEventTypeFilter),
    );
  }

  @override
  List<Object?> get props => [
        status,
        allHazards,
        filteredHazards,
        selectedHazard,
        filter,
        nextCursor,
        isLoadingMore,
        activeSiteId,
        activeProjectId,
        successMessage,
        errorMessage,
        isSubmitting,
        lifecycleItems,
        lifecycleNextCursor,
        isLoadingLifecycle,
        isLoadingMoreLifecycle,
        lifecycleEventType,
        lifecycleFrom,
        lifecycleTo,
        detailLifecycleItems,
        detailLifecycleNextCursor,
        isLoadingDetailLifecycle,
        isLoadingMoreDetailLifecycle,
        detailEventTypeFilter,
      ];
}
