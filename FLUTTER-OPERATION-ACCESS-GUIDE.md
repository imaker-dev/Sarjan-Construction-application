# Flutter Guide: Operation-Based Access Control

> **Base URL:** `http://localhost:3000/api/v1` (use your staging/production API base URL)  
> **Source:** `src/modules/auth/routes.ts`, `src/modules/auth/service.ts`, `docs/OPERATION-ACCESS.md`  
> **Related:** [Operation Access Architecture](./OPERATION-ACCESS.md) · [Auth & MFA API](./AUTH-MFA-API.md)

---

## 1. Core Concept: Operations vs Permissions vs Delegations

Sarjan Construction Backend separates access control into three distinct layers returned by `GET /api/v1/auth/me`:

| Field in `/auth/me` | Type | What it controls | Flutter usage |
| :--- | :--- | :--- | :--- |
| **`operations`** | `List<String>` | **Business operations** enabled for the employee (derived from active department memberships, direct dept-backed grants, and live PD/PI/Finance role inheritance). | Gate **business features, tabs, buttons, and workflows** (e.g. reports, safety, attendance, site wallet). |
| **`permissions`** | `List<String>` | **REST API / admin permissions** from assigned roles (e.g. `EMPLOYEE_ONBOARD`, `ORG_SITE_CREATE`, `ATTENDANCE_RECORD`). | Gate **admin/management actions** alongside scope & delegation flags. |
| **`delegations`** | `Object?` | **Company delegation switches** (`siteCreate`, `siteUpdate`, `deptManage`, `placement`, `employeeOnboard`, `memberSuspend`, `memberExit`, `scheduleManage`). | Required when a scoped role (like `PROJECT_INCHARGE` or `PROJECT_DIRECTOR`) performs delegated actions. |
| **`assignments`** | `List<RoleAssignment>` | **Where** the user holds each role (`COMPANY`, `HEAD_OFFICE`, `PROJECT`, `SITE`). | Filter/scope UI selectors to assigned `projectId` / `siteId` values. |

### Golden Rules for Flutter
1. **Never hardcode role names (`PROJECT_INCHARGE`, `SITE_ENGINEER`, etc.) to show/hide features.** An admin can enable or disable operations per department or per employee at any time. Always check `operations` (and `permissions` / `delegations` where applicable).
2. **`operations` and `delegations` are always live on `/auth/me`.** The backend resolves them fresh outside the profile cache on every `GET /api/v1/auth/me` request, so changes made by an admin take effect immediately on the next `/auth/me` fetch.
3. **UI gating is for UX only.** The backend enforces all operation, permission, scope, and delegation checks on every API call. Always handle `403 ACCESS_DENIED` / `403 DELEGATION_DISABLED` gracefully.

---

## 2. Fetching the Access Context (`GET /api/v1/auth/me`)

Call `GET /api/v1/auth/me` after login, on app resume, and whenever the user switches companies.

**Headers:**
```http
Authorization: Bearer <accessToken>
x-company-id: <company-uuid>
```

**Relevant Response Fields (`200 OK`):**
```json
{
  "id": "principal-uuid",
  "employeeId": "employee-uuid",
  "company": {
    "id": "511cb3d8-a756-4b02-b82f-2dcbec687400",
    "code": "SARJAN-01",
    "name": "Sarjan Construction Pvt Ltd",
    "isPlatform": false
  },
  "role": "PROJECT_INCHARGE",
  "roles": ["PROJECT_INCHARGE"],
  "isCompanyScoped": false,
  "permissions": [
    "ORG_PROJECT_READ",
    "ORG_SITE_READ",
    "DEPARTMENT_READ",
    "EMPLOYEE_READ",
    "EMPLOYEE_ONBOARD",
    "OPERATION_READ"
  ],
  "operations": [
    "DAILY_SITE_REPORT_VIEW",
    "ATTENDANCE_VIEW"
  ],
  "delegations": {
    "siteCreate": false,
    "siteUpdate": false,
    "deptManage": false,
    "placement": false,
    "employeeOnboard": true,
    "memberSuspend": false,
    "memberExit": false,
    "scheduleManage": false,
    "version": 3
  },
  "assignments": [
    {
      "id": "assignment-uuid",
      "roleKey": "PROJECT_INCHARGE",
      "roleName": "Project Incharge",
      "scopeType": "PROJECT",
      "headOfficeId": null,
      "headOfficeName": null,
      "projectId": "project-uuid",
      "projectName": "Metro Phase 2",
      "siteId": null,
      "siteName": null,
      "effectiveFrom": "2026-11-01T00:00:00.000Z",
      "effectiveTo": null
    }
  ],
  "departments": [
    {
      "departmentId": "dept-uuid",
      "departmentCode": "CIVIL-P2",
      "departmentName": "Civil Execution",
      "category": "EXECUTION",
      "isPrimary": true,
      "headOfficeId": null,
      "headOfficeName": null
    }
  ]
}
```

---

