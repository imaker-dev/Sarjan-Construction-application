import 'dart:typed_data';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/errors/failures.dart';
import 'package:sarjan_construction/core/errors/result.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery/data/datasources/machinery_remote_data_source.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';

class MachineryOnboardingRepositoryImpl implements MachineryOnboardingRepository {
  final MachineryRemoteDataSource _remoteDataSource;

  MachineryOnboardingRepositoryImpl({
    required MachineryRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on UnauthorizedException catch (e) {
      return Err(AuthFailure(e.message));
    } on ForbiddenException catch (e) {
      return Err(ServerFailure(e.message, statusCode: 403));
    } on RateLimitException catch (e) {
      return Err(ServerFailure(e.message, statusCode: 429));
    } on NetworkException catch (e) {
      return Err(ServerFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<MachineOptionItem>>> listSites() =>
      _guard(_remoteDataSource.listSites);

  @override
  Future<Result<List<MachineOptionItem>>> listDepartments({
    String? siteId,
    String category = 'MACHINERY',
  }) =>
      _guard(
        () => _remoteDataSource.listDepartments(
          siteId: siteId,
          category: category,
        ),
      );

  @override
  Future<Result<List<MachineOptionItem>>> listCategories() =>
      _guard(_remoteDataSource.listCategories);

  @override
  Future<Result<List<MachineryProviderItem>>> listProviders({String? role}) =>
      _guard(() => _remoteDataSource.listProviders(role: role));

  @override
  Future<Result<List<MachineOptionItem>>> listContractors() =>
      _guard(_remoteDataSource.listContractors);

  @override
  Future<Result<List<MachineOptionItem>>> listDocumentTypes() =>
      _guard(_remoteDataSource.listDocumentTypes);

  @override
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
  }) =>
      _guard(
        () => _remoteDataSource.listMachines(
          siteId: siteId,
          projectId: projectId,
          departmentId: departmentId,
          categoryId: categoryId,
          status: status,
          ownershipType: ownershipType,
          q: q,
          cursor: cursor,
          limit: limit,
        ),
      );

  @override
  Future<Result<MachineRecord>> lookupByCode(String code) =>
      _guard(() => _remoteDataSource.lookupByCode(code));

  @override
  Future<Result<List<MachineRecord>>> lookupMachines({
    String? q,
    String? serial,
    String? manufacturer,
    String? model,
    int limit = 50,
  }) =>
      _guard(
        () => _remoteDataSource.lookupMachines(
          q: q,
          serial: serial,
          manufacturer: manufacturer,
          model: model,
          limit: limit,
        ),
      );

  @override
  Future<Result<MachineRecord>> getMachineDetail(String id) =>
      _guard(() => _remoteDataSource.getMachineDetail(id));

  @override
  Future<Result<MachineRecord>> createMachineDraft(
    CreateMachinePayload payload,
  ) =>
      _guard(() => _remoteDataSource.createMachineDraft(payload));

  @override
  Future<Result<MachineRecord>> updateMachineDraft(
    String id,
    UpdateMachinePayload payload,
  ) =>
      _guard(() => _remoteDataSource.updateMachineDraft(id, payload));

  @override
  Future<Result<UploadedMediaFile>> uploadEvidenceFile({
    required String filePath,
    String? siteId,
  }) =>
      _guard(
        () => _remoteDataSource.uploadEvidenceFile(
          filePath: filePath,
          siteId: siteId,
        ),
      );

  @override
  Future<Result<UploadedMediaFile>> uploadSiteDocument({
    required String siteId,
    required String filePath,
    String documentType = 'OTHER',
    String? title,
    String? documentNumber,
    String? issueDate,
  }) =>
      _guard(
        () => _remoteDataSource.uploadSiteDocument(
          siteId: siteId,
          filePath: filePath,
          documentType: documentType,
          title: title,
          documentNumber: documentNumber,
          issueDate: issueDate,
        ),
      );

  @override
  Future<Result<MachinePhotoItem>> attachPhoto(
    String machineId, {
    required String documentId,
    String? caption,
    int sortOrder = 0,
  }) =>
      _guard(
        () => _remoteDataSource.attachPhoto(
          machineId,
          documentId: documentId,
          caption: caption,
          sortOrder: sortOrder,
        ),
      );

  @override
  Future<Result<void>> setPrimaryPhoto(String machineId, String photoId) =>
      _guard(() => _remoteDataSource.setPrimaryPhoto(machineId, photoId));

  @override
  Future<Result<MachineDocumentItem>> attachDocument(
    String machineId, {
    required String documentId,
    String? documentTypeId,
    String? documentNumber,
    String? issueDate,
    String? expiryDate,
    String? remarks,
  }) =>
      _guard(
        () => _remoteDataSource.attachDocument(
          machineId,
          documentId: documentId,
          documentTypeId: documentTypeId,
          documentNumber: documentNumber,
          issueDate: issueDate,
          expiryDate: expiryDate,
          remarks: remarks,
        ),
      );

  @override
  Future<Result<MachineRecord>> submitMachine(
    String machineId, {
    required int expectedVersion,
  }) =>
      _guard(
        () => _remoteDataSource.submitMachine(
          machineId,
          expectedVersion: expectedVersion,
        ),
      );

  @override
  Future<Result<MachineRecord>> resubmitMachine(
    String machineId, {
    required int expectedVersion,
  }) =>
      _guard(
        () => _remoteDataSource.resubmitMachine(
          machineId,
          expectedVersion: expectedVersion,
        ),
      );

  @override
  Future<Result<List<MachineSubmission>>> getSubmissions(String machineId) =>
      _guard(() => _remoteDataSource.getSubmissions(machineId));

  @override
  Future<Result<List<MachineLifecycleEvent>>> getEvents(String machineId) =>
      _guard(() => _remoteDataSource.getEvents(machineId));

  @override
  Future<Result<MachineRecord>> scanMachineQr(String qrValue) =>
      _guard(() => _remoteDataSource.scanMachineQr(qrValue));

  @override
  Future<Result<MachineRecord>> updateRegisterState(
    String machineId, {
    required int expectedVersion,
    required String registerState,
    required String reason,
  }) =>
      _guard(
        () => _remoteDataSource.updateRegisterState(
          machineId,
          expectedVersion: expectedVersion,
          registerState: registerState,
          reason: reason,
        ),
      );

  @override
  Future<Result<MachineQrCard>> issueQr(String machineId) =>
      _guard(() => _remoteDataSource.issueQr(machineId));

  @override
  Future<Result<MachineQrCard>> getPrintableQr(String machineId) =>
      _guard(() => _remoteDataSource.getPrintableQr(machineId));

  @override
  Future<Result<MachineQrCard>> reissueQr(
    String machineId, {
    required String reason,
  }) =>
      _guard(
        () => _remoteDataSource.reissueQr(machineId, reason: reason),
      );

  @override
  Future<Result<MachineQrCard>> revokeQr(
    String machineId, {
    required String reason,
  }) =>
      _guard(
        () => _remoteDataSource.revokeQr(machineId, reason: reason),
      );

  @override
  Future<Result<Uint8List>> downloadSiteDocumentBytes({
    required String siteId,
    required String linkId,
    String disposition = 'inline',
  }) =>
      _guard(
        () => _remoteDataSource.downloadSiteDocumentBytes(
          siteId: siteId,
          linkId: linkId,
          disposition: disposition,
        ),
      );
}
