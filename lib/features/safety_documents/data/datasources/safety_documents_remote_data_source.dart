import 'dart:convert';
import 'dart:typed_data';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';

abstract class SafetyDocumentsRemoteDataSource {
  Future<List<Map<String, String>>> listSites();

  Future<List<Map<String, String>>> listDepartments();

  Future<List<Map<String, String>>> listContractors({String? siteId});

  Future<List<Map<String, String>>> listEmployees({String? siteId});

  Future<List<SafetyRecordType>> listSubmittableRecordTypes({
    required String siteId,
  });

  Future<SafetyRecordType> getRecordTypeDetail(String recordTypeId);

  Future<SafetyRecordListResult> listSafetyRecords({
    String? siteId,
    String? status,
    String? workDateFrom,
    String? workDateTo,
    String? recordTypeId,
    String? cursor,
    int limit = 50,
  });

  Future<SafetyRecord> getSafetyRecordDetail(String recordId);

  Future<List<SafetyRecordEvent>> getSafetyRecordEvents(String recordId);

  Future<List<SafetyRecordSubmission>> getSafetyRecordSubmissions(
    String recordId,
  );

  Future<SafetyRecord> createSafetyRecord(CreateSafetyRecordRequest request);

  Future<SafetyRecord> updateSafetyRecord({
    required String recordId,
    required UpdateSafetyRecordRequest request,
  });

  Future<SafetyRecord> attachSafetyRecordDocuments({
    required String recordId,
    required List<String> documentIds,
    required int expectedVersion,
  });

  Future<SafetyRecord> submitSafetyRecord({
    required String recordId,
    required int expectedVersion,
  });

  Future<SafetyRecord> resubmitSafetyRecord({
    required String recordId,
    required int expectedVersion,
  });

  Future<List<SafetyDocument>> listRegisterDocuments({
    required RegisterScopeType scopeType,
    required String scopeId,
  });

  Future<SafetyDocument> uploadRegisterDocument({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String filePath,
    String? title,
    OrgDocumentType documentType = OrgDocumentType.other,
    String? documentNumber,
    DrawingDiscipline? discipline,
    String? revision,
    String? issueDate,
    OrgDocumentLinkStatus linkStatus = OrgDocumentLinkStatus.issued,
  });

  Future<Uint8List> downloadRegisterDocumentBytes({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String linkId,
    String disposition = 'inline',
  });

  Future<SafetyDocument> linkRegisterDocument({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String documentId,
    required OrgDocumentType documentType,
    required String title,
    String? documentNumber,
    DrawingDiscipline? discipline,
    String? revision,
    String? issueDate,
    OrgDocumentLinkStatus linkStatus = OrgDocumentLinkStatus.issued,
  });

  Future<SafetyDocument> updateRegisterDocument({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String linkId,
    required Map<String, dynamic> payload,
  });

  Future<SafetyRecordCalendarResponse> getSafetyRecordsCalendar({
    required String siteId,
    required String month,
    String? recordTypeId,
    String? employeeId,
    String? search,
    String? cursor,
    int limit = 50,
  });

  Future<List<SafetyDocument>> getSafetyRecordDocuments(String recordId);

  Future<Uint8List> downloadSafetyRecordDocumentBytes({
    required String recordId,
    required String documentId,
  });
}