## 3. Dart Models (`access_context.dart`)

```dart
class DelegationFlags {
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
    required this.siteCreate,
    required this.siteUpdate,
    required this.deptManage,
    required this.placement,
    required this.employeeOnboard,
    required this.memberSuspend,
    required this.memberExit,
    required this.scheduleManage,
    required this.version,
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
      version: json['version'] as int? ?? 0,
    );
  }
}

class RoleAssignment {
  final String id;
  final String roleKey;
  final String roleName;
  final String scopeType; // COMPANY | HEAD_OFFICE | PROJECT | SITE
  final String? headOfficeId;
  final String? projectId;
  final String? projectName;
  final String? siteId;
  final String? siteName;

  const RoleAssignment({
    required this.id,
    required this.roleKey,
    required this.roleName,
    required this.scopeType,
    this.headOfficeId,
    this.projectId,
    this.projectName,
    this.siteId,
    this.siteName,
  });

  factory RoleAssignment.fromJson(Map<String, dynamic> json) {
    return RoleAssignment(
      id: json['id'] as String,
      roleKey: json['roleKey'] as String,
      roleName: json['roleName'] as String,
      scopeType: json['scopeType'] as String,
      headOfficeId: json['headOfficeId'] as String?,
      projectId: json['projectId'] as String?,
      projectName: json['projectName'] as String?,
      siteId: json['siteId'] as String?,
      siteName: json['siteName'] as String?,
    );
  }
}

class UserAccessContext {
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
      employeeId: json['employeeId'] as String?,
      companyId: company?['id'] as String?,
      isCompanyScoped: json['isCompanyScoped'] as bool? ?? false,
      roles: Set<String>.from(json['roles'] as List<dynamic>? ?? const []),
      permissions: Set<String>.from(json['permissions'] as List<dynamic>? ?? const []),
      operations: Set<String>.from(json['operations'] as List<dynamic>? ?? const []),
      delegations: delegationsJson != null ? DelegationFlags.fromJson(delegationsJson) : null,
      assignments: assignmentsJson
          .map((e) => RoleAssignment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
```

---

## 4. Access Control Helper (`AccessController`)

Wrap `UserAccessContext` in your state management solution (`Riverpod`, `Bloc`, or `Provider`) with clean helper methods:

```dart
class AccessController {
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

  /// Example: Delegated action check (company-scoped bypasses delegation flag;
  /// project/site-scoped roles require the matching company delegation switch).
  bool canOnboardEmployee() {
    final ctx = context;
    if (ctx == null) return false;
    if (ctx.isCompanyScoped && hasPermission('EMPLOYEE_MANAGE')) return true;
    return hasPermission('EMPLOYEE_ONBOARD') &&
        (ctx.delegations?.employeeOnboard ?? false);
  }

  bool canCreateSite() {
    final ctx = context;
    if (ctx == null) return false;
    if (ctx.isCompanyScoped && hasPermission('ORG_SITE_CREATE')) return true;
    return hasPermission('ORG_SITE_CREATE') &&
        (ctx.delegations?.siteCreate ?? false);
  }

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
}
```

---

## 5. Reusable Flutter Gate Widgets & Route Guards

### 5.1 `OperationGate` Widget

Use this to conditionally show/hide buttons, cards, or menu items without duplicating `if` logic across screens:

```dart
import 'package:flutter/material.dart';

class OperationGate extends StatelessWidget {
  final AccessController access;
  final String? operation;
  final List<String>? anyOf;
  final String? permission;
  final Widget child;
  final Widget fallback;

  const OperationGate({
    super.key,
    required this.access,
    this.operation,
    this.anyOf,
    this.permission,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  bool _isAllowed() {
    if (operation != null && !access.hasOperation(operation!)) return false;
    if (anyOf != null && !access.hasAnyOperation(anyOf!)) return false;
    if (permission != null && !access.hasPermission(permission!)) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return _isAllowed() ? child : fallback;
  }
}
```

**Usage in UI:**
```dart
OperationGate(
  access: accessController,
  operation: 'DAILY_SITE_REPORT_SUBMIT',
  child: ElevatedButton(
    onPressed: _submitDailyReport,
    child: const Text('Submit Daily Report'),
  ),
)
```

### 5.2 Navigation / Route Guard (e.g., `GoRouter`)

Prevent deep links or stale tabs from opening a screen when an operation is disabled:

```dart
String? guardOperation({
  required AccessController access,
  required String requiredOperation,
  String fallbackRoute = '/unauthorized',
}) {
  if (!access.isLoaded) return '/loading';
  return access.hasOperation(requiredOperation) ? null : fallbackRoute;
}
```

---

## 6. Syncing & Handling `403` Responses

Because administrators can disable an operation on a department or revoke an employee's direct operation at any time:

1. **Refresh `/auth/me` on:**
   - Login / MFA completion
   - App foreground resume (`WidgetsBindingObserver` -> `AppLifecycleState.resumed`, throttled e.g. max once every 30s)
   - Pull-to-refresh on the home dashboard
   - Receiving a WebSocket notification indicating access/assignment updates
