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
    final lower = roleStr
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .trim();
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
  final String? loginIdType;
  final String? status;
  final String role;
  final String? roleName;
  final String? functionalRoleKey;
  final String? functionalCategory;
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
  final String? tradeCategory;
  final String? contactPhone;
  final String? contactEmail;
  final String? joiningDate;
  final String? photoDocumentId;
  final String? photoUrl;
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
  final DepartmentMembership? primaryDepartment;
  final List<String> _authorizedProjects;
  final Map<String, List<String>> _authorizedSitesByProject;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.loginIdType,
    this.status,
    required this.role,
    this.roleName,
    this.functionalRoleKey,
    this.functionalCategory,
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
    this.tradeCategory,
    this.contactPhone,
    this.contactEmail,
    this.joiningDate,
    this.photoDocumentId,
    this.photoUrl,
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
    this.primaryDepartment,
    List<String> authorizedProjects = const [],
    Map<String, List<String>> authorizedSitesByProject = const {},
  }) : _authorizedProjects = authorizedProjects,
       _authorizedSitesByProject = authorizedSitesByProject;

  const AuthUser.empty()
    : id = '',
      name = 'User',
      email = '',
      loginIdType = null,
      status = null,
      role = 'User',
      roleName = null,
      functionalRoleKey = null,
      functionalCategory = null,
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
      tradeCategory = null,
      contactPhone = null,
      contactEmail = null,
      joiningDate = null,
      photoDocumentId = null,
      photoUrl = null,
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
      primaryDepartment = null,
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

  static bool _matchesMachinery(String value) {
    final upper = value.toUpperCase();
    return upper.contains('MACHIN') ||
        upper.contains('EQUIP') ||
        upper.contains('PLANT') ||
        upper.contains('P&M') ||
        upper.contains('FLEET');
  }

  static bool _matchesSafety(String value) {
    return value.toUpperCase().contains('SAFETY');
  }

  static bool _matchesStore(String value) {
    final upper = value.toUpperCase();
    return upper.contains('STORE') ||
        upper.contains('INVENT') ||
        upper.contains('WAREHOUSE') ||
        upper.contains('MATERIAL');
  }

  /// Resolves the module key ('MACHINERY', 'SAFETY', 'STORE') dynamically,
  /// prioritizing backend `functionalRoleKey`, `functionalCategory`, and `primaryDepartment`.
  String get resolvedModuleKey {
    if (AppConstants.demoDepartmentOverride != null) {
      final override = AppConstants.demoDepartmentOverride!;
      if (_matchesMachinery(override)) return 'MACHINERY';
      if (_matchesSafety(override)) return 'SAFETY';
      return 'STORE';
    }

    final candidates = [
      functionalRoleKey,
      functionalCategory,
      primaryDepartment?.category,
      primaryDepartment?.departmentName,
      department,
      roleName,
      role,
    ];
    for (final candidate in candidates) {
      if (candidate == null || candidate.trim().isEmpty) continue;
      if (_matchesMachinery(candidate)) return 'MACHINERY';
      if (_matchesSafety(candidate)) return 'SAFETY';
      if (_matchesStore(candidate)) return 'STORE';
    }

    if (roleType == UserRole.machineryManager ||
        roleType == UserRole.machinerySupervisor ||
        roleType == UserRole.machineryOperator ||
        operations.any((o) {
          final u = o.toUpperCase();
          return u.startsWith('MACH_') || u.startsWith('EQUIP_');
        }) ||
        permissions.any((p) {
          final u = p.toUpperCase();
          return u.startsWith('MACH_') || u.startsWith('EQUIP_');
        })) {
      return 'MACHINERY';
    }

    if (roleType == UserRole.safetyOfficer ||
        roleType == UserRole.safetySupervisor ||
        roleType == UserRole.safetyManager ||
        operations.any((o) => o.toUpperCase().contains('SAFETY')) ||
        permissions.any((p) => p.toUpperCase().startsWith('SAFETY_'))) {
      return 'SAFETY';
    }

    return 'STORE';
  }

  bool get isMachineryUser => resolvedModuleKey == 'MACHINERY';

  bool get isSafetyUser => resolvedModuleKey == 'SAFETY';

  bool get isStoreUser => resolvedModuleKey == 'STORE';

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

  UserAccessContext toAccessContext() {
    final effectiveDepartments = <DepartmentMembership>[...departments];
    if (primaryDepartment != null &&
        !effectiveDepartments.any(
          (d) => d.departmentId == primaryDepartment!.departmentId,
        )) {
      effectiveDepartments.insert(0, primaryDepartment!);
    } else if (primaryDepartment != null) {
      final idx = effectiveDepartments.indexWhere(
        (d) => d.departmentId == primaryDepartment!.departmentId,
      );
      if (idx != -1 &&
          (effectiveDepartments[idx].siteId == null ||
              effectiveDepartments[idx].siteId!.isEmpty) &&
          primaryDepartment!.siteId != null &&
          primaryDepartment!.siteId!.isNotEmpty) {
        effectiveDepartments[idx] = primaryDepartment!;
      }
    }

    return UserAccessContext(
      employeeId: employeeId,
      companyId: companyId.isEmpty ? null : companyId,
      headOfficeId: headOfficeId ?? primaryDepartment?.headOfficeId,
      headOfficeName: headOfficeName ?? primaryDepartment?.headOfficeName,
      siteId: siteId ?? primaryDepartment?.siteId,
      siteName:
          siteName ??
          primaryDepartment?.siteName ??
          primaryDepartment?.departmentName,
      sites: sites,
      isCompanyScoped: isCompanyScoped,
      roles: Set<String>.from(roles.isNotEmpty ? roles : [role]),
      permissions: Set<String>.from(permissions),
      operations: Set<String>.from(operations),
      delegations: delegations,
      assignments: assignments,
      departments: effectiveDepartments,
    );
  }

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? loginIdType,
    String? status,
    String? role,
    String? roleName,
    String? functionalRoleKey,
    String? functionalCategory,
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
    String? tradeCategory,
    String? contactPhone,
    String? contactEmail,
    String? joiningDate,
    String? photoDocumentId,
    String? photoUrl,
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
    DepartmentMembership? primaryDepartment,
    List<String>? authorizedProjects,
    Map<String, List<String>>? authorizedSitesByProject,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      loginIdType: loginIdType ?? this.loginIdType,
      status: status ?? this.status,
      role: role ?? this.role,
      roleName: roleName ?? this.roleName,
      functionalRoleKey: functionalRoleKey ?? this.functionalRoleKey,
      functionalCategory: functionalCategory ?? this.functionalCategory,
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
      tradeCategory: tradeCategory ?? this.tradeCategory,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      joiningDate: joiningDate ?? this.joiningDate,
      photoDocumentId: photoDocumentId ?? this.photoDocumentId,
      photoUrl: photoUrl ?? this.photoUrl,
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
      primaryDepartment: primaryDepartment ?? this.primaryDepartment,
      authorizedProjects: authorizedProjects ?? _authorizedProjects,
      authorizedSitesByProject:
          authorizedSitesByProject ?? _authorizedSitesByProject,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'loginIdType': loginIdType,
    'status': status,
    'role': role,
    'roleName': roleName,
    'functionalRoleKey': functionalRoleKey,
    'functionalCategory': functionalCategory,
    'roles': roles,
    'department': department,
    'permissions': permissions,
    'operations': operations,
    'employeeId': employeeId,
    'employeeCode': employeeCode,
    'designation': designation,
    'tradeCategory': tradeCategory,
    'contactPhone': contactPhone,
    'contactEmail': contactEmail,
    'joiningDate': joiningDate,
    'photoDocumentId': photoDocumentId,
    'photoUrl': photoUrl,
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
    'primaryDepartment': primaryDepartment?.toJson(),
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
    final headOfficeMap =
        (json['headOffice'] ??
                employeeMap?['headOffice'] ??
                companyMap?['headOffice'])
            as Map<String, dynamic>?;
    final siteMap =
        (json['site'] ?? employeeMap?['site'] ?? companyMap?['site'])
            as Map<String, dynamic>?;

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
            parsedSites[sid] = (item['siteName'] ?? item['name'] ?? sid)
                .toString();
          }
        }
      }
    }

    final parsedRoles =
        (json['roles'] as List<dynamic>?)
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

    final assignmentsList =
        (json['assignments'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(RoleAssignment.fromJson)
            .toList() ??
        const <RoleAssignment>[];

    final departmentsList =
        (json['departments'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(DepartmentMembership.fromJson)
            .toList() ??
        const <DepartmentMembership>[];

    final primaryDepartmentJson =
        json['primaryDepartment'] as Map<String, dynamic>?;
    final primaryDepartmentObj = primaryDepartmentJson != null
        ? DepartmentMembership.fromJson(primaryDepartmentJson)
        : null;

    final permissionsRaw = <String>[];
    final rawPerms =
        json['permissions'] ??
        json['authorities'] ??
        json['privileges'] ??
        json['scopes'];
    if (rawPerms is List) {
      for (final p in rawPerms) {
        if (p is String && p.isNotEmpty) {
          permissionsRaw.add(p);
        } else if (p is Map) {
          final pStr = (p['name'] ?? p['code'] ?? p['permission'] ?? '')
              .toString();
          if (pStr.isNotEmpty) permissionsRaw.add(pStr);
        }
      }
    }

    final deptFromJson = extractString(json['department']);
    final primaryDept =
        primaryDepartmentObj ??
        departmentsList.where((d) => d.isPrimary).firstOrNull ??
        departmentsList.firstOrNull;
    final functionalRoleKeyRaw = json['functionalRoleKey']?.toString().trim();
    final functionalCategoryRaw = json['functionalCategory']?.toString().trim();
    String departmentRaw;
    if (deptFromJson.isNotEmpty) {
      departmentRaw = deptFromJson;
    } else if (primaryDept != null && primaryDept.departmentName.isNotEmpty) {
      departmentRaw = primaryDept.departmentName;
    } else if (functionalCategoryRaw != null &&
        functionalCategoryRaw.isNotEmpty) {
      departmentRaw = functionalCategoryRaw;
    } else if (functionalRoleKeyRaw != null &&
        functionalRoleKeyRaw.isNotEmpty) {
      departmentRaw = functionalRoleKeyRaw;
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

    final authorizedProjectsRaw =
        (json['authorizedProjects'] as List<dynamic>?)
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
      id:
          (json['id'] ??
                  json['sub'] ??
                  json['userId'] ??
                  json['principalId'] ??
                  '')
              .toString(),
      name:
          (json['displayName'] ??
                  json['name'] ??
                  json['fullName'] ??
                  json['adminDisplayName'] ??
                  '')
              .toString(),
      email:
          (json['loginId'] ??
                  json['email'] ??
                  json['contactEmail'] ??
                  json['adminLoginId'] ??
                  '')
              .toString(),
      loginIdType: json['loginIdType']?.toString(),
      status: json['status']?.toString(),
      role: primaryRole,
      roleName: json['roleName']?.toString(),
      functionalRoleKey: functionalRoleKeyRaw,
      functionalCategory: functionalCategoryRaw,
      roles: parsedRoles.isNotEmpty ? parsedRoles : [primaryRole],
      department: departmentRaw,
      permissions: permissionsRaw,
      operations:
          (json['operations'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      employeeId: (json['employeeId'] ?? employeeMap?['id'])?.toString(),
      employeeCode: (json['employeeCode'] ?? employeeMap?['code'])?.toString(),
      designation: json['designation']?.toString(),
      tradeCategory: json['tradeCategory']?.toString(),
      contactPhone: json['contactPhone']?.toString(),
      contactEmail: json['contactEmail']?.toString(),
      joiningDate: json['joiningDate']?.toString(),
      photoDocumentId:
          (json['photoDocumentId'] ?? employeeMap?['photoDocumentId'])
              ?.toString(),
      photoUrl: (json['photoUrl'] ?? employeeMap?['photoUrl'])?.toString(),
      companyId: (companyMap?['id'] ?? json['companyId'] ?? '').toString(),
      companyCode: (companyMap?['code'] ?? json['companyCode'])?.toString(),
      companyName:
          (companyMap?['name'] ??
                  json['companyName'] ??
                  json['companyCode'] ??
                  'Sarjan Construction')
              .toString(),
      headOfficeId:
          (json['headOfficeId'] ??
                  primaryDepartmentObj?.headOfficeId ??
                  employeeMap?['headOfficeId'] ??
                  companyMap?['headOfficeId'] ??
                  headOfficeMap?['id'])
              ?.toString(),
      headOfficeName:
          (json['headOfficeName'] ??
                  primaryDepartmentObj?.headOfficeName ??
                  employeeMap?['headOfficeName'] ??
                  companyMap?['headOfficeName'] ??
                  headOfficeMap?['name'])
              ?.toString(),
      siteId:
          (json['siteId'] ??
                  json['primarySiteId'] ??
                  primaryDepartmentObj?.siteId ??
                  employeeMap?['siteId'] ??
                  employeeMap?['primarySiteId'] ??
                  siteMap?['id'])
              ?.toString(),
      siteName:
          (json['siteName'] ??
                  primaryDepartmentObj?.siteName ??
                  primaryDepartmentObj?.departmentName ??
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
      primaryDepartment: primaryDepartmentObj,
      authorizedProjects: authorizedProjectsRaw,
      authorizedSitesByProject: sitesMapRaw,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    loginIdType,
    status,
    role,
    roleName,
    functionalRoleKey,
    functionalCategory,
    roles,
    department,
    permissions,
    operations,
    companyId,
    companyName,
    photoDocumentId,
    photoUrl,
    isCompanyScoped,
    mfaEnabled,
    mfaType,
    delegations,
    assignments,
    _authorizedProjects,
    _authorizedSitesByProject,
  ];
}
