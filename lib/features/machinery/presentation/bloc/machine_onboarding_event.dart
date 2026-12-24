import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';

sealed class MachineOnboardingEvent extends Equatable {
  const MachineOnboardingEvent();

  @override
  List<Object?> get props => [];
}

final class LoadMachineFormLookupsRequested extends MachineOnboardingEvent {
  final String? siteId;
  final MachineOwnershipType ownershipType;

  const LoadMachineFormLookupsRequested({
    this.siteId,
    this.ownershipType = MachineOwnershipType.companyOwned,
  });

  @override
  List<Object?> get props => [siteId, ownershipType];
}

final class LoadProvidersForOwnershipRequested extends MachineOnboardingEvent {
  final MachineOwnershipType ownershipType;

  const LoadProvidersForOwnershipRequested(this.ownershipType);

  @override
  List<Object?> get props => [ownershipType];
}

final class LoadDepartmentsForSiteRequested extends MachineOnboardingEvent {
  final String siteId;

  const LoadDepartmentsForSiteRequested(this.siteId);

  @override
  List<Object?> get props => [siteId];
}

final class LoadContractorsRequested extends MachineOnboardingEvent {
  const LoadContractorsRequested();
}

final class LoadMachineDetailRequested extends MachineOnboardingEvent {
  final String machineId;

  const LoadMachineDetailRequested(this.machineId);

  @override
  List<Object?> get props => [machineId];
}

final class CreateMachineDraftRequested extends MachineOnboardingEvent {
  final CreateMachinePayload payload;

  const CreateMachineDraftRequested(this.payload);

  @override
  List<Object?> get props => [payload];
}

final class UpdateMachineDraftRequested extends MachineOnboardingEvent {
  final String machineId;
  final UpdateMachinePayload payload;

  const UpdateMachineDraftRequested(this.machineId, this.payload);

  @override
  List<Object?> get props => [machineId, payload];
}

final class UploadAndAttachPhotoRequested extends MachineOnboardingEvent {
  final String machineId;
  final String filePath;
  final String? siteId;
  final String? caption;
  final int sortOrder;
  final bool markPrimary;

  const UploadAndAttachPhotoRequested({
    required this.machineId,
    required this.filePath,
    this.siteId,
    this.caption,
    this.sortOrder = 0,
    this.markPrimary = false,
  });

  @override
  List<Object?> get props => [
        machineId,
        filePath,
        siteId,
        caption,
        sortOrder,
        markPrimary,
      ];
}

final class SetPrimaryPhotoRequested extends MachineOnboardingEvent {
  final String machineId;
  final String photoId;

  const SetPrimaryPhotoRequested({
    required this.machineId,
    required this.photoId,
  });

  @override
  List<Object?> get props => [machineId, photoId];
}

final class UploadAndAttachDocumentRequested extends MachineOnboardingEvent {
  final String machineId;
  final String filePath;
  final String? siteId;
  final String? documentTypeId;
  final String? documentNumber;
  final String? issueDate;
  final String? expiryDate;
  final String? remarks;

  const UploadAndAttachDocumentRequested({
    required this.machineId,
    required this.filePath,
    this.siteId,
    this.documentTypeId,
    this.documentNumber,
    this.issueDate,
    this.expiryDate,
    this.remarks,
  });

  @override
  List<Object?> get props => [
        machineId,
        filePath,
        siteId,
        documentTypeId,
        documentNumber,
        issueDate,
        expiryDate,
        remarks,
      ];
}

final class SubmitMachineRequested extends MachineOnboardingEvent {
  final String machineId;
  final int expectedVersion;

  const SubmitMachineRequested({
    required this.machineId,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [machineId, expectedVersion];
}

final class UpdateMachineRegisterStateRequested extends MachineOnboardingEvent {
  final String machineId;
  final int expectedVersion;
  final String registerState;
  final String reason;

  const UpdateMachineRegisterStateRequested({
    required this.machineId,
    required this.expectedVersion,
    required this.registerState,
    required this.reason,
  });

  @override
  List<Object?> get props => [machineId, expectedVersion, registerState, reason];
}

final class LoadMachineQrCardRequested extends MachineOnboardingEvent {
  final String machineId;

  const LoadMachineQrCardRequested(this.machineId);

  @override
  List<Object?> get props => [machineId];
}

final class IssueMachineQrRequested extends MachineOnboardingEvent {
  final String machineId;

  const IssueMachineQrRequested(this.machineId);

  @override
  List<Object?> get props => [machineId];
}

final class ReissueMachineQrRequested extends MachineOnboardingEvent {
  final String machineId;
  final String reason;

  const ReissueMachineQrRequested({
    required this.machineId,
    required this.reason,
  });

  @override
  List<Object?> get props => [machineId, reason];
}

final class RevokeMachineQrRequested extends MachineOnboardingEvent {
  final String machineId;
  final String reason;

  const RevokeMachineQrRequested({
    required this.machineId,
    required this.reason,
  });

  @override
  List<Object?> get props => [machineId, reason];
}

final class ResubmitMachineRequested extends MachineOnboardingEvent {
  final String machineId;
  final int expectedVersion;

  const ResubmitMachineRequested({
    required this.machineId,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [machineId, expectedVersion];
}

final class ClearMachineOnboardingMessages extends MachineOnboardingEvent {
  const ClearMachineOnboardingMessages();
}