2. **Handle `403` in your HTTP / Dio interceptor:**
   - Check `response.data['error']['code']`:
     - `ACCESS_DENIED`: User lacks the operation, permission, or scope. Refresh `GET /api/v1/auth/me` so the Flutter UI immediately hides the revoked feature, and show a message: `"You no longer have access to this action."`
     - `DELEGATION_DISABLED`: Company admin turned off the delegation switch (e.g. `employeeOnboard`). Refresh `/auth/me` and inform the user.
     - `DELEGATION_NEVER`: Action is restricted to Company/Head Office admins only.

---

## 7. Optional: Operation Catalogue & Manager Inspection Endpoints

If your Flutter app includes manager/admin screens that display operation names or inspect who has which operations on a project/site:

- **Operation Catalogue (names, domains, scopes):**  
  `GET /api/v1/operations` (requires `OPERATION_READ`)
- **Project Effective Operations (keyset paginated):**  
  `GET /api/v1/org/projects/:id/effective-operations?cursor=&limit=50`
- **Site Effective Operations (keyset paginated):**  
  `GET /api/v1/org/sites/:id/effective-operations?cursor=&limit=50`

Each effective-operation row includes `source` (`DEPARTMENT`, `DIRECT`, or `ROLE`) and `inherited` (`true`/`false`) so managers can see *why* an employee has access.

---

## 8. Implementation Checklist for Mobile Team

- [ ] Fetch `GET /api/v1/auth/me` with `Authorization` + `x-company-id` right after login.
- [ ] Parse `operations`, `permissions`, `delegations`, `isCompanyScoped`, and `assignments` into a central `AccessController`.
- [ ] Gate all bottom-nav tabs, dashboard tiles, and action buttons with `OperationGate` / `hasOperation(...)` instead of role-name checks.
- [ ] For delegated manager actions (e.g. employee onboarding, site creation), check both `permission` and the matching `delegations` flag (or `isCompanyScoped`).
- [ ] Refresh `/auth/me` on app resume and whenever a `403 ACCESS_DENIED` or `403 DELEGATION_DISABLED` error is received.

---

## 9. Complete Operation Catalogue (341 Operations)

Below is the full list of operation keys from `OperationCatalogueEntry` grouped by `domain`.

- **Scopes (`appliesTo`):** Which department scope types (`COMPANY`, `HEAD_OFFICE`, `PROJECT`, `SITE`) the operation can be enabled on.
- **`sensitive`:** If `true`, never inherited by roles; requires explicit direct employee grant.
- **`leadershipInheritable`:** If `true`, `PROJECT_DIRECTOR` / `PROJECT_INCHARGE` inherit it from departments under their assigned project/sites.

### ACCOUNTING (15)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `ASSET_DISPOSAL_REVIEW` | Review asset disposal | `COMPANY, HEAD_OFFICE` | No | No |
| `ASSET_TRANSFER_RECORD` | Record asset transfer | `COMPANY, HEAD_OFFICE` | No | No |
| `BANK_RECONCILIATION_PREPARE` | Prepare bank reconciliation | `COMPANY, HEAD_OFFICE` | Yes | No |
| `BANK_RECONCILIATION_REVIEW` | Review bank reconciliation | `COMPANY, HEAD_OFFICE` | Yes | No |
| `BANK_TRANSACTION_IMPORT` | Import bank transactions | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCIAL_PERIOD_CLOSE_APPROVE` | Approve period close | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCIAL_PERIOD_CLOSE_PREPARE` | Prepare period close | `COMPANY, HEAD_OFFICE` | No | No |
| `FIXED_ASSET_REGISTER` | Register fixed asset | `COMPANY, HEAD_OFFICE` | No | No |
| `GENERAL_LEDGER_VIEW` | View general ledger | `COMPANY, HEAD_OFFICE` | No | No |
| `JOURNAL_ENTRY_PREPARE` | Prepare journal entry | `COMPANY, HEAD_OFFICE` | No | No |
| `JOURNAL_ENTRY_REVIEW` | Review journal entry | `COMPANY, HEAD_OFFICE` | No | No |
| `TAX_DOCUMENT_REGISTER` | Register tax document | `COMPANY, HEAD_OFFICE` | No | No |
| `TAX_LIABILITY_REVIEW` | Review tax liability | `COMPANY, HEAD_OFFICE` | No | No |
| `TAX_PAYMENT_APPROVE` | Approve tax payment | `COMPANY, HEAD_OFFICE` | Yes | No |
| `TAX_PAYMENT_RECORD` | Record tax payment | `COMPANY, HEAD_OFFICE` | Yes | No |

