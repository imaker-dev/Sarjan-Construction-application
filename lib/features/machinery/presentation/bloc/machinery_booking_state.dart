import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';

class MachineryBookingState extends Equatable {
  final bool isLoadingInbox;
  final bool isLoadingMore;
  final bool isLoadingDetail;
  final bool isActing;
  final List<MachineryBookingRequestItem> items;
  final List<MachineOptionItem> sites;
  final String? selectedDepartmentId;
  final String? selectedSiteId;
  final String? selectedStatus;
  final String? selectedPriority;
  final String? nextCursor;
  final MachineryBookingRequestItem? selectedRequest;
  final List<MachineryBookingHistoryEvent> history;
  final List<MachineryBookingHistoryEvent> allocationHistory;
  final String? successMessage;
  final String? errorMessage;

  const MachineryBookingState({
    this.isLoadingInbox = false,
    this.isLoadingMore = false,
    this.isLoadingDetail = false,
    this.isActing = false,
    this.items = const [],
    this.sites = const [],
    this.selectedDepartmentId,
    this.selectedSiteId,
    this.selectedStatus,
    this.selectedPriority,
    this.nextCursor,
    this.selectedRequest,
    this.history = const [],
    this.allocationHistory = const [],
    this.successMessage,
    this.errorMessage,
  });

  MachineryBookingState copyWith({
    bool? isLoadingInbox,
    bool? isLoadingMore,
    bool? isLoadingDetail,
    bool? isActing,
    List<MachineryBookingRequestItem>? items,
    List<MachineOptionItem>? sites,
    String? selectedDepartmentId,
    bool clearDepartmentId = false,
    String? selectedSiteId,
    bool clearSiteId = false,
    String? selectedStatus,
    bool clearStatus = false,
    String? selectedPriority,
    bool clearPriority = false,
    String? nextCursor,
    bool clearNextCursor = false,
    MachineryBookingRequestItem? selectedRequest,
    List<MachineryBookingHistoryEvent>? history,
    List<MachineryBookingHistoryEvent>? allocationHistory,
    String? successMessage,
    bool clearSuccess = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MachineryBookingState(
      isLoadingInbox: isLoadingInbox ?? this.isLoadingInbox,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      isActing: isActing ?? this.isActing,
      items: items ?? this.items,
      sites: sites ?? this.sites,
      selectedDepartmentId: clearDepartmentId
          ? null
          : (selectedDepartmentId ?? this.selectedDepartmentId),
      selectedSiteId:
          clearSiteId ? null : (selectedSiteId ?? this.selectedSiteId),
      selectedStatus:
          clearStatus ? null : (selectedStatus ?? this.selectedStatus),
      selectedPriority:
          clearPriority ? null : (selectedPriority ?? this.selectedPriority),
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      selectedRequest: selectedRequest ?? this.selectedRequest,
      history: history ?? this.history,
      allocationHistory: allocationHistory ?? this.allocationHistory,
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoadingInbox,
        isLoadingMore,
        isLoadingDetail,
        isActing,
        items,
        sites,
        selectedDepartmentId,
        selectedSiteId,
        selectedStatus,
        selectedPriority,
        nextCursor,
        selectedRequest,
        history,
        allocationHistory,
        successMessage,
        errorMessage,
      ];
}
