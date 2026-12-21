import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';

class SafetyDocument extends Equatable {
  final String id;
  final String companyId;
  final String? siteId;
  final String? projectId;
  final String documentId;
  final OrgDocumentType documentType;
  final String title;
  final String? documentNumber;
  final DrawingDiscipline? discipline;
  final String? revision;
  final DateTime? issueDate;
  final OrgDocumentLinkStatus linkStatus;
  final String? attachedByPrincipalId;
  final int version;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? fileName;
  final String? contentType;
  final int? sizeBytes;
  final DocumentStatus? status;

  const SafetyDocument({
    required this.id,
    this.companyId = '',
    this.siteId,
    this.projectId,
    required this.documentId,
    this.documentType = OrgDocumentType.other,
    required this.title,
    this.documentNumber,
    this.discipline,
    this.revision,
    this.issueDate,
    this.linkStatus = OrgDocumentLinkStatus.issued,
    this.attachedByPrincipalId,
    this.version = 0,
    this.createdAt,
    this.updatedAt,
    this.fileName,
    this.contentType,
    this.sizeBytes,
    this.status,
  });

  bool get isPdf {
    final ct = (contentType ?? '').toLowerCase();
    final fn = (fileName ?? title).toLowerCase();
    return ct.contains('pdf') || fn.endsWith('.pdf');
  }

  bool get isImage {
    final ct = (contentType ?? '').toLowerCase();
    final fn = (fileName ?? title).toLowerCase();
    return ct.startsWith('image/') ||
        fn.endsWith('.png') ||
        fn.endsWith('.jpg') ||
        fn.endsWith('.jpeg') ||
        fn.endsWith('.webp');
  }

  bool get isDownloadable => status == null || status!.isAvailable;

  factory SafetyDocument.fromJson(Map<String, dynamic> json) {
    final docMap = json['document'] is Map<String, dynamic>
        ? json['document'] as Map<String, dynamic>
        : null;
    return SafetyDocument(
      id: (json['id'] ?? '').toString(),
      companyId: (json['companyId'] ?? '').toString(),
      siteId: json['siteId']?.toString(),
      projectId: json['projectId']?.toString(),
      documentId: (json['documentId'] ?? docMap?['id'] ?? '').toString(),
      documentType: OrgDocumentType.fromApi(json['documentType']?.toString()),
      title: (json['title'] ?? docMap?['fileName'] ?? 'Untitled Document')
          .toString(),
      documentNumber: json['documentNumber']?.toString(),
      discipline: DrawingDiscipline.fromApi(json['discipline']?.toString()),
      revision: json['revision']?.toString(),
      issueDate: json['issueDate'] != null
          ? DateTime.tryParse(json['issueDate'].toString())
          : null,
      linkStatus:
          OrgDocumentLinkStatus.fromApi(json['linkStatus']?.toString()),
      attachedByPrincipalId: json['attachedByPrincipalId']?.toString(),
      version: (json['version'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
      fileName: (json['fileName'] ?? docMap?['fileName'])?.toString(),
      contentType: (json['contentType'] ?? docMap?['contentType'])?.toString(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ??
          (docMap?['sizeBytes'] as num?)?.toInt(),
      status: DocumentStatus.fromApi(
          (json['status'] ?? docMap?['status'])?.toString()),
    );
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        siteId,
        projectId,
        documentId,
        documentType,
        title,
        documentNumber,
        discipline,
        revision,
        issueDate,
        linkStatus,
        attachedByPrincipalId,
        version,
        createdAt,
        updatedAt,
        fileName,
        contentType,
        sizeBytes,
        status,
      ];
}
