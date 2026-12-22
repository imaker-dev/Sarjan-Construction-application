import 'package:equatable/equatable.dart';

sealed class MachineryFleetEvent extends Equatable {
  const MachineryFleetEvent();

  @override
  List<Object?> get props => [];
}

final class LoadMachineryFleetRequested extends MachineryFleetEvent {
  final String? siteId;
  final String? status;
  final bool refresh;

  const LoadMachineryFleetRequested({
    this.siteId,
    this.status,
    this.refresh = true,
  });

  @override
  List<Object?> get props => [siteId, status, refresh];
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

final class ScanMachineQrRequested extends MachineryFleetEvent {
  final String qrValue;

  const ScanMachineQrRequested(this.qrValue);

  @override
  List<Object?> get props => [qrValue];
}

final class ClearMachineryFleetMessage extends MachineryFleetEvent {
  const ClearMachineryFleetMessage();
}
