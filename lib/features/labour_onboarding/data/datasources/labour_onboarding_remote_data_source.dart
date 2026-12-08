import 'dart:convert';
import 'dart:typed_data';

import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';

abstract class LabourOnboardingRemoteDataSource {
  Future<List<LabourSiteOption>> listSites();

  Future<List<LabourDepartmentOption>> listEligibleDepartments(String siteId);

  Future<List<LabourRecord>> lookupLabours({
    String? displayName,
    String? contactPhone,
  });

  Future<({List<LabourRecord> items, String? nextCursor})> listLabours({
    String? siteId,
    String? projectId,
    String? status,
    String? skillCategory,
    String? contractorId,
    String? q,
    String? cursor,
    int limit = 50,
  });

  Future<LabourRecord> getLabourDetail(String id);

  Future<LabourRecord> registerLabour(RegisterLabourRequest request);

  Future<LabourRecord> updateLabourProfile(
    String id,
    Map<String, dynamic> payload,
  );

  Future<({List<LabourContractor> items, String? nextCursor})> listContractors({
    String status = 'ACTIVE',
    String? type,
    String? cursor,
    int limit = 50,
  });

  Future<LabourContractor> createContractor(CreateContractorRequest request);

  Future<LabourContractor> updateContractor(
    String id,
    Map<String, dynamic> payload,
  );

  Future<({List<LabourEngagement> items, String? nextCursor})> listEngagements(
    String labourId, {
    String? cursor,
    int limit = 50,
  });

  Future<LabourEngagement> createEngagement(
    String labourId,
    CreateEngagementRequest request,
  );

  Future<LabourEngagement> endEngagement(
    String labourId,
    String engagementId, {
    required String note,
    required int expectedVersion,
  });

  Future<LabourCard> issueCard(String labourId, {required String reason});

  Future<LabourCard?> getActiveCard(String labourId);

  Future<Uint8List> downloadCardPdfBytes(
    String labourId, {
    bool includeContact = false,
    bool includeAddress = false,
  });

  Future<LabourCard> revokeCard(
    String labourId, {
    required String reason,
    required int expectedVersion,
  });

  Future<LabourScanResult> scanQr(String qrValue);

  Future<String?> uploadEmployeePhoto({
    required String employeeId,
    required String filePath,
  });
}

