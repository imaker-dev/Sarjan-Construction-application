import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/core/config/app_constants.dart';
import 'package:sarjan_construction/features/auth/domain/models/access_context.dart';

enum UserRole {
  safetyOfficer(
    label: 'Safety Officer',
    code: 'SAFETY_OFFICER',
    description:
        'Register labour, record attendance, conduct inspections and report hazards.',
  ),
  safetySupervisor(
    label: 'Safety Supervisor',
    code: 'SAFETY_SUPERVISOR',
    description:
        'Monitor officers, review records and coordinate corrective actions.',
  ),
  safetyManager(
    label: 'Safety Manager',
    code: 'SAFETY_MANAGER',
    description:
        'Manage safety operations, review reports and approve authorized actions.',
  ),
  projectInCharge(
    label: 'Project In-charge (PI)',
    code: 'PROJECT_IN_CHARGE',
    description:
        'Handle authorized site exceptions, oversee escalations and coordinate departments.',
  ),
  siteEngineer(
    label: 'Site Engineer',
    code: 'SITE_ENGINEER',
    description:
        'Resolve hazards and engineering-related safety actions assigned to the engineering team.',
  ),
  storeKeeper(
    label: 'Store Keeper',
    code: 'STORE_KEEPER',
    description:
        'Manage physical inventory, issue materials, and receive consignments.',
  ),
  storeManager(
    label: 'Store Manager',
    code: 'STORE_MANAGER',
    description:
        'Oversee store operations, approve purchase requests, and conduct stock audits.',
  ),
  storeExecutive(
    label: 'Store Executive',
    code: 'STORE_EXECUTIVE',
    description:
        'Handle department requests, retainable asset tracking, and material receipts.',
  ),
  machineryManager(
    label: 'Machinery Manager',
    code: 'MACHINERY_MANAGER',
    description:
        'Manage fleet assets, approve bookings, review operations, and oversee maintenance.',
  ),
  machinerySupervisor(
    label: 'Machinery Supervisor',
    code: 'MACHINERY_SUPERVISOR',
    description:
        'Supervise site machine operations, assign operators, and conduct inspections.',
  ),
  machineryOperator(
    label: 'Machinery Operator',
    code: 'MACHINERY_OPERATOR',
    description:
        'Operate site machinery, log start/close meters, and report breakdowns/fuel.',
  ),
  admin(
    label: 'Admin',
    code: 'ADMIN',
    description: 'Configure permissions, masters and site-level policies.',
  ),
  employee(
    label: 'Employee',
    code: 'EMPLOYEE',
    description:
        'Access self-service attendance, tasks, and assigned site operations.',
  );

  final String label;
  final String code;
  final String description;

  const UserRole({
    required this.label,
    required this.code,
    required this.description,
  });

  static UserRole fromString(String roleStr) {
    final lower =
        roleStr.toLowerCase().replaceAll('_', ' ').replaceAll('-', ' ').trim();
    if (lower.contains('admin') ||
        lower.contains('owner') ||
        lower.contains('super')) {
      return UserRole.admin;
    }

    if (lower.contains('safety')) {
      if (lower.contains('supervisor')) {
        return UserRole.safetySupervisor;
      }
      if (lower.contains('manager') ||
          lower.contains('director') ||
          lower.contains('head')) {
        return UserRole.safetyManager;
      }
      return UserRole.safetyOfficer;
    }

    if (lower.contains('machin') ||
        lower.contains('equipment') ||
        lower.contains('p&m') ||
        lower.contains('fleet') ||
        lower.contains('plant') ||
        lower.contains('operator') ||
        lower.contains('mechanic')) {
      if (lower.contains('manager') ||
          lower.contains('head') ||
          lower.contains('incharge')) {
        return UserRole.machineryManager;
      }
      if (lower.contains('supervisor') ||
          lower.contains('lead') ||
          lower.contains('foreman')) {
        return UserRole.machinerySupervisor;
      }
      return UserRole.machineryOperator;
    }

    if (lower.contains('store') ||
        lower.contains('warehouse') ||
        lower.contains('inventory') ||
        lower.contains('material')) {
      if (lower.contains('manager') ||
          lower.contains('incharge') ||
          lower.contains('in charge') ||
          lower.contains('head')) {
        return UserRole.storeManager;
      }
      if (lower.contains('executive') || lower.contains('officer')) {
        return UserRole.storeExecutive;
      }
      return UserRole.storeKeeper;
    }
    if (lower.contains('engineer') || lower.contains('tech')) {
      return UserRole.siteEngineer;
    }
    if (lower.contains('incharge') ||
        lower.contains('in charge') ||
        lower.contains('pi')) {
      return UserRole.projectInCharge;
    }

    return UserRole.storeKeeper;
  }
}

