import 'package:equatable/equatable.dart';

class LabourProfilePayload extends Equatable {
  final String? dateOfBirth;
  final String? gender;
  final String? bloodGroup;
  final String? currentAddress;
  final String? permanentAddress;

  const LabourProfilePayload({
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
    this.currentAddress,
    this.permanentAddress,
  });

  factory LabourProfilePayload.fromJson(Map<String, dynamic> json) {
    return LabourProfilePayload(
      dateOfBirth: json['dateOfBirth']?.toString(),
      gender: json['gender']?.toString(),
      bloodGroup: json['bloodGroup']?.toString(),
      currentAddress: json['currentAddress']?.toString(),
      permanentAddress: json['permanentAddress']?.toString(),
    );
  }

  bool get isEmpty =>
      (dateOfBirth == null || dateOfBirth!.isEmpty) &&
      (gender == null || gender!.isEmpty) &&
      (bloodGroup == null || bloodGroup!.isEmpty) &&
      (currentAddress == null || currentAddress!.isEmpty) &&
      (permanentAddress == null || permanentAddress!.isEmpty);

  Map<String, dynamic> toJson() => {
        if (dateOfBirth != null && dateOfBirth!.isNotEmpty)
          'dateOfBirth': dateOfBirth,
        if (gender != null && gender!.isNotEmpty) 'gender': gender,
        if (bloodGroup != null && bloodGroup!.isNotEmpty)
          'bloodGroup': bloodGroup,
        if (currentAddress != null && currentAddress!.isNotEmpty)
          'currentAddress': currentAddress,
        if (permanentAddress != null && permanentAddress!.isNotEmpty)
          'permanentAddress': permanentAddress,
      };

  @override
  List<Object?> get props => [
        dateOfBirth,
        gender,
        bloodGroup,
        currentAddress,
        permanentAddress,
      ];
}

class RegisterLabourRequest extends Equatable {
  final String siteId;
  final String departmentId;
  final String source;
  final String? contractorId;
  final String? employeeId;
  final String? displayName;
  final String? engagementType;
  final String? skillCategory;
  final String? skillLevel;
  final String? tradeCategory;
  final String? jobRole;
  final String joiningDate;
  final String? contactPhone;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final LabourProfilePayload? profile;
  final String idempotencyKey;

  const RegisterLabourRequest({
    required this.siteId,
    required this.departmentId,
    required this.source,
    this.contractorId,
    this.employeeId,
    this.displayName,
    this.engagementType,
    this.skillCategory,
    this.skillLevel,
    this.tradeCategory,
    this.jobRole,
    required this.joiningDate,
    this.contactPhone,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.profile,
    required this.idempotencyKey,
  });

  Map<String, dynamic> toJson() => {
        'siteId': siteId,
        'departmentId': departmentId,
        'source': source,
        if (contractorId != null && contractorId!.isNotEmpty)
          'contractorId': contractorId,
        if (employeeId != null && employeeId!.isNotEmpty)
          'employeeId': employeeId,
        if ((employeeId == null || employeeId!.isEmpty) &&
            displayName != null &&
            displayName!.isNotEmpty)
          'displayName': displayName,
        if (engagementType != null && engagementType!.isNotEmpty)
          'engagementType': engagementType,
        if (skillCategory != null && skillCategory!.isNotEmpty)
          'skillCategory': skillCategory,
        if (skillLevel != null && skillLevel!.isNotEmpty)
          'skillLevel': skillLevel,
        if (tradeCategory != null && tradeCategory!.isNotEmpty)
          'tradeCategory': tradeCategory,
        if (jobRole != null && jobRole!.isNotEmpty) 'jobRole': jobRole,
        'joiningDate': joiningDate,
        if (contactPhone != null && contactPhone!.isNotEmpty)
          'contactPhone': contactPhone,
        if (emergencyContactName != null && emergencyContactName!.isNotEmpty)
          'emergencyContactName': emergencyContactName,
        if (emergencyContactPhone != null && emergencyContactPhone!.isNotEmpty)
          'emergencyContactPhone': emergencyContactPhone,
        if (profile != null && !profile!.isEmpty) 'profile': profile!.toJson(),
        'idempotencyKey': idempotencyKey,
      };

