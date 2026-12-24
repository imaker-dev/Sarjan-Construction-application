import 'package:equatable/equatable.dart';

sealed class MachineryFleetEvent extends Equatable {
  const MachineryFleetEvent();

  @override
  List<Object?> get props => [];
}

final class LoadMachineryFleetRequested extends MachineryFleetEvent {
  final String? siteId;
  final String? status;
  final String? ownershipType;
  final String? q;
  final bool refresh;

  const LoadMachineryFleetRequested({
    this.siteId,
    this.status,
    this.ownershipType,
    this.q,
    this.refresh = true,
  });

  @override
  List<Object?> get props => [siteId, status, ownershipType, q, refresh];
}

final class LoadMoreMachineryFleetRequested extends MachineryFleetEvent {
  const LoadMoreMachineryFleetRequested();
}

final class LookupMachineByCodeRequested extends MachineryFleetEvent {
  final String code;

  const LookupMachineByCodeRequested(this.code);

  @override
  List<Object?> get props => [code];
}

final class SearchMachinesLookupRequested extends MachineryFleetEvent {
  final String? q;
  final String? serial;
  final String? manufacturer;
  final String? model;

  const SearchMachinesLookupRequested({
    this.q,
    this.serial,
    this.manufacturer,
    this.model,
  });

  @override
  List<Object?> get props => [q, serial, manufacturer, model];
}

final class ScanMachineQrRequested extends MachineryFleetEvent {
  final String qrValue;

  const ScanMachineQrRequested(this.qrValue);

  @override
  List<Object?> get props => [qrValue];
}

final class ClearMachineryFleetMessage extends MachineryFleetEvent {
  const ClearMachineryFleetMessage();
}