### BILLING (29)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `BILL_PAYMENT_APPROVE` | Approve bill payment | `COMPANY, HEAD_OFFICE` | No | No |
| `BILL_PAYMENT_PROPOSE` | Propose bill payment | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_ADVANCE_TRACK` | Track client advances | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_BILL_APPROVE` | Approve client bill | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_BILL_DRAFT` | Draft client bill | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_BILL_PREPARE` | Client Bill Prepare | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `CLIENT_BILL_REVIEW` | Review client bill | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_BILL_SUBMIT` | Client Bill Submit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `CLIENT_BILL_VIEW` | Client Bill View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `CLIENT_COLLECTION_ACTION_RECORD` | Record collection action | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_CREDIT_NOTE_RECORD` | Record client credit note | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_INVOICE_ISSUE` | Issue client invoice | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_OUTSTANDING_REVIEW` | Review client outstanding | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_RECEIPT_ALLOCATE` | Allocate client receipt | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_RECEIPT_RECORD` | Record client receipt | `COMPANY, HEAD_OFFICE` | No | No |
| `CLIENT_RETENTION_TRACK` | Track client retention | `COMPANY, HEAD_OFFICE` | No | No |
| `INVOICE_VERIFY` | Verify invoice | `COMPANY, HEAD_OFFICE` | No | No |
| `PURCHASE_ORDER_FINANCE_REVIEW` | Finance-review purchase order | `COMPANY, HEAD_OFFICE` | No | No |
| `PURCHASE_PAYMENT_PROCESS` | Process purchase payment | `COMPANY, HEAD_OFFICE` | Yes | No |
| `PURCHASE_REQUEST_FINANCE_REVIEW` | Finance-review purchase request | `COMPANY, HEAD_OFFICE` | No | No |
| `RETENTION_RELEASE_REVIEW` | Review retention release | `COMPANY, HEAD_OFFICE` | No | No |
| `SUBCONTRACTOR_BILL_REVIEW` | Review subcontractor bill | `COMPANY, HEAD_OFFICE` | No | No |
| `VENDOR_ADVANCE_PAYMENT_PROCESS` | Process vendor advance payment | `COMPANY, HEAD_OFFICE` | Yes | No |
| `VENDOR_ADVANCE_RECOVERY_RECORD` | Record advance recovery | `COMPANY, HEAD_OFFICE` | No | No |
| `VENDOR_ADVANCE_REQUEST_REVIEW` | Review vendor advance request | `COMPANY, HEAD_OFFICE` | No | No |
| `VENDOR_CREDIT_NOTE_RECORD` | Record vendor credit note | `COMPANY, HEAD_OFFICE` | No | No |
| `VENDOR_INVOICE_SITE_VERIFY` | Vendor Invoice Site Verify | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `VENDOR_INVOICE_SUBMIT` | Submit vendor invoice | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `VENDOR_INVOICE_VIEW` | Vendor Invoice View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### BUDGET (8)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `PROJECT_BUDGET_APPROVE` | Approve project budget | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_BUDGET_REVIEW` | Review project budget | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_COST_ACTUALS_REVIEW` | Review cost actuals | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_COST_COMMITMENT_RECORD` | Record cost commitment | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_COST_TO_COMPLETE_UPDATE` | Update cost to complete | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_ESTIMATE_PREPARE` | Prepare project estimate | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_ESTIMATE_REVISE` | Revise project estimate | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_VARIATION_COST_REVIEW` | Review variation cost | `COMPANY, HEAD_OFFICE` | No | No |

### EMPLOYEE_RECORDS (4)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `FINANCE_EMPLOYEE_DIRECTORY_VIEW` | Employee directory view | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_EMPLOYEE_SENSITIVE_READ` | Finance Employee Sensitive Read | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCE_EMPLOYMENT_DETAILS_VIEW` | Employment details view | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_PAYROLL_RECORD_VIEW` | Payroll record view | `COMPANY, HEAD_OFFICE` | Yes | No |