class SafetyDocumentsRemoteDataSourceImpl
    implements SafetyDocumentsRemoteDataSource {
  final ApiClient _apiClient;

  SafetyDocumentsRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  String _basePath(RegisterScopeType scopeType, String scopeId) {
    return scopeType == RegisterScopeType.project
        ? '${AppUrls.projects}/$scopeId/documents'
        : '${AppUrls.sites}/$scopeId/documents';
  }

  @override
  Future<List<Map<String, String>>> listSites() async {
    final res = await _apiClient.get(AppUrls.sites);
    final decoded = jsonDecode(res.body);
    final items = decoded is List<dynamic>
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['items'] ?? decoded['data'] ?? const <dynamic>[])
                as List<dynamic>
            : const <dynamic>[]);
    return items
        .whereType<Map<String, dynamic>>()
        .map((s) => {
              'id': (s['id'] ?? '').toString(),
              'name': (s['name'] ?? s['code'] ?? s['id'] ?? '').toString(),
              'projectId': (s['projectId'] ?? '').toString(),
            })
        .where((s) => (s['id'] ?? '').isNotEmpty)
        .toList();
  }

  @override
  Future<List<SafetyDocument>> listRegisterDocuments({
    required RegisterScopeType scopeType,
    required String scopeId,
  }) async {
    final res = await _apiClient.get(_basePath(scopeType, scopeId));
    final decoded = jsonDecode(res.body);
    final raw = decoded is List<dynamic>
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['items'] ?? decoded['data'] ?? const <dynamic>[])
                as List<dynamic>
            : const <dynamic>[]);
    return raw
        .whereType<Map<String, dynamic>>()
        .map(SafetyDocument.fromJson)
        .toList();
  }

  @override
  Future<SafetyDocument> uploadRegisterDocument({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String filePath,
    String? title,
    OrgDocumentType documentType = OrgDocumentType.other,
    String? documentNumber,
    DrawingDiscipline? discipline,
    String? revision,
    String? issueDate,
    OrgDocumentLinkStatus linkStatus = OrgDocumentLinkStatus.issued,
  }) async {
    final fields = <String, String>{
      'documentType': documentType.apiValue,
      'linkStatus': linkStatus.apiValue,
      if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
      if (documentNumber != null && documentNumber.trim().isNotEmpty)
        'documentNumber': documentNumber.trim(),
      if (discipline != null) 'discipline': discipline.apiValue,
      if (revision != null && revision.trim().isNotEmpty)
        'revision': revision.trim(),
      if (issueDate != null && issueDate.trim().isNotEmpty)
        'issueDate': issueDate.trim(),
    };

    final res = await _apiClient.postMultipart(
      '${_basePath(scopeType, scopeId)}/upload',
      fields: fields,
      fileField: 'file',
      filePath: filePath,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return SafetyDocument.fromJson(data);
  }

  @override
  Future<Uint8List> downloadRegisterDocumentBytes({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String linkId,
    String disposition = 'inline',
  }) async {
    final res = await _apiClient.get(
      '${_basePath(scopeType, scopeId)}/$linkId/download',
      queryParameters: {'disposition': disposition},
    );
    return res.bodyBytes;
  }

  @override
  Future<SafetyDocument> linkRegisterDocument({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String documentId,
    required OrgDocumentType documentType,
    required String title,
    String? documentNumber,
    DrawingDiscipline? discipline,
    String? revision,
    String? issueDate,
    OrgDocumentLinkStatus linkStatus = OrgDocumentLinkStatus.issued,
  }) async {
    final body = <String, dynamic>{
      'documentId': documentId,
      'documentType': documentType.apiValue,
      'title': title,
      'linkStatus': linkStatus.apiValue,
      if (documentNumber != null && documentNumber.trim().isNotEmpty)
        'documentNumber': documentNumber.trim(),
      if (discipline != null) 'discipline': discipline.apiValue,
      if (revision != null && revision.trim().isNotEmpty)
        'revision': revision.trim(),
      if (issueDate != null && issueDate.trim().isNotEmpty)
        'issueDate': issueDate.trim(),
    };
    final res = await _apiClient.post(
      _basePath(scopeType, scopeId),
      body: body,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return SafetyDocument.fromJson(data);
  }

  @override
  Future<SafetyDocument> updateRegisterDocument({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String linkId,
    required Map<String, dynamic> payload,
  }) async {
    final res = await _apiClient.patch(
      '${_basePath(scopeType, scopeId)}/$linkId',
      body: payload,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return SafetyDocument.fromJson(data);
  }

  @override
  Future<SafetyRecordCalendarResponse> getSafetyRecordsCalendar({
    required String siteId,
    required String month,
    String? recordTypeId,
    String? employeeId,
    String? search,
    String? cursor,
    int limit = 50,
  }) async {
    final queryParameters = <String, dynamic>{
      'siteId': siteId,
      'month': month,
      'limit': limit.clamp(1, 100).toString(),
      if (recordTypeId != null && recordTypeId.isNotEmpty)
        'recordTypeId': recordTypeId,
      if (employeeId != null && employeeId.isNotEmpty)
        'employeeId': employeeId,
      if (search != null && search.isNotEmpty) 'search': search,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };
    final res = await _apiClient.get(
      '${AppUrls.safetyRecords}/calendar',
      queryParameters: queryParameters,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return SafetyRecordCalendarResponse.fromJson(data);
  }

  @override
  Future<List<SafetyDocument>> getSafetyRecordDocuments(String recordId) async {
    final res = await _apiClient.get('${AppUrls.safetyRecords}/$recordId');
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return SafetyDocument.listFromSafetyRecordJson(data);
  }

  @override
  Future<Uint8List> downloadSafetyRecordDocumentBytes({
    required String recordId,
    required String documentId,
  }) async {
    final res = await _apiClient.get(
      '${AppUrls.safetyRecords}/$recordId/documents/$documentId',
    );
    return res.bodyBytes;
  }

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List<dynamic>) return decoded;
    if (decoded is Map<String, dynamic>) {
      final items = decoded['items'] ??
          decoded['data'] ??
          decoded['records'] ??
          decoded['events'] ??
          decoded['submissions'] ??
          decoded['recordTypes'];
      if (items is List<dynamic>) return items;
      if (items is Map<String, dynamic>) {
        final nested = items['items'] ?? items['data'];
        if (nested is List<dynamic>) return nested;
      }
    }
    return const <dynamic>[];
  }

  Map<String, dynamic> _extractMap(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      if (decoded['data'] is Map<String, dynamic>) {
        return decoded['data'] as Map<String, dynamic>;
      }
      if (decoded['record'] is Map<String, dynamic>) {
        return decoded['record'] as Map<String, dynamic>;
      }
      return decoded;
    }
    return const <String, dynamic>{};
  }

  @override
  Future<List<Map<String, String>>> listDepartments() async {
    final res = await _apiClient.get(AppUrls.departments);
    final items = _extractList(jsonDecode(res.body));
    return items
        .whereType<Map<String, dynamic>>()
        .map((d) => {
              'id': (d['id'] ?? '').toString(),
              'name': (d['name'] ?? d['code'] ?? d['id'] ?? '').toString(),
            })
        .where((d) => (d['id'] ?? '').isNotEmpty)
        .toList();
  }

  @override
  Future<List<Map<String, String>>> listContractors({String? siteId}) async {
    final res = await _apiClient.get(
      AppUrls.labourContractors,
      queryParameters: {
        'limit': '100',
        if (siteId != null && siteId.trim().isNotEmpty) 'siteId': siteId.trim(),
      },
    );
    final items = _extractList(jsonDecode(res.body));
    return items
        .whereType<Map<String, dynamic>>()
        .map((c) => {
              'id': (c['id'] ?? '').toString(),
              'name': (c['name'] ?? c['code'] ?? c['id'] ?? '').toString(),
            })
        .where((c) => (c['id'] ?? '').isNotEmpty)
        .toList();
  }

  @override
  Future<List<Map<String, String>>> listEmployees({String? siteId}) async {
    final res = await _apiClient.get(
      AppUrls.employees,
      queryParameters: {
        'limit': '100',
        if (siteId != null && siteId.trim().isNotEmpty) 'siteId': siteId.trim(),
      },
    );
    final items = _extractList(jsonDecode(res.body));
    return items
        .whereType<Map<String, dynamic>>()
        .map((e) {
          final code = (e['employeeCode'] ?? e['code'] ?? '').toString();
          final name = (e['displayName'] ??
                  e['fullName'] ??
                  e['name'] ??
                  code)
              .toString();
          return {
            'id': (e['id'] ?? '').toString(),
            'name': code.isNotEmpty ? '$name ($code)' : name,
          };
        })
        .where((e) => (e['id'] ?? '').isNotEmpty)
        .toList();
  }

  @override
  Future<List<SafetyRecordType>> listSubmittableRecordTypes({
    required String siteId,
  }) async {
    final res = await _apiClient.get(
      AppUrls.safetyRecordTypesSubmittable,
      queryParameters: {'siteId': siteId.trim()},
    );
    final items = _extractList(jsonDecode(res.body));
    return items
        .whereType<Map<String, dynamic>>()
        .map(SafetyRecordType.fromJson)
        .where((t) => t.id.isNotEmpty)
        .toList();
  }

  @override
  Future<SafetyRecordType> getRecordTypeDetail(String recordTypeId) async {
    final res = await _apiClient.get(
      '${AppUrls.safetyRecordTypes}/${recordTypeId.trim()}',
    );
    final data = _extractMap(jsonDecode(res.body));
    return SafetyRecordType.fromJson(data);
  }

  @override
  Future<SafetyRecordListResult> listSafetyRecords({
    String? siteId,
    String? status,
    String? workDateFrom,
    String? workDateTo,
    String? recordTypeId,
    String? cursor,
    int limit = 50,
  }) async {
    final queryParameters = <String, dynamic>{
      'limit': limit.clamp(1, 100).toString(),
      if (siteId != null && siteId.trim().isNotEmpty) 'siteId': siteId.trim(),
      if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
      if (workDateFrom != null && workDateFrom.trim().isNotEmpty)
        'workDateFrom': workDateFrom.trim(),
      if (workDateTo != null && workDateTo.trim().isNotEmpty)
        'workDateTo': workDateTo.trim(),
      if (recordTypeId != null && recordTypeId.trim().isNotEmpty)
        'recordTypeId': recordTypeId.trim(),
      if (cursor != null && cursor.trim().isNotEmpty) 'cursor': cursor.trim(),
    };
    final res = await _apiClient.get(
      AppUrls.safetyRecords,
      queryParameters: queryParameters,
    );
    final decoded = jsonDecode(res.body);
    final items = _extractList(decoded)
        .whereType<Map<String, dynamic>>()
        .map(SafetyRecord.fromJson)
        .toList();
    String? nextCursor;
    if (decoded is Map<String, dynamic>) {
      nextCursor = decoded['nextCursor']?.toString() ??
          (decoded['pagination'] is Map<String, dynamic>
              ? (decoded['pagination'] as Map<String, dynamic>)['nextCursor']
                  ?.toString()
              : null);
    }
    return SafetyRecordListResult(items: items, nextCursor: nextCursor);
  }

  @override
  Future<SafetyRecord> getSafetyRecordDetail(String recordId) async {
    final res = await _apiClient.get('${AppUrls.safetyRecords}/$recordId');
    final data = _extractMap(jsonDecode(res.body));
    return SafetyRecord.fromJson(data);
  }

  @override
  Future<List<SafetyRecordEvent>> getSafetyRecordEvents(String recordId) async {
    final res =
        await _apiClient.get('${AppUrls.safetyRecords}/$recordId/events');
    final items = _extractList(jsonDecode(res.body));
    return items
        .whereType<Map<String, dynamic>>()
        .map(SafetyRecordEvent.fromJson)
        .toList();
  }

  @override
  Future<List<SafetyRecordSubmission>> getSafetyRecordSubmissions(
    String recordId,
  ) async {
    final res =
        await _apiClient.get('${AppUrls.safetyRecords}/$recordId/submissions');
    final items = _extractList(jsonDecode(res.body));
    return items
        .whereType<Map<String, dynamic>>()
        .map(SafetyRecordSubmission.fromJson)
        .toList();
  }

  @override
  Future<SafetyRecord> createSafetyRecord(
    CreateSafetyRecordRequest request,
  ) async {
    final res = await _apiClient.post(
      AppUrls.safetyRecords,
      body: request.toJson(),
    );
    final data = _extractMap(jsonDecode(res.body));
    return SafetyRecord.fromJson(data);
  }

  @override
  Future<SafetyRecord> updateSafetyRecord({
    required String recordId,
    required UpdateSafetyRecordRequest request,
  }) async {
    final res = await _apiClient.patch(
      '${AppUrls.safetyRecords}/$recordId',
      body: request.toJson(),
    );
    final data = _extractMap(jsonDecode(res.body));
    return SafetyRecord.fromJson(data);
  }

  @override
  Future<SafetyRecord> attachSafetyRecordDocuments({
    required String recordId,
    required List<String> documentIds,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.safetyRecords}/$recordId/documents',
      body: {
        'documentIds': documentIds.take(20).toList(),
        'expectedVersion': expectedVersion,
      },
    );
    final data = _extractMap(jsonDecode(res.body));
    return SafetyRecord.fromJson(data);
  }

  @override
  Future<SafetyRecord> submitSafetyRecord({
    required String recordId,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.safetyRecords}/$recordId/submit',
      body: {'expectedVersion': expectedVersion},
    );
    final data = _extractMap(jsonDecode(res.body));
    return SafetyRecord.fromJson(data);
  }

  @override
  Future<SafetyRecord> resubmitSafetyRecord({
    required String recordId,
    required int expectedVersion,
  }) async {
    final res = await _apiClient.post(
      '${AppUrls.safetyRecords}/$recordId/resubmit',
      body: {'expectedVersion': expectedVersion},
    );
    final data = _extractMap(jsonDecode(res.body));
    return SafetyRecord.fromJson(data);
  }
}
