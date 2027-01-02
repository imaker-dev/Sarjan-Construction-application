import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';

enum SafetyRecordStatus {
  draft('DRAFT', 'Draft'),
  submitted('SUBMITTED', 'Submitted'),
  underReview('UNDER_REVIEW', 'Under Review'),
  returned('RETURNED', 'Returned'),
  accepted('ACCEPTED', 'Accepted'),
  rejected('REJECTED', 'Rejected'),
  closed('CLOSED', 'Closed');

  final String apiValue;
  final String label;

  const SafetyRecordStatus(this.apiValue, this.label);

  static SafetyRecordStatus fromApi(String? value) {
    final upper = (value ?? '').trim().toUpperCase();
    for (final s in values) {
      if (s.apiValue == upper) return s;
    }
    return SafetyRecordStatus.draft;
  }

  bool get canEdit =>
      this == SafetyRecordStatus.draft || this == SafetyRecordStatus.returned;
}

class SafetyRecordAudience extends Equatable {
  final String mode; // SITE | DEPARTMENT | EMPLOYEES
  final String? departmentId;
  final List<String> employeeIds;

  const SafetyRecordAudience({
    this.mode = 'SITE',
    this.departmentId,
    this.employeeIds = const [],
  });

  factory SafetyRecordAudience.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const SafetyRecordAudience();
    final rawIds = json['employeeIds'];
    final ids = rawIds is List
        ? rawIds.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : const <String>[];
    return SafetyRecordAudience(
      mode: (json['mode'] ?? 'SITE').toString().toUpperCase(),
      departmentId: json['departmentId']?.toString(),
      employeeIds: ids,
    );
  }

  /// Strictly obeys `additionalProperties: false` for `POST /safety/records`.
  Map<String, dynamic> toJson() {
    final normalizedMode = mode.toUpperCase();
    if (normalizedMode == 'DEPARTMENT' &&
        departmentId != null &&
        departmentId!.trim().isNotEmpty) {
      return {
        'mode': 'DEPARTMENT',
        'departmentId': departmentId!.trim(),
      };
    }
    if (normalizedMode == 'EMPLOYEES' && employeeIds.isNotEmpty) {
      return {
        'mode': 'EMPLOYEES',
        'employeeIds': employeeIds
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .take(50)
            .toList(),
      };
    }
    return const {'mode': 'SITE'};
  }

  String get label {
    switch (mode.toUpperCase()) {
      case 'DEPARTMENT':
        return 'Department';
      case 'EMPLOYEES':
        return 'Selected Employees (${employeeIds.length})';
      default:
        return 'Entire Site';
    }
  }

  @override
  List<Object?> get props => [mode, departmentId, employeeIds];
}

class SafetyRecordFieldOption extends Equatable {
  final String value;
  final String label;

  const SafetyRecordFieldOption({required this.value, required this.label});

  factory SafetyRecordFieldOption.fromDynamic(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final v = (raw['value'] ?? raw['key'] ?? raw['id'] ?? raw['label'] ?? '')
          .toString();
      final l = (raw['label'] ?? raw['name'] ?? v).toString();
      return SafetyRecordFieldOption(value: v, label: l);
    }
    final s = raw.toString();
    return SafetyRecordFieldOption(value: s, label: s);
  }

  @override
  List<Object?> get props => [value, label];
}

class SafetyRecordFieldDescriptor extends Equatable {
  final String key;
  final String label;
  final String type; // text, textarea, number, decimal, boolean, select, date
  final bool required;
  final String? placeholder;
  final String? description;
  final List<SafetyRecordFieldOption> options;
  final int? maxLength;
  final num? min;
  final num? max;
  final bool integerOnly;

  const SafetyRecordFieldDescriptor({
    required this.key,
    required this.label,
    required this.type,
    this.required = false,
    this.placeholder,
    this.description,
    this.options = const [],
    this.maxLength,
    this.min,
    this.max,
    this.integerOnly = false,
  });

  static String _normalizeType(String raw) {
    final t = raw.trim().toLowerCase();
    if (t == 'bool' || t == 'boolean' || t == 'checkbox' || t == 'toggle') {
      return 'boolean';
    }
    if (t == 'decimal') return 'decimal';
    if (t == 'number' || t == 'integer' || t == 'int' || t == 'float') {
      return 'number';
    }
    if (t == 'select' ||
        t == 'enum' ||
        t == 'dropdown' ||
        t == 'single_select' ||
        t == 'radio') {
      return 'select';
    }
    if (t == 'textarea' || t == 'long_text' || t == 'multiline') {
      return 'textarea';
    }
    if (t == 'date') return 'date';
    return 'text';
  }

