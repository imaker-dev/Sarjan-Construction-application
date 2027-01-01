import 'dart:convert';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';

abstract class MachineryOperatorRemoteDataSource {
  Future<MachineryOperatorPage> listOperators({
    String? q,
    String? eligibility,
    String? workerClass,
    String? sourceKind,
    String? siteId,
    String? cursor,
    int limit = 50,
  });

  Future<MachineryOperatorRecord> getOperatorDetail(String employeeId);

  Future<MachineryOperatorRecord> createManagedOperator({
    required String displayName,
    required String engagementType,
    required String managingDepartmentId,
    required String siteId,
    required String sourceKind,
    required String idempotencyKey,
    String? employeeCode,
    String? designation,
    String? tradeCategory,
    String? joiningDate,
    String? contactPhone,
    String? contactEmail,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? experienceStartDate,
    String? contractorId,
    String? providerId,
    String? machineId,
    String? engagementStartDate,
    String? engagementEndDate,
    String? remarks,
    String? profilePhotoDocumentId,
    List<Map<String, dynamic>>? documents,
    String? notes,
  });

  Future<MachineryOperatorRecord> createOperator({
    required String employeeId,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  });

  Future<MachineryOperatorRecord> updateOperator(
    String employeeId, {
    required int expectedVersion,
    String? displayName,
    String? engagementType,
    String? designation,
    String? tradeCategory,
    String? joiningDate,
    String? contactPhone,
    String? contactEmail,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? experienceStartDate,
    String? profilePhotoDocumentId,
    String? notes,
  });

  Future<MachineryOperatorRecord> setOperatorEligibility(
    String employeeId, {
    required String eligibility,
    required String reason,
    required int expectedVersion,
  });

  Future<OperatorSiteSuspension> suspendAtSite(
    String employeeId, {
    required String siteId,
    required String reason,
  });

  Future<void> reinstateAtSite(
    String employeeId, {
    required String siteId,
    required String reason,
  });

  Future<List<OperatorEngagementRecord>> listEngagements(
    String employeeId, {
    String? cursor,
    int limit = 50,
  });

  Future<OperatorEngagementRecord> createEngagement(
    String employeeId, {
    required String sourceKind,
    required String managingDepartmentId,
    required String siteId,
    String? contractorId,
    String? providerId,
    String? machineId,
    String? engagementStartDate,
    String? engagementEndDate,
    String? supersedeReason,
    String? remarks,
  });

  Future<void> closeEngagement(
    String employeeId,
    String engagementId, {
    required String closeReason,
  });

  Future<List<MachineryOperatorHistoryEvent>> getOperatorHistory(
    String employeeId, {
    String? cursor,
    int limit = 50,
  });

  Future<List<OperatorWorkHistoryItem>> getWorkHistory(
    String employeeId, {
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  });

  Future<OperatorWorkSummary> getWorkSummary(
    String employeeId, {
    required String from,
    required String to,
  });
}