### ENGINEERING (8)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `DEFECT_RECTIFICATION_VERIFY` | Verify defect rectification | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `DEFECT_REPORT_CREATE` | Create defect report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `DRAWING_ISSUE_FOR_CONSTRUCTION` | Issue drawing for construction | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `DRAWING_REVIEW` | Review drawing | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `DRAWING_REVISION_SUBMIT` | Submit drawing revision | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `DRAWING_SUBMIT` | Submit drawing | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TECHNICAL_INSPECTION_RECORD` | Record technical inspection | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TECHNICAL_INSPECTION_REQUEST` | Request technical inspection | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### LABOUR (32)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `EMPLOYEE_CONTACT_VIEW` | Employee Contact View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `EMPLOYEE_DIRECTORY_VIEW` | Employee Directory View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `EMPLOYEE_EXIT` | Employee Exit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `EMPLOYEE_MEMBERSHIP_MANAGE` | Employee Membership Manage | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `EMPLOYEE_ONBOARD` | Employee Onboard | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `EMPLOYEE_PROFILE_UPDATE` | Employee Profile Update | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `EMPLOYEE_REINSTATE` | Employee Reinstate | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `EMPLOYEE_SUSPEND` | Employee Suspend | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `LABOUR_ATTENDANCE_CORRECTION_REQUEST` | Request attendance correction | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `LABOUR_ATTENDANCE_MARK` | Mark labour attendance | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `LABOUR_ATTENDANCE_REVIEW` | Review attendance correction | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `LABOUR_DAILY_REPORT_SUBMIT` | Submit daily labour report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `LABOUR_PROJECT_ASSIGN` | Assign labour to project | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `LABOUR_RECORD_CREATE` | Create labour record | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `LABOUR_SHIFT_ASSIGN` | Assign shift | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SELF_ATTENDANCE_PUNCH` | Self Attendance Punch | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SELF_ATTENDANCE_VIEW` | Self Attendance View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SELF_LEAVE_REQUEST` | Self Leave Request | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SELF_LEAVE_VIEW` | Self Leave View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_ATTENDANCE_CORRECTION_APPROVE` | Site Attendance Correction Approve | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_ATTENDANCE_CORRECTION_REJECT` | Site Attendance Correction Reject | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_ATTENDANCE_CORRECTION_REVIEW` | Site Attendance Correction Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_ATTENDANCE_REPORT_VIEW` | Site Attendance Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_ATTENDANCE_REVIEW` | Site Attendance Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_ATTENDANCE_VIEW` | Site Attendance View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_LEAVE_APPROVE` | Site Leave Approve | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_LEAVE_REJECT` | Site Leave Reject | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_LEAVE_REPORT_VIEW` | Site Leave Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_LEAVE_REQUEST_REVIEW` | Site Leave Request Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_LEAVE_RETURN` | Site Leave Return | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_LEAVE_VIEW` | Site Leave View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORKFORCE_HISTORY_VIEW` | Workforce History View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### PAYROLL (12)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `EMPLOYEE_ADVANCE_REVIEW` | Review employee advance | `COMPANY, HEAD_OFFICE` | Yes | No |
| `EMPLOYEE_ADVANCE_SETTLE` | Settle employee advance | `COMPANY, HEAD_OFFICE` | Yes | No |
| `EMPLOYEE_EXPENSE_SUBMIT` | Submit employee expense | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | No |
| `EMPLOYEE_PAYROLL_PREPARE` | Prepare payroll | `COMPANY, HEAD_OFFICE` | Yes | No |
| `EXPENSE_REIMBURSEMENT_APPROVE` | Approve expense reimbursement | `COMPANY, HEAD_OFFICE` | No | No |
| `EXPENSE_REIMBURSEMENT_PROCESS` | Process expense reimbursement | `COMPANY, HEAD_OFFICE` | Yes | No |
| `EXPENSE_REIMBURSEMENT_REVIEW` | Review expense reimbursement | `COMPANY, HEAD_OFFICE` | No | No |
| `PAYROLL_INPUT_REVIEW` | Review payroll inputs | `COMPANY, HEAD_OFFICE` | Yes | No |
| `PAYROLL_REPORT_GENERATE` | Payroll report | `COMPANY, HEAD_OFFICE` | Yes | No |
| `PAYROLL_REVIEW` | Review payroll | `COMPANY, HEAD_OFFICE` | Yes | No |
| `SALARY_PAYMENT_APPROVE` | Approve salary payment | `COMPANY, HEAD_OFFICE` | Yes | No |
| `SALARY_PAYMENT_PROCESS` | Process salary payment | `COMPANY, HEAD_OFFICE` | Yes | No |

