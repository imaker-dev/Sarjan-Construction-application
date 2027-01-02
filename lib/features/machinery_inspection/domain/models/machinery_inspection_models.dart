import 'package:equatable/equatable.dart';

class InspectionMachineSummary extends Equatable {
  final String id;
  final String code;
  final String name;
  final String? categoryName;
  final String? subcategory;
  final String? primaryPhotoDocumentId;
  final String? primaryPhotoUrl;
  final List<String> photoUrls;
  final String? status;
  final String? manufacturer;
  final String? model;
  final int? manufacturingYear;
  final String? serialNumber;
  final String? registrationNumber;
  final String? engineNumber;
  final String? chassisNumber;
  final String? ownershipType;
  final String? energyType;
  final String? initialCondition;
  final String? capacityValue;
  final String? capacityUnit;
  final String? ratedPowerValue;
  final String? ratedPowerUnit;
  final String? tankCapacityLitres;
  final bool? hasHourMeter;
  final bool? hasOdometer;
  final String? initialHourMeterReading;
  final String? initialOdometerReading;
  final DateTime? readingAt;
  final DateTime? receivedAt;
  final String? receiptSource;
  final String? registerState;
  final String? observedDamage;
  final String? conditionRemarks;
  final String? description;
  final String? workArea;
  final String? zone;
  final String? storageLocation;
  final String? siteId;

  const InspectionMachineSummary({
    required this.id,
    required this.code,
    required this.name,
    this.categoryName,
    this.subcategory,
    this.primaryPhotoDocumentId,
    this.primaryPhotoUrl,
    this.photoUrls = const [],
    this.status,
    this.manufacturer,
    this.model,
    this.manufacturingYear,
    this.serialNumber,
    this.registrationNumber,
    this.engineNumber,
    this.chassisNumber,
    this.ownershipType,
    this.energyType,
    this.initialCondition,
    this.capacityValue,
    this.capacityUnit,
    this.ratedPowerValue,
    this.ratedPowerUnit,
    this.tankCapacityLitres,
    this.hasHourMeter,
    this.hasOdometer,
    this.initialHourMeterReading,
    this.initialOdometerReading,
    this.readingAt,
    this.receivedAt,
    this.receiptSource,
    this.registerState,
    this.observedDamage,
    this.conditionRemarks,
    this.description,
    this.workArea,
    this.zone,
    this.storageLocation,
    this.siteId,
  });

