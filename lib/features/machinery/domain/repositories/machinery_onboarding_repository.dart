import 'dart:typed_data';
import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';

abstract class MachineryOnboardingRepository {
  Future<Result<List<MachineOptionItem>>> listSites();

  Future<Result<List<MachineOptionItem>>> listDepartments({
    String? siteId,
    String category = 'MACHINERY',
  });

  Future<Result<List<MachineOptionItem>>> listCategories();

  Future<Result<List<MachineryProviderItem>>> listProviders({String? role});

  Future<Result<List<MachineOptionItem>>> listContractors();

  Future<Result<List<MachineOptionItem>>> listDocumentTypes();

  Future<Result<MachineListPage>> listMachines({
    String? siteId,
    String? projectId,
    String? departmentId,
    String? categoryId,
    String? status,
    String? ownershipType,
    String? q,
    String? cursor,
    int limit = 50,
  });

  Future<Result<MachineRecord>> lookupByCode(String code);

  Future<Result<List<MachineRecord>>> lookupMachines({
    String? q,
    String? serial,
    String? manufacturer,
    String? model,
    int limit = 50,
  });

  Future<Result<MachineRecord>> getMachineDetail(String id);

  Future<Result<MachineRecord>> createMachineDraft(
    CreateMachinePayload payload,
  );

  Future<Result<MachineRecord>> updateMachineDraft(
    String id,
    UpdateMachinePayload payload,
  );

  Future<Result<UploadedMediaFile>> uploadEvidenceFile({
    required String filePath,
    String? siteId,
  });

  Future<Result<UploadedMediaFile>> uploadSiteDocument({
    required String siteId,
    required String filePath,
    String documentType = 'OTHER',
    String? title,
    String? documentNumber,
    String? issueDate,
  });

  Future<Result<MachinePhotoItem>> attachPhoto(
    String machineId, {
    required String documentId,
    String? caption,
    int sortOrder = 0,
  });

  Future<Result<void>> setPrimaryPhoto(String machineId, String photoId);

  Future<Result<MachineDocumentItem>> attachDocument(
    String machineId, {
    required String documentId,
    String? documentTypeId,
    String? documentNumber,
    String? issueDate,
    String? expiryDate,
    String? remarks,
  });

  Future<Result<MachineRecord>> submitMachine(
    String machineId, {
    required int expectedVersion,
  });

  Future<Result<MachineRecord>> resubmitMachine(
    String machineId, {
    required int expectedVersion,
  });

  Future<Result<List<MachineSubmission>>> getSubmissions(String machineId);

  Future<Result<List<MachineLifecycleEvent>>> getEvents(String machineId);

  Future<Result<MachineRecord>> scanMachineQr(String qrValue);

  Future<Result<MachineRecord>> updateRegisterState(
    String machineId, {
    required int expectedVersion,
    required String registerState,
    required String reason,
  });

  Future<Result<MachineQrCard>> issueQr(String machineId);

  Future<Result<MachineQrCard>> getPrintableQr(String machineId);

  Future<Result<MachineQrCard>> reissueQr(
    String machineId, {
    required String reason,
  });

  Future<Result<MachineQrCard>> revokeQr(
    String machineId, {
    required String reason,
  });

  Future<Result<List<Map<String, dynamic>>>> listSiteDocuments(String siteId);

  Future<Result<Uint8List>> downloadSiteDocumentBytes({
    required String siteId,
    required String linkId,
    String disposition = 'inline',
  });
}