### PROJECT_ADMIN (29)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `MILESTONE_APPROVE` | Milestone Approve | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MILESTONE_CREATE` | Milestone Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MILESTONE_REJECT` | Milestone Reject | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MILESTONE_RETURN` | Milestone Return | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MILESTONE_REVIEW` | Milestone Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MILESTONE_SUBMIT` | Milestone Submit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MILESTONE_UPDATE` | Milestone Update | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MILESTONE_VIEW` | Milestone View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_DETAILS_VIEW` | Project Details View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_DOCUMENT_MANAGE` | Project Document Manage | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_MILESTONE_MANAGE` | Manage milestones | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_PLAN_CREATE` | Create project plan | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_PLAN_SUBMIT` | Project Plan Submit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_PLAN_UPDATE` | Update project plan | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_PLAN_VIEW` | Project Plan View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_TEAM_ASSIGN` | Assign project team | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_TEAM_VIEW` | View project team | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_CLOSE` | Close site | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | No |
| `SITE_CREATE` | Create site | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_DEPARTMENT_CREATE` | Site Department Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_DEPARTMENT_HEAD_ASSIGN` | Site Department Head Assign | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_DEPARTMENT_UPDATE` | Site Department Update | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_DEPARTMENT_VIEW` | Site Department View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_DETAILS_UPDATE` | Site Details Update | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_DETAILS_VIEW` | Site Details View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_DOCUMENT_MANAGE` | Site Document Manage | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_DOCUMENT_VIEW` | Site Document View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_TEAM_VIEW` | Site Team View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_UPDATE` | Update site | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### PROJECT_FINANCE (13)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `CASH_FLOW_FORECAST_SUBMIT` | Submit cash-flow forecast | `COMPANY, HEAD_OFFICE` | No | No |
| `PETTY_CASH_EXPENSE_SUBMIT` | Submit petty-cash expense | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PETTY_CASH_REQUEST_CREATE` | Petty Cash Request Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PETTY_CASH_REQUEST_SUBMIT` | Submit petty-cash request | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PETTY_CASH_REQUEST_TRACK` | Petty Cash Request Track | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PETTY_CASH_REQUEST_VIEW` | Petty Cash Request View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_BUDGET_CREATE` | Create project budget | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_BUDGET_REVISE` | Revise project budget | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_BUDGET_VIEW` | View project budget | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_COST_REPORT_VIEW` | View project cost report | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_WALLET_EXPENSE_CREATE` | Project Wallet Expense Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_WALLET_EXPENSE_SUBMIT` | Project Wallet Expense Submit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_WALLET_EXPENSE_VIEW` | Project Wallet Expense View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### PROJECT_REPORTS (31)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `DAILY_SITE_REPORT_SUBMIT` | Submit daily site report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_ACTIVITY_VIEW` | Project Activity View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_AUDIT_VIEW` | Project Audit View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_COST_REPORT_GENERATE` | Generate project cost report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | No |
| `PROJECT_COST_SUMMARY_VIEW` | Project Cost Summary View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_DASHBOARD_VIEW` | View project dashboard | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_DOCUMENT_UPLOAD` | Upload project document | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_DOCUMENT_VIEW` | View project documents | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_HANDOVER_SUBMIT` | Submit project handover | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_MACHINERY_REPORT_VIEW` | View machinery report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_MATERIAL_REPORT_VIEW` | View material report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_MILESTONE_REPORT_VIEW` | Project Milestone Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_PROFIT_LOSS_SUMMARY_VIEW` | Project Profit Loss Summary View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_PROGRESS_REPORT_VIEW` | Project Progress Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_PROGRESS_VIEW` | Project Progress View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_QUALITY_REPORT_VIEW` | View quality report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_REPORT_EXPORT` | Project Report Export | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_REPORT_VIEW` | Project Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_SAFETY_REPORT_VIEW` | View safety report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_ACTIVITY_VIEW` | Site Activity View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_AUDIT_VIEW` | Site Audit View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_EXPENSE_REPORT_VIEW` | Site Expense Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_LOG_VIEW` | Site Log View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_PROCUREMENT_REPORT_VIEW` | Site Procurement Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_PROGRESS_REPORT_VIEW` | Site Progress Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_QUALITY_REPORT_VIEW` | Site Quality Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_REPORT_EXPORT` | Site Report Export | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_SAFETY_REPORT_VIEW` | Site Safety Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_WALLET_REPORT_VIEW` | Site Wallet Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_WORKFORCE_REPORT_VIEW` | Site Workforce Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WEEKLY_PROJECT_REPORT_GENERATE` | Generate weekly project report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### QUALITY (19)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `CONCRETE_CUBE_SAMPLE_REGISTER` | Register concrete cube sample | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `CONCRETE_CUBE_TEST_RESULT_RECORD` | Record cube test result | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MATERIAL_TEST_REQUEST` | Request material test | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MATERIAL_TEST_RESULT_RECORD` | Record material test result | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `NON_CONFORMANCE_CORRECTIVE_ACTION` | Manage non-conformance action | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `NON_CONFORMANCE_REPORT_CREATE` | Create non-conformance report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_INSPECTION_APPROVE` | Quality Inspection Approve | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_INSPECTION_CREATE` | Quality Inspection Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_INSPECTION_RECORD` | Record quality inspection | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_INSPECTION_REJECT` | Quality Inspection Reject | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_INSPECTION_REQUEST` | Request quality inspection | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_INSPECTION_REVIEW` | Quality Inspection Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_INSPECTION_SUBMIT` | Quality Inspection Submit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_INSPECTION_VIEW` | Quality Inspection View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_NCR_ASSIGN` | Quality Ncr Assign | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_NCR_CLOSE` | Quality Ncr Close | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_NCR_CREATE` | Quality Ncr Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_PLAN_MANAGE` | Manage quality plan | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `QUALITY_REPORT_VIEW` | Quality Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### QUOTATION (11)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `CONTRACT_CHANGE_ORDER_COST_REVIEW` | Review change order cost | `COMPANY, HEAD_OFFICE` | No | No |
| `CONTRACT_FINANCIAL_TERMS_REVIEW` | Review contract financial terms | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_QUOTATION_APPROVE` | Approve quotation | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_QUOTATION_COST_REVIEW` | Quotation cost review | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_QUOTATION_ISSUE` | Issue quotation | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_QUOTATION_PREPARE` | Prepare project quotation | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_QUOTATION_REVIEW` | Project Quotation Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_QUOTATION_REVISE` | Revise quotation | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_QUOTATION_SUBMIT` | Project Quotation Submit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_QUOTATION_VIEW` | Project Quotation View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `VENDOR_QUOTATION_COST_REVIEW` | Vendor quotation review | `COMPANY, HEAD_OFFICE` | No | No |

