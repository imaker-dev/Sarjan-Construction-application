import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/features/auth/domain/models/access_context.dart';

class AccessController extends Equatable {
  final UserAccessContext? context;

  const AccessController(this.context);

  bool get isLoaded => context != null;

  /// Primary check for business features/screens.
  bool hasOperation(String operationKey) {
    return context?.operations.contains(operationKey) ?? false;
  }

  bool hasAnyOperation(Iterable<String> operationKeys) {
    final ops = context?.operations;
    if (ops == null) return false;
    return operationKeys.any(ops.contains);
  }

  bool hasAllOperations(Iterable<String> operationKeys) {
    final ops = context?.operations;
    if (ops == null) return false;
    return operationKeys.every(ops.contains);
  }

  /// Primary check for REST/admin permissions.
  bool hasPermission(String permissionKey) {
    return context?.permissions.contains(permissionKey) ?? false;
  }

  bool _checkDelegated({
    required String permission,
    required bool delegationFlag,
    String? companyScopedOverridePermission,
  }) {
    final ctx = context;
    if (ctx == null) return false;
    if (ctx.isCompanyScoped &&
        hasPermission(companyScopedOverridePermission ?? permission)) {
      return true;
    }
    return hasPermission(permission) && delegationFlag;
  }

  bool canOnboardEmployee() => _checkDelegated(
        permission: PermissionKeys.employeeOnboard,
        companyScopedOverridePermission: PermissionKeys.employeeManage,
        delegationFlag: context?.delegations?.employeeOnboard ?? false,
      );

  bool canCreateSite() => _checkDelegated(
        permission: PermissionKeys.orgSiteCreate,
        delegationFlag: context?.delegations?.siteCreate ?? false,
      );

  bool canUpdateSite() => _checkDelegated(
        permission: PermissionKeys.orgSiteUpdate,
        delegationFlag: context?.delegations?.siteUpdate ?? false,
      );

  bool canManageDepartment() => _checkDelegated(
        permission: PermissionKeys.departmentManage,
        delegationFlag: context?.delegations?.deptManage ?? false,
      );

  bool canPlaceMember() => _checkDelegated(
        permission: PermissionKeys.employeeManage,
        delegationFlag: context?.delegations?.placement ?? false,
      );

  bool canSuspendMember() => _checkDelegated(
        permission: PermissionKeys.employeeManage,
        delegationFlag: context?.delegations?.memberSuspend ?? false,
      );

  bool canExitMember() => _checkDelegated(
        permission: PermissionKeys.employeeManage,
        delegationFlag: context?.delegations?.memberExit ?? false,
      );

  bool canManageSchedule() => _checkDelegated(
        permission: PermissionKeys.employeeManage,
        delegationFlag: context?.delegations?.scheduleManage ?? false,
      );

  /// Scoped project IDs assigned to the user (empty if company-wide or none).
  Set<String> get assignedProjectIds {
    return context?.assignments
            .map((a) => a.projectId)
            .whereType<String>()
            .toSet() ??
        const {};
  }

  /// Scoped site IDs assigned to the user.
  Set<String> get assignedSiteIds {
    return context?.assignments
            .map((a) => a.siteId)
            .whereType<String>()
            .toSet() ??
        const {};
  }

  @override
  List<Object?> get props => [context];
}
