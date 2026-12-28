import 'package:equatable/equatable.dart';

abstract class MachineryBookingEvent extends Equatable {
  const MachineryBookingEvent();

  @override
  List<Object?> get props => [];
}

class LoadMachinesAvailabilityEvent extends MachineryBookingEvent {
  final String? siteId;
  final String? categoryId;
  final bool? availableOnly;
  final DateTime? from;
  final DateTime? to;
  final String? query;
  final bool loadMore;

  const LoadMachinesAvailabilityEvent({
    this.siteId,
    this.categoryId,
    this.availableOnly,
    this.from,
    this.to,
    this.query,
    this.loadMore = false,
  });

  @override
  List<Object?> get props => [
    siteId,
    categoryId,
    availableOnly,
    from,
    to,
    query,
    loadMore,
  ];
}

class SearchMachineryScheduleEvent extends MachineryBookingEvent {
  final String siteId;
  final String? categoryId;
  final String? query;
  final DateTime from;
  final DateTime to;

  const SearchMachineryScheduleEvent({
    required this.siteId,
    this.categoryId,
    this.query,
    required this.from,
    required this.to,
  });

  @override
  List<Object?> get props => [siteId, categoryId, query, from, to];
}

class LoadMachineryRequestsEvent extends MachineryBookingEvent {
  final String? siteId;
  final String? departmentId;
  final String? status;
  final bool loadMore;

  const LoadMachineryRequestsEvent({
    this.siteId,
    this.departmentId,
    this.status,
    this.loadMore = false,
  });

  @override
  List<Object?> get props => [siteId, departmentId, status, loadMore];
}

class CreateMachineryRequestDraftEvent extends MachineryBookingEvent {
  final Map<String, dynamic> payload;

  const CreateMachineryRequestDraftEvent({required this.payload});

  @override
  List<Object?> get props => [payload];
}

class UpdateMachineryRequestDraftEvent extends MachineryBookingEvent {
  final String requestId;
  final Map<String, dynamic> payload;

  const UpdateMachineryRequestDraftEvent({
    required this.requestId,
    required this.payload,
  });

  @override
  List<Object?> get props => [requestId, payload];
}

class SubmitMachineryRequestEvent extends MachineryBookingEvent {
  final String requestId;
  final int expectedVersion;

  const SubmitMachineryRequestEvent({
    required this.requestId,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [requestId, expectedVersion];
}

class ClearBookingMessagesEvent extends MachineryBookingEvent {
  const ClearBookingMessagesEvent();
}