### REPORT (31)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `FINANCE_ACCOUNTS_PAYABLE_AGING_VIEW` | AP aging report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_ACCOUNTS_RECEIVABLE_AGING_VIEW` | AR aging report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_BALANCE_SHEET_VIEW` | Balance sheet | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCE_BANK_RECONCILIATION_REPORT_VIEW` | Bank reconciliation report | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCE_BILLING_REPORT_VIEW` | Billing report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_BUDGET_VARIANCE_REPORT_VIEW` | Budget variance report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_CASH_FLOW_REPORT_VIEW` | Cash-flow report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_CLIENT_OUTSTANDING_REPORT_VIEW` | Client outstanding report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_COMPANY_PROFIT_LOSS_VIEW` | Company P&L report | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCE_COST_TO_COMPLETE_REPORT_VIEW` | Cost-to-complete report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_EMPLOYEE_COST_REPORT_VIEW` | Employee cost report | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCE_EXPENSE_CLAIM_REPORT_VIEW` | Expense claim report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_EXPENSE_REPORT_VIEW` | Expense report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_FIXED_ASSET_REPORT_VIEW` | Fixed asset report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_GENERAL_LEDGER_REPORT_VIEW` | General ledger report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_PAYMENT_DUE_REPORT_VIEW` | Payment due report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_PAYROLL_SUMMARY_REPORT_VIEW` | Payroll summary report | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCE_PETTY_CASH_REPORT_VIEW` | Petty-cash report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_PROJECT_BUDGET_REPORT_VIEW` | Budget report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_PROJECT_COMPARISON_REPORT_VIEW` | Project comparison report | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCE_PROJECT_MARGIN_REPORT_VIEW` | Project margin report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_PROJECT_PROFIT_LOSS_VIEW` | Project P&L report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_PROJECT_WALLET_REPORT_VIEW` | Project wallet report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_REPORT_EXPORT` | Export report | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCE_SALARY_REPORT_VIEW` | Salary report | `COMPANY, HEAD_OFFICE` | Yes | No |
| `FINANCE_SITE_PROFIT_LOSS_VIEW` | Site P&L report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_TAX_REGISTER_REPORT_VIEW` | Tax register report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_TRIAL_BALANCE_VIEW` | Trial balance | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_VENDOR_OUTSTANDING_REPORT_VIEW` | Vendor outstanding report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_WALLET_REPORT_VIEW` | Wallet report | `COMPANY, HEAD_OFFICE` | No | No |
| `FINANCE_WORK_IN_PROGRESS_REPORT_VIEW` | Work-in-progress report | `COMPANY, HEAD_OFFICE` | No | No |

### SAFETY (18)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `SAFETY_ALERT_VIEW` | Safety Alert View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_CORRECTIVE_ACTION_ASSIGN` | Assign corrective action | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_CORRECTIVE_ACTION_CLOSE` | Safety Corrective Action Close | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_CORRECTIVE_ACTION_VERIFY` | Verify corrective action | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_DASHBOARD_VIEW` | Safety Dashboard View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_HAZARD_REPORT` | Report hazard | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_INCIDENT_REPORT` | Report incident | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_INDUCTION_RECORD` | Record safety induction | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_INSPECTION_CREATE` | Safety Inspection Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_INSPECTION_SUBMIT` | Submit safety inspection | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_INSPECTION_VIEW` | Safety Inspection View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_KPI_VIEW` | Safety KPI View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_OBSERVATION_CREATE` | Safety Observation Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_OBSERVATION_VIEW` | Safety Observation View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_PERMIT_CLOSE` | Close work permit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_PERMIT_REQUEST` | Request work permit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SAFETY_REPORT_EXPORT` | Safety Report Export | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | Yes | No |
| `SAFETY_REPORT_VIEW` | Safety Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### STORES (31)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `MACHINERY_ALLOCATION_REVIEW` | Review machinery allocation | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MACHINERY_BOOKING_REQUEST` | Request machinery booking | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MACHINERY_CHECK_IN_OUT_RECORD` | Record machinery check in/out | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MACHINERY_DAILY_LOG_SUBMIT` | Submit machinery daily log | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MACHINERY_FUEL_RECORD` | Record machinery fuel | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MACHINERY_MAINTENANCE_REQUEST` | Request machinery maintenance | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MATERIAL_INSPECTION_RECORD` | Record material inspection | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MATERIAL_ISSUE_RECORD` | Record material issue | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MATERIAL_RECEIPT_RECORD` | Record material receipt | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MATERIAL_REQUEST_REVIEW` | Review material request | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MATERIAL_REQUEST_SUBMIT` | Submit material request | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `MATERIAL_RETURN_RECORD` | Record material return | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PURCHASE_REQUEST_CREATE` | Purchase Request Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PURCHASE_REQUEST_REVIEW` | Purchase Request Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PURCHASE_REQUEST_SUBMIT` | Submit purchase request | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PURCHASE_REQUEST_UPDATE` | Purchase Request Update | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PURCHASE_REQUEST_VIEW` | Purchase Request View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_MATERIAL_REPORT_VIEW` | Site Material Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_MATERIAL_REQUEST_CREATE` | Site Material Request Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_MATERIAL_REQUEST_REVIEW` | Site Material Request Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_MATERIAL_REQUEST_VIEW` | Site Material Request View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_STOCK_ADJUSTMENT_REQUEST` | Site Stock Adjustment Request | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_STOCK_ISSUE` | Site Stock Issue | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_STOCK_RECEIVE` | Site Stock Receive | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_STOCK_RETURN` | Site Stock Return | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_STOCK_VIEW` | Site Stock View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `STOCK_TRANSFER_REQUEST` | Request stock transfer | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `VENDOR_QUOTATION_COMPARE` | Compare vendor quotations | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `VENDOR_QUOTATION_REQUEST` | Vendor Quotation Request | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `VENDOR_QUOTATION_TECHNICAL_REVIEW` | Vendor Quotation Technical Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `VENDOR_QUOTATION_VIEW` | Vendor Quotation View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### TESTING (1)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `TEST_OPERATION` | Test Operation | `COMPANY` | Yes | No |

