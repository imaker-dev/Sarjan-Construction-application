import 'package:equatable/equatable.dart';

abstract class TvtEvent extends Equatable {
  const TvtEvent();

  @override
  List<Object?> get props => [];
}

class LoadTvtSessionsListEvent extends TvtEvent {
  final String? siteId;
  final String? status;
  final String? dateFrom;
  final String? dateTo;

  const LoadTvtSessionsListEvent({
    this.siteId,
    this.status,
    this.dateFrom,
    this.dateTo,
  });

  @override
  List<Object?> get props => [siteId, status, dateFrom, dateTo];
}

class LoadTvtSessionDetailEvent extends TvtEvent {
  final String sessionId;
  final String? rosterStatusFilter;

  const LoadTvtSessionDetailEvent(
    this.sessionId, {
    this.rosterStatusFilter,
  });

  @override
  List<Object?> get props => [sessionId, rosterStatusFilter];
}

class StartTvtSessionEvent extends TvtEvent {
  final String sessionId;
  final int expectedVersion;

  const StartTvtSessionEvent(this.sessionId, this.expectedVersion);

  @override
  List<Object?> get props => [sessionId, expectedVersion];
}

class CloseTvtSessionEvent extends TvtEvent {
  final String sessionId;
  final int expectedVersion;

  const CloseTvtSessionEvent(this.sessionId, this.expectedVersion);

  @override
  List<Object?> get props => [sessionId, expectedVersion];
}

class MarkTvtManualBatchEvent extends TvtEvent {
  final String sessionId;
  final List<String> employeeIds;

  const MarkTvtManualBatchEvent(this.sessionId, this.employeeIds);

  @override
  List<Object?> get props => [sessionId, employeeIds];
}

class ScanTvtQrEvent extends TvtEvent {
  final String sessionId;
  final String qrValue;

  const ScanTvtQrEvent(this.sessionId, this.qrValue);

  @override
  List<Object?> get props => [sessionId, qrValue];
}

class ClearTvtMessagesEvent extends TvtEvent {
  const ClearTvtMessagesEvent();
}
