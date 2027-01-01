import 'dart:convert';
import 'dart:typed_data';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';

abstract class MachineryRemoteDataSource {
  Future<List<MachineOptionItem>> listSites();

  Future<List<MachineOptionItem>> listDepartments({
    String? siteId,
    String category = 'MACHINERY',
  });

  Future<List<MachineOptionItem>> listCategories();

  Future<List<MachineryProviderItem>> listProviders({String? role});

  Future<List<MachineOptionItem>> listContractors();

  Future<List<MachineOptionItem>> listDocumentTypes();

  Future<MachineListPage> listMachines({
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

  Future<MachineRecord> lookupByCode(String code);

  Future<List<MachineRecord>> lookupMachines({
    String? q,
    String? serial,
    String? manufacturer,
    String? model,
    int limit = 50,
  });

  Future<MachineRecord> getMachineDetail(String id);

  Future<MachineRecord> createMachineDraft(CreateMachinePayload payload);

  Future<MachineRecord> updateMachineDraft(
    String id,
    UpdateMachinePayload payload,
  );

  Future<UploadedMediaFile> uploadEvidenceFile({
    required String filePath,
    String? siteId,
  });

  Future<UploadedMediaFile> uploadSiteDocument({
    required String siteId,
    required String filePath,
    String documentType = 'OTHER',
    String? title,
    String? documentNumber,
    String? issueDate,
  });

  Future<MachinePhotoItem> attachPhoto(
    String machineId, {
    required String documentId,
    String? caption,
    int sortOrder = 0,
  });

  Future<void> setPrimaryPhoto(String machineId, String photoId);

  Future<MachineDocumentItem> attachDocument(
    String machineId, {
    required String documentId,
    String? documentTypeId,
    String? documentNumber,
    String? issueDate,
    String? expiryDate,
    String? remarks,
  });

  Future<MachineRecord> submitMachine(
    String machineId, {
    required int expectedVersion,
  });

  Future<MachineRecord> resubmitMachine(
    String machineId, {
    required int expectedVersion,
  });

  Future<List<MachineSubmission>> getSubmissions(String machineId);

  Future<List<MachineLifecycleEvent>> getEvents(String machineId);

  Future<MachineRecord> scanMachineQr(String qrValue);

  Future<MachineRecord> updateRegisterState(
    String machineId, {
    required int expectedVersion,
    required String registerState,
    required String reason,
  });

  Future<MachineQrCard> issueQr(String machineId);

  Future<MachineQrCard> getPrintableQr(String machineId);

  Future<MachineQrCard> reissueQr(String machineId, {required String reason});

  Future<MachineQrCard> revokeQr(String machineId, {required String reason});

  Future<List<Map<String, dynamic>>> listSiteDocuments(String siteId);

  Future<Uint8List> downloadSiteDocumentBytes({
    required String siteId,
    required String linkId,
    String disposition = 'inline',
  });
}

class MachineryRemoteDataSourceImpl implements MachineryRemoteDataSource {
  final ApiClient _apiClient;
  final MediaUploadService _mediaUploadService;

  MachineryRemoteDataSourceImpl({
    required ApiClient apiClient,
    MediaUploadService? mediaUploadService,
  }) : _apiClient = apiClient,
       _mediaUploadService =
           mediaUploadService ?? MediaUploadService(apiClient: apiClient);

  List<dynamic> _extractList(
    dynamic decoded, [
    List<String> keys = const ['items', 'data'],
  ]) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in keys) {
        final value = decoded[key];
        if (value is List) return value;
      }
    }
    return const [];
  }

  @override
  Future<List<MachineOptionItem>> listSites() async {
    final res = await _apiClient.get(AppUrls.sites);
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, const ['sites', 'items', 'data'])
        .whereType<Map<String, dynamic>>()
        .where(
          (m) =>
              (m['status']?.toString().toUpperCase() ?? 'ACTIVE') == 'ACTIVE',
        )
        .map(MachineOptionItem.fromJson)
        .where((s) => s.id.isNotEmpty)
        .toList();
  }

  @override
  Future<List<MachineOptionItem>> listDepartments({
    String? siteId,
    String category = 'MACHINERY',
  }) async {
    final res = await _apiClient.get(
      AppUrls.departments,
      queryParameters: {
        'status': 'ACTIVE',
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
      },
    );
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, const ['departments', 'items', 'data'])
        .whereType<Map<String, dynamic>>()
        .where((m) {
          if (category.isEmpty) return true;
          return m['category']?.toString().toUpperCase() ==
              category.toUpperCase();
        })
        .map(MachineOptionItem.fromJson)
        .where((d) => d.id.isNotEmpty)
        .toList();
  }

  @override
  Future<List<MachineOptionItem>> listCategories() async {
    final res = await _apiClient.get(
      AppUrls.machineCategories,
      queryParameters: const {'status': 'PUBLISHED', 'limit': 50},
    );
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, const ['items', 'categories', 'data'])
        .whereType<Map<String, dynamic>>()
        .map(MachineOptionItem.fromJson)
        .where((c) => c.id.isNotEmpty)
        .toList();
  }

  @override
  Future<List<MachineryProviderItem>> listProviders({String? role}) async {
    final items = <MachineryProviderItem>[];
    String? cursor;
    do {
      final res = await _apiClient.get(
        AppUrls.machineryProviders,
        queryParameters: {
          if (role != null && role.isNotEmpty) 'role': role,
          'status': 'ACTIVE',
          'limit': 50,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      final decoded = jsonDecode(res.body);
      final pageItems =
          _extractList(decoded, const ['items', 'providers', 'data'])
              .whereType<Map<String, dynamic>>()
              .map(MachineryProviderItem.fromJson)
              .where((p) => p.id.isNotEmpty);
      items.addAll(pageItems);
      cursor = decoded is Map<String, dynamic>
          ? decoded['nextCursor']?.toString()
          : null;
    } while (cursor != null && cursor.isNotEmpty);
    return items;
  }

  @override
  Future<List<MachineOptionItem>> listContractors() async {
    final res = await _apiClient.get(
      AppUrls.labourContractors,
      queryParameters: const {'status': 'ACTIVE', 'limit': 100},
    );
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, const ['items', 'contractors', 'data'])
        .whereType<Map<String, dynamic>>()
        .map(MachineOptionItem.fromJson)
        .where((c) => c.id.isNotEmpty)
        .toList();
  }

  @override
  Future<List<MachineOptionItem>> listDocumentTypes() async {
    final res = await _apiClient.get(AppUrls.machineDocumentTypes);
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, const ['documentTypes', 'items', 'data'])
        .whereType<Map<String, dynamic>>()
        .where(
          (m) =>
              (m['status']?.toString().toUpperCase() ?? 'ACTIVE') == 'ACTIVE',
        )
        .map(MachineOptionItem.fromJson)
        .where((t) => t.id.isNotEmpty)
        .toList();
  }

  @override
  Future<MachineListPage> listMachines({
    String? siteId,
    String? projectId,
    String? departmentId,
    String? categoryId,
    String? status,
    String? ownershipType,
    String? q,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machines,
      queryParameters: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
        if (departmentId != null && departmentId.isNotEmpty)
          'departmentId': departmentId,
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (ownershipType != null && ownershipType.isNotEmpty)
          'ownershipType': ownershipType,
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    if (decoded is List) {
      return MachineListPage(
        items: decoded
            .whereType<Map<String, dynamic>>()
            .map(MachineRecord.fromJson)
            .toList(),
      );
    }
    final map = decoded as Map<String, dynamic>;
    final rawList = _extractList(map, const ['items', 'machines', 'data']);
    return MachineListPage(
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(MachineRecord.fromJson)
          .toList(),
      nextCursor: map['nextCursor']?.toString(),
    );
  }

  @override
  Future<MachineRecord> lookupByCode(String code) async {
    final res = await _apiClient.get(
      AppUrls.machinesLookup,
      queryParameters: {'code': code.trim()},
    );
    final decoded = jsonDecode(res.body);
    if (decoded is Map<String, dynamic>) {
      final list = _extractList(decoded, const ['items', 'machines', 'data']);
      if (list.isNotEmpty && list.first is Map<String, dynamic>) {
        return MachineRecord.fromJson(list.first as Map<String, dynamic>);
      }
      if (decoded.containsKey('machine') || decoded.containsKey('id')) {
        return MachineRecord.fromJson(decoded);
      }
    }
    throw FormatException('Machine not found for code: $code');
  }

  @override
  Future<List<MachineRecord>> lookupMachines({
    String? q,
    String? serial,
    String? manufacturer,
    String? model,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machinesLookup,
      queryParameters: {
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        if (serial != null && serial.trim().isNotEmpty) 'serial': serial.trim(),
        if (manufacturer != null && manufacturer.trim().isNotEmpty)
          'manufacturer': manufacturer.trim(),
        if (model != null && model.trim().isNotEmpty) 'model': model.trim(),
        'limit': limit.clamp(1, 50),
      },
    );
    final decoded = jsonDecode(res.body);
    if (decoded is List) {
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(MachineRecord.fromJson)
          .toList();
    }
    if (decoded is Map<String, dynamic>) {
      final list = _extractList(decoded, const ['items', 'machines', 'data']);
      if (list.isNotEmpty) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(MachineRecord.fromJson)
            .toList();
      }
      if (decoded.containsKey('machine') || decoded.containsKey('id')) {
        return [MachineRecord.fromJson(decoded)];
      }
    }
    return const [];
  }

  @override
  Future<MachineRecord> getMachineDetail(String id) async {
    final res = await _apiClient.get('${AppUrls.machines}/$id');
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineRecord.fromJson(decoded);
  }

  @override
  Future<MachineRecord> createMachineDraft(CreateMachinePayload payload) async {
    final res = await _apiClient.post(AppUrls.machines, body: payload.toJson());
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineRecord.fromJson(decoded);
  }

  @override
  Future<MachineRecord> updateMachineDraft(
    String id,
    UpdateMachinePayload payload,
  ) async {
    final res = await _apiClient.patch(
      '${AppUrls.machines}/$id',
      body: payload.toJson(),
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineRecord.fromJson(decoded);
  }

  @override
  Future<UploadedMediaFile> uploadEvidenceFile({
    required String filePath,
    String? siteId,
  }) {
    return _mediaUploadService.uploadImage(filePath: filePath, siteId: siteId);
  }

  @override
  Future<UploadedMediaFile> uploadSiteDocument({
    required String siteId,
    required String filePath,
    String documentType = 'OTHER',
    String? title,
    String? documentNumber,
    String? issueDate,
  }) async {
    final fields = <String, String>{
      'documentType': documentType,
      if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
      if (documentNumber != null && documentNumber.trim().isNotEmpty)
        'documentNumber': documentNumber.trim(),
      if (issueDate != null && issueDate.trim().isNotEmpty)
        'issueDate': issueDate.trim(),
    };
    final res = await _apiClient.postMultipart(
      '${AppUrls.sites}/$siteId/documents/upload',
      fields: fields,
      fileField: 'file',
      filePath: filePath,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final map = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return UploadedMediaFile.fromJson(map, localPath: filePath);
  }

  @override
  Future<MachinePhotoItem> attachPhoto(
    String machineId, {
    required String documentId,
    String? caption,
    int sortOrder = 0,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machines}/$machineId/photos',
      body: {
        'documentId': documentId,
        if (caption != null && caption.trim().isNotEmpty)
          'caption': caption.trim(),
        'sortOrder': sortOrder,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final map = decoded['photo'] is Map<String, dynamic>
        ? decoded['photo'] as Map<String, dynamic>
        : decoded;
    return MachinePhotoItem.fromJson(map);
  }

  @override
  Future<void> setPrimaryPhoto(String machineId, String photoId) async {
    await _apiClient.post(
      '${AppUrls.machines}/$machineId/photos/$photoId/primary',
      body: const <String, dynamic>{},
    );
  }

  @override
  Future<MachineDocumentItem> attachDocument(
    String machineId, {
    required String documentId,
    String? documentTypeId,
    String? documentNumber,
    String? issueDate,
    String? expiryDate,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machines}/$machineId/documents',
      body: {
        'documentId': documentId,
        if (documentTypeId != null && documentTypeId.trim().isNotEmpty)
          'documentTypeId': documentTypeId.trim(),
        if (documentNumber != null && documentNumber.trim().isNotEmpty)
          'documentNumber': documentNumber.trim(),
        if (issueDate != null && issueDate.trim().isNotEmpty)
          'issueDate': issueDate.trim(),
        if (expiryDate != null && expiryDate.trim().isNotEmpty)
          'expiryDate': expiryDate.trim(),
        if (remarks != null && remarks.trim().isNotEmpty)
          'remarks': remarks.trim(),
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final map = decoded['document'] is Map<String, dynamic>
        ? decoded['document'] as Map<String, dynamic>
        : decoded;
    return MachineDocumentItem.fromJson(map);
  }

  @override
  Future<MachineRecord> submitMachine(
    String machineId, {
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machines}/$machineId/submit',
      body: {'expectedVersion': expectedVersion},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineRecord.fromJson(decoded);
  }

  @override
  Future<MachineRecord> resubmitMachine(
    String machineId, {
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machines}/$machineId/resubmit',
      body: {'expectedVersion': expectedVersion},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineRecord.fromJson(decoded);
  }

  @override
  Future<List<MachineSubmission>> getSubmissions(String machineId) async {
    final res = await _apiClient.get(
      '${AppUrls.machines}/$machineId/submissions',
    );
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, const ['submissions', 'items', 'data'])
        .whereType<Map<String, dynamic>>()
        .map(MachineSubmission.fromJson)
        .toList();
  }

  @override
  Future<List<MachineLifecycleEvent>> getEvents(String machineId) async {
    final res = await _apiClient.get('${AppUrls.machines}/$machineId/events');
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, const ['events', 'items', 'data'])
        .whereType<Map<String, dynamic>>()
        .map(MachineLifecycleEvent.fromJson)
        .toList();
  }

  @override
  Future<MachineRecord> scanMachineQr(String qrValue) async {
    final res = await _apiClient.post(
      AppUrls.machinesScan,
      body: {'qrValue': qrValue.trim()},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineRecord.fromJson(decoded);
  }

  @override
  Future<MachineRecord> updateRegisterState(
    String machineId, {
    required int expectedVersion,
    required String registerState,
    required String reason,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machines}/$machineId/register-state',
      body: {
        'expectedVersion': expectedVersion,
        'registerState': registerState,
        'reason': reason.trim(),
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineRecord.fromJson(decoded);
  }

  @override
  Future<MachineQrCard> issueQr(String machineId) async {
    final res = await _apiClient.post(
      '${AppUrls.machines}/$machineId/qr',
      body: const <String, dynamic>{},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineQrCard.fromJson(decoded);
  }

  @override
  Future<MachineQrCard> getPrintableQr(String machineId) async {
    final res = await _apiClient.get('${AppUrls.machines}/$machineId/qr/print');
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineQrCard.fromJson(decoded);
  }

  @override
  Future<MachineQrCard> reissueQr(
    String machineId, {
    required String reason,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machines}/$machineId/qr/reissue',
      body: {'reason': reason.trim()},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineQrCard.fromJson(decoded);
  }

  @override
  Future<MachineQrCard> revokeQr(
    String machineId, {
    required String reason,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machines}/$machineId/qr/revoke',
      body: {'reason': reason.trim()},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return MachineQrCard.fromJson(decoded);
  }

  @override
  Future<List<Map<String, dynamic>>> listSiteDocuments(String siteId) async {
    final res = await _apiClient.get('${AppUrls.sites}/$siteId/documents');
    final decoded = jsonDecode(res.body);
    final rawList = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic>
              ? (decoded['items'] as List? ??
                    decoded['documents'] as List? ??
                    decoded['data'] as List? ??
                    const <dynamic>[])
              : const <dynamic>[]);
    return rawList.whereType<Map<String, dynamic>>().toList();
  }

  @override
  Future<Uint8List> downloadSiteDocumentBytes({
    required String siteId,
    required String linkId,
    String disposition = 'inline',
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.sites}/$siteId/documents/$linkId/download',
      queryParameters: {'disposition': disposition},
    );
    return res.bodyBytes;
  }
}