### WALLET (16)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `PETTY_CASH_EXPENSE_REVIEW` | Petty-cash expense review | `COMPANY, HEAD_OFFICE` | No | No |
| `PETTY_CASH_REQUEST_APPROVE` | Petty-cash request approve | `COMPANY, HEAD_OFFICE` | No | No |
| `PETTY_CASH_REQUEST_REVIEW` | Petty-cash request review | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_CASH_FLOW_FORECAST_REVISE` | Revise cash-flow forecast | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_CASH_FLOW_FORECAST_SUBMIT` | Submit cash-flow forecast | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_CASH_FLOW_REVIEW` | Review cash flow | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_WALLET_CLOSE` | Close project wallet | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_WALLET_CREDIT_PROCESS` | Wallet credit | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_WALLET_LEDGER_VIEW` | Wallet ledger view | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_WALLET_RECEIPT_CONFIRM` | Wallet receipt confirm | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_WALLET_RECONCILE` | Wallet reconcile | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_WALLET_REPORT_GENERATE` | Wallet report | `COMPANY, HEAD_OFFICE` | No | No |
| `PROJECT_WALLET_REPORT_VIEW` | Project Wallet Report View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_WALLET_RETURN_FUNDS` | Return wallet funds | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_WALLET_REVERSAL_REQUEST` | Project Wallet Reversal Request | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_WALLET_VIEW` | Project Wallet View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

### WORK_EXECUTION (33)

| Operation Key | Name | Scopes (`appliesTo`) | Sensitive | Leadership Inheritable |
| :--- | :--- | :--- | :---: | :---: |
| `DELAY_REPORT_SUBMIT` | Submit delay report | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `PROJECT_PROGRESS_UPDATE` | Project Progress Update | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `REQUEST_FOR_INFORMATION_RESPOND` | Respond to RFI | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `REQUEST_FOR_INFORMATION_SUBMIT` | Submit RFI | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_INSTRUCTION_ACKNOWLEDGE` | Acknowledge site instruction | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_INSTRUCTION_CLOSE` | Close site instruction | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_INSTRUCTION_CREATE` | Create site instruction | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `SITE_LOG_CREATE` | Site Log Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_APPROVE` | Task Approve | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_ASSIGN` | Task Assign | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_CANCEL` | Task Cancel | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_COMMENT` | Task Comment | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_CREATE` | Task Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_EVIDENCE_ATTACH` | Task Evidence Attach | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_REASSIGN` | Task Reassign | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_REJECT` | Task Reject | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_RETURN` | Task Return | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_REVIEW` | Task Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_UPDATE` | Task Update | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `TASK_VIEW` | Task View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_COMPLETION_SUBMIT` | Submit work completion | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_MEASUREMENT_RECORD` | Record work measurement | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PACKAGE_ASSIGN` | Assign work package | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PACKAGE_CREATE` | Create work package | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PLAN_APPROVE` | Work Plan Approve | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PLAN_CREATE` | Work Plan Create | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PLAN_RETURN` | Work Plan Return | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PLAN_REVIEW` | Work Plan Review | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PLAN_SUBMIT` | Work Plan Submit | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PLAN_UPDATE` | Work Plan Update | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PLAN_VIEW` | Work Plan View | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PROGRESS_REVIEW` | Review work progress | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |
| `WORK_PROGRESS_SUBMIT` | Submit work progress | `COMPANY, HEAD_OFFICE, PROJECT, SITE` | No | Yes |