  static String _humanizeKey(String key) {
    final cleaned = key.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    if (cleaned.isEmpty) return key;
    return cleaned
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty
            ? ''
            : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  factory SafetyRecordFieldDescriptor.fromJson(
    Map<String, dynamic> json, {
    String? fallbackKey,
    bool forceRequired = false,
  }) {
    final constraints = json['constraints'] is Map<String, dynamic>
        ? json['constraints'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final key = (json['key'] ?? json['name'] ?? json['id'] ?? fallbackKey ?? '')
        .toString();
    final rawOptions = constraints['options'] ??
        json['options'] ??
        json['enum'] ??
        json['choices'];
    final options = rawOptions is List
        ? rawOptions.map(SafetyRecordFieldOption.fromDynamic).toList()
        : const <SafetyRecordFieldOption>[];
    final rawType = (json['type'] ??
            (options.isNotEmpty ? 'select' : 'text'))
        .toString();
    final maxLength = (constraints['maxLength'] ?? json['maxLength']) is num
        ? ((constraints['maxLength'] ?? json['maxLength']) as num).toInt()
        : null;
    final min = (constraints['min'] ?? json['min']) is num
        ? (constraints['min'] ?? json['min']) as num
        : null;
    final max = (constraints['max'] ?? json['max']) is num
        ? (constraints['max'] ?? json['max']) as num
        : null;
    final integerOnly =
        constraints['integerOnly'] == true || json['integerOnly'] == true;
    final normalizedType = _normalizeType(rawType);
    return SafetyRecordFieldDescriptor(
      key: key,
      label: (json['label'] ?? json['title'] ?? _humanizeKey(key)).toString(),
      type: (normalizedType == 'text' && (maxLength ?? 0) > 300)
          ? 'textarea'
          : normalizedType,
      required: forceRequired ||
          json['required'] == true ||
          json['isRequired'] == true,
      placeholder: json['placeholder']?.toString(),
      description: json['description']?.toString(),
      options: options,
      maxLength: maxLength,
      min: min,
      max: max,
      integerOnly: integerOnly,
    );
  }

  @override
  List<Object?> get props => [
        key,
        label,
        type,
        required,
        placeholder,
        description,
        options,
        maxLength,
        min,
        max,
        integerOnly,
      ];
}

class SafetyRecordType extends Equatable {
  final String id;
  final String key;
  final String name;
  final String? description;
  final String status;
  final int revision;
  final List<SafetyRecordFieldDescriptor> fields;
  final Map<String, dynamic> rawDescriptor;

  const SafetyRecordType({
    required this.id,
    required this.key,
    required this.name,
    this.description,
    this.status = 'ACTIVE',
    this.revision = 1,
    this.fields = const [],
    this.rawDescriptor = const {},
  });

  static List<SafetyRecordFieldDescriptor> _parseFields(
    dynamic descriptor,
  ) {
    if (descriptor == null) return const [];
    if (descriptor is List) {
      return descriptor
          .whereType<Map<String, dynamic>>()
          .map(SafetyRecordFieldDescriptor.fromJson)
          .where((f) => f.key.isNotEmpty)
          .toList();
    }
    if (descriptor is Map<String, dynamic>) {
      // Shape 1: { fields: [...] }
      final fieldsList = descriptor['fields'] ?? descriptor['items'];
      if (fieldsList is List) {
        return fieldsList
            .whereType<Map<String, dynamic>>()
            .map(SafetyRecordFieldDescriptor.fromJson)
            .where((f) => f.key.isNotEmpty)
            .toList();
      }
      // Shape 2: JSON Schema { type: 'object', properties: { ... }, required: [...] }
      final props = descriptor['properties'];
      if (props is Map<String, dynamic>) {
        final requiredKeys = (descriptor['required'] is List
                ? (descriptor['required'] as List)
                    .map((e) => e.toString())
                    .toSet()
                : <String>{});
        return props.entries
            .where((e) => e.value is Map<String, dynamic>)
            .map((e) => SafetyRecordFieldDescriptor.fromJson(
                  e.value as Map<String, dynamic>,
                  fallbackKey: e.key,
                  forceRequired: requiredKeys.contains(e.key),
                ))
            .where((f) => f.key.isNotEmpty)
            .toList();
      }
      // Shape 3: nested schema / descriptor
      if (descriptor['schema'] is Map<String, dynamic>) {
        return _parseFields(descriptor['schema']);
      }
      if (descriptor['valueSchema'] is Map<String, dynamic>) {
        return _parseFields(descriptor['valueSchema']);
      }
    }
    return const [];
  }

  factory SafetyRecordType.fromJson(Map<String, dynamic> json) {
    final descriptorRaw = json['descriptor'] ??
        json['schema'] ??
        json['fieldsDescriptor'] ??
        json['valueSchema'] ??
        json['fields'];
    final rawMap = descriptorRaw is Map<String, dynamic>
        ? descriptorRaw
        : const <String, dynamic>{};
    return SafetyRecordType(
      id: (json['id'] ?? '').toString(),
      key: (json['key'] ?? json['code'] ?? '').toString(),
      name: (json['name'] ?? json['title'] ?? json['key'] ?? 'Record Type')
          .toString(),
      description: json['description']?.toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      revision: (json['revision'] as num?)?.toInt() ??
          (json['currentRevision'] as num?)?.toInt() ??
          (json['version'] as num?)?.toInt() ??
          1,
      fields: _parseFields(descriptorRaw),
      rawDescriptor: rawMap,
    );
  }

  @override
  List<Object?> get props => [
        id,
        key,
        name,
        description,
        status,
        revision,
        fields,
        rawDescriptor,
      ];
}

class SafetyRecord extends Equatable {
  final String id;
  final String companyId;
  final String siteId;
  final String? projectId;
  final String recordTypeId;
  final String? recordTypeKey;
  final String? recordTypeName;
  final int recordTypeRevision;
  final String workDate; // YYYY-MM-DD
  final String timezone;
  final SafetyRecordStatus status;
  final String rawStatus;
  final String? shiftKey;
  final String? reportingDepartmentId;
  final String? reportingDepartmentName;
  final String? contractorId;
  final String? contractorName;
  final String? siteName;
  final String? projectName;
  final String? zone;
  final String? floor;
  final String? workActivity;
  final SafetyRecordAudience audience;
  final Map<String, dynamic> values;
  final List<String> documentIds;
  final List<SafetyDocument> documents;
  final List<String> relatedHazardIds;
  final List<String> relatedInspectionIds;
  final String? submittedByEmployeeId;
  final String? submittedByName;
  final String? returnReason;
  final String? reviewNotes;
  final int version;
  final int latestSubmissionRevision;
  final DateTime? submittedAt;
  final DateTime? reviewedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SafetyRecord({
    required this.id,
    this.companyId = '',
    required this.siteId,
    this.projectId,
    required this.recordTypeId,
    this.recordTypeKey,
    this.recordTypeName,
    this.recordTypeRevision = 1,
    required this.workDate,
    this.timezone = 'Asia/Kolkata',
    this.status = SafetyRecordStatus.draft,
    this.rawStatus = 'DRAFT',
    this.shiftKey,
    this.reportingDepartmentId,
    this.reportingDepartmentName,
    this.contractorId,
    this.contractorName,
    this.siteName,
    this.projectName,
    this.zone,
    this.floor,
    this.workActivity,
    this.audience = const SafetyRecordAudience(),
    this.values = const {},
    this.documentIds = const [],
    this.documents = const [],
    this.relatedHazardIds = const [],
    this.relatedInspectionIds = const [],
    this.submittedByEmployeeId,
    this.submittedByName,
    this.returnReason,
    this.reviewNotes,
    this.version = 0,
    this.latestSubmissionRevision = 0,
    this.submittedAt,
    this.reviewedAt,
    this.createdAt,
    this.updatedAt,
  });

  String get displayTypeName {
    if (recordTypeName != null && recordTypeName!.trim().isNotEmpty) {
      return recordTypeName!.trim();
    }
    if (recordTypeKey != null && recordTypeKey!.trim().isNotEmpty) {
      return recordTypeKey!.trim();
    }
    return 'Safety Record';
  }

  /// Displays `workDate` (`YYYY-MM-DD`) in `DD/MM/YYYY`.
  String get formattedWorkDate {
    final trimmed = workDate.trim();
    final parts = trimmed.split('T').first.split('-');
    if (parts.length == 3) {
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    }
    final dt = DateTime.tryParse(trimmed);
    if (dt != null) {
      final d = dt.day.toString().padLeft(2, '0');
      final m = dt.month.toString().padLeft(2, '0');
      return '$d/$m/${dt.year}';
    }
    return trimmed;
  }

  int get evidenceCount =>
      documents.isNotEmpty ? documents.length : documentIds.length;

  factory SafetyRecord.fromJson(Map<String, dynamic> json) {
    final rtMap = json['recordType'] is Map<String, dynamic>
        ? json['recordType'] as Map<String, dynamic>
        : null;
    final siteMap = json['site'] is Map<String, dynamic>
        ? json['site'] as Map<String, dynamic>
        : null;
    final projectMap = json['project'] is Map<String, dynamic>
        ? json['project'] as Map<String, dynamic>
        : null;
    final deptMap = json['reportingDepartment'] is Map<String, dynamic>
        ? json['reportingDepartment'] as Map<String, dynamic>
        : null;
    final contractorMap = json['contractor'] is Map<String, dynamic>
        ? json['contractor'] as Map<String, dynamic>
        : null;
    final submittedByMap = json['submittedByEmployee'] is Map<String, dynamic>
        ? json['submittedByEmployee'] as Map<String, dynamic>
        : null;

    final rawDocIds = (json['documentIds'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();

    final parsedDocs = SafetyDocument.listFromSafetyRecordJson(json);

    final rawHazards = (json['relatedHazardIds'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();

    final rawInspections =
        (json['relatedInspectionIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList();

    final rawValues = json['values'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['values'] as Map<String, dynamic>)
        : <String, dynamic>{};

    final rawStatus = (json['status'] ?? 'DRAFT').toString().toUpperCase();
    final rawWorkDate =
        (json['workDate'] ?? json['recordDate'] ?? '').toString();
    final cleanWorkDate = rawWorkDate.split('T').first;

    return SafetyRecord(
      id: (json['id'] ?? '').toString(),
      companyId: (json['companyId'] ?? '').toString(),
      siteId: (json['siteId'] ?? siteMap?['id'] ?? '').toString(),
      projectId: (json['projectId'] ?? projectMap?['id'])?.toString(),
      recordTypeId:
          (json['recordTypeId'] ?? rtMap?['id'] ?? '').toString(),
      recordTypeKey: (json['recordTypeKey'] ?? rtMap?['key'])?.toString(),
      recordTypeName: (json['recordTypeName'] ?? rtMap?['name'])?.toString(),
      recordTypeRevision: (json['recordTypeRevision'] as num?)?.toInt() ?? 1,
      workDate: cleanWorkDate,
      timezone: (json['timezone'] ?? 'Asia/Kolkata').toString(),
      status: SafetyRecordStatus.fromApi(rawStatus),
      rawStatus: rawStatus,
      shiftKey: json['shiftKey']?.toString(),
      reportingDepartmentId:
          (json['reportingDepartmentId'] ?? deptMap?['id'])?.toString(),
      reportingDepartmentName: deptMap?['name']?.toString(),
      contractorId: (json['contractorId'] ?? contractorMap?['id'])?.toString(),
      contractorName: contractorMap?['name']?.toString(),
      siteName: siteMap?['name']?.toString(),
      projectName: projectMap?['name']?.toString(),
      zone: json['zone']?.toString(),
      floor: json['floor']?.toString(),
      workActivity: json['workActivity']?.toString(),
      audience: SafetyRecordAudience.fromJson(
        json['audience'] is Map<String, dynamic>
            ? json['audience'] as Map<String, dynamic>
            : null,
      ),
      values: rawValues,
      documentIds: rawDocIds,
      documents: parsedDocs,
      relatedHazardIds: rawHazards,
      relatedInspectionIds: rawInspections,
      submittedByEmployeeId:
          (json['submittedByEmployeeId'] ?? submittedByMap?['id'])?.toString(),
      submittedByName: submittedByMap?['displayName']?.toString(),
      returnReason: json['returnReason']?.toString(),
      reviewNotes: (json['reviewNotes'] ?? json['reviewerNotes'])?.toString(),
      version: (json['version'] as num?)?.toInt() ?? 0,
      latestSubmissionRevision:
          (json['latestSubmissionRevision'] as num?)?.toInt() ?? 0,
      submittedAt: json['submittedAt'] != null
          ? DateTime.tryParse(json['submittedAt'].toString())
          : null,
      reviewedAt: json['reviewedAt'] != null
          ? DateTime.tryParse(json['reviewedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  SafetyRecord copyWith({
    String? recordTypeName,
    String? recordTypeKey,
    List<String>? documentIds,
    List<SafetyDocument>? documents,
    SafetyRecordStatus? status,
    String? rawStatus,
    int? version,
  }) {
    return SafetyRecord(
      id: id,
      companyId: companyId,
      siteId: siteId,
      projectId: projectId,
      recordTypeId: recordTypeId,
      recordTypeKey: recordTypeKey ?? this.recordTypeKey,
      recordTypeName: recordTypeName ?? this.recordTypeName,
      recordTypeRevision: recordTypeRevision,
      workDate: workDate,
      timezone: timezone,
      status: status ?? this.status,
      rawStatus: rawStatus ?? this.rawStatus,
      shiftKey: shiftKey,
      reportingDepartmentId: reportingDepartmentId,
      reportingDepartmentName: reportingDepartmentName,
      contractorId: contractorId,
      contractorName: contractorName,
      siteName: siteName,
      projectName: projectName,
      zone: zone,
      floor: floor,
      workActivity: workActivity,
      audience: audience,
      values: values,
      documentIds: documentIds ?? this.documentIds,
      documents: documents ?? this.documents,
      relatedHazardIds: relatedHazardIds,
      relatedInspectionIds: relatedInspectionIds,
      submittedByEmployeeId: submittedByEmployeeId,
      submittedByName: submittedByName,
      returnReason: returnReason,
      reviewNotes: reviewNotes,
      version: version ?? this.version,
      latestSubmissionRevision: latestSubmissionRevision,
      submittedAt: submittedAt,
      reviewedAt: reviewedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        siteId,
        projectId,
        recordTypeId,
        recordTypeKey,
        recordTypeName,
        recordTypeRevision,
        workDate,
        timezone,
        status,
        rawStatus,
        shiftKey,
        reportingDepartmentId,
        reportingDepartmentName,
        contractorId,
        contractorName,
        siteName,
        projectName,
        zone,
        floor,
        workActivity,
        audience,
        values,
        documentIds,
        documents,
        relatedHazardIds,
        relatedInspectionIds,
        submittedByEmployeeId,
        submittedByName,
        returnReason,
        reviewNotes,
        version,
        latestSubmissionRevision,
        submittedAt,
        reviewedAt,
        createdAt,
        updatedAt,
      ];
}

class SafetyRecordEvent extends Equatable {
  final String id;
  final String eventType;
  final String? fromStatus;
  final String? toStatus;
  final String? note;
  final String? actorName;
  final DateTime? createdAt;

  const SafetyRecordEvent({
    required this.id,
    required this.eventType,
    this.fromStatus,
    this.toStatus,
    this.note,
    this.actorName,
    this.createdAt,
  });

  factory SafetyRecordEvent.fromJson(Map<String, dynamic> json) {
    final actorMap = json['actor'] is Map<String, dynamic>
        ? json['actor'] as Map<String, dynamic>
        : (json['actorEmployee'] is Map<String, dynamic>
            ? json['actorEmployee'] as Map<String, dynamic>
            : null);
    final payload = json['payload'] is Map<String, dynamic>
        ? json['payload'] as Map<String, dynamic>
        : null;
    return SafetyRecordEvent(
      id: (json['id'] ?? '').toString(),
      eventType: (json['eventType'] ?? json['type'] ?? json['action'] ?? 'EVENT')
          .toString(),
      fromStatus: (json['fromStatus'] ?? payload?['fromStatus'])?.toString(),
      toStatus: (json['toStatus'] ?? payload?['toStatus'])?.toString(),
      note: (json['note'] ??
              json['reason'] ??
              json['remarks'] ??
              payload?['reason'] ??
              payload?['note'])
          ?.toString(),
      actorName: (actorMap?['displayName'] ??
              actorMap?['name'] ??
              json['actorName'])
          ?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : (json['occurredAt'] != null
              ? DateTime.tryParse(json['occurredAt'].toString())
              : null),
    );
  }

  String get displayTitle {
    return eventType
        .replaceAll('_', ' ')
        .toLowerCase()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  @override
  List<Object?> get props => [
        id,
        eventType,
        fromStatus,
        toStatus,
        note,
        actorName,
        createdAt,
      ];
}

class SafetyRecordSubmission extends Equatable {
  final String id;
  final int revision;
  final Map<String, dynamic> values;
  final List<String> documentIds;
  final String? notes;
  final String? submittedByName;
  final DateTime? submittedAt;

  const SafetyRecordSubmission({
    required this.id,
    this.revision = 1,
    this.values = const {},
    this.documentIds = const [],
    this.notes,
    this.submittedByName,
    this.submittedAt,
  });

  factory SafetyRecordSubmission.fromJson(Map<String, dynamic> json) {
    final snapshot = json['snapshot'] is Map<String, dynamic>
        ? json['snapshot'] as Map<String, dynamic>
        : null;
    final submittedBy = json['submittedByEmployee'] is Map<String, dynamic>
        ? json['submittedByEmployee'] as Map<String, dynamic>
        : null;
    final rawValues = json['values'] ?? snapshot?['values'];
    final rawDocs = json['documentIds'] ?? snapshot?['documentIds'];
    return SafetyRecordSubmission(
      id: (json['id'] ?? '').toString(),
      revision: (json['revision'] ??
              json['submissionRevision'] ??
              json['version'] ??
              1) is num
          ? ((json['revision'] ??
                  json['submissionRevision'] ??
                  json['version'] ??
                  1) as num)
              .toInt()
          : 1,
      values: rawValues is Map<String, dynamic>
          ? Map<String, dynamic>.from(rawValues)
          : const {},
      documentIds: rawDocs is List
          ? rawDocs.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
          : const [],
      notes: (json['notes'] ?? json['remarks'] ?? snapshot?['notes'])
          ?.toString(),
      submittedByName: submittedBy?['displayName']?.toString(),
      submittedAt: (json['submittedAt'] ?? json['createdAt']) != null
          ? DateTime.tryParse(
              (json['submittedAt'] ?? json['createdAt']).toString(),
            )
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        revision,
        values,
        documentIds,
        notes,
        submittedByName,
        submittedAt,
      ];
}

/// Request body for `POST /api/v1/safety/records` (`additionalProperties: false`).
class CreateSafetyRecordRequest {
  final String siteId;
  final String? recordTypeId;
  final String? recordTypeKey;
  final String workDate; // YYYY-MM-DD
  final String idempotencyKey;
  final String? shiftKey;
  final String? reportingDepartmentId;
  final String? contractorId;
  final String? zone;
  final String? floor;
  final String? workActivity;
  final SafetyRecordAudience? audience;
  final Map<String, dynamic>? values;
  final List<String>? documentIds;
  final List<String>? relatedHazardIds;
  final List<String>? relatedInspectionIds;

  const CreateSafetyRecordRequest({
    required this.siteId,
    this.recordTypeId,
    this.recordTypeKey,
    required this.workDate,
    required this.idempotencyKey,
    this.shiftKey,
    this.reportingDepartmentId,
    this.contractorId,
    this.zone,
    this.floor,
    this.workActivity,
    this.audience,
    this.values,
    this.documentIds,
    this.relatedHazardIds,
    this.relatedInspectionIds,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'siteId': siteId.trim(),
      'workDate': workDate.trim(),
      'idempotencyKey': idempotencyKey.trim().length > 80
          ? idempotencyKey.trim().substring(0, 80)
          : idempotencyKey.trim(),
    };
    if (recordTypeId != null && recordTypeId!.trim().isNotEmpty) {
      map['recordTypeId'] = recordTypeId!.trim();
    } else if (recordTypeKey != null &&
        recordTypeKey!.trim().length >= 2) {
      final key = recordTypeKey!.trim();
      map['recordTypeKey'] = key.length > 80 ? key.substring(0, 80) : key;
    }
    if (shiftKey != null && shiftKey!.trim().isNotEmpty) {
      final shift = shiftKey!.trim();
      map['shiftKey'] = shift.length > 40 ? shift.substring(0, 40) : shift;
    }
    if (reportingDepartmentId != null &&
        reportingDepartmentId!.trim().isNotEmpty) {
      map['reportingDepartmentId'] = reportingDepartmentId!.trim();
    }
    if (contractorId != null && contractorId!.trim().isNotEmpty) {
      map['contractorId'] = contractorId!.trim();
    }
    if (zone != null && zone!.trim().isNotEmpty) {
      final z = zone!.trim();
      map['zone'] = z.length > 120 ? z.substring(0, 120) : z;
    }
    if (floor != null && floor!.trim().isNotEmpty) {
      final f = floor!.trim();
      map['floor'] = f.length > 60 ? f.substring(0, 60) : f;
    }
    if (workActivity != null && workActivity!.trim().isNotEmpty) {
      final a = workActivity!.trim();
      map['workActivity'] = a.length > 200 ? a.substring(0, 200) : a;
    }
    if (audience != null) {
      map['audience'] = audience!.toJson();
    }
    if (values != null && values!.isNotEmpty) {
      map['values'] = values;
    }
    if (documentIds != null && documentIds!.isNotEmpty) {
      map['documentIds'] = documentIds!
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .take(20)
          .toList();
    }
    if (relatedHazardIds != null && relatedHazardIds!.isNotEmpty) {
      map['relatedHazardIds'] = relatedHazardIds!
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .take(20)
          .toList();
    }
    if (relatedInspectionIds != null && relatedInspectionIds!.isNotEmpty) {
      map['relatedInspectionIds'] = relatedInspectionIds!
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .take(20)
          .toList();
    }
    return map;
  }
}

/// Request body for `PATCH /api/v1/safety/records/:id`.
class UpdateSafetyRecordRequest {
  final int expectedVersion;
  final String? workDate;
  final String? shiftKey;
  final String? reportingDepartmentId;
  final String? contractorId;
  final String? zone;
  final String? floor;
  final String? workActivity;
  final SafetyRecordAudience? audience;
  final Map<String, dynamic>? values;
  final List<String>? documentIds;
  final List<String>? relatedHazardIds;
  final List<String>? relatedInspectionIds;

  const UpdateSafetyRecordRequest({
    required this.expectedVersion,
    this.workDate,
    this.shiftKey,
    this.reportingDepartmentId,
    this.contractorId,
    this.zone,
    this.floor,
    this.workActivity,
    this.audience,
    this.values,
    this.documentIds,
    this.relatedHazardIds,
    this.relatedInspectionIds,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'expectedVersion': expectedVersion,
    };
    if (workDate != null && workDate!.trim().isNotEmpty) {
      map['workDate'] = workDate!.trim();
    }
    if (shiftKey != null && shiftKey!.trim().isNotEmpty) {
      final shift = shiftKey!.trim();
      map['shiftKey'] = shift.length > 40 ? shift.substring(0, 40) : shift;
    }
    if (reportingDepartmentId != null &&
        reportingDepartmentId!.trim().isNotEmpty) {
      map['reportingDepartmentId'] = reportingDepartmentId!.trim();
    }
    if (contractorId != null && contractorId!.trim().isNotEmpty) {
      map['contractorId'] = contractorId!.trim();
    }
    if (zone != null && zone!.trim().isNotEmpty) {
      final z = zone!.trim();
      map['zone'] = z.length > 120 ? z.substring(0, 120) : z;
    }
    if (floor != null && floor!.trim().isNotEmpty) {
      final f = floor!.trim();
      map['floor'] = f.length > 60 ? f.substring(0, 60) : f;
    }
    if (workActivity != null && workActivity!.trim().isNotEmpty) {
      final a = workActivity!.trim();
      map['workActivity'] = a.length > 200 ? a.substring(0, 200) : a;
    }
    if (audience != null) {
      map['audience'] = audience!.toJson();
    }
    if (values != null) {
      map['values'] = values;
    }
    if (documentIds != null) {
      map['documentIds'] = documentIds!
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .take(20)
          .toList();
    }
    if (relatedHazardIds != null) {
      map['relatedHazardIds'] = relatedHazardIds!
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .take(20)
          .toList();
    }
    if (relatedInspectionIds != null) {
      map['relatedInspectionIds'] = relatedInspectionIds!
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .take(20)
          .toList();
    }
    return map;
  }
}

class SafetyRecordListResult extends Equatable {
  final List<SafetyRecord> items;
  final String? nextCursor;

  const SafetyRecordListResult({
    this.items = const [],
    this.nextCursor,
  });

  @override
  List<Object?> get props => [items, nextCursor];
}