class MachineryOperatorRemoteDataSourceImpl
    implements MachineryOperatorRemoteDataSource {
  final ApiClient _apiClient;

  MachineryOperatorRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  List<dynamic> _extractList(
    dynamic decoded, [
    List<String> keys = const ['items', 'operators', 'events', 'history', 'data'],
  ]) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in keys) {
        final v = decoded[key];
        if (v is List) return v;
      }
    }
    return const [];
  }

  @override
  Future<MachineryOperatorPage> listOperators({
    String? q,
    String? eligibility,
    String? workerClass,
    String? sourceKind,
    String? siteId,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      AppUrls.machineryOperators,
      queryParameters: {
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        if (eligibility != null && eligibility.isNotEmpty)
          'eligibility': eligibility,
        if (workerClass != null && workerClass.isNotEmpty)
          'workerClass': workerClass,
        if (sourceKind != null && sourceKind.isNotEmpty)
          'sourceKind': sourceKind,
        if (siteId != null && siteId.isNotEmpty) 'siteId': siteId,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    final decoded = jsonDecode(res.body);
    final rawList = _extractList(decoded, const ['items', 'operators', 'data']);
    final nextCursor = decoded is Map<String, dynamic>
        ? decoded['nextCursor']?.toString()
        : null;
    return MachineryOperatorPage(
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(MachineryOperatorRecord.fromJson)
          .toList(),
      nextCursor: nextCursor,
    );
  }

  @override
  Future<MachineryOperatorRecord> getOperatorDetail(String employeeId) async {
    final res = await _apiClient.get('${AppUrls.machineryOperators}/$employeeId');
    return MachineryOperatorRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryOperatorRecord> createManagedOperator({
    required String displayName,
    required String engagementType,
    required String managingDepartmentId,
    required String siteId,
    required String sourceKind,
    required String idempotencyKey,
    String? employeeCode,
    String? designation,
    String? tradeCategory,
    String? joiningDate,
    String? contactPhone,
    String? contactEmail,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? experienceStartDate,
    String? contractorId,
    String? providerId,
    String? machineId,
    String? engagementStartDate,
    String? engagementEndDate,
    String? remarks,
    String? profilePhotoDocumentId,
    List<Map<String, dynamic>>? documents,
    String? notes,
  }) async {
    final docList = List<Map<String, dynamic>>.from(documents ?? const []);
    if (profilePhotoDocumentId != null &&
        profilePhotoDocumentId.trim().isNotEmpty &&
        !docList.any(
          (d) => d['documentId']?.toString() == profilePhotoDocumentId.trim(),
        )) {
      docList.add({
        'documentId': profilePhotoDocumentId.trim(),
        'documentType': 'PHOTO',
        'title': 'Profile photo',
      });
    }

    final body = <String, dynamic>{
      'displayName': displayName.trim(),
      'engagementType': engagementType,
      'managingDepartmentId': managingDepartmentId,
      'siteId': siteId,
      'sourceKind': sourceKind,
      'idempotencyKey': idempotencyKey,
      if (employeeCode != null && employeeCode.trim().isNotEmpty)
        'employeeCode': employeeCode.trim(),
      if (designation != null && designation.trim().isNotEmpty)
        'designation': designation.trim(),
      if (tradeCategory != null && tradeCategory.trim().isNotEmpty)
        'tradeCategory': tradeCategory.trim(),
      if (joiningDate != null && joiningDate.trim().isNotEmpty)
        'joiningDate': joiningDate.trim(),
      if (contactPhone != null && contactPhone.trim().isNotEmpty)
        'contactPhone': contactPhone.trim(),
      if (contactEmail != null && contactEmail.trim().isNotEmpty)
        'contactEmail': contactEmail.trim(),
      if (emergencyContactName != null &&
          emergencyContactName.trim().isNotEmpty &&
          emergencyContactPhone != null &&
          emergencyContactPhone.trim().isNotEmpty) ...{
        'emergencyContactName': emergencyContactName.trim(),
        'emergencyContactPhone': emergencyContactPhone.trim(),
      },
      if (dateOfBirth != null && dateOfBirth.trim().isNotEmpty)
        'dateOfBirth': dateOfBirth.trim(),
      if (currentAddress != null && currentAddress.trim().isNotEmpty)
        'currentAddress': currentAddress.trim(),
      if (permanentAddress != null && permanentAddress.trim().isNotEmpty)
        'permanentAddress': permanentAddress.trim(),
      if (experienceStartDate != null && experienceStartDate.trim().isNotEmpty)
        'experienceStartDate': experienceStartDate.trim(),
      if ((sourceKind == 'CONTRACTOR_SUPPLIED' ||
              sourceKind == 'MACHINE_SUPPLIED') &&
          contractorId != null &&
          contractorId.trim().isNotEmpty)
        'contractorId': contractorId.trim(),
      if ((sourceKind == 'CONTRACTOR_SUPPLIED' ||
              sourceKind == 'MACHINE_SUPPLIED') &&
          machineId != null &&
          machineId.trim().isNotEmpty)
        'machineId': machineId.trim(),
      if ((sourceKind == 'CONTRACTOR_SUPPLIED' ||
              sourceKind == 'MACHINE_SUPPLIED') &&
          providerId != null &&
          providerId.trim().isNotEmpty)
        'providerId': providerId.trim(),
      if (engagementStartDate != null && engagementStartDate.trim().isNotEmpty)
        'engagementStartDate': engagementStartDate.trim(),
      if (engagementEndDate != null && engagementEndDate.trim().isNotEmpty)
        'engagementEndDate': engagementEndDate.trim(),
      if (remarks != null && remarks.trim().isNotEmpty)
        'remarks': remarks.trim(),
      if (profilePhotoDocumentId != null &&
          profilePhotoDocumentId.trim().isNotEmpty)
        'profilePhotoDocumentId': profilePhotoDocumentId.trim(),
      if (docList.isNotEmpty) 'documents': docList,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    };

    final res = await _apiClient.post(
      '${AppUrls.machineryOperators}/managed',
      body: body,
    );
    return MachineryOperatorRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryOperatorRecord> createOperator({
    required String employeeId,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? profilePhotoDocumentId,
    String? experienceStartDate,
    String? notes,
  }) async {
    final res = await _apiClient.post(
      AppUrls.machineryOperators,
      body: {
        'employeeId': employeeId,
        if (dateOfBirth != null && dateOfBirth.trim().isNotEmpty)
          'dateOfBirth': dateOfBirth.trim(),
        if (currentAddress != null && currentAddress.trim().isNotEmpty)
          'currentAddress': currentAddress.trim(),
        if (permanentAddress != null && permanentAddress.trim().isNotEmpty)
          'permanentAddress': permanentAddress.trim(),
        if (profilePhotoDocumentId != null &&
            profilePhotoDocumentId.trim().isNotEmpty)
          'profilePhotoDocumentId': profilePhotoDocumentId.trim(),
        if (experienceStartDate != null &&
            experienceStartDate.trim().isNotEmpty)
          'experienceStartDate': experienceStartDate.trim(),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    return MachineryOperatorRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryOperatorRecord> updateOperator(
    String employeeId, {
    required int expectedVersion,
    String? displayName,
    String? engagementType,
    String? designation,
    String? tradeCategory,
    String? joiningDate,
    String? contactPhone,
    String? contactEmail,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? dateOfBirth,
    String? currentAddress,
    String? permanentAddress,
    String? experienceStartDate,
    String? profilePhotoDocumentId,
    String? notes,
  }) async {
    final body = <String, dynamic>{
      'expectedVersion': expectedVersion,
      if (displayName != null && displayName.trim().isNotEmpty)
        'displayName': displayName.trim(),
      if (engagementType != null && engagementType.trim().isNotEmpty)
        'engagementType': engagementType.trim(),
      if (designation != null && designation.trim().isNotEmpty)
        'designation': designation.trim(),
      if (tradeCategory != null && tradeCategory.trim().isNotEmpty)
        'tradeCategory': tradeCategory.trim(),
      if (joiningDate != null && joiningDate.trim().isNotEmpty)
        'joiningDate': joiningDate.trim(),
      if (contactPhone != null && contactPhone.trim().isNotEmpty)
        'contactPhone': contactPhone.trim(),
      if (contactEmail != null && contactEmail.trim().isNotEmpty)
        'contactEmail': contactEmail.trim(),
      if (emergencyContactName != null &&
          emergencyContactName.trim().isNotEmpty &&
          emergencyContactPhone != null &&
          emergencyContactPhone.trim().isNotEmpty) ...{
        'emergencyContactName': emergencyContactName.trim(),
        'emergencyContactPhone': emergencyContactPhone.trim(),
      },
      if (dateOfBirth != null && dateOfBirth.trim().isNotEmpty)
        'dateOfBirth': dateOfBirth.trim(),
      if (currentAddress != null && currentAddress.trim().isNotEmpty)
        'currentAddress': currentAddress.trim(),
      if (permanentAddress != null && permanentAddress.trim().isNotEmpty)
        'permanentAddress': permanentAddress.trim(),
      if (experienceStartDate != null && experienceStartDate.trim().isNotEmpty)
        'experienceStartDate': experienceStartDate.trim(),
      if (profilePhotoDocumentId != null &&
          profilePhotoDocumentId.trim().isNotEmpty)
        'profilePhotoDocumentId': profilePhotoDocumentId.trim(),
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    };

    final res = await _apiClient.patch(
      '${AppUrls.machineryOperators}/$employeeId',
      body: body,
    );
    return MachineryOperatorRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<MachineryOperatorRecord> setOperatorEligibility(
    String employeeId, {
    required String eligibility,
    required String reason,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryOperators}/$employeeId/eligibility',
      body: {
        'eligibility': eligibility,
        'reason': reason.trim(),
        'expectedVersion': expectedVersion,
      },
    );
    return MachineryOperatorRecord.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<OperatorSiteSuspension> suspendAtSite(
    String employeeId, {
    required String siteId,
    required String reason,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryOperators}/$employeeId/site-suspension',
      body: {'siteId': siteId, 'reason': reason.trim()},
    );
    return OperatorSiteSuspension.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> reinstateAtSite(
    String employeeId, {
    required String siteId,
    required String reason,
  }) async {
    await _apiClient.post(
      '${AppUrls.machineryOperators}/$employeeId/site-reinstatement',
      body: {'siteId': siteId, 'reason': reason.trim()},
    );
  }

  @override
  Future<List<OperatorEngagementRecord>> listEngagements(
    String employeeId, {
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryOperators}/$employeeId/engagements',
      queryParameters: {
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    return _extractList(jsonDecode(res.body), const ['items', 'engagements'])
        .whereType<Map<String, dynamic>>()
        .map(OperatorEngagementRecord.fromJson)
        .toList();
  }

  @override
  Future<OperatorEngagementRecord> createEngagement(
    String employeeId, {
    required String sourceKind,
    required String managingDepartmentId,
    required String siteId,
    String? contractorId,
    String? providerId,
    String? machineId,
    String? engagementStartDate,
    String? engagementEndDate,
    String? supersedeReason,
    String? remarks,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.machineryOperators}/$employeeId/engagements',
      body: {
        'sourceKind': sourceKind,
        'managingDepartmentId': managingDepartmentId,
        'siteId': siteId,
        if (contractorId != null && contractorId.trim().isNotEmpty)
          'contractorId': contractorId.trim(),
        if (providerId != null && providerId.trim().isNotEmpty)
          'providerId': providerId.trim(),
        if (machineId != null && machineId.trim().isNotEmpty)
          'machineId': machineId.trim(),
        if (engagementStartDate != null &&
            engagementStartDate.trim().isNotEmpty)
          'engagementStartDate': engagementStartDate.trim(),
        if (engagementEndDate != null && engagementEndDate.trim().isNotEmpty)
          'engagementEndDate': engagementEndDate.trim(),
        if (supersedeReason != null && supersedeReason.trim().isNotEmpty)
          'supersedeReason': supersedeReason.trim(),
        if (remarks != null && remarks.trim().isNotEmpty)
          'remarks': remarks.trim(),
      },
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final eng = decoded['engagement'] is Map<String, dynamic>
        ? decoded['engagement'] as Map<String, dynamic>
        : decoded;
    return OperatorEngagementRecord.fromJson(eng);
  }

  @override
  Future<void> closeEngagement(
    String employeeId,
    String engagementId, {
    required String closeReason,
  }) async {
    await _apiClient.post(
      '${AppUrls.machineryOperators}/$employeeId/engagements/$engagementId/close',
      body: {'closeReason': closeReason.trim()},
    );
  }

  @override
  Future<List<MachineryOperatorHistoryEvent>> getOperatorHistory(
    String employeeId, {
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryOperators}/$employeeId/history',
      queryParameters: {
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    return _extractList(
      jsonDecode(res.body),
      const ['items', 'events', 'history', 'data'],
    )
        .whereType<Map<String, dynamic>>()
        .map(MachineryOperatorHistoryEvent.fromJson)
        .toList();
  }

  @override
  Future<List<OperatorWorkHistoryItem>> getWorkHistory(
    String employeeId, {
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryOperators}/$employeeId/work-history',
      queryParameters: {
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        'limit': limit.clamp(1, 100),
      },
    );
    return _extractList(jsonDecode(res.body), const ['items', 'data'])
        .whereType<Map<String, dynamic>>()
        .map(OperatorWorkHistoryItem.fromJson)
        .toList();
  }

  @override
  Future<OperatorWorkSummary> getWorkSummary(
    String employeeId, {
    required String from,
    required String to,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.machineryOperators}/$employeeId/work-summary',
      queryParameters: {'from': from, 'to': to},
    );
    return OperatorWorkSummary.fromJson(
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }
}