class AuthUser extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role;
  final List<String> roles;
  final String department;
  final String companyId;
  final String? companyCode;
  final String companyName;
  final List<String> permissions;
  final List<String> operations;
  final String? employeeId;
  final String? employeeCode;
  final String? designation;
  final String? headOfficeId;
  final String? headOfficeName;
  final String? siteId;
  final String? siteName;
  final Map<String, String> sites;
  final bool isPlatform;
  final bool isCompanyScoped;
  final bool mfaEnabled;
  final String? mfaType;
  final DelegationFlags? delegations;
  final List<RoleAssignment> assignments;
  final List<DepartmentMembership> departments;
  final List<String> _authorizedProjects;
  final Map<String, List<String>> _authorizedSitesByProject;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.roles = const [],
    this.department = 'Store',
    this.companyId = '',
    this.companyCode,
    this.companyName = 'Sarjan Construction',
    this.permissions = const [],
    this.operations = const [],
    this.employeeId,
    this.employeeCode,
    this.designation,
    this.headOfficeId,
    this.headOfficeName,
    this.siteId,
    this.siteName,
    this.sites = const {},
    this.isPlatform = false,
    this.isCompanyScoped = false,
    this.mfaEnabled = false,
    this.mfaType,
    this.delegations,
    this.assignments = const [],
    this.departments = const [],
    List<String> authorizedProjects = const [],
    Map<String, List<String>> authorizedSitesByProject = const {},
  })  : _authorizedProjects = authorizedProjects,
        _authorizedSitesByProject = authorizedSitesByProject;

  const AuthUser.empty()
      : id = '',
        name = 'User',
        email = '',
        role = 'User',
        roles = const [],
        department = 'Store',
        companyId = '',
        companyCode = null,
        companyName = '',
        permissions = const [],
        operations = const [],
        employeeId = null,
        employeeCode = null,
        designation = null,
        headOfficeId = null,
        headOfficeName = null,
        siteId = null,
        siteName = null,
        sites = const {},
        isPlatform = false,
        isCompanyScoped = false,
        mfaEnabled = false,
        mfaType = null,
        delegations = null,
        assignments = const [],
        departments = const [],
        _authorizedProjects = const [],
        _authorizedSitesByProject = const {};

  static AuthUser forRole(UserRole userRole) {
    String dept = 'Store';
    if (userRole.code.startsWith('SAFETY_')) {
      dept = 'Safety';
    } else if (userRole.code.startsWith('MACHINERY_')) {
      dept = 'Machinery';
    }
    return AuthUser(
      id: '',
      name: userRole.label,
      email: '',
      role: userRole.label,
      roles: [userRole.code],
      department: dept,
      companyId: '',
      companyName: '',
    );
  }

  UserRole get roleType => UserRole.fromString(role);

  bool get isAdmin =>
      roleType == UserRole.admin ||
      role.toLowerCase().contains('admin') ||
      role.toLowerCase().contains('owner');

  bool get isMachineryUser {
    if (AppConstants.demoDepartmentOverride != null) {
      final override = AppConstants.demoDepartmentOverride!.toLowerCase();
      return override.contains('machin') || override.contains('equip');
    }
    final deptLower = department.toLowerCase();
    final roleLower = role.toLowerCase();
    return deptLower.contains('machin') ||
        deptLower.contains('equip') ||
        deptLower.contains('plant') ||
        deptLower.contains('p&m') ||
        deptLower.contains('fleet') ||
        roleLower.contains('machin') ||
        roleLower.contains('operator') ||
        roleLower.contains('fleet') ||
        roleType == UserRole.machineryManager ||
        roleType == UserRole.machinerySupervisor ||
        roleType == UserRole.machineryOperator ||
        permissions.any((p) =>
            p.toUpperCase().startsWith('MACH_') ||
            p.toUpperCase().startsWith('EQUIP_'));
  }

  bool get isSafetyUser {
    if (AppConstants.demoDepartmentOverride != null) {
      return AppConstants.demoDepartmentOverride!.toLowerCase().contains('safety');
    }
    if (isMachineryUser) return false;
    final deptLower = department.toLowerCase();
    final roleLower = role.toLowerCase();
    return deptLower.contains('safety') ||
        roleLower.contains('safety') ||
        roleType == UserRole.safetyOfficer ||
        roleType == UserRole.safetySupervisor ||
        roleType == UserRole.safetyManager ||
        permissions.any((p) => p.toUpperCase().startsWith('SAFETY_'));
  }

  bool get isStoreUser => !isSafetyUser && !isMachineryUser;

  bool hasPermission(String permissionKey) {
    if (isAdmin) return true;
    return permissions.contains(permissionKey);
  }

  List<String> get authorizedProjects {
    if (_authorizedProjects.isNotEmpty) return _authorizedProjects;
    return assignments
        .map((a) => a.projectName ?? a.projectId)
        .whereType<String>()
        .toSet()
        .toList();
  }

  bool canAccessProject(String project) =>
      authorizedProjects.isEmpty || authorizedProjects.contains(project);

  List<String> sitesForProject(String project) {
    final explicit = _authorizedSitesByProject[project];
    if (explicit != null) return explicit;
    return assignments
        .where((a) => (a.projectName ?? a.projectId) == project)
        .map((a) => a.siteName ?? a.siteId)
        .whereType<String>()
        .toSet()
        .toList();
  }

  Map<String, List<String>> get authorizedSitesByProject {
    if (_authorizedSitesByProject.isNotEmpty) return _authorizedSitesByProject;
    final map = <String, List<String>>{};
    for (final project in authorizedProjects) {
      map[project] = sitesForProject(project);
    }
    return map;
  }

  AttendanceAnchorResolution resolveAttendanceAnchor() =>
      toAccessContext().resolveAnchor();

  UserAccessContext toAccessContext() => UserAccessContext(
        employeeId: employeeId,
        companyId: companyId.isEmpty ? null : companyId,
        headOfficeId: headOfficeId,
        headOfficeName: headOfficeName,
        siteId: siteId,
        siteName: siteName,
        sites: sites,
        isCompanyScoped: isCompanyScoped,
        roles: Set<String>.from(roles.isNotEmpty ? roles : [role]),
        permissions: Set<String>.from(permissions),
        operations: Set<String>.from(operations),
        delegations: delegations,
        assignments: assignments,
        departments: departments,
      );

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    List<String>? roles,
    String? department,
    String? companyId,
    String? companyCode,
    String? companyName,
    List<String>? permissions,
    List<String>? operations,
    String? employeeId,
    String? employeeCode,
    String? designation,
    String? headOfficeId,
    String? headOfficeName,
    String? siteId,
    String? siteName,
    Map<String, String>? sites,
    bool? isPlatform,
    bool? isCompanyScoped,
    bool? mfaEnabled,
    String? mfaType,
    DelegationFlags? delegations,
    List<RoleAssignment>? assignments,
    List<DepartmentMembership>? departments,
    List<String>? authorizedProjects,
    Map<String, List<String>>? authorizedSitesByProject,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      roles: roles ?? this.roles,
      department: department ?? this.department,
      companyId: companyId ?? this.companyId,
      companyCode: companyCode ?? this.companyCode,
      companyName: companyName ?? this.companyName,
      permissions: permissions ?? this.permissions,
      operations: operations ?? this.operations,
      employeeId: employeeId ?? this.employeeId,
      employeeCode: employeeCode ?? this.employeeCode,
      designation: designation ?? this.designation,
      headOfficeId: headOfficeId ?? this.headOfficeId,
      headOfficeName: headOfficeName ?? this.headOfficeName,
      siteId: siteId ?? this.siteId,
      siteName: siteName ?? this.siteName,
      sites: sites ?? this.sites,
      isPlatform: isPlatform ?? this.isPlatform,
      isCompanyScoped: isCompanyScoped ?? this.isCompanyScoped,
      mfaEnabled: mfaEnabled ?? this.mfaEnabled,
      mfaType: mfaType ?? this.mfaType,
      delegations: delegations ?? this.delegations,
      assignments: assignments ?? this.assignments,
      departments: departments ?? this.departments,
      authorizedProjects: authorizedProjects ?? _authorizedProjects,
      authorizedSitesByProject:
          authorizedSitesByProject ?? _authorizedSitesByProject,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'roles': roles,
        'department': department,
        'permissions': permissions,
        'operations': operations,
        'employeeId': employeeId,
        'employeeCode': employeeCode,
        'designation': designation,
        'companyId': companyId,
        'companyCode': companyCode,
        'companyName': companyName,
        'headOfficeId': headOfficeId,
        'headOfficeName': headOfficeName,
        'siteId': siteId,
        'siteName': siteName,
        'sites': sites.entries
            .map((e) => {'siteId': e.key, 'siteName': e.value})
            .toList(),
        'isPlatform': isPlatform,
        'isCompanyScoped': isCompanyScoped,
        'mfaEnabled': mfaEnabled,
        'mfaType': mfaType,
        'delegations': delegations?.toJson(),
        'assignments': assignments.map((a) => a.toJson()).toList(),
        'departments': departments.map((d) => d.toJson()).toList(),
        'authorizedProjects': _authorizedProjects,
        'authorizedSitesByProject': _authorizedSitesByProject,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    String extractString(dynamic val) {
      if (val == null) return '';
      if (val is String) return val.trim();
      if (val is Map) {
        return (val['name'] ??
                val['roleName'] ??
                val['title'] ??
                val['code'] ??
                val['label'] ??
                '')
            .toString()
            .trim();
      }
      return val.toString().trim();
    }

    final companyMap = json['company'] is Map<String, dynamic>
        ? json['company'] as Map<String, dynamic>
        : null;
    final employeeMap = json['employee'] is Map<String, dynamic>
        ? json['employee'] as Map<String, dynamic>
        : null;
    final headOfficeMap = (json['headOffice'] ??
            employeeMap?['headOffice'] ??
            companyMap?['headOffice']) as Map<String, dynamic>?;
    final siteMap = (json['site'] ??
            employeeMap?['site'] ??
            companyMap?['site']) as Map<String, dynamic>?;

    final parsedSites = <String, String>{};
    for (final rawList in [
      json['sites'],
      employeeMap?['sites'],
      companyMap?['sites'],
    ]) {
      if (rawList is List) {
        for (final item in rawList.whereType<Map<String, dynamic>>()) {
          final sid = (item['siteId'] ?? item['id'])?.toString();
          if (sid != null && sid.isNotEmpty) {
            parsedSites[sid] =
                (item['siteName'] ?? item['name'] ?? sid).toString();
          }
        }
      }
    }

    final parsedRoles = (json['roles'] as List<dynamic>?)
            ?.map(extractString)
            .where((e) => e.isNotEmpty)
            .toList() ??
        const <String>[];
    final roleStr = extractString(json['role']);
    final primaryRole = roleStr.isNotEmpty
        ? roleStr
        : (parsedRoles.isNotEmpty ? parsedRoles.first : 'USER');

    final delegationsMap = json['delegations'] is Map<String, dynamic>
        ? json['delegations'] as Map<String, dynamic>
        : null;

    final assignmentsList = (json['assignments'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(RoleAssignment.fromJson)
            .toList() ??
        const <RoleAssignment>[];

    final departmentsList = (json['departments'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(DepartmentMembership.fromJson)
            .toList() ??
        const <DepartmentMembership>[];

    final permissionsRaw = <String>[];
    final rawPerms = json['permissions'] ??
        json['authorities'] ??
        json['privileges'] ??
        json['scopes'];
    if (rawPerms is List) {
      for (final p in rawPerms) {
        if (p is String && p.isNotEmpty) {
          permissionsRaw.add(p);
        } else if (p is Map) {
          final pStr =
              (p['name'] ?? p['code'] ?? p['permission'] ?? '').toString();
          if (pStr.isNotEmpty) permissionsRaw.add(pStr);
        }
      }
    }

    final deptFromJson = extractString(json['department']);
    final primaryDept = departmentsList.where((d) => d.isPrimary).firstOrNull ??
        departmentsList.firstOrNull;
    String departmentRaw;
    if (deptFromJson.isNotEmpty) {
      departmentRaw = deptFromJson;
    } else if (primaryDept != null && primaryDept.departmentName.isNotEmpty) {
      departmentRaw = primaryDept.departmentName;
    } else {
      final roleLower = primaryRole.toLowerCase();
      if (roleLower.contains('safety')) {
        departmentRaw = 'Safety';
      } else if (roleLower.contains('machin') ||
          roleLower.contains('operator') ||
          roleLower.contains('equip') ||
          roleLower.contains('fleet') ||
          roleLower.contains('plant')) {
        departmentRaw = 'Machinery';
      } else {
        departmentRaw = 'Store';
      }
    }

    final authorizedProjectsRaw = (json['authorizedProjects'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];

    final sitesMapRaw =
        (json['authorizedSitesByProject'] as Map<String, dynamic>?)?.map(
              (k, v) => MapEntry(
                k,
                (v as List<dynamic>).map((e) => e.toString()).toList(),
              ),
            ) ??
            const <String, List<String>>{};

    return AuthUser(
      id: (json['id'] ??
              json['sub'] ??
              json['userId'] ??
              json['principalId'] ??
              '')
          .toString(),
      name: (json['displayName'] ??
              json['name'] ??
              json['fullName'] ??
              json['adminDisplayName'] ??
              '')
          .toString(),
      email: (json['loginId'] ??
              json['email'] ??
              json['contactEmail'] ??
              json['adminLoginId'] ??
              '')
          .toString(),
      role: primaryRole,
      roles: parsedRoles.isNotEmpty ? parsedRoles : [primaryRole],
      department: departmentRaw,
      permissions: permissionsRaw,
      operations: (json['operations'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      employeeId: (json['employeeId'] ?? employeeMap?['id'])?.toString(),
      employeeCode:
          (json['employeeCode'] ?? employeeMap?['code'])?.toString(),
      designation: json['designation']?.toString(),
      companyId: (companyMap?['id'] ?? json['companyId'] ?? '').toString(),
      companyCode: (companyMap?['code'] ?? json['companyCode'])?.toString(),
      companyName: (companyMap?['name'] ??
              json['companyName'] ??
              json['companyCode'] ??
              'Sarjan Construction')
          .toString(),
      headOfficeId: (json['headOfficeId'] ??
              employeeMap?['headOfficeId'] ??
              companyMap?['headOfficeId'] ??
              headOfficeMap?['id'])
          ?.toString(),
      headOfficeName: (json['headOfficeName'] ??
              employeeMap?['headOfficeName'] ??
              companyMap?['headOfficeName'] ??
              headOfficeMap?['name'])
          ?.toString(),
      siteId: (json['siteId'] ??
              json['primarySiteId'] ??
              employeeMap?['siteId'] ??
              employeeMap?['primarySiteId'] ??
              siteMap?['id'])
          ?.toString(),
      siteName: (json['siteName'] ??
              employeeMap?['siteName'] ??
              siteMap?['name'])
          ?.toString(),
      sites: parsedSites,
      isPlatform:
          (companyMap?['isPlatform'] ?? json['isPlatform']) as bool? ?? false,
      isCompanyScoped: json['isCompanyScoped'] as bool? ?? false,
      mfaEnabled: json['mfaEnabled'] as bool? ?? false,
      mfaType: json['mfaType']?.toString(),
      delegations: delegationsMap != null
          ? DelegationFlags.fromJson(delegationsMap)
          : null,
      assignments: assignmentsList,
      departments: departmentsList,
      authorizedProjects: authorizedProjectsRaw,
      authorizedSitesByProject: sitesMapRaw,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        roles,
        department,
        permissions,
        operations,
        companyId,
        companyName,
        isCompanyScoped,
        mfaEnabled,
        mfaType,
        delegations,
        assignments,
        _authorizedProjects,
        _authorizedSitesByProject,
      ];
}
