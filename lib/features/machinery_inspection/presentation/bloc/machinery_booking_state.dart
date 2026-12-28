import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';

class MachineryBookingState extends Equatable {
  final bool isLoadingAvailability;
  final List<MachineAvailabilityItem> availabilityItems;
  final String? availabilityNextCursor;
  final bool availableOnlyFilter;
  final DateTime? filterFrom;
  final DateTime? filterTo;
  final String? filterCategoryId;
  final String? filterQuery;

  final bool isLoadingRequests;
  final List<MachineryRequestItem> requests;
  final String? requestsNextCursor;
  final String? requestStatusFilter;
  final String? requestDepartmentId;

  final bool isSearchingSchedule;
  final ScheduleSearchResponse? scheduleSearchResult;

  final bool isSubmitting;
  final MachineryRequestItem? lastMutatedRequest;
  final String? errorMessage;
  final String? successMessage;

  const MachineryBookingState({
    this.isLoadingAvailability = false,
    this.availabilityItems = const [],
    this.availabilityNextCursor,
    this.availableOnlyFilter = false,
    this.filterFrom,
    this.filterTo,
    this.filterCategoryId,
    this.filterQuery,
    this.isLoadingRequests = false,
    this.requests = const [],
    this.requestsNextCursor,
    this.requestStatusFilter,
    this.requestDepartmentId,
    this.isSearchingSchedule = false,
    this.scheduleSearchResult,
    this.isSubmitting = false,
    this.lastMutatedRequest,
    this.errorMessage,
    this.successMessage,
  });

  MachineryBookingState copyWith({
    bool? isLoadingAvailability,
    List<MachineAvailabilityItem>? availabilityItems,
    String? availabilityNextCursor,
    bool clearAvailabilityNextCursor = false,
    bool? availableOnlyFilter,
    DateTime? filterFrom,
    bool clearFilterFrom = false,
    DateTime? filterTo,
    bool clearFilterTo = false,
    String? filterCategoryId,
    bool clearFilterCategoryId = false,
    String? filterQuery,
    bool? isLoadingRequests,
    List<MachineryRequestItem>? requests,
    String? requestsNextCursor,
    bool clearRequestsNextCursor = false,
    String? requestStatusFilter,
    bool clearRequestStatusFilter = false,
    String? requestDepartmentId,
    bool clearRequestDepartmentId = false,
    bool? isSearchingSchedule,
    ScheduleSearchResponse? scheduleSearchResult,
    bool clearScheduleSearchResult = false,
    bool? isSubmitting,
    MachineryRequestItem? lastMutatedRequest,
    bool clearLastMutatedRequest = false,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return MachineryBookingState(
      isLoadingAvailability:
          isLoadingAvailability ?? this.isLoadingAvailability,
      availabilityItems: availabilityItems ?? this.availabilityItems,
      availabilityNextCursor: clearAvailabilityNextCursor
          ? null
          : (availabilityNextCursor ?? this.availabilityNextCursor),
      availableOnlyFilter: availableOnlyFilter ?? this.availableOnlyFilter,
      filterFrom: clearFilterFrom ? null : (filterFrom ?? this.filterFrom),
      filterTo: clearFilterTo ? null : (filterTo ?? this.filterTo),
      filterCategoryId: clearFilterCategoryId
          ? null
          : (filterCategoryId ?? this.filterCategoryId),
      filterQuery: filterQuery ?? this.filterQuery,
      isLoadingRequests: isLoadingRequests ?? this.isLoadingRequests,
      requests: requests ?? this.requests,
      requestsNextCursor: clearRequestsNextCursor
          ? null
          : (requestsNextCursor ?? this.requestsNextCursor),
      requestStatusFilter: clearRequestStatusFilter
          ? null
          : (requestStatusFilter ?? this.requestStatusFilter),
      requestDepartmentId: clearRequestDepartmentId
          ? null
          : (requestDepartmentId ?? this.requestDepartmentId),
      isSearchingSchedule: isSearchingSchedule ?? this.isSearchingSchedule,
      scheduleSearchResult: clearScheduleSearchResult
          ? null
          : (scheduleSearchResult ?? this.scheduleSearchResult),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      lastMutatedRequest: clearLastMutatedRequest
          ? null
          : (lastMutatedRequest ?? this.lastMutatedRequest),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
    isLoadingAvailability,
    availabilityItems,
    availabilityNextCursor,
    availableOnlyFilter,
    filterFrom,
    filterTo,
    filterCategoryId,
    filterQuery,
    isLoadingRequests,
    requests,
    requestsNextCursor,
    requestStatusFilter,
    requestDepartmentId,
    isSearchingSchedule,
    scheduleSearchResult,
    isSubmitting,
    lastMutatedRequest,
    errorMessage,
    successMessage,
  ];
}