  @override
  List<Object?> get props => [
        siteId,
        departmentId,
        source,
        contractorId,
        employeeId,
        displayName,
        engagementType,
        skillCategory,
        skillLevel,
        tradeCategory,
        jobRole,
        joiningDate,
        contactPhone,
        emergencyContactName,
        emergencyContactPhone,
        profile,
        idempotencyKey,
      ];
}

class LabourContractor extends Equatable {
  final String id;
  final String code;
  final String name;
  final String type;
  final String? workOrderRef;
  final String? contactName;
  final String? contactPhone;
  final String? parentContractorId;
  final String status;

  const LabourContractor({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    this.workOrderRef,
    this.contactName,
    this.contactPhone,
    this.parentContractorId,
    this.status = 'ACTIVE',
  });

  factory LabourContractor.fromJson(Map<String, dynamic> json) {
    return LabourContractor(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      type: (json['type'] ?? 'CONTRACTOR').toString(),
      workOrderRef: json['workOrderRef']?.toString(),
      contactName: json['contactName']?.toString(),
      contactPhone: json['contactPhone']?.toString(),
      parentContractorId: json['parentContractorId']?.toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        code,
        name,
        type,
        workOrderRef,
        contactName,
        contactPhone,
        parentContractorId,
        status,
      ];
}

class CreateContractorRequest extends Equatable {
  final String code;
  final String name;
  final String type;
  final String? workOrderRef;
  final String? contactName;
  final String? contactPhone;
  final String? parentContractorId;

  const CreateContractorRequest({
    required this.code,
    required this.name,
    required this.type,
    this.workOrderRef,
    this.contactName,
    this.contactPhone,
    this.parentContractorId,
  });

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'type': type,
        if (workOrderRef != null && workOrderRef!.isNotEmpty)
          'workOrderRef': workOrderRef,
        if (contactName != null && contactName!.isNotEmpty)
          'contactName': contactName,
        if (contactPhone != null && contactPhone!.isNotEmpty)
          'contactPhone': contactPhone,
        if (parentContractorId != null && parentContractorId!.isNotEmpty)
          'parentContractorId': parentContractorId,
      };

  @override
  List<Object?> get props => [
        code,
        name,
        type,
        workOrderRef,
        contactName,
        contactPhone,
        parentContractorId,
      ];
}

class LabourSiteOption extends Equatable {
  final String id;
  final String name;
  final String? code;
  final String? projectId;

  const LabourSiteOption({
    required this.id,
    required this.name,
    this.code,
    this.projectId,
  });

  factory LabourSiteOption.fromJson(Map<String, dynamic> json) {
    return LabourSiteOption(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['siteName'] ?? '').toString(),
      code: json['code']?.toString(),
      projectId: json['projectId']?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, name, code, projectId];
}

class LabourDepartmentOption extends Equatable {
  static const Set<String> eligibleCategories = {
    'OPERATIONS',
    'CUSTOM',
    'SITE_ENGINEERING',
    'MACHINERY',
  };

  final String id;
  final String name;
  final String category;
  final String scopeType;
  final String status;

  const LabourDepartmentOption({
    required this.id,
    required this.name,
    required this.category,
    required this.scopeType,
    required this.status,
  });

  bool get isEligibleForLabour =>
      status.toUpperCase() == 'ACTIVE' &&
      scopeType.toUpperCase() == 'SITE' &&
      eligibleCategories.contains(category.toUpperCase());

  factory LabourDepartmentOption.fromJson(Map<String, dynamic> json) {
    return LabourDepartmentOption(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      scopeType: (json['scopeType'] ?? 'SITE').toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
    );
  }

  @override
  List<Object?> get props => [id, name, category, scopeType, status];
}

class LabourRecord extends Equatable {
  final String id;
  final String? employeeCode;
  final String displayName;
  final String status;
  final String? source;
  final String? contractorId;
  final String? contractorName;
  final String? siteId;
  final String? siteName;
  final String? departmentId;
  final String? departmentName;
  final String? engagementType;
  final String? skillCategory;
  final String? skillLevel;
  final String? tradeCategory;
  final String? jobRole;
  final String? joiningDate;
  final String? contactPhone;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final LabourProfilePayload? profile;
  final String? currentEngagementId;
  final String? photoDocumentId;
  final String? photoUrl;
  final int version;

