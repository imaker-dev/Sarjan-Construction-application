import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';

abstract class SafetyDocumentsEvent extends Equatable {
  const SafetyDocumentsEvent();

  @override
  List<Object?> get props => [];
}

class LoadRegisterDocumentsEvent extends SafetyDocumentsEvent {
  final RegisterScopeType scopeType;
  final String? scopeId;

  const LoadRegisterDocumentsEvent({
    this.scopeType = RegisterScopeType.site,
    this.scopeId,
  });

  @override
  List<Object?> get props => [scopeType, scopeId];
}

class UploadRegisterDocumentEvent extends SafetyDocumentsEvent {
  final RegisterScopeType scopeType;
  final String scopeId;
  final String filePath;
  final String? title;
  final OrgDocumentType documentType;
  final String? documentNumber;
  final DrawingDiscipline? discipline;
  final String? revision;
  final String? issueDate;
  final OrgDocumentLinkStatus linkStatus;

  const UploadRegisterDocumentEvent({
    required this.scopeType,
    required this.scopeId,
    required this.filePath,
    this.title,
    this.documentType = OrgDocumentType.other,
    this.documentNumber,
    this.discipline,
    this.revision,
    this.issueDate,
    this.linkStatus = OrgDocumentLinkStatus.issued,
  });

  @override
  List<Object?> get props => [
        scopeType,
        scopeId,
        filePath,
        title,
        documentType,
        documentNumber,
        discipline,
        revision,
        issueDate,
        linkStatus,
      ];
}

class LinkRegisterDocumentEvent extends SafetyDocumentsEvent {
  final RegisterScopeType scopeType;
  final String scopeId;
  final String documentId;
  final OrgDocumentType documentType;
  final String title;
  final String? documentNumber;
  final DrawingDiscipline? discipline;
  final String? revision;
  final String? issueDate;
  final OrgDocumentLinkStatus linkStatus;

  const LinkRegisterDocumentEvent({
    required this.scopeType,
    required this.scopeId,
    required this.documentId,
    required this.documentType,
    required this.title,
    this.documentNumber,
    this.discipline,
    this.revision,
    this.issueDate,
    this.linkStatus = OrgDocumentLinkStatus.issued,
  });

  @override
  List<Object?> get props => [
        scopeType,
        scopeId,
        documentId,
        documentType,
        title,
        documentNumber,
        discipline,
        revision,
        issueDate,
        linkStatus,
      ];
}

class UpdateRegisterDocumentEvent extends SafetyDocumentsEvent {
  final RegisterScopeType scopeType;
  final String scopeId;
  final String linkId;
  final Map<String, dynamic> payload;

  const UpdateRegisterDocumentEvent({
    required this.scopeType,
    required this.scopeId,
    required this.linkId,
    required this.payload,
  });

  @override
  List<Object?> get props => [scopeType, scopeId, linkId, payload];
}

class ClearSafetyDocumentMessagesEvent extends SafetyDocumentsEvent {
  const ClearSafetyDocumentMessagesEvent();
}

class LoadSafetyRecordsCalendarEvent extends SafetyDocumentsEvent {
  final String siteId;
  final String month;
  final String? recordTypeId;
  final String? employeeId;
  final String? search;
  final String? cursor;
  final int limit;

  const LoadSafetyRecordsCalendarEvent({
    required this.siteId,
    required this.month,
    this.recordTypeId,
    this.employeeId,
    this.search,
    this.cursor,
    this.limit = 50,
  });

  @override
  List<Object?> get props => [
        siteId,
        month,
        recordTypeId,
        employeeId,
        search,
        cursor,
        limit,
      ];
}

class LoadSafetyRecordsEvent extends SafetyDocumentsEvent {
  final String? siteId;
  final String? status;
  final String? workDateFrom;
  final String? workDateTo;
  final bool silent;

  const LoadSafetyRecordsEvent({
    this.siteId,
    this.status,
    this.workDateFrom,
    this.workDateTo,
    this.silent = false,
  });

  @override
  List<Object?> get props => [siteId, status, workDateFrom, workDateTo, silent];
}

class LoadSubmittableRecordTypesEvent extends SafetyDocumentsEvent {
  final String siteId;

  const LoadSubmittableRecordTypesEvent({required this.siteId});

  @override
  List<Object?> get props => [siteId];
}

class CreateSafetyRecordEvent extends SafetyDocumentsEvent {
  final CreateSafetyRecordRequest request;
  final bool submitImmediately;

  const CreateSafetyRecordEvent({
    required this.request,
    this.submitImmediately = false,
  });

  @override
  List<Object?> get props => [request, submitImmediately];
}

class UpdateSafetyRecordEvent extends SafetyDocumentsEvent {
  final String recordId;
  final UpdateSafetyRecordRequest request;
  final bool submitAfterUpdate;
  final bool isResubmit;

  const UpdateSafetyRecordEvent({
    required this.recordId,
    required this.request,
    this.submitAfterUpdate = false,
    this.isResubmit = false,
  });

  @override
  List<Object?> get props => [
        recordId,
        request,
        submitAfterUpdate,
        isResubmit,
      ];
}

class SubmitSafetyRecordEvent extends SafetyDocumentsEvent {
  final String recordId;
  final int expectedVersion;
  final bool isResubmit;

  const SubmitSafetyRecordEvent({
    required this.recordId,
    required this.expectedVersion,
    this.isResubmit = false,
  });

  @override
  List<Object?> get props => [recordId, expectedVersion, isResubmit];
}

class AttachSafetyRecordDocumentsEvent extends SafetyDocumentsEvent {
  final String recordId;
  final List<String> documentIds;
  final int expectedVersion;

  const AttachSafetyRecordDocumentsEvent({
    required this.recordId,
    required this.documentIds,
    required this.expectedVersion,
  });

  @override
  List<Object?> get props => [recordId, documentIds, expectedVersion];
}

class ClearSafetyRecordActionEvent extends SafetyDocumentsEvent {
  const ClearSafetyRecordActionEvent();
}
