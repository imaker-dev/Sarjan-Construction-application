import 'dart:typed_data';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';

abstract class SafetyDocumentsRepository {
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
