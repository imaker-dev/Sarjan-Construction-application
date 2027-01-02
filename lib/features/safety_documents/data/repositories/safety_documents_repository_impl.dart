import 'dart:typed_data';
import 'package:sarjan_construction/features/safety_documents/data/datasources/safety_documents_remote_data_source.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';

class SafetyDocumentsRepositoryImpl implements SafetyDocumentsRepository {
  final SafetyDocumentsRemoteDataSource _remoteDataSource;

  SafetyDocumentsRepositoryImpl({
    required SafetyDocumentsRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<List<Map<String, String>>> listSites() =>
      _remoteDataSource.listSites();

  @override
  Future<List<Map<String, String>>> listDepartments() =>
      _remoteDataSource.listDepartments();

  @override
  Future<List<Map<String, String>>> listContractors({String? siteId}) =>
      _remoteDataSource.listContractors(siteId: siteId);

  @override
  Future<List<Map<String, String>>> listEmployees({String? siteId}) =>
      _remoteDataSource.listEmployees(siteId: siteId);

  @override
  Future<List<SafetyRecordType>> listSubmittableRecordTypes({
    required String siteId,
  }) =>
      _remoteDataSource.listSubmittableRecordTypes(siteId: siteId);

  @override
  Future<SafetyRecordType> getRecordTypeDetail(String recordTypeId) =>
      _remoteDataSource.getRecordTypeDetail(recordTypeId);

  @override
  Future<SafetyRecordListResult> listSafetyRecords({
    String? siteId,
    String? status,
    String? workDateFrom,
    String? workDateTo,
    String? recordTypeId,
    String? cursor,
    int limit = 50,
  }) =>
      _remoteDataSource.listSafetyRecords(
        siteId: siteId,
        status: status,
        workDateFrom: workDateFrom,
        workDateTo: workDateTo,
        recordTypeId: recordTypeId,
        cursor: cursor,
        limit: limit,
      );

  @override
  Future<SafetyRecord> getSafetyRecordDetail(String recordId) =>
      _remoteDataSource.getSafetyRecordDetail(recordId);

  @override
  Future<List<SafetyRecordEvent>> getSafetyRecordEvents(String recordId) =>
      _remoteDataSource.getSafetyRecordEvents(recordId);

  @override
  Future<List<SafetyRecordSubmission>> getSafetyRecordSubmissions(
    String recordId,
  ) =>
      _remoteDataSource.getSafetyRecordSubmissions(recordId);

  @override
  Future<SafetyRecord> createSafetyRecord(CreateSafetyRecordRequest request) =>
      _remoteDataSource.createSafetyRecord(request);

  @override
  Future<SafetyRecord> updateSafetyRecord({
    required String recordId,
    required UpdateSafetyRecordRequest request,
  }) =>
      _remoteDataSource.updateSafetyRecord(
        recordId: recordId,
        request: request,
      );

  @override
  Future<SafetyRecord> attachSafetyRecordDocuments({
    required String recordId,
    required List<String> documentIds,
    required int expectedVersion,
  }) =>
      _remoteDataSource.attachSafetyRecordDocuments(
        recordId: recordId,
        documentIds: documentIds,
        expectedVersion: expectedVersion,
      );

  @override
  Future<SafetyRecord> submitSafetyRecord({
    required String recordId,
    required int expectedVersion,
  }) =>
      _remoteDataSource.submitSafetyRecord(
        recordId: recordId,
        expectedVersion: expectedVersion,
      );

  @override
  Future<SafetyRecord> resubmitSafetyRecord({
    required String recordId,
    required int expectedVersion,
  }) =>
      _remoteDataSource.resubmitSafetyRecord(
        recordId: recordId,
        expectedVersion: expectedVersion,
      );

  @override
  Future<List<SafetyDocument>> listRegisterDocuments({
    required RegisterScopeType scopeType,
    required String scopeId,
  }) =>
      _remoteDataSource.listRegisterDocuments(
        scopeType: scopeType,
        scopeId: scopeId,
      );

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
  }) =>
      _remoteDataSource.uploadRegisterDocument(
        scopeType: scopeType,
        scopeId: scopeId,
        filePath: filePath,
        title: title,
        documentType: documentType,
        documentNumber: documentNumber,
        discipline: discipline,
        revision: revision,
        issueDate: issueDate,
        linkStatus: linkStatus,
      );

  @override
  Future<Uint8List> downloadRegisterDocumentBytes({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String linkId,
    String disposition = 'inline',
  }) =>
      _remoteDataSource.downloadRegisterDocumentBytes(
        scopeType: scopeType,
        scopeId: scopeId,
        linkId: linkId,
        disposition: disposition,
      );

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
  }) =>
      _remoteDataSource.linkRegisterDocument(
        scopeType: scopeType,
        scopeId: scopeId,
        documentId: documentId,
        documentType: documentType,
        title: title,
        documentNumber: documentNumber,
        discipline: discipline,
        revision: revision,
        issueDate: issueDate,
        linkStatus: linkStatus,
      );

  @override
  Future<SafetyDocument> updateRegisterDocument({
    required RegisterScopeType scopeType,
    required String scopeId,
    required String linkId,
    required Map<String, dynamic> payload,
  }) =>
      _remoteDataSource.updateRegisterDocument(
        scopeType: scopeType,
        scopeId: scopeId,
        linkId: linkId,
        payload: payload,
      );

  @override
  Future<SafetyRecordCalendarResponse> getSafetyRecordsCalendar({
    required String siteId,
    required String month,
    String? recordTypeId,
    String? employeeId,
    String? search,
    String? cursor,
    int limit = 50,
  }) =>
      _remoteDataSource.getSafetyRecordsCalendar(
        siteId: siteId,
        month: month,
        recordTypeId: recordTypeId,
        employeeId: employeeId,
        search: search,
        cursor: cursor,
        limit: limit,
      );

  @override
  Future<List<SafetyDocument>> getSafetyRecordDocuments(String recordId) =>
      _remoteDataSource.getSafetyRecordDocuments(recordId);

  @override
  Future<Uint8List> downloadSafetyRecordDocumentBytes({
    required String recordId,
    required String documentId,
  }) =>
      _remoteDataSource.downloadSafetyRecordDocumentBytes(
        recordId: recordId,
        documentId: documentId,
      );
}
