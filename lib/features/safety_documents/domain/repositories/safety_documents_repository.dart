import 'dart:typed_data';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';

abstract class SafetyDocumentsRepository {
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
