import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/auth/domain/models/access_context.dart';

enum UserRole {
  admin,
  projectInCharge,
  siteEngineer,
  safetyOfficer,
  safetySupervisor,
  safetyManager,
  employee,
}

class AuthUser extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role;
  final List<String> roles;
  final String department;
  final List<String> permissions;
  final List<String> operations;
  final String? employeeId;
  final String? employeeCode;
  final String? designation;
  final String? companyId;
  final String? companyCode;
  final String? companyName;
  final bool isPlatform;
  final bool isCompanyScoped;
  final bool mfaEnabled;
  final String? mfaType;
  final DelegationFlags? delegations;
  final List<RoleAssignment> assignments;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.roles = const [],
    this.department = '',
    this.permissions = const [],
    this.operations = const [],
    this.employeeId,
    this.employeeCode,
    this.designation,
    this.companyId,
    this.companyCode,
    this.companyName,
    this.isPlatform = false,
    this.isCompanyScoped = false,
    this.mfaEnabled = false,
    this.mfaType,
    this.delegations,
    this.assignments = const [],
  });

  const AuthUser.empty()
      : id = '',
        name = '',
        email = '',
        role = 'EMPLOYEE',
        roles = const [],
        department = '',
        permissions = const [],
        operations = const [],
        employeeId = null,
        employeeCode = null,
        designation = null,
        companyId = null,
        companyCode = null,
        companyName = null,
        isPlatform = false,
        isCompanyScoped = false,
        mfaEnabled = false,
        mfaType = null,
        delegations = null,
        assignments = const [];

  UserRole get roleType {
    final normalized = role.toUpperCase();
    if (normalized.contains('ADMIN') || normalized == 'HO_ADMIN') {
      return UserRole.admin;
    }
    if (normalized.contains('INCHARGE') || normalized == 'PROJECT_INCHARGE') {
      return UserRole.projectInCharge;
    }
    if (normalized.contains('ENGINEER')) return UserRole.siteEngineer;
    if (normalized == 'SAFETY_OFFICER') return UserRole.safetyOfficer;
    if (normalized == 'SAFETY_SUPERVISOR') return UserRole.safetySupervisor;
    if (normalized == 'SAFETY_MANAGER') return UserRole.safetyManager;
    return UserRole.employee;
  }

  bool get isMachineryUser =>
      department.toUpperCase().contains('MACHINERY') ||
      role.toUpperCase().contains('MACHINERY');

  bool get isSafetyUser =>
      department.toUpperCase().contains('SAFETY') ||
      role.toUpperCase().contains('SAFETY');

  List<String> get authorizedProjects => assignments
      .map((a) => a.projectName ?? a.projectId)
      .whereType<String>()
      .toSet()
      .toList();

  bool hasPermission(String permissionKey) =>
      permissions.contains(permissionKey);

  List<String> sitesForProject(String project) => assignments
      .where((a) => (a.projectName ?? a.projectId) == project)
      .map((a) => a.siteName ?? a.siteId)
      .whereType<String>()
      .toSet()
      .toList();

  Map<String, List<String>> get authorizedSitesByProject {
    final map = <String, List<String>>{};
    for (final project in authorizedProjects) {
      map[project] = sitesForProject(project);
    }
    return map;
  }

  UserAccessContext toAccessContext() => UserAccessContext(
        employeeId: employeeId,
        companyId: companyId,
        isCompanyScoped: isCompanyScoped,
        roles: Set<String>.from(roles.isNotEmpty ? roles : [role]),
        permissions: Set<String>.from(permissions),
        operations: Set<String>.from(operations),
        delegations: delegations,
        assignments: assignments,
      );

  AuthUser copyWith({
    bool? mfaEnabled,
    String? mfaType,
    bool clearMfaType = false,
  }) {
    return AuthUser(
      id: id,
      name: name,
      email: email,
      role: role,
      roles: roles,
      permissions: permissions,
      operations: operations,
      employeeId: employeeId,
      employeeCode: employeeCode,
      designation: designation,
      companyId: companyId,
      companyCode: companyCode,
      companyName: companyName,
      isPlatform: isPlatform,
      isCompanyScoped: isCompanyScoped,
      mfaEnabled: mfaEnabled ?? this.mfaEnabled,
      mfaType: clearMfaType ? null : (mfaType ?? this.mfaType),
      delegations: delegations,
      assignments: assignments,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': name,
        'loginId': email,
        'role': role,
        'roles': roles,
        'permissions': permissions,
        'operations': operations,
        'employeeId': employeeId,
        'employeeCode': employeeCode,
        'designation': designation,
        'companyId': companyId,
        'companyCode': companyCode,
        'companyName': companyName,
        'isPlatform': isPlatform,
        'isCompanyScoped': isCompanyScoped,
        'mfaEnabled': mfaEnabled,
        'mfaType': mfaType,
        'delegations': delegations?.toJson(),
        'assignments': assignments.map((a) => a.toJson()).toList(),
      };

  /// Parses both `/auth/login` `user` payload and `/auth/me` payload.
  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final companyMap = json['company'] is Map<String, dynamic>
        ? json['company'] as Map<String, dynamic>
        : null;

    final parsedRoles = (json['roles'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];
    final primaryRole = json['role']?.toString() ??
        (parsedRoles.isNotEmpty ? parsedRoles.first : 'USER');

    final delegationsMap = json['delegations'] is Map<String, dynamic>
        ? json['delegations'] as Map<String, dynamic>
        : null;

    final assignmentsList = (json['assignments'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(RoleAssignment.fromJson)
            .toList() ??
        const <RoleAssignment>[];

    return AuthUser(
      id: json['id']?.toString() ?? '',
      name: (json['displayName'] ?? json['name'] ?? '').toString(),
      email: (json['loginId'] ?? json['email'] ?? json['contactEmail'] ?? '')
          .toString(),
      role: primaryRole,
      roles: parsedRoles.isNotEmpty ? parsedRoles : [primaryRole],
      permissions: (json['permissions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      operations: (json['operations'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      employeeId: json['employeeId']?.toString(),
      employeeCode: json['employeeCode']?.toString(),
      designation: json['designation']?.toString(),
      companyId: (companyMap?['id'] ?? json['companyId'])?.toString(),
      companyCode: (companyMap?['code'] ?? json['companyCode'])?.toString(),
      companyName: (companyMap?['name'] ?? json['companyName'])?.toString(),
      isPlatform:
          (companyMap?['isPlatform'] ?? json['isPlatform']) as bool? ?? false,
      isCompanyScoped: json['isCompanyScoped'] as bool? ?? false,
      mfaEnabled: json['mfaEnabled'] as bool? ?? false,
      mfaType: json['mfaType']?.toString(),
      delegations: delegationsMap != null
          ? DelegationFlags.fromJson(delegationsMap)
          : null,
      assignments: assignmentsList,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        roles,
        permissions,
        operations,
        companyId,
        isCompanyScoped,
        mfaEnabled,
        mfaType,
        delegations,
        assignments,
      ];
}
