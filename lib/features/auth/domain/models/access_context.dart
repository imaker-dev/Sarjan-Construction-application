import 'package:equatable/equatable.dart';

class DelegationFlags extends Equatable {
  final bool siteCreate;
  final bool siteUpdate;
  final bool deptManage;
  final bool placement;
  final bool employeeOnboard;
  final bool memberSuspend;
  final bool memberExit;
  final bool scheduleManage;
  final int version;

  const DelegationFlags({
    this.siteCreate = false,
    this.siteUpdate = false,
    this.deptManage = false,
    this.placement = false,
    this.employeeOnboard = false,
    this.memberSuspend = false,
    this.memberExit = false,
    this.scheduleManage = false,
    this.version = 0,
  });

  factory DelegationFlags.fromJson(Map<String, dynamic> json) {
    return DelegationFlags(
      siteCreate: json['siteCreate'] as bool? ?? false,
      siteUpdate: json['siteUpdate'] as bool? ?? false,
      deptManage: json['deptManage'] as bool? ?? false,
      placement: json['placement'] as bool? ?? false,
      employeeOnboard: json['employeeOnboard'] as bool? ?? false,
      memberSuspend: json['memberSuspend'] as bool? ?? false,
      memberExit: json['memberExit'] as bool? ?? false,
      scheduleManage: json['scheduleManage'] as bool? ?? false,
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'siteCreate': siteCreate,
        'siteUpdate': siteUpdate,
        'deptManage': deptManage,
        'placement': placement,
        'employeeOnboard': employeeOnboard,
        'memberSuspend': memberSuspend,
        'memberExit': memberExit,
        'scheduleManage': scheduleManage,
        'version': version,
      };

  @override
  List<Object?> get props => [
        siteCreate,
        siteUpdate,
        deptManage,
        placement,
        employeeOnboard,
        memberSuspend,
        memberExit,
        scheduleManage,
        version,
      ];
}

class RoleAssignment extends Equatable {
  final String id;
  final String roleKey;
  final String roleName;
  final String scopeType; // COMPANY | HEAD_OFFICE | PROJECT | SITE
  final String? headOfficeId;
  final String? headOfficeName;
  final String? projectId;
  final String? projectName;
  final String? siteId;
  final String? siteName;
  final DateTime? effectiveFrom;
  final DateTime? effectiveTo;

  const RoleAssignment({
    required this.id,
    required this.roleKey,
    required this.roleName,
    required this.scopeType,
    this.headOfficeId,
    this.headOfficeName,
    this.projectId,
    this.projectName,
    this.siteId,
    this.siteName,
    this.effectiveFrom,
    this.effectiveTo,
  });

  factory RoleAssignment.fromJson(Map<String, dynamic> json) {
    return RoleAssignment(
      id: json['id']?.toString() ?? '',
      roleKey: json['roleKey']?.toString() ?? '',
      roleName: json['roleName']?.toString() ?? '',
      scopeType: json['scopeType']?.toString() ?? 'COMPANY',
      headOfficeId: json['headOfficeId']?.toString(),
      headOfficeName: json['headOfficeName']?.toString(),
      projectId: json['projectId']?.toString(),
      projectName: json['projectName']?.toString(),
      siteId: json['siteId']?.toString(),
      siteName: json['siteName']?.toString(),
      effectiveFrom: json['effectiveFrom'] != null
          ? DateTime.tryParse(json['effectiveFrom'].toString())
          : null,
      effectiveTo: json['effectiveTo'] != null
          ? DateTime.tryParse(json['effectiveTo'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'roleKey': roleKey,
        'roleName': roleName,
        'scopeType': scopeType,
        'headOfficeId': headOfficeId,
        'headOfficeName': headOfficeName,
        'projectId': projectId,
        'projectName': projectName,
        'siteId': siteId,
        'siteName': siteName,
        'effectiveFrom': effectiveFrom?.toIso8601String(),
        'effectiveTo': effectiveTo?.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        roleKey,
        roleName,
        scopeType,
        headOfficeId,
        projectId,
        siteId,
      ];
}

class UserAccessContext extends Equatable {
  final String? employeeId;
  final String? companyId;
  final bool isCompanyScoped;
  final Set<String> roles;
  final Set<String> permissions;
  final Set<String> operations;
  final DelegationFlags? delegations;
  final List<RoleAssignment> assignments;

  const UserAccessContext({
    this.employeeId,
    this.companyId,
    required this.isCompanyScoped,
    required this.roles,
    required this.permissions,
    required this.operations,
    this.delegations,
    required this.assignments,
  });

  factory UserAccessContext.fromMeJson(Map<String, dynamic> json) {
    final company = json['company'] as Map<String, dynamic>?;
    final delegationsJson = json['delegations'] as Map<String, dynamic>?;
    final assignmentsJson = json['assignments'] as List<dynamic>? ?? const [];

    return UserAccessContext(
      employeeId: json['employeeId']?.toString(),
      companyId: (company?['id'] ?? json['companyId'])?.toString(),
      isCompanyScoped: json['isCompanyScoped'] as bool? ?? false,
      roles: Set<String>.from(
        (json['roles'] as List<dynamic>? ?? const []).map((e) => e.toString()),
      ),
      permissions: Set<String>.from(
        (json['permissions'] as List<dynamic>? ?? const [])
            .map((e) => e.toString()),
      ),
      operations: Set<String>.from(
        (json['operations'] as List<dynamic>? ?? const [])
            .map((e) => e.toString()),
      ),
      delegations: delegationsJson != null
          ? DelegationFlags.fromJson(delegationsJson)
          : null,
      assignments: assignmentsJson
          .whereType<Map<String, dynamic>>()
          .map(RoleAssignment.fromJson)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        employeeId,
        companyId,
        isCompanyScoped,
        roles,
        permissions,
        operations,
        delegations,
        assignments,
      ];
}