  factory InspectionMachineSummary.fromJson(Map<String, dynamic> json) {
    final category = json['category'] is Map<String, dynamic>
        ? json['category'] as Map<String, dynamic>
        : null;
    final photoUrls = (json['photoUrls'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final rawPrimaryUrl = json['primaryPhotoUrl']?.toString();
    return InspectionMachineSummary(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      categoryName: (json['categoryName'] ?? category?['name'])?.toString(),
      subcategory: json['subcategory']?.toString(),
      primaryPhotoDocumentId: json['primaryPhotoDocumentId']?.toString(),
      primaryPhotoUrl: (rawPrimaryUrl != null && rawPrimaryUrl.isNotEmpty)
          ? rawPrimaryUrl
          : (photoUrls.isNotEmpty ? photoUrls.first : null),
      photoUrls: photoUrls,
      status: json['status']?.toString(),
      manufacturer: json['manufacturer']?.toString(),
      model: json['model']?.toString(),
      manufacturingYear: (json['manufacturingYear'] as num?)?.toInt(),
      serialNumber: json['serialNumber']?.toString(),
      registrationNumber: json['registrationNumber']?.toString(),
      engineNumber: json['engineNumber']?.toString(),
      chassisNumber: json['chassisNumber']?.toString(),
      ownershipType: json['ownershipType']?.toString(),
      energyType: json['energyType']?.toString(),
      initialCondition: json['initialCondition']?.toString(),
      capacityValue: json['capacityValue']?.toString(),
      capacityUnit: json['capacityUnit']?.toString(),
      ratedPowerValue: json['ratedPowerValue']?.toString(),
      ratedPowerUnit: json['ratedPowerUnit']?.toString(),
      tankCapacityLitres: json['tankCapacityLitres']?.toString(),
      hasHourMeter: json['hasHourMeter'] as bool?,
      hasOdometer: json['hasOdometer'] as bool?,
      initialHourMeterReading: json['initialHourMeterReading']?.toString(),
      initialOdometerReading: json['initialOdometerReading']?.toString(),
      readingAt: json['readingAt'] != null
          ? DateTime.tryParse(json['readingAt'].toString())
          : null,
      receivedAt: json['receivedAt'] != null
          ? DateTime.tryParse(json['receivedAt'].toString())
          : null,
      receiptSource: json['receiptSource']?.toString(),
      registerState: json['registerState']?.toString(),
      observedDamage: json['observedDamage']?.toString(),
      conditionRemarks: json['conditionRemarks']?.toString(),
      description: json['description']?.toString(),
      workArea: json['workArea']?.toString(),
      zone: json['zone']?.toString(),
      storageLocation: json['storageLocation']?.toString(),
      siteId: json['siteId']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    categoryName,
    subcategory,
    primaryPhotoDocumentId,
    primaryPhotoUrl,
    photoUrls,
    status,
    manufacturer,
    model,
    manufacturingYear,
    serialNumber,
    registrationNumber,
    engineNumber,
    chassisNumber,
    ownershipType,
    energyType,
    initialCondition,
    capacityValue,
    capacityUnit,
    ratedPowerValue,
    ratedPowerUnit,
    tankCapacityLitres,
    hasHourMeter,
    hasOdometer,
    initialHourMeterReading,
    initialOdometerReading,
    readingAt,
    receivedAt,
    receiptSource,
    registerState,
    observedDamage,
    conditionRemarks,
    description,
    workArea,
    zone,
    storageLocation,
    siteId,
  ];
}

class InspectionTaskItem extends Equatable {
  final String id;
  final int version;
  final String status;
  final String purpose;
  final String origin;
  final String assignmentMode;
  final InspectionMachineSummary machine;
  final String? siteId;
  final String? siteName;
  final String? storageLocation;
  final String? backingDepartmentName;
  final String? assignedDepartmentId;
  final String? assignedDepartmentName;
  final String? leadName;
  final String? callerRole;
  final DateTime? dueAt;
  final DateTime? deadlineAt;
  final bool overdue;
  final String? reportId;
  final String? reportCode;
  final String? reportStatus;
  final String? configurationGap;
  final int activeHoldCount;
  final List<String> allowedActions;
  final String? instructions;
  final List<String> supportingDocumentIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const InspectionTaskItem({
    required this.id,
    required this.version,
    required this.status,
    required this.purpose,
    this.origin = '',
    this.assignmentMode = '',
    required this.machine,
    this.siteId,
    this.siteName,
    this.storageLocation,
    this.backingDepartmentName,
    this.assignedDepartmentId,
    this.assignedDepartmentName,
    this.leadName,
    this.callerRole,
    this.dueAt,
    this.deadlineAt,
    this.overdue = false,
    this.reportId,
    this.reportCode,
    this.reportStatus,
    this.configurationGap,
    this.activeHoldCount = 0,
    this.allowedActions = const [],
    this.instructions,
    this.supportingDocumentIds = const [],
    this.createdAt,
    this.updatedAt,
  });

  bool get isOpen => status == 'OPEN' || status == 'ESCALATED_UNASSIGNED';
  bool get isReturned => status == 'RETURNED';
  bool get isInProgress => status == 'IN_PROGRESS';
  bool get isAssigned => status == 'ASSIGNED';
  bool get canClaim =>
      allowedActions.contains('CLAIM') ||
      (isOpen && assignedDepartmentId != null);

  InspectionTaskItem withDetailsFallback(InspectionTaskItem fallback) {
    final useFallbackMachine =
        machine.primaryPhotoUrl == null &&
        machine.name == 'Machine' &&
        machine.code.isEmpty;
    return InspectionTaskItem(
      id: id.isNotEmpty ? id : fallback.id,
      version: version,
      status: status.isNotEmpty ? status : fallback.status,
      purpose: purpose.isNotEmpty ? purpose : fallback.purpose,
      origin: origin.isNotEmpty ? origin : fallback.origin,
      assignmentMode: assignmentMode.isNotEmpty
          ? assignmentMode
          : fallback.assignmentMode,
      machine: useFallbackMachine ? fallback.machine : machine,
      siteId: siteId ?? fallback.siteId,
      siteName: siteName ?? fallback.siteName,
      storageLocation: storageLocation ?? fallback.storageLocation,
      backingDepartmentName:
          backingDepartmentName ?? fallback.backingDepartmentName,
      assignedDepartmentId:
          assignedDepartmentId ?? fallback.assignedDepartmentId,
      assignedDepartmentName:
          assignedDepartmentName ?? fallback.assignedDepartmentName,
      leadName: leadName ?? fallback.leadName,
      callerRole: callerRole ?? fallback.callerRole,
      dueAt: dueAt ?? fallback.dueAt,
      deadlineAt: deadlineAt ?? fallback.deadlineAt,
      overdue: overdue || fallback.overdue,
      reportId: reportId ?? fallback.reportId,
      reportCode: reportCode ?? fallback.reportCode,
      reportStatus: reportStatus ?? fallback.reportStatus,
      configurationGap: configurationGap ?? fallback.configurationGap,
      activeHoldCount: activeHoldCount,
      allowedActions: allowedActions.isNotEmpty
          ? allowedActions
          : fallback.allowedActions,
      instructions: instructions ?? fallback.instructions,
      supportingDocumentIds: supportingDocumentIds.isNotEmpty
          ? supportingDocumentIds
          : fallback.supportingDocumentIds,
      createdAt: createdAt ?? fallback.createdAt,
      updatedAt: updatedAt ?? fallback.updatedAt,
    );
  }

  factory InspectionTaskItem.fromJson(Map<String, dynamic> json) {
    final item = json['item'] is Map<String, dynamic>
        ? json['item'] as Map<String, dynamic>
        : json;

    final machineMap = item['machine'] is Map<String, dynamic>
        ? item['machine'] as Map<String, dynamic>
        : <String, dynamic>{
            'id': item['machineId'] ?? '',
            'code': item['machineCode'] ?? '',
            'name': item['machineName'] ?? 'Machine',
          };
    final siteMap = item['site'] is Map<String, dynamic>
        ? item['site'] as Map<String, dynamic>
        : null;
    final backingDept = item['backingDepartment'] is Map<String, dynamic>
        ? item['backingDepartment'] as Map<String, dynamic>
        : null;
    final assignedDept = item['assignedDepartment'] is Map<String, dynamic>
        ? item['assignedDepartment'] as Map<String, dynamic>
        : null;
    final leadMap = item['lead'] is Map<String, dynamic>
        ? item['lead'] as Map<String, dynamic>
        : null;
    final reportMap = item['report'] is Map<String, dynamic>
        ? item['report'] as Map<String, dynamic>
        : null;

    return InspectionTaskItem(
      id: (item['id'] ?? json['id'] ?? '').toString(),
      version:
          (item['version'] as num?)?.toInt() ??
          (json['version'] as num?)?.toInt() ??
          0,
      status: (item['status'] ?? json['status'] ?? 'OPEN').toString(),
      purpose: (item['purpose'] ?? json['purpose'] ?? 'PERIODIC').toString(),
      origin: (item['origin'] ?? json['origin'] ?? '').toString(),
      assignmentMode: (item['assignmentMode'] ?? json['assignmentMode'] ?? '')
          .toString(),
      machine: InspectionMachineSummary.fromJson(machineMap),
      siteId: (siteMap?['id'] ?? item['siteId'] ?? json['siteId'])?.toString(),
      siteName: siteMap?['name']?.toString(),
      storageLocation: item['storageLocation']?.toString(),
      backingDepartmentName: backingDept?['name']?.toString(),
      assignedDepartmentId:
          (assignedDept?['id'] ?? json['assignedDepartmentId'])?.toString(),
      assignedDepartmentName: assignedDept?['name']?.toString(),
      leadName: leadMap?['displayName']?.toString(),
      callerRole: item['callerRole']?.toString(),
      dueAt: item['dueAt'] != null
          ? DateTime.tryParse(item['dueAt'].toString())
          : null,
      deadlineAt: item['deadlineAt'] != null
          ? DateTime.tryParse(item['deadlineAt'].toString())
          : null,
      overdue: item['overdue'] == true,
      reportId: (reportMap?['id'] ?? item['reportId'] ?? json['reportId'])
          ?.toString(),
      reportCode: reportMap?['code']?.toString(),
      reportStatus: reportMap?['status']?.toString(),
      configurationGap: item['configurationGap']?.toString(),
      activeHoldCount: (item['activeHoldCount'] as num?)?.toInt() ?? 0,
      allowedActions: (item['allowedActions'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      instructions: (json['instructions'] ?? item['instructions'])?.toString(),
      supportingDocumentIds:
          ((json['supportingDocumentIds'] ?? item['supportingDocumentIds'])
                      as List<dynamic>? ??
                  const [])
              .map((e) => e.toString())
              .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    version,
    status,
    purpose,
    origin,
    assignmentMode,
    machine,
    siteId,
    siteName,
    storageLocation,
    backingDepartmentName,
    assignedDepartmentId,
    assignedDepartmentName,
    leadName,
    callerRole,
    dueAt,
    deadlineAt,
    overdue,
    reportId,
    reportCode,
    reportStatus,
    configurationGap,
    activeHoldCount,
    allowedActions,
    instructions,
    supportingDocumentIds,
    createdAt,
    updatedAt,
  ];
}

class ChecklistQuestionItem extends Equatable {
  final String key;
  final String section;
  final String check;
  final String responseType;
  final bool requiredField;
  final bool naAllowed;
  final String severity;
  final String holdEffect;
  final bool failRequiresRemarks;
  final int failRequiresPhotoCount;
  bool get failRequiresPhotos => failRequiresPhotoCount > 0;
  final List<String> choices;
  final String? measurementUnit;
  final String? competency;
  final String? legalStanding;
  final String? originScopeLevel;
  final String? originTemplateKey;
  final int? originRevision;
  final String? applicabilityState;
  final String? applicabilityReason;

  const ChecklistQuestionItem({
    required this.key,
    required this.section,
    required this.check,
    this.responseType = 'PASS_FAIL',
    this.requiredField = true,
    this.naAllowed = false,
    this.severity = 'MAJOR',
    this.holdEffect = 'NONE',
    this.failRequiresRemarks = false,
    this.failRequiresPhotoCount = 0,
    this.choices = const [],
    this.measurementUnit,
    this.competency,
    this.legalStanding,
    this.originScopeLevel,
    this.originTemplateKey,
    this.originRevision,
    this.applicabilityState,
    this.applicabilityReason,
  });

  factory ChecklistQuestionItem.fromJson(Map<String, dynamic> json) {
    final raw = json['item'] is Map<String, dynamic>
        ? json['item'] as Map<String, dynamic>
        : json;
    final failReq = raw['failRequires'] is Map<String, dynamic>
        ? raw['failRequires'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return ChecklistQuestionItem(
      key: (raw['key'] ?? '').toString(),
      section: (raw['section'] ?? 'General').toString(),
      check:
          (raw['check'] ??
                  raw['description'] ??
                  raw['label'] ??
                  raw['key'] ??
                  '')
              .toString(),
      responseType: (raw['responseType'] ?? 'PASS_FAIL').toString(),
      requiredField: raw['required'] != false,
      naAllowed: raw['naAllowed'] == true,
      severity: (raw['severity'] ?? 'MAJOR').toString(),
      holdEffect: (raw['holdEffect'] ?? 'NONE').toString(),
      failRequiresRemarks: failReq['remarks'] == true,
      failRequiresPhotoCount: failReq['photos'] is num
          ? (failReq['photos'] as num).toInt()
          : (failReq['photos'] == true ? 1 : 0),
      choices: (raw['choices'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      measurementUnit: (raw['measurementUnit'] ?? raw['unit'])?.toString(),
      competency: raw['competency']?.toString(),
      legalStanding: raw['legalStanding']?.toString(),
      originScopeLevel: json['originScopeLevel']?.toString(),
      originTemplateKey: json['originTemplateKey']?.toString(),
      originRevision: (json['originRevision'] as num?)?.toInt(),
      applicabilityState: json['applicabilityState']?.toString(),
      applicabilityReason: json['applicabilityReason']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
    key,
    section,
    check,
    responseType,
    requiredField,
    naAllowed,
    severity,
    holdEffect,
    failRequiresRemarks,
    failRequiresPhotoCount,
    choices,
    measurementUnit,
    competency,
    legalStanding,
    originScopeLevel,
    originTemplateKey,
    originRevision,
    applicabilityState,
    applicabilityReason,
  ];
}

enum ChecklistAnswerStatus {
  pass('PASS'),
  fail('FAIL'),
  attention('ATTENTION'),
  notApplicable('NOT_APPLICABLE'),
  pending('PENDING');

  final String apiValue;
  const ChecklistAnswerStatus(this.apiValue);

  static ChecklistAnswerStatus fromApi(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    for (final e in values) {
      if (e.apiValue == normalized) return e;
    }
    return ChecklistAnswerStatus.pending;
  }
}

enum FuelObservationMethod {
  litres('LITRES'),
  percentage('PERCENTAGE'),
  gaugeObservation('GAUGE_OBSERVATION'),
  unknown('UNKNOWN'),
  notApplicable('NOT_APPLICABLE');

  final String apiValue;
  const FuelObservationMethod(this.apiValue);

  static FuelObservationMethod fromApi(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    for (final e in values) {
      if (e.apiValue == normalized) return e;
    }
    return FuelObservationMethod.notApplicable;
  }
}

enum GeneralConditionRating {
  good('GOOD'),
  fair('FAIR'),
  poor('POOR');

  final String apiValue;
  const GeneralConditionRating(this.apiValue);

  static GeneralConditionRating fromApi(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    for (final e in values) {
      if (e.apiValue == normalized) return e;
    }
    return GeneralConditionRating.good;
  }
}

enum DamageObservationSeverity {
  low('LOW'),
  medium('MEDIUM'),
  high('HIGH'),
  critical('CRITICAL');

  final String apiValue;
  const DamageObservationSeverity(this.apiValue);

  static DamageObservationSeverity fromApi(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    for (final e in values) {
      if (e.apiValue == normalized) return e;
    }
    return DamageObservationSeverity.medium;
  }
}

enum DocumentFindingStatus {
  presentValid('PRESENT_VALID'),
  presentExpired('PRESENT_EXPIRED'),
  missing('MISSING'),
  notChecked('NOT_CHECKED');

  final String apiValue;
  const DocumentFindingStatus(this.apiValue);

  static DocumentFindingStatus fromApi(String? value) {
    final normalized = (value ?? '').trim().toUpperCase();
    for (final e in values) {
      if (e.apiValue == normalized) return e;
    }
    return DocumentFindingStatus.presentValid;
  }
}

class ChecklistAnswerDraft {
  String itemKey;
  ChecklistAnswerStatus answer;
  String? measurementValue;
  String? measurementUnit;
  String? text;
  String? choice;
  String? remarks;
  String? naExplanation;
  List<String> photoDocumentIds;

  ChecklistAnswerDraft({
    required this.itemKey,
    this.answer = ChecklistAnswerStatus.pending,
    this.measurementValue,
    this.measurementUnit,
    this.text,
    this.choice,
    this.remarks,
    this.naExplanation,
    List<String>? photoDocumentIds,
  }) : photoDocumentIds = photoDocumentIds ?? [];

  factory ChecklistAnswerDraft.fromJson(Map<String, dynamic> json) {
    return ChecklistAnswerDraft(
      itemKey: (json['itemKey'] ?? '').toString(),
      answer: ChecklistAnswerStatus.fromApi(json['answer']?.toString()),
      measurementValue: json['measurementValue']?.toString(),
      measurementUnit: json['measurementUnit']?.toString(),
      text: json['text']?.toString(),
      choice: json['choice']?.toString(),
      remarks: json['remarks']?.toString(),
      naExplanation: json['naExplanation']?.toString(),
      photoDocumentIds: (json['photoDocumentIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'itemKey': itemKey,
    'answer': answer.apiValue,
    if (measurementValue != null && measurementValue!.trim().isNotEmpty)
      'measurementValue': measurementValue!.trim(),
    if (measurementUnit != null && measurementUnit!.trim().isNotEmpty)
      'measurementUnit': measurementUnit!.trim(),
    if (text != null && text!.trim().isNotEmpty) 'text': text!.trim(),
    if (choice != null && choice!.trim().isNotEmpty) 'choice': choice!.trim(),
    if (remarks != null && remarks!.trim().isNotEmpty)
      'remarks': remarks!.trim(),
    if (naExplanation != null && naExplanation!.trim().isNotEmpty)
      'naExplanation': naExplanation!.trim(),
    if (photoDocumentIds.isNotEmpty) 'photoDocumentIds': photoDocumentIds,
    'capturedAt': DateTime.now().toUtc().toIso8601String(),
  };
}

class FuelObservationDraft {
  FuelObservationMethod method;
  String? litres;
  String? percentage;
  String? gaugeText;
  String? tankCapacityLitres;
  bool capacityVerified;
  String? methodNote;

  FuelObservationDraft({
    this.method = FuelObservationMethod.notApplicable,
    this.litres,
    this.percentage,
    this.gaugeText,
    this.tankCapacityLitres,
    this.capacityVerified = false,
    this.methodNote,
  });

  factory FuelObservationDraft.fromJson(Map<String, dynamic> json) {
    return FuelObservationDraft(
      method: FuelObservationMethod.fromApi(json['method']?.toString()),
      litres: json['litres']?.toString(),
      percentage: json['percentage']?.toString(),
      gaugeText: json['gaugeText']?.toString(),
      tankCapacityLitres: json['tankCapacityLitres']?.toString(),
      capacityVerified: json['capacityVerified'] == true,
      methodNote: json['methodNote']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'method': method.apiValue,
    if (method == FuelObservationMethod.litres &&
        litres != null &&
        litres!.trim().isNotEmpty)
      'litres': litres!.trim(),
    if (method == FuelObservationMethod.percentage &&
        percentage != null &&
        percentage!.trim().isNotEmpty)
      'percentage': percentage!.trim(),
    if (method == FuelObservationMethod.gaugeObservation &&
        gaugeText != null &&
        gaugeText!.trim().isNotEmpty)
      'gaugeText': gaugeText!.trim(),
    if ((method == FuelObservationMethod.litres ||
            method == FuelObservationMethod.percentage ||
            method == FuelObservationMethod.gaugeObservation) &&
        tankCapacityLitres != null &&
        tankCapacityLitres!.trim().isNotEmpty) ...{
      'tankCapacityLitres': tankCapacityLitres!.trim(),
      'capacityVerified': capacityVerified,
    },
    if (methodNote != null && methodNote!.trim().isNotEmpty)
      'methodNote': methodNote!.trim(),
  };
}

class InitialReceiptAccessoryDraft {
  final String item;
  final bool present;
  final String? notes;

  const InitialReceiptAccessoryDraft({
    required this.item,
    this.present = true,
    this.notes,
  });

  factory InitialReceiptAccessoryDraft.fromJson(Map<String, dynamic> json) {
    return InitialReceiptAccessoryDraft(
      item: (json['item'] ?? '').toString(),
      present: json['present'] as bool? ?? true,
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'item': item.trim(),
    'present': present,
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
  };
}

class InitialReceiptDraft {
  String? handoverAt;
  String? handoverByName;
  String? receivedByEmployeeId;
  List<String> arrivalPhotoDocumentIds;
  List<String> identityPlatePhotoDocumentIds;
  String? existingDamageNotes;
  List<String> existingDamagePhotoDocumentIds;
  String? startingHourMeter;
  String? startingOdometer;
  List<InitialReceiptAccessoryDraft> accessories;
  String? discrepancies;
  List<String> acknowledgementDocumentIds;

  InitialReceiptDraft({
    this.handoverAt,
    this.handoverByName,
    this.receivedByEmployeeId,
    List<String>? arrivalPhotoDocumentIds,
    List<String>? identityPlatePhotoDocumentIds,
    this.existingDamageNotes,
    List<String>? existingDamagePhotoDocumentIds,
    this.startingHourMeter,
    this.startingOdometer,
    List<InitialReceiptAccessoryDraft>? accessories,
    this.discrepancies,
    List<String>? acknowledgementDocumentIds,
  }) : arrivalPhotoDocumentIds = arrivalPhotoDocumentIds ?? [],
       identityPlatePhotoDocumentIds = identityPlatePhotoDocumentIds ?? [],
       existingDamagePhotoDocumentIds = existingDamagePhotoDocumentIds ?? [],
       accessories = accessories ?? [],
       acknowledgementDocumentIds = acknowledgementDocumentIds ?? [];

  factory InitialReceiptDraft.fromJson(Map<String, dynamic> json) {
    return InitialReceiptDraft(
      handoverAt: json['handoverAt']?.toString(),
      handoverByName: json['handoverByName']?.toString(),
      receivedByEmployeeId: json['receivedByEmployeeId']?.toString(),
      arrivalPhotoDocumentIds:
          (json['arrivalPhotoDocumentIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      identityPlatePhotoDocumentIds:
          (json['identityPlatePhotoDocumentIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      existingDamageNotes: json['existingDamageNotes']?.toString(),
      existingDamagePhotoDocumentIds:
          (json['existingDamagePhotoDocumentIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      startingHourMeter: json['startingHourMeter']?.toString(),
      startingOdometer: json['startingOdometer']?.toString(),
      accessories: (json['accessories'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(InitialReceiptAccessoryDraft.fromJson)
          .toList(),
      discrepancies: json['discrepancies']?.toString(),
      acknowledgementDocumentIds:
          (json['acknowledgementDocumentIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'handoverAt': (handoverAt != null && handoverAt!.trim().isNotEmpty)
        ? handoverAt!.trim()
        : DateTime.now().toUtc().toIso8601String(),
    if (handoverByName != null && handoverByName!.trim().isNotEmpty)
      'handoverByName': handoverByName!.trim(),
    if (receivedByEmployeeId != null && receivedByEmployeeId!.trim().isNotEmpty)
      'receivedByEmployeeId': receivedByEmployeeId!.trim(),
    if (arrivalPhotoDocumentIds.isNotEmpty)
      'arrivalPhotoDocumentIds': arrivalPhotoDocumentIds,
    if (identityPlatePhotoDocumentIds.isNotEmpty)
      'identityPlatePhotoDocumentIds': identityPlatePhotoDocumentIds,
    if (existingDamageNotes != null && existingDamageNotes!.trim().isNotEmpty)
      'existingDamageNotes': existingDamageNotes!.trim(),
    if (existingDamagePhotoDocumentIds.isNotEmpty)
      'existingDamagePhotoDocumentIds': existingDamagePhotoDocumentIds,
    if (startingHourMeter != null && startingHourMeter!.trim().isNotEmpty)
      'startingHourMeter': startingHourMeter!.trim(),
    if (startingOdometer != null && startingOdometer!.trim().isNotEmpty)
      'startingOdometer': startingOdometer!.trim(),
    if (accessories.isNotEmpty)
      'accessories': accessories.map((a) => a.toJson()).toList(),
    if (discrepancies != null && discrepancies!.trim().isNotEmpty)
      'discrepancies': discrepancies!.trim(),
    if (acknowledgementDocumentIds.isNotEmpty)
      'acknowledgementDocumentIds': acknowledgementDocumentIds,
  };
}

class InspectionReportDetail extends Equatable {
  final String id;
  final String code;
  final String status;
  final String purpose;
  final int version;
  final int? currentRevision;
  final DateTime? resolvedAt;
  final List<String> compositionExplanation;
  final Map<String, dynamic> resolutionAuditJson;
  final List<Map<String, dynamic>> templatePinsJson;
  final List<ChecklistQuestionItem> checklistItems;
  final Map<String, dynamic> draftJson;
  final List<Map<String, dynamic>> revisions;
  final List<Map<String, dynamic>> reviews;

  const InspectionReportDetail({
    required this.id,
    required this.code,
    required this.status,
    required this.purpose,
    required this.version,
    this.currentRevision,
    this.resolvedAt,
    this.compositionExplanation = const [],
    this.resolutionAuditJson = const {},
    this.templatePinsJson = const [],
    this.checklistItems = const [],
    this.draftJson = const {},
    this.revisions = const [],
    this.reviews = const [],
  });

  factory InspectionReportDetail.fromJson(Map<String, dynamic> json) {
    final reportMap = json['report'] is Map<String, dynamic>
        ? json['report'] as Map<String, dynamic>
        : json;
    final rawResolution =
        reportMap['resolutionJson'] ?? reportMap['resolvedChecklist'];
    final resolution = rawResolution is Map<String, dynamic>
        ? rawResolution
        : const <String, dynamic>{};
    final rawItems = resolution['items'] as List<dynamic>? ?? const [];
    final rawDraft = reportMap['draftJson'] ?? reportMap['draftState'];
    final rawAudit = reportMap['resolutionAuditJson'];

    return InspectionReportDetail(
      id: (reportMap['id'] ?? '').toString(),
      code: (reportMap['code'] ?? '').toString(),
      status: (reportMap['status'] ?? 'IN_PROGRESS').toString(),
      purpose: (reportMap['purpose'] ?? 'PERIODIC').toString(),
      version: (reportMap['version'] as num?)?.toInt() ?? 0,
      currentRevision: (reportMap['currentRevision'] as num?)?.toInt(),
      resolvedAt: reportMap['resolvedAt'] != null
          ? DateTime.tryParse(reportMap['resolvedAt'].toString())
          : null,
      compositionExplanation:
          ((resolution['compositionExplanation'] ??
                          reportMap['compositionExplanation'])
                      as List<dynamic>? ??
                  const [])
              .map((e) => e.toString())
              .toList(),
      resolutionAuditJson: rawAudit is Map<String, dynamic>
          ? rawAudit
          : const {},
      templatePinsJson:
          (reportMap['templatePinsJson'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .toList(),
      checklistItems: rawItems
          .whereType<Map<String, dynamic>>()
          .map(ChecklistQuestionItem.fromJson)
          .toList(),
      draftJson: rawDraft is Map<String, dynamic> ? rawDraft : const {},
      revisions:
          ((json['revisions'] ?? reportMap['revisions']) as List<dynamic>? ??
                  const [])
              .whereType<Map<String, dynamic>>()
              .toList(),
      reviews:
          ((json['reviews'] ?? reportMap['reviews']) as List<dynamic>? ??
                  const [])
              .whereType<Map<String, dynamic>>()
              .toList(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    status,
    purpose,
    version,
    currentRevision,
    resolvedAt,
    compositionExplanation,
    resolutionAuditJson,
    templatePinsJson,
    checklistItems,
    draftJson,
    revisions,
    reviews,
  ];
}

class MachineDamageReportItem extends Equatable {
  final String id;
  final String severity;
  final String description;
  final String status;
  final String? immediateAction;
  final List<String> photoDocumentIds;
  final DateTime? createdAt;

  const MachineDamageReportItem({
    required this.id,
    required this.severity,
    required this.description,
    required this.status,
    this.immediateAction,
    this.photoDocumentIds = const [],
    this.createdAt,
  });

  factory MachineDamageReportItem.fromJson(Map<String, dynamic> json) {
    return MachineDamageReportItem(
      id: (json['id'] ?? '').toString(),
      severity: (json['severity'] ?? 'MEDIUM').toString(),
      description: (json['description'] ?? '').toString(),
      status: (json['status'] ?? 'OPEN').toString(),
      immediateAction: json['immediateAction']?.toString(),
      photoDocumentIds: (json['photoDocumentIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    severity,
    description,
    status,
    immediateAction,
    photoDocumentIds,
    createdAt,
  ];
}

class MachineSafetyHoldItem extends Equatable {
  final String id;
  final String reason;
  final String status;
  final String? source;
  final DateTime? createdAt;

  const MachineSafetyHoldItem({
    required this.id,
    required this.reason,
    required this.status,
    this.source,
    this.createdAt,
  });

  factory MachineSafetyHoldItem.fromJson(Map<String, dynamic> json) {
    return MachineSafetyHoldItem(
      id: (json['id'] ?? '').toString(),
      reason: (json['reason'] ?? '').toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      source: json['source']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [id, reason, status, source, createdAt];
}
