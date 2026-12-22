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
  final String? safetyRecordId;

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
    this.safetyRecordId,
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
      safetyRecordId: json['safetyRecordId']?.toString(),
    );
  }

  static List<SafetyDocument> listFromSafetyRecordJson(
    Map<String, dynamic> recordJson,
  ) {
    final recordId = (recordJson['id'] ?? '').toString();
    final siteId = recordJson['siteId']?.toString();
    final projectId = recordJson['projectId']?.toString();
    final companyId = (recordJson['companyId'] ?? '').toString();
    final recordDate = recordJson['recordDate'] != null
        ? DateTime.tryParse(recordJson['recordDate'].toString())
        : null;
    final createdAt = recordJson['createdAt'] != null
        ? DateTime.tryParse(recordJson['createdAt'].toString())
        : null;

    final rawDocs = recordJson['documents'];
    if (rawDocs is List<dynamic> && rawDocs.isNotEmpty) {
      final list = <SafetyDocument>[];
      for (final item in rawDocs.whereType<Map<String, dynamic>>()) {
        final docId = (item['documentId'] ?? item['id'] ?? '').toString();
        if (docId.isEmpty) continue;
        final fileName = item['fileName']?.toString();
        list.add(
          SafetyDocument(
            id: docId,
            companyId: companyId,
            siteId: siteId,
            projectId: projectId,
            documentId: docId,
            documentType:
                OrgDocumentType.fromApi(item['documentType']?.toString()),
            title: (item['title'] ?? fileName ?? 'Safety Record Document')
                .toString(),
            issueDate: recordDate,
            createdAt: createdAt,
            fileName: fileName,
            contentType: item['contentType']?.toString(),
            sizeBytes: (item['sizeBytes'] as num?)?.toInt(),
            status: DocumentStatus.fromApi(item['status']?.toString()),
            safetyRecordId: recordId,
          ),
        );
      }
      if (list.isNotEmpty) return list;
    }

    final docIds = (recordJson['documentIds'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    return [
      for (var i = 0; i < docIds.length; i++)
        SafetyDocument(
          id: docIds[i],
          companyId: companyId,
          siteId: siteId,
          projectId: projectId,
          documentId: docIds[i],
          documentType: OrgDocumentType.other,
          title: 'Safety Record Document ${i + 1}',
          issueDate: recordDate,
          createdAt: createdAt,
          safetyRecordId: recordId,
        ),
    ];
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
        safetyRecordId,
      ];
}

enum SafetyRecordCalendarDayStatus {
  accepted('ACCEPTED', 'Accepted', 'A'),
  underReview('UNDER_REVIEW', 'Under Review', 'R'),
  submitted('SUBMITTED', 'Submitted', 'S'),
  returned('RETURNED', 'Returned', 'RT'),
  draft('DRAFT', 'Draft', 'D'),
  missing('MISSING', 'Missing', 'M');

  final String apiValue;
  final String label;
  final String shortCode;

  const SafetyRecordCalendarDayStatus(
    this.apiValue,
    this.label,
    this.shortCode,
  );

  static SafetyRecordCalendarDayStatus? fromApi(String? value) {
    if (value == null || value.isEmpty) return null;
    final upper = value.toUpperCase();
    for (final s in values) {
      if (s.apiValue == upper) return s;
    }
    return null;
  }
}

class SafetyRecordCalendarDay extends Equatable {
  final SafetyRecordCalendarDayStatus? status;
  final String rawStatus;
  final int recordCount;
  final int documentCount;
  final int siteDocumentCount;
  final String? latestRecordId;
  final String? latestSiteDocumentLinkId;

  const SafetyRecordCalendarDay({
    this.status,
    required this.rawStatus,
    this.recordCount = 0,
    this.documentCount = 0,
    this.siteDocumentCount = 0,
    this.latestRecordId,
    this.latestSiteDocumentLinkId,
  });

  factory SafetyRecordCalendarDay.fromJson(Map<String, dynamic> json) {
    final raw = (json['status'] ?? '').toString();
    return SafetyRecordCalendarDay(
      status: SafetyRecordCalendarDayStatus.fromApi(raw),
      rawStatus: raw,
      recordCount: (json['recordCount'] as num?)?.toInt() ?? 0,
      documentCount: (json['documentCount'] as num?)?.toInt() ?? 0,
      siteDocumentCount: (json['siteDocumentCount'] as num?)?.toInt() ?? 0,
      latestRecordId: json['latestRecordId']?.toString(),
      latestSiteDocumentLinkId: json['latestSiteDocumentLinkId']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        status,
        rawStatus,
        recordCount,
        documentCount,
        siteDocumentCount,
        latestRecordId,
        latestSiteDocumentLinkId,
      ];
}

class SafetyRecordCalendarTotals extends Equatable {
  final int submitted;
  final int accepted;
  final int underReview;
  final int returned;
  final int draft;
  final int missing;
  final int documents;

  const SafetyRecordCalendarTotals({
    this.submitted = 0,
    this.accepted = 0,
    this.underReview = 0,
    this.returned = 0,
    this.draft = 0,
    this.missing = 0,
    this.documents = 0,
  });

  factory SafetyRecordCalendarTotals.fromJson(Map<String, dynamic> json) {
    return SafetyRecordCalendarTotals(
      submitted: (json['submitted'] as num?)?.toInt() ?? 0,
      accepted: (json['accepted'] as num?)?.toInt() ?? 0,
      underReview: (json['underReview'] as num?)?.toInt() ?? 0,
      returned: (json['returned'] as num?)?.toInt() ?? 0,
      draft: (json['draft'] as num?)?.toInt() ?? 0,
      missing: (json['missing'] as num?)?.toInt() ?? 0,
      documents: (json['documents'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        submitted,
        accepted,
        underReview,
        returned,
        draft,
        missing,
        documents,
      ];
}

class SafetyRecordCalendarEmployee extends Equatable {
  final String employeeId;
  final String employeeCode;
  final String displayName;
  final String? designation;
  final Map<String, SafetyRecordCalendarDay?> days;
  final SafetyRecordCalendarTotals totals;

  const SafetyRecordCalendarEmployee({
    required this.employeeId,
    required this.employeeCode,
    required this.displayName,
    this.designation,
    this.days = const {},
    this.totals = const SafetyRecordCalendarTotals(),
  });

  factory SafetyRecordCalendarEmployee.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final parsedDays = <String, SafetyRecordCalendarDay?>{};
    if (rawDays is Map<String, dynamic>) {
      for (final entry in rawDays.entries) {
        final key = entry.key.padLeft(2, '0');
        final val = entry.value;
        parsedDays[key] = val is Map<String, dynamic>
            ? SafetyRecordCalendarDay.fromJson(val)
            : null;
      }
    }
    final totalsJson = json['totals'] is Map<String, dynamic>
        ? json['totals'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return SafetyRecordCalendarEmployee(
      employeeId: (json['employeeId'] ?? '').toString(),
      employeeCode: (json['employeeCode'] ?? '').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      designation: json['designation']?.toString(),
      days: parsedDays,
      totals: SafetyRecordCalendarTotals.fromJson(totalsJson),
    );
  }

  @override
  List<Object?> get props => [
        employeeId,
        employeeCode,
        displayName,
        designation,
        days,
        totals,
      ];
}

class SafetyRecordCalendarResponse extends Equatable {
  final String siteId;
  final String month;
  final int daysInMonth;
  final String timezone;
  final List<SafetyRecordCalendarEmployee> items;
  final String? nextCursor;

  const SafetyRecordCalendarResponse({
    required this.siteId,
    required this.month,
    required this.daysInMonth,
    this.timezone = 'Asia/Kolkata',
    this.items = const [],
    this.nextCursor,
  });

  factory SafetyRecordCalendarResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return SafetyRecordCalendarResponse(
      siteId: (json['siteId'] ?? '').toString(),
      month: (json['month'] ?? '').toString(),
      daysInMonth: (json['daysInMonth'] as num?)?.toInt() ?? 30,
      timezone: (json['timezone'] ?? 'Asia/Kolkata').toString(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(SafetyRecordCalendarEmployee.fromJson)
          .toList(),
      nextCursor: json['nextCursor']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        siteId,
        month,
        daysInMonth,
        timezone,
        items,
        nextCursor,
      ];
}
