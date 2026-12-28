import 'package:equatable/equatable.dart';

enum OperatorEligibilityStatus {
  active('ACTIVE', 'Active'),
  inactive('INACTIVE', 'Inactive');

  final String apiValue;
  final String label;

  const OperatorEligibilityStatus(this.apiValue, this.label);

  static OperatorEligibilityStatus fromApi(String? value) {
    final normalized = value?.trim().toUpperCase();
    return OperatorEligibilityStatus.values.firstWhere(
      (e) => e.apiValue == normalized,
      orElse: () => OperatorEligibilityStatus.active,
    );
  }
}

class OperatorSiteSuspension extends Equatable {
  final String id;
  final String? siteId;
  final String? siteName;
  final String? reason;
  final String? suspendedAt;
  final String? liftedAt;
  final bool isActive;

  const OperatorSiteSuspension({
    required this.id,
    this.siteId,
    this.siteName,
    this.reason,
    this.suspendedAt,
    this.liftedAt,
    this.isActive = true,
  });

  factory OperatorSiteSuspension.fromJson(Map<String, dynamic> json) {
    final site = json['site'] as Map<String, dynamic>?;
    return OperatorSiteSuspension(
      id: (json['id'] ?? '').toString(),
      siteId: (json['siteId'] ?? site?['id'])?.toString(),
      siteName: (json['siteName'] ?? site?['name'])?.toString(),
      reason: json['reason']?.toString(),
      suspendedAt: json['suspendedAt']?.toString(),
      liftedAt: json['liftedAt']?.toString(),
      isActive: json['isActive'] as bool? ?? (json['liftedAt'] == null),
    );
  }

  @override
  List<Object?> get props => [
        id,
        siteId,
        siteName,
        reason,
        suspendedAt,
        liftedAt,
        isActive,
      ];
}

class MachineryOperatorRecord extends Equatable {
  final String employeeId;
  final String? employeeCode;
  final String displayName;
  final String? designation;
  final String? contactPhone;
  final String? contactEmail;
  final String? dateOfBirth;
  final String? currentAddress;
  final String? permanentAddress;
  final String? profilePhotoDocumentId;
  final String? profilePhotoUrl;
  final String? experienceStartDate;
  final String? notes;
  final OperatorEligibilityStatus eligibility;
  final int version;
  final List<OperatorSiteSuspension> suspensions;

  const MachineryOperatorRecord({
    required this.employeeId,
    this.employeeCode,
    required this.displayName,
    this.designation,
    this.contactPhone,
    this.contactEmail,
    this.dateOfBirth,
    this.currentAddress,
    this.permanentAddress,
    this.profilePhotoDocumentId,
    this.profilePhotoUrl,
    this.experienceStartDate,
    this.notes,
    this.eligibility = OperatorEligibilityStatus.active,
    this.version = 0,
    this.suspensions = const [],
  });

  factory MachineryOperatorRecord.fromJson(Map<String, dynamic> json) {
    final map = json['operator'] is Map<String, dynamic>
        ? json['operator'] as Map<String, dynamic>
        : json;
    final emp = map['employee'] as Map<String, dynamic>?;
    final rawSuspensions = map['suspensions'] as List?;
    final suspensions = (rawSuspensions ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(OperatorSiteSuspension.fromJson)
        .toList();

    final empId = (map['employeeId'] ?? emp?['id'] ?? map['id'] ?? '').toString();
    final name = (map['displayName'] ??
            map['name'] ??
            emp?['displayName'] ??
            emp?['name'] ??
            map['employeeCode'] ??
            emp?['employeeCode'] ??
            empId)
        .toString();

    return MachineryOperatorRecord(
      employeeId: empId,
      employeeCode: (map['employeeCode'] ?? emp?['employeeCode'])?.toString(),
      displayName: name,
      designation: (map['designation'] ?? emp?['designation'])?.toString(),
      contactPhone: (map['contactPhone'] ?? emp?['contactPhone'])?.toString(),
      contactEmail: (map['contactEmail'] ?? emp?['contactEmail'])?.toString(),
      dateOfBirth: map['dateOfBirth']?.toString(),
      currentAddress: map['currentAddress']?.toString(),
      permanentAddress: map['permanentAddress']?.toString(),
      profilePhotoDocumentId: map['profilePhotoDocumentId']?.toString(),
      profilePhotoUrl: (map['profilePhotoUrl'] ?? map['photoUrl'])?.toString(),
      experienceStartDate: map['experienceStartDate']?.toString(),
      notes: map['notes']?.toString(),
      eligibility: OperatorEligibilityStatus.fromApi(
        map['eligibility']?.toString(),
      ),
      version: (map['version'] as num?)?.toInt() ?? 0,
      suspensions: suspensions,
    );
  }

  @override
  List<Object?> get props => [
        employeeId,
        employeeCode,
        displayName,
        dateOfBirth,
        currentAddress,
        permanentAddress,
        profilePhotoDocumentId,
        profilePhotoUrl,
        experienceStartDate,
        notes,
        eligibility,
        version,
        suspensions,
      ];
}

class MachineryOperatorPage extends Equatable {
  final List<MachineryOperatorRecord> items;
  final String? nextCursor;

  const MachineryOperatorPage({
    required this.items,
    this.nextCursor,
  });

  @override
  List<Object?> get props => [items, nextCursor];
}

class MachineryOperatorHistoryEvent extends Equatable {
  final String id;
  final String eventType;
  final String? message;
  final String? actorName;
  final String? actorEmployeeCode;
  final String createdAt;

  const MachineryOperatorHistoryEvent({
    required this.id,
    required this.eventType,
    this.message,
    this.actorName,
    this.actorEmployeeCode,
    required this.createdAt,
  });

  factory MachineryOperatorHistoryEvent.fromJson(Map<String, dynamic> json) {
    final actor = json['actor'] as Map<String, dynamic>?;
    final payload = json['payload'] as Map<String, dynamic>?;
    return MachineryOperatorHistoryEvent(
      id: (json['id'] ?? '').toString(),
      eventType:
          (json['eventType'] ?? json['type'] ?? json['action'] ?? 'EVENT')
              .toString(),
      message: (json['message'] ??
              json['reason'] ??
              json['note'] ??
              payload?['reason'] ??
              payload?['eligibility'])
          ?.toString(),
      actorName: (json['actorName'] ?? actor?['displayName'])?.toString(),
      actorEmployeeCode: actor?['employeeCode']?.toString(),
      createdAt: (json['createdAt'] ?? json['occurredAt'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        eventType,
        message,
        actorName,
        actorEmployeeCode,
        createdAt,
      ];
}