  const LabourRecord({
    required this.id,
    this.employeeCode,
    required this.displayName,
    this.status = 'ACTIVE',
    this.source,
    this.contractorId,
    this.contractorName,
    this.siteId,
    this.siteName,
    this.departmentId,
    this.departmentName,
    this.engagementType,
    this.skillCategory,
    this.skillLevel,
    this.tradeCategory,
    this.jobRole,
    this.joiningDate,
    this.contactPhone,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.profile,
    this.currentEngagementId,
    this.photoDocumentId,
    this.photoUrl,
    this.version = 0,
  });

  factory LabourRecord.fromJson(Map<String, dynamic> json) {
    final employee = json['employee'] as Map<String, dynamic>?;
    final card = json['card'] as Map<String, dynamic>?;
    final contractor = json['contractor'] as Map<String, dynamic>?;
    final site = json['site'] as Map<String, dynamic>?;
    final department = json['department'] as Map<String, dynamic>?;
    final sensitive = json['sensitive'] as Map<String, dynamic>?;
    final profileMap =
        (json['profile'] ?? sensitive?['profile']) as Map<String, dynamic>?;
    final engagementsList = json['engagements'] as List<dynamic>?;
    Map<String, dynamic>? currentEng =
        (json['currentEngagement'] ?? json['engagement']) as Map<String, dynamic>?;
    if (currentEng == null &&
        engagementsList != null &&
        engagementsList.isNotEmpty) {
      for (final item in engagementsList) {
        if (item is Map<String, dynamic>) {
          currentEng ??= item;
          if ((item['status'] ?? '').toString().toUpperCase() == 'ACTIVE') {
            currentEng = item;
            break;
          }
        }
      }
    }

    return LabourRecord(
      id: (employee?['id'] ?? json['employeeId'] ?? json['id'] ?? '').toString(),
      employeeCode:
          (json['employeeCode'] ?? employee?['employeeCode'])?.toString(),
      displayName: (json['displayName'] ??
              json['name'] ??
              employee?['displayName'] ??
              '')
          .toString(),
      status: (json['status'] ??
              employee?['status'] ??
              currentEng?['status'] ??
              'ACTIVE')
          .toString(),
      source: (json['source'] ?? currentEng?['source'])?.toString(),
      contractorId: (json['contractorId'] ??
              contractor?['id'] ??
              currentEng?['contractorId'])
          ?.toString(),
      contractorName:
          (json['contractorName'] ?? contractor?['name'])?.toString(),
      siteId: (json['siteId'] ?? site?['id'] ?? currentEng?['siteId'])
          ?.toString(),
      siteName:
          (json['siteName'] ?? site?['name'] ?? currentEng?['siteName'])
              ?.toString(),
      departmentId: (json['departmentId'] ??
              department?['id'] ??
              currentEng?['departmentId'])
          ?.toString(),
      departmentName: (json['departmentName'] ??
              department?['name'] ??
              currentEng?['departmentName'])
          ?.toString(),
      engagementType:
          (json['engagementType'] ?? currentEng?['engagementType'])?.toString(),
      skillCategory:
          (json['skillCategory'] ?? currentEng?['skillCategory'])?.toString(),
      skillLevel:
          (json['skillLevel'] ?? currentEng?['skillLevel'])?.toString(),
      tradeCategory: (json['tradeCategory'] ??
              employee?['tradeCategory'] ??
              currentEng?['tradeCategory'])
          ?.toString(),
      jobRole: (json['jobRole'] ??
              employee?['designation'] ??
              currentEng?['jobRole'])
          ?.toString(),
      joiningDate: (json['joiningDate'] ??
              employee?['joiningDate'] ??
              currentEng?['joiningDate'])
          ?.toString(),
      contactPhone:
          (json['contactPhone'] ?? employee?['contactPhone'])?.toString(),
      emergencyContactName: (json['emergencyContactName'] ??
              sensitive?['emergencyContactName'])
          ?.toString(),
      emergencyContactPhone: (json['emergencyContactPhone'] ??
              sensitive?['emergencyContactPhone'])
          ?.toString(),
      profile: profileMap != null
          ? LabourProfilePayload.fromJson(profileMap)
          : null,
      currentEngagementId: (json['currentEngagementId'] ??
              currentEng?['id'] ??
              (json['employeeId'] != null ? json['id'] : null))
          ?.toString(),
      photoDocumentId: (json['photoDocumentId'] ??
              employee?['photoDocumentId'] ??
              card?['photoDocumentId'])
          ?.toString(),
      photoUrl: (json['photoUrl'] ?? employee?['photoUrl'] ?? card?['photoUrl'])
          ?.toString(),
      version: ((json['version'] ?? employee?['version']) as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeCode,
        displayName,
        status,
        source,
        contractorId,
        contractorName,
        siteId,
        siteName,
        departmentId,
        departmentName,
        engagementType,
        skillCategory,
        skillLevel,
        tradeCategory,
        jobRole,
        joiningDate,
        contactPhone,
        emergencyContactName,
        emergencyContactPhone,
        profile,
        currentEngagementId,
        photoDocumentId,
        photoUrl,
        version,
      ];
}

class LabourEngagement extends Equatable {
  final String id;
  final String? siteId;
  final String? siteName;
  final String? departmentId;
  final String? departmentName;
  final String source;
  final String? contractorId;
  final String? contractorName;
  final String? skillCategory;
  final String? joiningDate;
  final String? endedAt;
  final String? endReason;
  final String status;
  final int version;

  const LabourEngagement({
    required this.id,
    this.siteId,
    this.siteName,
    this.departmentId,
    this.departmentName,
    required this.source,
    this.contractorId,
    this.contractorName,
    this.skillCategory,
    this.joiningDate,
    this.endedAt,
    this.endReason,
    this.status = 'ACTIVE',
    this.version = 0,
  });

  bool get isActive => status.toUpperCase() == 'ACTIVE' && endedAt == null;

  factory LabourEngagement.fromJson(Map<String, dynamic> json) {
    final site = json['site'] as Map<String, dynamic>?;
    final dept = json['department'] as Map<String, dynamic>?;
    final contractor = json['contractor'] as Map<String, dynamic>?;
    return LabourEngagement(
      id: (json['id'] ?? '').toString(),
      siteId: (json['siteId'] ?? site?['id'])?.toString(),
      siteName: (json['siteName'] ?? site?['name'])?.toString(),
      departmentId: (json['departmentId'] ?? dept?['id'])?.toString(),
      departmentName: (json['departmentName'] ?? dept?['name'])?.toString(),
      source: (json['source'] ?? 'INDIVIDUAL').toString(),
      contractorId: (json['contractorId'] ?? contractor?['id'])?.toString(),
      contractorName:
          (json['contractorName'] ?? contractor?['name'])?.toString(),
      skillCategory: json['skillCategory']?.toString(),
      joiningDate: json['joiningDate']?.toString(),
      endedAt: json['endedAt']?.toString(),
      endReason: json['endReason']?.toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        siteId,
        siteName,
        departmentId,
        departmentName,
        source,
        contractorId,
        contractorName,
        skillCategory,
        joiningDate,
        endedAt,
        endReason,
        status,
        version,
      ];
}

class CreateEngagementRequest extends Equatable {
  final String siteId;
  final String departmentId;
  final String source;
  final String? contractorId;
  final String? endCurrentEngagementId;
  final String? endReason;
  final String? skillCategory;
  final String joiningDate;
  final String idempotencyKey;

  const CreateEngagementRequest({
    required this.siteId,
    required this.departmentId,
    required this.source,
    this.contractorId,
    this.endCurrentEngagementId,
    this.endReason,
    this.skillCategory,
    required this.joiningDate,
    required this.idempotencyKey,
  });

  Map<String, dynamic> toJson() => {
        'siteId': siteId,
        'departmentId': departmentId,
        'source': source,
        if (contractorId != null && contractorId!.isNotEmpty)
          'contractorId': contractorId,
        if (endCurrentEngagementId != null &&
            endCurrentEngagementId!.isNotEmpty)
          'endCurrentEngagementId': endCurrentEngagementId,
        if (endReason != null && endReason!.isNotEmpty) 'endReason': endReason,
        if (skillCategory != null && skillCategory!.isNotEmpty)
          'skillCategory': skillCategory,
        'joiningDate': joiningDate,
        'idempotencyKey': idempotencyKey,
      };

  @override
  List<Object?> get props => [
        siteId,
        departmentId,
        source,
        contractorId,
        endCurrentEngagementId,
        endReason,
        skillCategory,
        joiningDate,
        idempotencyKey,
      ];
}

class LabourCard extends Equatable {
  final String id;
  final String? cardNumber;
  final String? qrValue;
  final String status;
  final String? issuedAt;
  final String? revokedAt;
  final String? photoDocumentId;
  final String? photoUrl;
  final int version;

  const LabourCard({
    required this.id,
    this.cardNumber,
    this.qrValue,
    this.status = 'ACTIVE',
    this.issuedAt,
    this.revokedAt,
    this.photoDocumentId,
    this.photoUrl,
    this.version = 0,
  });

  factory LabourCard.fromJson(Map<String, dynamic> json) {
    return LabourCard(
      id: (json['id'] ?? '').toString(),
      cardNumber: (json['cardNumber'] ?? json['cardSerialNo'])?.toString(),
      qrValue: (json['qrValue'] ?? json['qrToken'] ?? json['qrCode'])?.toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      issuedAt: json['issuedAt']?.toString(),
      revokedAt: json['revokedAt']?.toString(),
      photoDocumentId: json['photoDocumentId']?.toString(),
      photoUrl: json['photoUrl']?.toString(),
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        cardNumber,
        qrValue,
        status,
        issuedAt,
        revokedAt,
        photoDocumentId,
        photoUrl,
        version,
      ];
}

class LabourScanResult extends Equatable {
  final bool valid;
  final String? labourId;
  final String? displayName;
  final String? employeeCode;
  final String? siteName;
  final String? contractorName;
  final String? skillCategory;
  final String? cardStatus;
  final String? photoDocumentId;
  final String? photoUrl;
  final String? message;

  const LabourScanResult({
    required this.valid,
    this.labourId,
    this.displayName,
    this.employeeCode,
    this.siteName,
    this.contractorName,
    this.skillCategory,
    this.cardStatus,
    this.photoDocumentId,
    this.photoUrl,
    this.message,
  });

  factory LabourScanResult.fromJson(Map<String, dynamic> json) {
    final labour = json['labour'] as Map<String, dynamic>?;
    final card = json['card'] as Map<String, dynamic>?;
    final site = json['site'] as Map<String, dynamic>?;
    final contractor = json['contractor'] as Map<String, dynamic>?;
    final denied = json['denied'] as bool?;
    return LabourScanResult(
      valid: json['valid'] as bool? ?? (denied != null ? !denied : true),
      labourId:
          (json['employeeId'] ?? json['labourId'] ?? labour?['id'])?.toString(),
      displayName:
          (json['displayName'] ?? labour?['displayName'])?.toString(),
      employeeCode: (json['labourId'] ??
              json['employeeCode'] ??
              labour?['employeeCode'])
          ?.toString(),
      siteName: (site?['name'] ?? json['siteName'] ?? labour?['siteName'])
          ?.toString(),
      contractorName: (contractor?['name'] ??
              json['contractorName'] ??
              labour?['contractorName'])
          ?.toString(),
      skillCategory:
          (json['skillCategory'] ?? labour?['skillCategory'])?.toString(),
      cardStatus: (json['engagementStatus'] ??
              json['employeeStatus'] ??
              json['cardStatus'] ??
              card?['status'])
          ?.toString(),
      photoDocumentId: (json['photoDocumentId'] ??
              labour?['photoDocumentId'] ??
              card?['photoDocumentId'])
          ?.toString(),
      photoUrl:
          (json['photoUrl'] ?? labour?['photoUrl'] ?? card?['photoUrl'])
              ?.toString(),
      message: json['message']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        valid,
        labourId,
        displayName,
        employeeCode,
        siteName,
        contractorName,
        skillCategory,
        cardStatus,
        photoDocumentId,
        photoUrl,
        message,
      ];
}
