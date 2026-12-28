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
  final String scopeType;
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
    final headOfficeMap = json['headOffice'] as Map<String, dynamic>?;
    final projectMap = json['project'] as Map<String, dynamic>?;
    final siteMap = json['site'] as Map<String, dynamic>?;

    return RoleAssignment(
      id: json['id']?.toString() ?? '',
      roleKey: json['roleKey']?.toString() ?? '',
      roleName: json['roleName']?.toString() ?? '',
      scopeType: json['scopeType']?.toString() ?? 'COMPANY',
      headOfficeId: (json['headOfficeId'] ?? headOfficeMap?['id'])?.toString(),
      headOfficeName: (json['headOfficeName'] ?? headOfficeMap?['name'])
          ?.toString(),
      projectId: (json['projectId'] ?? projectMap?['id'])?.toString(),
      projectName: (json['projectName'] ?? projectMap?['name'])?.toString(),
      siteId: (json['siteId'] ?? siteMap?['id'])?.toString(),
      siteName: (json['siteName'] ?? siteMap?['name'])?.toString(),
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

class DepartmentMembership extends Equatable {
  final String departmentId;
  final String? departmentCode;
  final String departmentName;
  final String? category;
  final String? categoryLabel;
  final String? scopeType;
  final bool isPrimary;
  final String? headOfficeId;
  final String? headOfficeName;
  final String? projectId;
  final String? siteId;
  final String? siteName;

  const DepartmentMembership({
    required this.departmentId,
    this.departmentCode,
    required this.departmentName,
    this.category,
    this.categoryLabel,
    this.scopeType,
    this.isPrimary = false,
    this.headOfficeId,
    this.headOfficeName,
    this.projectId,
    this.siteId,
    this.siteName,
  });

  factory DepartmentMembership.fromJson(Map<String, dynamic> json) {
    final headOfficeMap = json['headOffice'] as Map<String, dynamic>?;
    final projectMap = json['project'] as Map<String, dynamic>?;
    final siteMap = json['site'] as Map<String, dynamic>?;
    return DepartmentMembership(
      departmentId: (json['departmentId'] ?? json['id'])?.toString() ?? '',
      departmentCode: (json['departmentCode'] ?? json['code'])?.toString(),
      departmentName:
          (json['departmentName'] ?? json['name'])?.toString() ?? '',
      category: json['category']?.toString(),
      categoryLabel: json['categoryLabel']?.toString(),
      scopeType: json['scopeType']?.toString(),
      isPrimary: json['isPrimary'] as bool? ?? false,
      headOfficeId: (json['headOfficeId'] ?? headOfficeMap?['id'])?.toString(),
      headOfficeName: (json['headOfficeName'] ?? headOfficeMap?['name'])
          ?.toString(),
      projectId: (json['projectId'] ?? projectMap?['id'])?.toString(),
      siteId: (json['siteId'] ?? siteMap?['id'])?.toString(),
      siteName: (json['siteName'] ?? siteMap?['name'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'departmentId': departmentId,
    'departmentCode': departmentCode,
    'departmentName': departmentName,
    'category': category,
    'categoryLabel': categoryLabel,
    'scopeType': scopeType,
    'isPrimary': isPrimary,
    'headOfficeId': headOfficeId,
    'headOfficeName': headOfficeName,
    'projectId': projectId,
    'siteId': siteId,
    'siteName': siteName,
  };

  @override
  List<Object?> get props => [
    departmentId,
    departmentCode,
    departmentName,
    category,
    categoryLabel,
    scopeType,
    isPrimary,
    headOfficeId,
    headOfficeName,
    projectId,
    siteId,
    siteName,
  ];
}

class AttendanceAnchorResolution extends Equatable {
  final String? siteId;
  final String? siteName;
  final String? headOfficeId;
  final String? headOfficeName;
  final bool requiresSite;
  final Map<String, String> availableSites;
  final List<String> projectIds;

  const AttendanceAnchorResolution({
    this.siteId,
    this.siteName,
    this.headOfficeId,
    this.headOfficeName,
    this.requiresSite = false,
    this.availableSites = const {},
    this.projectIds = const [],
  });

  bool get hasAnchor =>
      (siteId != null && siteId!.isNotEmpty) ||
      (headOfficeId != null && headOfficeId!.isNotEmpty);

  @override
  List<Object?> get props => [
    siteId,
    siteName,
    headOfficeId,
    headOfficeName,
    requiresSite,
    availableSites,
    projectIds,
  ];
}

AttendanceAnchorResolution resolveAttendanceAnchor({
  required Iterable<String> roles,
  required List<RoleAssignment> assignments,
  required List<DepartmentMembership> departments,
  String? fallbackHeadOfficeId,
  String? fallbackHeadOfficeName,
  String? fallbackSiteId,
  String? fallbackSiteName,
  Map<String, String> fallbackSites = const {},
}) {
  final availableSites = <String, String>{};
  for (final a in assignments) {
    if (a.siteId != null && a.siteId!.isNotEmpty) {
      availableSites[a.siteId!] = a.siteName ?? a.siteId!;
    }
  }
  for (final d in departments) {
    if (d.siteId != null && d.siteId!.isNotEmpty) {
      availableSites.putIfAbsent(d.siteId!, () => d.siteName ?? d.siteId!);
    }
  }
  for (final entry in fallbackSites.entries) {
    if (entry.key.isNotEmpty) {
      availableSites.putIfAbsent(entry.key, () => entry.value);
    }
  }
  if (fallbackSiteId != null && fallbackSiteId.isNotEmpty) {
    availableSites.putIfAbsent(
      fallbackSiteId,
      () => fallbackSiteName ?? fallbackSiteId,
    );
  }

  bool isSiteRequiringRoleKey(String raw) {
    final norm = raw.toUpperCase().replaceAll(' ', '_');
    return norm.contains('PROJECT_INCHARGE') ||
        norm.contains('PROJECT_DIRECTOR') ||
        norm.contains('SITE_INCHARGE') ||
        norm.contains('SITE_ENGINEER') ||
        norm.contains('SITE_SUPERVISOR') ||
        norm.contains('SAFETY_OFFICER') ||
        norm.contains('SAFETY_SUPERVISOR') ||
        norm.contains('FOREMAN') ||
        norm.contains('STORE_KEEPER');
  }

  final requiresSite =
      roles.any(isSiteRequiringRoleKey) ||
      assignments.any(
        (a) =>
            a.scopeType == 'SITE' ||
            a.scopeType == 'PROJECT' ||
            isSiteRequiringRoleKey(a.roleKey) ||
            isSiteRequiringRoleKey(a.roleName),
      );

  final projectIds = assignments
      .map((a) => a.projectId)
      .whereType<String>()
      .where((id) => id.isNotEmpty)
      .toSet()
      .toList();

  if (availableSites.isNotEmpty) {
    final first = availableSites.entries.first;
    return AttendanceAnchorResolution(
      siteId: first.key,
      siteName: first.value,
      requiresSite: requiresSite,
      availableSites: availableSites,
      projectIds: projectIds,
    );
  }

  if (requiresSite) {
    return AttendanceAnchorResolution(
      requiresSite: true,
      projectIds: projectIds,
    );
  }

  String? hoId;
  String? hoName;

  for (final a in assignments) {
    if (a.headOfficeId != null && a.headOfficeId!.isNotEmpty) {
      hoId = a.headOfficeId;
      hoName = a.headOfficeName;
      break;
    }
  }

  if (hoId == null || hoId.isEmpty) {
    final primaryDepts = departments.where((d) => d.isPrimary);
    for (final d in [...primaryDepts, ...departments]) {
      if (d.headOfficeId != null && d.headOfficeId!.isNotEmpty) {
        hoId = d.headOfficeId;
        hoName = d.headOfficeName ?? d.departmentName;
        break;
      }
    }
  }

  if ((hoId == null || hoId.isEmpty) &&
      fallbackHeadOfficeId != null &&
      fallbackHeadOfficeId.isNotEmpty) {
    hoId = fallbackHeadOfficeId;
    hoName = fallbackHeadOfficeName;
  }

  return AttendanceAnchorResolution(
    headOfficeId: hoId,
    headOfficeName: hoName ?? (hoId != null ? 'Head Office' : null),
    requiresSite: false,
  );
}

class UserAccessContext extends Equatable {
  final String? employeeId;
  final String? companyId;
  final String? headOfficeId;
  final String? headOfficeName;
  final String? siteId;
  final String? siteName;
  final Map<String, String> sites;
  final bool isCompanyScoped;
  final Set<String> roles;
  final Set<String> permissions;
  final Set<String> operations;
  final DelegationFlags? delegations;
  final List<RoleAssignment> assignments;
  final List<DepartmentMembership> departments;

  const UserAccessContext({
    this.employeeId,
    this.companyId,
    this.headOfficeId,
    this.headOfficeName,
    this.siteId,
    this.siteName,
    this.sites = const {},
    required this.isCompanyScoped,
    required this.roles,
    required this.permissions,
    required this.operations,
    this.delegations,
    required this.assignments,
    this.departments = const [],
  });

  AttendanceAnchorResolution resolveAnchor() => resolveAttendanceAnchor(
    roles: roles,
    assignments: assignments,
    departments: departments,
    fallbackHeadOfficeId: headOfficeId,
    fallbackHeadOfficeName: headOfficeName,
    fallbackSiteId: siteId,
    fallbackSiteName: siteName,
    fallbackSites: sites,
  );

  factory UserAccessContext.fromMeJson(Map<String, dynamic> json) {
    final company = json['company'] as Map<String, dynamic>?;
    final employee = json['employee'] as Map<String, dynamic>?;
    final headOffice =
        (json['headOffice'] ??
                employee?['headOffice'] ??
                company?['headOffice'])
            as Map<String, dynamic>?;
    final site =
        (json['site'] ?? employee?['site'] ?? company?['site'])
            as Map<String, dynamic>?;
    final delegationsJson = json['delegations'] as Map<String, dynamic>?;
    final assignmentsJson = json['assignments'] as List<dynamic>? ?? const [];
    final departmentsJson = json['departments'] as List<dynamic>? ?? const [];
    final primaryDepartmentJson =
        json['primaryDepartment'] as Map<String, dynamic>?;

    final parsedAssignments = assignmentsJson
        .whereType<Map<String, dynamic>>()
        .map(RoleAssignment.fromJson)
        .toList();
    final parsedDepartments = departmentsJson
        .whereType<Map<String, dynamic>>()
        .map(DepartmentMembership.fromJson)
        .toList();
    final primaryDepartment = primaryDepartmentJson != null
        ? DepartmentMembership.fromJson(primaryDepartmentJson)
        : null;
    if (primaryDepartment != null &&
        !parsedDepartments.any(
          (d) => d.departmentId == primaryDepartment.departmentId,
        )) {
      parsedDepartments.insert(0, primaryDepartment);
    } else if (primaryDepartment != null) {
      final idx = parsedDepartments.indexWhere(
        (d) => d.departmentId == primaryDepartment.departmentId,
      );
      if (idx != -1 &&
          (parsedDepartments[idx].siteId == null ||
              parsedDepartments[idx].siteId!.isEmpty) &&
          primaryDepartment.siteId != null &&
          primaryDepartment.siteId!.isNotEmpty) {
        parsedDepartments[idx] = primaryDepartment;
      }
    }

    final parsedSites = <String, String>{};
    for (final rawList in [
      json['sites'],
      employee?['sites'],
      company?['sites'],
    ]) {
      if (rawList is List) {
        for (final item in rawList.whereType<Map<String, dynamic>>()) {
          final id = (item['siteId'] ?? item['id'])?.toString();
          if (id != null && id.isNotEmpty) {
            final name = (item['siteName'] ?? item['name'] ?? id).toString();
            parsedSites[id] = name;
          }
        }
      }
    }

    final resolvedSiteId =
        (json['siteId'] ??
                json['primarySiteId'] ??
                primaryDepartment?.siteId ??
                employee?['siteId'] ??
                employee?['primarySiteId'] ??
                site?['id'])
            ?.toString();
    final resolvedSiteName =
        (json['siteName'] ??
                primaryDepartment?.siteName ??
                primaryDepartment?.departmentName ??
                employee?['siteName'] ??
                site?['name'])
            ?.toString();

    final resolvedHoId =
        (json['headOfficeId'] ??
                employee?['headOfficeId'] ??
                company?['headOfficeId'] ??
                headOffice?['id'] ??
                parsedDepartments
                    .where(
                      (d) =>
                          d.headOfficeId != null && d.headOfficeId!.isNotEmpty,
                    )
                    .map((d) => d.headOfficeId)
                    .firstOrNull ??
                parsedAssignments
                    .where(
                      (a) =>
                          a.headOfficeId != null && a.headOfficeId!.isNotEmpty,
                    )
                    .map((a) => a.headOfficeId)
                    .firstOrNull)
            ?.toString();
    final resolvedHoName =
        (json['headOfficeName'] ??
                employee?['headOfficeName'] ??
                company?['headOfficeName'] ??
                headOffice?['name'] ??
                parsedDepartments
                    .where(
                      (d) =>
                          d.headOfficeId != null && d.headOfficeId!.isNotEmpty,
                    )
                    .map((d) => d.headOfficeName)
                    .firstOrNull ??
                parsedAssignments
                    .where(
                      (a) =>
                          a.headOfficeId != null && a.headOfficeId!.isNotEmpty,
                    )
                    .map((a) => a.headOfficeName)
                    .firstOrNull)
            ?.toString();

    return UserAccessContext(
      employeeId: (json['employeeId'] ?? employee?['id'])?.toString(),
      companyId: (company?['id'] ?? json['companyId'])?.toString(),
      headOfficeId: resolvedHoId,
      headOfficeName: resolvedHoName,
      siteId: resolvedSiteId,
      siteName: resolvedSiteName,
      sites: parsedSites,
      isCompanyScoped: json['isCompanyScoped'] as bool? ?? false,
      roles: Set<String>.from(
        (json['roles'] as List<dynamic>? ?? const []).map((e) => e.toString()),
      ),
      permissions: Set<String>.from(
        (json['permissions'] as List<dynamic>? ?? const []).map(
          (e) => e.toString(),
        ),
      ),
      operations: Set<String>.from(
        (json['operations'] as List<dynamic>? ?? const []).map(
          (e) => e.toString(),
        ),
      ),
      delegations: delegationsJson != null
          ? DelegationFlags.fromJson(delegationsJson)
          : null,
      assignments: parsedAssignments,
      departments: parsedDepartments,
    );
  }

  @override
  List<Object?> get props => [
    employeeId,
    companyId,
    headOfficeId,
    headOfficeName,
    isCompanyScoped,
    roles,
    permissions,
    operations,
    delegations,
    assignments,
    departments,
  ];
}
