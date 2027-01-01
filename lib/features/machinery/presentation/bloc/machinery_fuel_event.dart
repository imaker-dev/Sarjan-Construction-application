import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';

abstract class MachineryFuelEvent extends Equatable {
  const MachineryFuelEvent();

  @override
  List<Object?> get props => [];
}

class LoadFuelWorkspaceRequested extends MachineryFuelEvent {
  final String? siteId;
  final String? storageId;

  const LoadFuelWorkspaceRequested({this.siteId, this.storageId});

  @override
  List<Object?> get props => [siteId, storageId];
}

class SelectFuelStorageRequested extends MachineryFuelEvent {
  final String storageId;

  const SelectFuelStorageRequested(this.storageId);

  @override
  List<Object?> get props => [storageId];
}

class SubmitDirectFuelIssueRequested extends MachineryFuelEvent {
  final DirectFuelIssuePayload payload;

  const SubmitDirectFuelIssueRequested(this.payload);

  @override
  List<Object?> get props => [payload];
}

class AcknowledgeFuelIssueRequested extends MachineryFuelEvent {
  final String issueId;
  final String outcome;
  final num? acknowledgedQuantityLitres;
  final String? note;
  final List<String>? evidenceDocumentIds;
  final int expectedVersion;

  const AcknowledgeFuelIssueRequested({
    required this.issueId,
    required this.outcome,
    this.acknowledgedQuantityLitres,
    this.note,
    this.evidenceDocumentIds,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [
        issueId,
        outcome,
        acknowledgedQuantityLitres,
        note,
        evidenceDocumentIds,
        expectedVersion,
      ];
}

class CreateFuelStorageRequested extends MachineryFuelEvent {
  final Map<String, dynamic> body;

  const CreateFuelStorageRequested(this.body);

  @override
  List<Object?> get props => [body];
}

class PostFuelOpeningBalanceRequested extends MachineryFuelEvent {
  final String storageId;
  final Map<String, dynamic> body;

  const PostFuelOpeningBalanceRequested({
    required this.storageId,
    required this.body,
  });

  @override
  List<Object?> get props => [storageId, body];
}

class CreateFuelReceiptRequested extends MachineryFuelEvent {
  final String storageId;
  final Map<String, dynamic> body;

  const CreateFuelReceiptRequested({
    required this.storageId,
    required this.body,
  });

  @override
  List<Object?> get props => [storageId, body];
}

class UpdateFuelReceiptRequested extends MachineryFuelEvent {
  final String receiptId;
  final Map<String, dynamic> body;

  const UpdateFuelReceiptRequested({
    required this.receiptId,
    required this.body,
  });

  @override
  List<Object?> get props => [receiptId, body];
}

class PostFuelReceiptRequested extends MachineryFuelEvent {
  final String receiptId;
  final int expectedVersion;

  const PostFuelReceiptRequested({
    required this.receiptId,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [receiptId, expectedVersion];
}

class DiscardFuelReceiptRequested extends MachineryFuelEvent {
  final String receiptId;
  final int expectedVersion;
  final String? reason;

  const DiscardFuelReceiptRequested({
    required this.receiptId,
    required this.expectedVersion,
    this.reason,
  });

  @override
  List<Object?> get props => [receiptId, expectedVersion, reason];
}

class SubmitFuelCountRequested extends MachineryFuelEvent {
  final String storageId;
  final Map<String, dynamic> body;

  const SubmitFuelCountRequested({
    required this.storageId,
    required this.body,
  });

  @override
  List<Object?> get props => [storageId, body];
}

class CreateFuelAdjustmentRequested extends MachineryFuelEvent {
  final String storageId;
  final Map<String, dynamic> body;

  const CreateFuelAdjustmentRequested({
    required this.storageId,
    required this.body,
  });

  @override
  List<Object?> get props => [storageId, body];
}

class CreateFuelTransferRequested extends MachineryFuelEvent {
  final Map<String, dynamic> body;

  const CreateFuelTransferRequested(this.body);

  @override
  List<Object?> get props => [body];
}

class LoadMachineFuelHistoryRequested extends MachineryFuelEvent {
  final String machineId;
  final String? from;
  final String? to;

  const LoadMachineFuelHistoryRequested({
    required this.machineId,
    this.from,
    this.to,
  });

  @override
  List<Object?> get props => [machineId, from, to];
}

class CreateFuelRequestRequested extends MachineryFuelEvent {
  final Map<String, dynamic> body;

  const CreateFuelRequestRequested(this.body);

  @override
  List<Object?> get props => [body];
}

class UpdateFuelRequestRequested extends MachineryFuelEvent {
  final String requestId;
  final Map<String, dynamic> body;

  const UpdateFuelRequestRequested({
    required this.requestId,
    required this.body,
  });

  @override
  List<Object?> get props => [requestId, body];
}

class DecideFuelRequestRequested extends MachineryFuelEvent {
  final String requestId;
  final Map<String, dynamic> body;

  const DecideFuelRequestRequested({
    required this.requestId,
    required this.body,
  });

  @override
  List<Object?> get props => [requestId, body];
}

class CloseFuelRequestRemainderRequested extends MachineryFuelEvent {
  final String requestId;
  final Map<String, dynamic> body;

  const CloseFuelRequestRemainderRequested({
    required this.requestId,
    required this.body,
  });

  @override
  List<Object?> get props => [requestId, body];
}

class CreateFuelReturnRequested extends MachineryFuelEvent {
  final Map<String, dynamic> body;

  const CreateFuelReturnRequested(this.body);

  @override
  List<Object?> get props => [body];
}

class ClearMachineryFuelMessages extends MachineryFuelEvent {
  const ClearMachineryFuelMessages();
}
