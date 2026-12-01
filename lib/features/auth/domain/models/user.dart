import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/core/config/app_constants.dart';

enum UserRole {
  safetyOfficer(
    label: 'Safety Officer',
    code: 'SAFETY_OFFICER',
    description: 'Register labour, record attendance, conduct inspections and report hazards.',
  ),
  safetySupervisor(
    label: 'Safety Supervisor',
    code: 'SAFETY_SUPERVISOR',
    description: 'Monitor officers, review records and coordinate corrective actions.',
  ),
  safetyManager(
    label: 'Safety Manager',
    code: 'SAFETY_MANAGER',
    description: 'Manage safety operations, review reports and approve authorized actions.',
  ),
  projectInCharge(
    label: 'Project In-charge (PI)',
    code: 'PROJECT_IN_CHARGE',
    description: 'Handle authorized site exceptions, oversee escalations and coordinate departments.',
  ),
  siteEngineer(
    label: 'Site Engineer',
    code: 'SITE_ENGINEER',
    description: 'Resolve hazards and engineering-related safety actions assigned to the engineering team.',
  ),
  storeKeeper(
    label: 'Store Keeper',
    code: 'STORE_KEEPER',
    description: 'Manage physical inventory, issue materials, and receive consignments.',
  ),
  storeManager(
    label: 'Store Manager',
    code: 'STORE_MANAGER',
    description: 'Oversee store operations, approve purchase requests, and conduct stock audits.',
  ),
  storeExecutive(
    label: 'Store Executive',
    code: 'STORE_EXECUTIVE',
    description: 'Handle department requests, retainable asset tracking, and material receipts.',
  ),
  machineryManager(
    label: 'Machinery Manager',
    code: 'MACHINERY_MANAGER',
    description: 'Manage fleet assets, approve bookings, review operations, and oversee maintenance.',
  ),
  machinerySupervisor(
    label: 'Machinery Supervisor',
    code: 'MACHINERY_SUPERVISOR',
    description: 'Supervise site machine operations, assign operators, and conduct inspections.',
  ),
  machineryOperator(
    label: 'Machinery Operator',
    code: 'MACHINERY_OPERATOR',
    description: 'Operate site machinery, log start/close meters, and report breakdowns/fuel.',
  ),
  admin(
    label: 'Admin',
    code: 'ADMIN',
    description: 'Configure permissions, masters and site-level policies.',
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
    final lower = roleStr.toLowerCase().replaceAll('_', ' ').replaceAll('-', ' ').trim();
    if (lower.contains('admin') || lower.contains('owner') || lower.contains('super')) {
      return UserRole.admin;
    }

    if (lower.contains('safety')) {
      if (lower.contains('supervisor')) {
        return UserRole.safetySupervisor;
      }
      if (lower.contains('manager') || lower.contains('director') || lower.contains('head')) {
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
      if (lower.contains('manager') || lower.contains('head') || lower.contains('incharge')) {
        return UserRole.machineryManager;
      }
      if (lower.contains('supervisor') || lower.contains('lead') || lower.contains('foreman')) {
        return UserRole.machinerySupervisor;
      }
      return UserRole.machineryOperator;
    }

    if (lower.contains('store') ||
        lower.contains('warehouse') ||
        lower.contains('inventory') ||
        lower.contains('material')) {
      if (lower.contains('manager') || lower.contains('incharge') || lower.contains('in charge') || lower.contains('head')) {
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
    if (lower.contains('incharge') || lower.contains('in charge') || lower.contains('pi')) {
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
  final String department;
  final String companyId;
  final String companyName;
  final List<String> permissions;
  final List<String> authorizedProjects;
  final Map<String, List<String>> authorizedSitesByProject;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.department = 'Store',
    this.companyId = '',
    this.companyName = 'Sarjan Construction',
    this.permissions = const [],
    this.authorizedProjects = const [],
    this.authorizedSitesByProject = const {},
  });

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

  bool canAccessProject(String project) =>
      authorizedProjects.isEmpty || authorizedProjects.contains(project);

  List<String> sitesForProject(String project) {
    return authorizedSitesByProject[project] ?? const [];
  }

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? department,
    String? companyId,
    String? companyName,
    List<String>? permissions,
    List<String>? authorizedProjects,
    Map<String, List<String>>? authorizedSitesByProject,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      department: department ?? this.department,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      permissions: permissions ?? this.permissions,
      authorizedProjects: authorizedProjects ?? this.authorizedProjects,
      authorizedSitesByProject:
          authorizedSitesByProject ?? this.authorizedSitesByProject,
    );
  }

  const AuthUser.empty()
      : id = '',
        name = 'User',
        email = '',
        role = 'User',
        department = 'Store',
        companyId = '',
        companyName = '',
        permissions = const [],
        authorizedProjects = const [],
        authorizedSitesByProject = const {};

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
      department: dept,
      companyId: '',
      companyName: '',
      permissions: const [],
      authorizedProjects: const [],
      authorizedSitesByProject: const {},
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'department': department,
        'companyId': companyId,
        'companyName': companyName,
        'permissions': permissions,
        'authorizedProjects': authorizedProjects,
        'authorizedSitesByProject': authorizedSitesByProject,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {

    String extractString(dynamic val) {
      if (val == null) return '';
      if (val is String) return val.trim();
      if (val is Map) {
        return (val['name'] ?? val['roleName'] ?? val['title'] ?? val['code'] ?? val['label'] ?? '').toString().trim();
      }
      return val.toString().trim();
    }

    String roleRaw = '';
    if (json['role'] != null) {
      roleRaw = extractString(json['role']);
    } else if (json['roles'] is List && (json['roles'] as List).isNotEmpty) {
      roleRaw = extractString((json['roles'] as List).first);
    } else if (json['roleName'] != null) {
      roleRaw = extractString(json['roleName']);
    } else if (json['role_name'] != null) {
      roleRaw = extractString(json['role_name']);
    } else if (json['roleType'] != null) {
      roleRaw = extractString(json['roleType']);
    } else if (json['userRole'] != null) {
      roleRaw = extractString(json['userRole']);
    } else if (json['designation'] != null) {
      roleRaw = extractString(json['designation']);
    } else if (json['position'] != null) {
      roleRaw = extractString(json['position']);
    }
    if (roleRaw.isEmpty) {
      roleRaw = 'User';
    }

    String deptRaw = '';
    if (json['department'] != null) {
      deptRaw = extractString(json['department']);
    } else if (json['dept'] != null) {
      deptRaw = extractString(json['dept']);
    } else if (json['departmentName'] != null) {
      deptRaw = extractString(json['departmentName']);
    } else if (json['department_name'] != null) {
      deptRaw = extractString(json['department_name']);
    } else if (json['deptName'] != null) {
      deptRaw = extractString(json['deptName']);
    } else if (json['userDepartment'] != null) {
      deptRaw = extractString(json['userDepartment']);
    } else if (json['portal'] != null) {
      deptRaw = extractString(json['portal']);
    } else if (json['portal_type'] != null) {
      deptRaw = extractString(json['portal_type']);
    } else if (json['portalType'] != null) {
      deptRaw = extractString(json['portalType']);
    } else if (json['module'] != null) {
      deptRaw = extractString(json['module']);
    } else if (json['user_type'] != null) {
      deptRaw = extractString(json['user_type']);
    } else if (json['userType'] != null) {
      deptRaw = extractString(json['userType']);
    } else if (json['dept_code'] != null) {
      deptRaw = extractString(json['dept_code']);
    } else if (json['departmentCode'] != null) {
      deptRaw = extractString(json['departmentCode']);
    } else if (json['access_type'] != null) {
      deptRaw = extractString(json['access_type']);
    }

    final String departmentRaw;
    if (deptRaw.isNotEmpty) {
      departmentRaw = deptRaw;
    } else {
      final roleLower = roleRaw.toLowerCase();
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

    final nameRaw = json['name'] ??
        json['fullName'] ??
        json['full_name'] ??
        json['displayName'] ??
        json['adminDisplayName'] ??
        json['userName'] ??
        json['username'] ??
        (json['email'] is String
            ? (json['email'] as String).split('@').first
            : null) ??
        (json['loginId'] is String
            ? (json['loginId'] as String).split('@').first
            : null) ??
        'User';

    final emailRaw = json['email'] ??
        json['loginId'] ??
        json['adminLoginId'] ??
        json['username'] ??
        '';

    final companyIdRaw = json['companyId'] ??
        json['company_id'] ??
        json['tenantId'] ??
        json['x-company-id'] ??
        '';

    final companyNameRaw = json['companyName'] ??
        json['company_name'] ??
        json['companyCode'] ??
        json['legalName'] ??
        'Sarjan Construction';

    final List<String> permissionsRaw = [];
    final rawPerms = json['permissions'] ??
        json['authorities'] ??
        json['privileges'] ??
        json['scopes'] ??
        json['userPermissions'];
    if (rawPerms is List) {
      for (final p in rawPerms) {
        if (p is String && p.isNotEmpty) {
          permissionsRaw.add(p);
        } else if (p is Map) {
          final pStr = (p['name'] ?? p['code'] ?? p['permission'] ?? '').toString();
          if (pStr.isNotEmpty) permissionsRaw.add(pStr);
        }
      }
    }

    final authorizedProjectsRaw = (json['authorizedProjects'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];

    final sitesRaw = (json['authorizedSitesByProject'] as Map<String, dynamic>?)
            ?.map((k, v) => MapEntry(
                k, (v as List<dynamic>).map((e) => e.toString()).toList())) ??
        const <String, List<String>>{};

    return AuthUser(
      id: (json['id'] ?? json['sub'] ?? json['userId'] ?? json['principalId'] ?? json['adminPrincipalId'] ?? 'user').toString(),
      name: nameRaw.toString(),
      email: emailRaw.toString(),
      role: roleRaw,
      department: departmentRaw,
      companyId: companyIdRaw.toString(),
      companyName: companyNameRaw.toString(),
      permissions: permissionsRaw,
      authorizedProjects: authorizedProjectsRaw,
      authorizedSitesByProject: sitesRaw,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        department,
        companyId,
        companyName,
        permissions,
        authorizedProjects,
        authorizedSitesByProject,
      ];
}
