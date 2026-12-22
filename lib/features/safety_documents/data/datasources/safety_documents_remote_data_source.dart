import 'dart:convert';
import 'dart:typed_data';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';

abstract class SafetyDocumentsRemoteDataSource {
  Future<List<Map<String, String>>> listSites();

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
}