class LabourOnboardingRemoteDataSourceImpl
    implements LabourOnboardingRemoteDataSource {
  LabourOnboardingRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  List<dynamic> _extractList(dynamic decoded, List<String> keys) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in keys) {
        final value = decoded[key];
        if (value is List) return value;
      }
    }
    return const <dynamic>[];
  }

  String? _extractNextCursor(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      return decoded['nextCursor']?.toString();
    }
    return null;
  }

  @override
  Future<List<LabourSiteOption>> listSites() async {
    final res = await _apiClient.get(AppUrls.sites);
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, ['sites', 'items', 'data'])
        .whereType<Map<String, dynamic>>()
        .map(LabourSiteOption.fromJson)
        .toList();
  }

  @override
  Future<List<LabourDepartmentOption>> listEligibleDepartments(
    String siteId,
  ) async {
    final res = await _apiClient.get(
      AppUrls.departments,
      queryParameters: {
        'siteId': siteId,
        'status': 'ACTIVE',
      },
    );
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, ['departments', 'items', 'data'])
        .whereType<Map<String, dynamic>>()
        .map(LabourDepartmentOption.fromJson)
        .where((d) => d.isEligibleForLabour)
        .toList();
  }

  @override
  Future<List<LabourRecord>> lookupLabours({
    String? displayName,
    String? contactPhone,
  }) async {
    final res = await _apiClient.get(
      AppUrls.laboursLookup,
      queryParameters: {
        if (displayName != null && displayName.trim().isNotEmpty)
          'displayName': displayName.trim(),
        if (contactPhone != null && contactPhone.trim().isNotEmpty)
          'contactPhone': contactPhone.trim(),
      },
    );
    final decoded = jsonDecode(res.body);
    return _extractList(decoded, ['labours', 'items', 'data', 'matches'])
        .whereType<Map<String, dynamic>>()
        .map(LabourRecord.fromJson)
        .toList();
  }

  @override
  Future<({List<LabourRecord> items, String? nextCursor})> listLabours({
    String? siteId,
    String? projectId,
    String? status,
    String? skillCategory,
    String? contractorId,
    String? q,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.labours,
      queryParameters: {
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (projectId != null && projectId.isNotEmpty) 'projectId': projectId,
        if (status != null && status.isNotEmpty) 'status': status,
        if (skillCategory != null && skillCategory.isNotEmpty)
          'skillCategory': skillCategory,
        if (contractorId != null && contractorId.isNotEmpty)
          'contractorId': contractorId,
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    return (
      items: _extractList(decoded, ['labours', 'items', 'data'])
          .whereType<Map<String, dynamic>>()
          .map(LabourRecord.fromJson)
          .toList(),
      nextCursor: _extractNextCursor(decoded),
    );
  }

  @override
  Future<LabourRecord> getLabourDetail(String id) async {
    final res = await _apiClient.get('${AppUrls.labours}/$id');
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['labour'] as Map<String, dynamic>?) ?? decoded;
    return LabourRecord.fromJson(data);
  }

  @override
  Future<LabourRecord> registerLabour(RegisterLabourRequest request) async {
    final res = await _apiClient.post(
      AppUrls.labours,
      body: request.toJson(),
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['labour'] as Map<String, dynamic>?) ?? decoded;
    return LabourRecord.fromJson(data);
  }

  @override
  Future<LabourRecord> updateLabourProfile(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final res = await _apiClient.patch(
      '${AppUrls.labours}/$id',
      body: payload,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['labour'] as Map<String, dynamic>?) ?? decoded;
    return LabourRecord.fromJson(data);
  }

  @override
  Future<({List<LabourContractor> items, String? nextCursor})> listContractors({
    String status = 'ACTIVE',
    String? type,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.labourContractors,
      queryParameters: {
        if (status.isNotEmpty) 'status': status,
        if (type != null && type.isNotEmpty) 'type': type,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    return (
      items: _extractList(decoded, ['contractors', 'items', 'data'])
          .whereType<Map<String, dynamic>>()
          .map(LabourContractor.fromJson)
          .toList(),
      nextCursor: _extractNextCursor(decoded),
    );
  }

  @override
  Future<LabourContractor> createContractor(
    CreateContractorRequest request,
  ) async {
    final res = await _apiClient.post(
      AppUrls.labourContractors,
      body: request.toJson(),
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['contractor'] as Map<String, dynamic>?) ?? decoded;
    return LabourContractor.fromJson(data);
  }

  @override
  Future<LabourContractor> updateContractor(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final res = await _apiClient.patch(
      '${AppUrls.labourContractors}/$id',
      body: payload,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['contractor'] as Map<String, dynamic>?) ?? decoded;
    return LabourContractor.fromJson(data);
  }

  @override
  Future<({List<LabourEngagement> items, String? nextCursor})> listEngagements(
    String labourId, {
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.labours}/$labourId/engagements',
      queryParameters: {
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    return (
      items: _extractList(decoded, ['engagements', 'items', 'data'])
          .whereType<Map<String, dynamic>>()
          .map(LabourEngagement.fromJson)
          .toList(),
      nextCursor: _extractNextCursor(decoded),
    );
  }

  @override
  Future<LabourEngagement> createEngagement(
    String labourId,
    CreateEngagementRequest request,
  ) async {
    final res = await _apiClient.post(
      '${AppUrls.labours}/$labourId/engagements',
      body: request.toJson(),
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['engagement'] as Map<String, dynamic>?) ?? decoded;
    return LabourEngagement.fromJson(data);
  }

  @override
  Future<LabourEngagement> endEngagement(
    String labourId,
    String engagementId, {
    required String note,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.labours}/$labourId/engagements/$engagementId/end',
      body: {
        'note': note,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['engagement'] as Map<String, dynamic>?) ?? decoded;
    return LabourEngagement.fromJson(data);
  }

  @override
  Future<LabourCard> issueCard(
    String labourId, {
    required String reason,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.labours}/$labourId/card',
      body: {'reason': reason},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['card'] as Map<String, dynamic>?) ?? decoded;
    return LabourCard.fromJson(data);
  }

  @override
  Future<LabourCard?> getActiveCard(String labourId) async {
    try {
      final res = await _apiClient.get('${AppUrls.labours}/$labourId/card');
      final decoded = jsonDecode(res.body);
      if (decoded == null) return null;
      if (decoded is Map<String, dynamic>) {
        final data = (decoded['card'] as Map<String, dynamic>?) ?? decoded;
        if ((data['id'] ?? '').toString().isEmpty &&
            (data['qrValue'] ?? data['qrToken'] ?? '').toString().isEmpty) {
          return null;
        }
        return LabourCard.fromJson(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Uint8List> downloadCardPdfBytes(
    String labourId, {
    bool includeContact = false,
    bool includeAddress = false,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.labours}/$labourId/card.pdf',
      queryParameters: {
        'includeContact': includeContact.toString(),
        'includeAddress': includeAddress.toString(),
      },
    );
    return res.bodyBytes;
  }

  @override
  Future<LabourCard> revokeCard(
    String labourId, {
    required String reason,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.labours}/$labourId/card/revoke',
      body: {
        'reason': reason,
        'expectedVersion': expectedVersion,
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (decoded['card'] as Map<String, dynamic>?) ?? decoded;
    return LabourCard.fromJson(data);
  }

  @override
  Future<LabourScanResult> scanQr(String qrValue) async {
    final res = await _apiClient.post(
      AppUrls.labourScan,
      body: {'qrValue': qrValue},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return LabourScanResult.fromJson(decoded);
  }

  @override
  Future<String?> uploadEmployeePhoto({
    required String employeeId,
    required String filePath,
  }) async {
    final res = await _apiClient.postMultipart(
      '${AppUrls.labours}/$employeeId/photo',
      fields: const {'title': 'Worker Profile Photo'},
      fileField: 'file',
      filePath: filePath,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return (decoded['documentId'] ?? decoded['id'])?.toString();
  }
}
