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
  final String? designation;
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
    this.designation,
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
        if (skillCategory != null && skillCategory!.isNotEmpty)
          'skillCategory': skillCategory,
        if (skillLevel != null && skillLevel!.isNotEmpty)
          'skillLevel': skillLevel,
        if (tradeCategory != null && tradeCategory!.isNotEmpty)
          'tradeCategory': tradeCategory,
        if ((designation != null && designation!.isNotEmpty) ||
            (jobRole != null && jobRole!.isNotEmpty))
          'designation':
              (designation != null && designation!.isNotEmpty)
                  ? designation
                  : jobRole,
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
        designation,
        jobRole,
        joiningDate,
        contactPhone,
        emergencyContactName,
        emergencyContactPhone,
        profile,
        idempotencyKey,
      ];
}

class OnboardingMissingItem extends Equatable {
  final String key;
  final String label;
  final String category;

  const OnboardingMissingItem({
    required this.key,
    required this.label,
    required this.category,
  });

  factory OnboardingMissingItem.fromJson(Map<String, dynamic> json) {
    return OnboardingMissingItem(
      key: (json['key'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [key, label, category];
}

class LabourContractor extends Equatable {
  final String id;
  final String code;
  final String name;
  final String type;
  final String? workOrderRef;
  final String? contactName;
  final String? contactPhone;
  final String? contactEmail;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? gstNumber;
  final String? panNumber;
  final List<String> tradeCategories;
  final String? projectId;
  final List<String> siteIds;
  final String? contractStartDate;
  final String? contractEndDate;
  final String? contractValue;
  final int? approvedHeadcount;
  final String? labourLicenceNo;
  final String? labourLicenceValidUntil;
  final String? pfCode;
  final String? esicCode;
  final String? wcPolicyNo;
  final String? wcPolicyValidUntil;
  final String? bankAccountName;
  final String? bankAccountNo;
  final String? bankIfscCode;
  final String? bankName;
  final int? paymentTermsDays;
  final String? parentContractorId;
  final String status;
  final int version;
  final int? onboardingPendingCount;
  final List<OnboardingMissingItem> onboardingMissing;
  final int activeWorkersCount;
  final int presentTodayCount;
  final int absentTodayCount;

  const LabourContractor({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    this.workOrderRef,
    this.contactName,
    this.contactPhone,
    this.contactEmail,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.gstNumber,
    this.panNumber,
    this.tradeCategories = const [],
    this.projectId,
    this.siteIds = const [],
    this.contractStartDate,
    this.contractEndDate,
    this.contractValue,
    this.approvedHeadcount,
    this.labourLicenceNo,
    this.labourLicenceValidUntil,
    this.pfCode,
    this.esicCode,
    this.wcPolicyNo,
    this.wcPolicyValidUntil,
    this.bankAccountName,
    this.bankAccountNo,
    this.bankIfscCode,
    this.bankName,
    this.paymentTermsDays,
    this.parentContractorId,
    this.status = 'ACTIVE',
    this.version = 0,
    this.onboardingPendingCount,
    this.onboardingMissing = const [],
    this.activeWorkersCount = 0,
    this.presentTodayCount = 0,
    this.absentTodayCount = 0,
  });

  factory LabourContractor.fromJson(Map<String, dynamic> json) {
    final rawTrades = json['tradeCategories'] as List<dynamic>? ?? const [];
    final rawSites = json['siteIds'] as List<dynamic>? ?? const [];
    final rawMissing = json['onboardingMissing'] as List<dynamic>? ?? const [];
    final att = json['todayAttendance'] is Map<String, dynamic>
        ? json['todayAttendance'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return LabourContractor(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      type: (json['type'] ?? 'CONTRACTOR').toString(),
      workOrderRef: json['workOrderRef']?.toString(),
      contactName: json['contactName']?.toString(),
      contactPhone: json['contactPhone']?.toString(),
      contactEmail: json['contactEmail']?.toString(),
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      pincode: json['pincode']?.toString(),
      gstNumber: json['gstNumber']?.toString(),
      panNumber: json['panNumber']?.toString(),
      tradeCategories: rawTrades.map((e) => e.toString()).toList(),
      projectId: json['projectId']?.toString(),
      siteIds: rawSites.map((e) => e.toString()).toList(),
      contractStartDate: json['contractStartDate']?.toString(),
      contractEndDate: json['contractEndDate']?.toString(),
      contractValue: json['contractValue']?.toString(),
      approvedHeadcount: (json['approvedHeadcount'] as num?)?.toInt(),
      labourLicenceNo: json['labourLicenceNo']?.toString(),
      labourLicenceValidUntil: json['labourLicenceValidUntil']?.toString(),
      pfCode: json['pfCode']?.toString(),
      esicCode: json['esicCode']?.toString(),
      wcPolicyNo: json['wcPolicyNo']?.toString(),
      wcPolicyValidUntil: json['wcPolicyValidUntil']?.toString(),
      bankAccountName: json['bankAccountName']?.toString(),
      bankAccountNo: json['bankAccountNo']?.toString(),
      bankIfscCode: json['bankIfscCode']?.toString(),
      bankName: json['bankName']?.toString(),
      paymentTermsDays: (json['paymentTermsDays'] as num?)?.toInt(),
      parentContractorId: json['parentContractorId']?.toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      version: (json['version'] as num?)?.toInt() ?? 0,
      onboardingPendingCount:
          (json['onboardingPendingCount'] as num?)?.toInt(),
      onboardingMissing: rawMissing
          .whereType<Map<String, dynamic>>()
          .map(OnboardingMissingItem.fromJson)
          .toList(),
      activeWorkersCount: (att['activeWorkersCount'] as num?)?.toInt() ?? 0,
      presentTodayCount: (att['presentTodayCount'] as num?)?.toInt() ?? 0,
      absentTodayCount: (att['absentTodayCount'] as num?)?.toInt() ?? 0,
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
        contactEmail,
        address,
        city,
        state,
        pincode,
        gstNumber,
        panNumber,
        tradeCategories,
        projectId,
        siteIds,
        contractStartDate,
        contractEndDate,
        contractValue,
        approvedHeadcount,
        labourLicenceNo,
        labourLicenceValidUntil,
        pfCode,
        esicCode,
        wcPolicyNo,
        wcPolicyValidUntil,
        bankAccountName,
        bankAccountNo,
        bankIfscCode,
        bankName,
        paymentTermsDays,
        parentContractorId,
        status,
        version,
        onboardingPendingCount,
        onboardingMissing,
        activeWorkersCount,
        presentTodayCount,
        absentTodayCount,
      ];
}

class CreateContractorRequest extends Equatable {
  final String? code;
  final String name;
  final String type;
  final String? workOrderRef;
  final String? contactName;
  final String? contactPhone;
  final String? contactEmail;
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? gstNumber;
  final String? panNumber;
  final List<String>? tradeCategories;
  final String? projectId;
  final List<String>? siteIds;
  final String? contractStartDate;
  final String? contractEndDate;
  final String? contractValue;
  final int? approvedHeadcount;
  final String? labourLicenceNo;
  final String? labourLicenceValidUntil;
  final String? pfCode;
  final String? esicCode;
  final String? wcPolicyNo;
  final String? wcPolicyValidUntil;
  final String? bankAccountName;
  final String? bankAccountNo;
  final String? bankIfscCode;
  final String? bankName;
  final int? paymentTermsDays;
  final String? parentContractorId;

  const CreateContractorRequest({
    this.code,
    required this.name,
    required this.type,
    this.workOrderRef,
    this.contactName,
    this.contactPhone,
    this.contactEmail,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.gstNumber,
    this.panNumber,
    this.tradeCategories,
    this.projectId,
    this.siteIds,
    this.contractStartDate,
    this.contractEndDate,
    this.contractValue,
    this.approvedHeadcount,
    this.labourLicenceNo,
    this.labourLicenceValidUntil,
    this.pfCode,
    this.esicCode,
    this.wcPolicyNo,
    this.wcPolicyValidUntil,
    this.bankAccountName,
    this.bankAccountNo,
    this.bankIfscCode,
    this.bankName,
    this.paymentTermsDays,
    this.parentContractorId,
  });

  Map<String, dynamic> toJson() => {
        if (code != null && code!.trim().isNotEmpty) 'code': code!.trim(),
        'name': name,
        'type': type,
        if (workOrderRef != null && workOrderRef!.isNotEmpty)
          'workOrderRef': workOrderRef,
        if (contactName != null && contactName!.isNotEmpty)
          'contactName': contactName,
        if (contactPhone != null && contactPhone!.isNotEmpty)
          'contactPhone': contactPhone,
        if (contactEmail != null && contactEmail!.isNotEmpty)
          'contactEmail': contactEmail,
        if (address != null && address!.isNotEmpty) 'address': address,
        if (city != null && city!.isNotEmpty) 'city': city,
        if (state != null && state!.isNotEmpty) 'state': state,
        if (pincode != null && pincode!.isNotEmpty) 'pincode': pincode,
        if (gstNumber != null && gstNumber!.isNotEmpty) 'gstNumber': gstNumber,
        if (panNumber != null && panNumber!.isNotEmpty) 'panNumber': panNumber,
        if (tradeCategories != null && tradeCategories!.isNotEmpty)
          'tradeCategories': tradeCategories,
        if (projectId != null && projectId!.isNotEmpty) 'projectId': projectId,
        if (siteIds != null && siteIds!.isNotEmpty) 'siteIds': siteIds,
        if (contractStartDate != null && contractStartDate!.isNotEmpty)
          'contractStartDate': contractStartDate,
        if (contractEndDate != null && contractEndDate!.isNotEmpty)
          'contractEndDate': contractEndDate,
        if (contractValue != null && contractValue!.isNotEmpty)
          'contractValue': contractValue,
        if (approvedHeadcount != null) 'approvedHeadcount': approvedHeadcount,
        if (labourLicenceNo != null && labourLicenceNo!.isNotEmpty)
          'labourLicenceNo': labourLicenceNo,
        if (labourLicenceValidUntil != null &&
            labourLicenceValidUntil!.isNotEmpty)
          'labourLicenceValidUntil': labourLicenceValidUntil,
        if (pfCode != null && pfCode!.isNotEmpty) 'pfCode': pfCode,
        if (esicCode != null && esicCode!.isNotEmpty) 'esicCode': esicCode,
        if (wcPolicyNo != null && wcPolicyNo!.isNotEmpty)
          'wcPolicyNo': wcPolicyNo,
        if (wcPolicyValidUntil != null && wcPolicyValidUntil!.isNotEmpty)
          'wcPolicyValidUntil': wcPolicyValidUntil,
        if (bankAccountName != null && bankAccountName!.isNotEmpty)
          'bankAccountName': bankAccountName,
        if (bankAccountNo != null && bankAccountNo!.isNotEmpty)
          'bankAccountNo': bankAccountNo,
        if (bankIfscCode != null && bankIfscCode!.isNotEmpty)
          'bankIfscCode': bankIfscCode,
        if (bankName != null && bankName!.isNotEmpty) 'bankName': bankName,
        if (paymentTermsDays != null) 'paymentTermsDays': paymentTermsDays,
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
        contactEmail,
        address,
        city,
        state,
        pincode,
        gstNumber,
        panNumber,
        tradeCategories,
        projectId,
        siteIds,
        contractStartDate,
        contractEndDate,
        contractValue,
        approvedHeadcount,
        labourLicenceNo,
        labourLicenceValidUntil,
        pfCode,
        esicCode,
        wcPolicyNo,
        wcPolicyValidUntil,
        bankAccountName,
        bankAccountNo,
        bankIfscCode,
        bankName,
        paymentTermsDays,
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
  final String? contactEmail;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final LabourProfilePayload? profile;
  final String? currentEngagementId;
  final String? photoDocumentId;
  final String? photoUrl;
  final String? fitnessStatus;
  final String? fitnessUntil;
  final String? safetyInductionAt;
  final String? ppeIssuedAt;
  final String? todayAttendanceStatus;
  final String? todayAttendanceSessionStatus;
  final String? todayAttendancePunchInAt;
  final String? todayAttendancePunchOutAt;
  final int? onboardingPendingCount;
  final List<OnboardingMissingItem> onboardingMissing;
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
    this.contactEmail,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.profile,
    this.currentEngagementId,
    this.photoDocumentId,
    this.photoUrl,
    this.fitnessStatus,
    this.fitnessUntil,
    this.safetyInductionAt,
    this.ppeIssuedAt,
    this.todayAttendanceStatus,
    this.todayAttendanceSessionStatus,
    this.todayAttendancePunchInAt,
    this.todayAttendancePunchOutAt,
    this.onboardingPendingCount,
    this.onboardingMissing = const [],
    this.version = 0,
  });

  factory LabourRecord.fromJson(Map<String, dynamic> json) {
    final employee = json['employee'] as Map<String, dynamic>?;
    final card = json['card'] as Map<String, dynamic>?;
    final contractor = json['contractor'] as Map<String, dynamic>?;
    final site = json['site'] as Map<String, dynamic>?;
    final department = json['department'] as Map<String, dynamic>?;
    final sensitive = json['sensitive'] as Map<String, dynamic>?;
    final todayAttendance = json['todayAttendance'] as Map<String, dynamic>?;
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
      employeeCode: (json['employeeCode'] ??
              employee?['employeeCode'] ??
              json['labourId'])
          ?.toString(),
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
      contactPhone: (json['contactPhone'] ??
              employee?['contactPhone'] ??
              json['maskedPhone'])
          ?.toString(),
      contactEmail:
          (json['contactEmail'] ?? employee?['contactEmail'])?.toString(),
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
      fitnessStatus:
          (json['fitnessStatus'] ?? currentEng?['fitnessStatus'])?.toString(),
      fitnessUntil:
          (json['fitnessUntil'] ?? currentEng?['fitnessUntil'])?.toString(),
      safetyInductionAt:
          (json['safetyInductionAt'] ?? currentEng?['safetyInductionAt'])
              ?.toString(),
      ppeIssuedAt:
          (json['ppeIssuedAt'] ?? currentEng?['ppeIssuedAt'])?.toString(),
      todayAttendanceStatus: todayAttendance?['status']?.toString(),
      todayAttendanceSessionStatus:
          todayAttendance?['sessionStatus']?.toString(),
      todayAttendancePunchInAt: todayAttendance?['punchInAt']?.toString(),
      todayAttendancePunchOutAt: todayAttendance?['punchOutAt']?.toString(),
      onboardingPendingCount:
          (json['onboardingPendingCount'] as num?)?.toInt(),
      onboardingMissing: (json['onboardingMissing'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(OnboardingMissingItem.fromJson)
          .toList(),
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
        contactEmail,
        emergencyContactName,
        emergencyContactPhone,
        profile,
        currentEngagementId,
        photoDocumentId,
        photoUrl,
        fitnessStatus,
        fitnessUntil,
        safetyInductionAt,
        ppeIssuedAt,
        todayAttendanceStatus,
        todayAttendanceSessionStatus,
        todayAttendancePunchInAt,
        todayAttendancePunchOutAt,
        onboardingPendingCount,
        onboardingMissing,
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
  final String? skillLevel;
  final String? tradeCategory;
  final String? jobRole;
  final String? fitnessStatus;
  final String? fitnessUntil;
  final String? cardStatus;
  final String? photoDocumentId;
  final String? photoUrl;
  final List<String> allowedActions;
  final String? message;

  const LabourScanResult({
    required this.valid,
    this.labourId,
    this.displayName,
    this.employeeCode,
    this.siteName,
    this.contractorName,
    this.skillCategory,
    this.skillLevel,
    this.tradeCategory,
    this.jobRole,
    this.fitnessStatus,
    this.fitnessUntil,
    this.cardStatus,
    this.photoDocumentId,
    this.photoUrl,
    this.allowedActions = const [],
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
      skillLevel: (json['skillLevel'] ?? labour?['skillLevel'])?.toString(),
      tradeCategory:
          (json['tradeCategory'] ?? labour?['tradeCategory'])?.toString(),
      jobRole: (json['jobRole'] ?? labour?['jobRole'])?.toString(),
      fitnessStatus:
          (json['fitnessStatus'] ?? labour?['fitnessStatus'])?.toString(),
      fitnessUntil:
          (json['fitnessUntil'] ?? labour?['fitnessUntil'])?.toString(),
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
      allowedActions: (json['allowedActions'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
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
        skillLevel,
        tradeCategory,
        jobRole,
        fitnessStatus,
        fitnessUntil,
        cardStatus,
        photoDocumentId,
        photoUrl,
        allowedActions,
        message,
      ];
}

class LabourDocument extends Equatable {
  static const List<String> documentTypes = [
    'AADHAAR',
    'PAN',
    'VOTER_ID',
    'PASSPORT',
    'DRIVING_LICENSE',
    'OPERATOR_LICENSE',
    'TRADE_CERTIFICATE',
    'ACADEMIC_CERTIFICATE',
    'FITNESS_CERTIFICATE',
    'POLICE_VERIFICATION',
    'EMPLOYMENT_CONTRACT',
    'BANK_DETAILS',
    'PHOTO',
  ];

  static String formatType(String type) {
    return type
        .split('_')
        .map((w) => w.isEmpty
            ? ''
            : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  final String id;
  final String? employeeId;
  final String? documentId;
  final String documentType;
  final String? title;
  final String? documentNumber;
  final String? expiryDate;
  final String? fileName;
  final String? contentType;
  final int? sizeBytes;
  final String? downloadUrl;
  final String? createdAt;
  final bool isLatest;

  const LabourDocument({
    required this.id,
    this.employeeId,
    this.documentId,
    required this.documentType,
    this.title,
    this.documentNumber,
    this.expiryDate,
    this.fileName,
    this.contentType,
    this.sizeBytes,
    this.downloadUrl,
    this.createdAt,
    this.isLatest = true,
  });

  bool get isImage =>
      (contentType ?? '').toLowerCase().startsWith('image/') ||
      (fileName ?? '').toLowerCase().endsWith('.jpg') ||
      (fileName ?? '').toLowerCase().endsWith('.jpeg') ||
      (fileName ?? '').toLowerCase().endsWith('.png');

  bool get isPdf =>
      (contentType ?? '').toLowerCase().contains('pdf') ||
      (fileName ?? '').toLowerCase().endsWith('.pdf');

  factory LabourDocument.fromJson(Map<String, dynamic> json) {
    return LabourDocument(
      id: (json['id'] ?? json['documentId'] ?? '').toString(),
      employeeId: json['employeeId']?.toString(),
      documentId: (json['documentId'] ?? json['id'])?.toString(),
      documentType: (json['documentType'] ?? 'AADHAAR').toString(),
      title: json['title']?.toString(),
      documentNumber: json['documentNumber']?.toString(),
      expiryDate: json['expiryDate']?.toString(),
      fileName: json['fileName']?.toString(),
      contentType: json['contentType']?.toString(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
      downloadUrl: json['downloadUrl']?.toString(),
      createdAt: json['createdAt']?.toString(),
      isLatest: json['isLatest'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeId,
        documentId,
        documentType,
        title,
        documentNumber,
        expiryDate,
        fileName,
        contentType,
        sizeBytes,
        downloadUrl,
        createdAt,
        isLatest,
      ];
}

class ContractorDocument extends Equatable {
  static const List<String> documentTypes = [
    'LABOUR_LICENCE',
    'WC_POLICY',
    'GST_CERTIFICATE',
    'PAN_CARD',
    'WORK_ORDER',
    'BANK_PROOF',
    'PF_REGISTRATION',
    'ESIC_REGISTRATION',
    'OTHER',
  ];

  static String formatType(String type) {
    return type
        .split('_')
        .map((w) => w.isEmpty
            ? ''
            : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  final String id;
  final String? contractorId;
  final String? documentId;
  final String documentType;
  final String? title;
  final String? documentNumber;
  final String? expiryDate;
  final String? fileName;
  final String? contentType;
  final int? sizeBytes;
  final String? downloadUrl;
  final String? createdAt;
  final bool isLatest;
  final String? verificationStatus;
  final String? rejectionReason;
  final int? version;

  const ContractorDocument({
    required this.id,
    this.contractorId,
    this.documentId,
    required this.documentType,
    this.title,
    this.documentNumber,
    this.expiryDate,
    this.fileName,
    this.contentType,
    this.sizeBytes,
    this.downloadUrl,
    this.createdAt,
    this.isLatest = true,
    this.verificationStatus,
    this.rejectionReason,
    this.version,
  });

  bool get isImage =>
      (contentType ?? '').toLowerCase().startsWith('image/') ||
      (fileName ?? '').toLowerCase().endsWith('.jpg') ||
      (fileName ?? '').toLowerCase().endsWith('.jpeg') ||
      (fileName ?? '').toLowerCase().endsWith('.png');

  bool get isPdf =>
      (contentType ?? '').toLowerCase().contains('pdf') ||
      (fileName ?? '').toLowerCase().endsWith('.pdf');

  factory ContractorDocument.fromJson(Map<String, dynamic> json) {
    return ContractorDocument(
      id: (json['id'] ?? json['documentId'] ?? '').toString(),
      contractorId: json['contractorId']?.toString(),
      documentId: (json['documentId'] ?? json['id'])?.toString(),
      documentType: (json['documentType'] ?? 'OTHER').toString(),
      title: json['title']?.toString(),
      documentNumber: json['documentNumber']?.toString(),
      expiryDate: json['expiryDate']?.toString(),
      fileName: json['fileName']?.toString(),
      contentType: json['contentType']?.toString(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
      downloadUrl: json['downloadUrl']?.toString(),
      createdAt: json['createdAt']?.toString(),
      isLatest: json['isLatest'] as bool? ?? true,
      verificationStatus: json['verificationStatus']?.toString(),
      rejectionReason: json['rejectionReason']?.toString(),
      version: (json['version'] as num?)?.toInt(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        contractorId,
        documentId,
        documentType,
        title,
        documentNumber,
        expiryDate,
        fileName,
        contentType,
        sizeBytes,
        downloadUrl,
        createdAt,
        isLatest,
        verificationStatus,
        rejectionReason,
        version,
      ];
}


class ListPaginationMeta extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;
  final String? nextCursor;

  const ListPaginationMeta({
    this.page = 1,
    this.limit = 50,
    this.total = 0,
    this.totalPages = 1,
    this.hasNextPage = false,
    this.hasPrevPage = false,
    this.nextCursor,
  });

  factory ListPaginationMeta.fromJson(Map<String, dynamic> json) {
    return ListPaginationMeta(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 50,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPrevPage: json['hasPrevPage'] as bool? ?? false,
      nextCursor: json['nextCursor']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        page,
        limit,
        total,
        totalPages,
        hasNextPage,
        hasPrevPage,
        nextCursor,
      ];
}


class LabourListFiltersMeta extends Equatable {
  final List<String> statuses;
  final List<String> sources;
  final List<String> skillCategories;

  const LabourListFiltersMeta({
    this.statuses = const [],
    this.sources = const [],
    this.skillCategories = const [],
  });

  factory LabourListFiltersMeta.fromJson(Map<String, dynamic> json) {
    List<String> readList(String key) {
      final raw = json[key];
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      return const [];
    }

    return LabourListFiltersMeta(
      statuses: readList('statuses'),
      sources: readList('sources'),
      skillCategories: readList('skillCategories'),
    );
  }

  @override
  List<Object?> get props => [statuses, sources, skillCategories];
}

class LabourListSummary extends Equatable {
  final int totalLabour;
  final int activeLabour;
  final int endedLabour;
  final int presentToday;
  final int absentToday;

  const LabourListSummary({
    this.totalLabour = 0,
    this.activeLabour = 0,
    this.endedLabour = 0,
    this.presentToday = 0,
    this.absentToday = 0,
  });

  factory LabourListSummary.fromJson(Map<String, dynamic> json) {
    return LabourListSummary(
      totalLabour: (json['totalLabour'] as num?)?.toInt() ?? 0,
      activeLabour: (json['activeLabour'] as num?)?.toInt() ?? 0,
      endedLabour: (json['endedLabour'] as num?)?.toInt() ?? 0,
      presentToday: (json['presentToday'] as num?)?.toInt() ?? 0,
      absentToday: (json['absentToday'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        totalLabour,
        activeLabour,
        endedLabour,
        presentToday,
        absentToday,
      ];
}
