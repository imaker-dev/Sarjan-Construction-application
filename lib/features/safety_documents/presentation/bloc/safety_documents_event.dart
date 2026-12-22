import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';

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
