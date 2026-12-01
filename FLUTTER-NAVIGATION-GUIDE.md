# Flutter Guide: Admin-Style Menu & Priority Bottom Navigation

> **Reference Web Config:** `Sarjan-construction-web/src/config/navigation.config.js`  
> **Access Control Dependency:** [Flutter Operation-Based Access Guide](./FLUTTER-OPERATION-ACCESS-GUIDE.md)

---

## 1. Navigation Strategy (Mobile vs Web Admin)

On the web admin panel (`NAV_CONFIG`), navigation is grouped into 5 sections (`HOME`, `PLATFORM`, `ORGANIZATION`, `ATTENDANCE & REPORTING`, `FINANCE & WALLET`).  
On mobile (Flutter), we keep the **same permission/operation/role gating** and **same sectioned menu**, while placing the **highest-priority daily items** in a **Bottom Navigation Bar** (max 5 slots) and putting all remaining permitted items inside a **"More" Drawer / Menu Sheet**:

### Priority Order for Bottom Navigation
The app filters all menu items using `AccessController` first, then promotes the top **4** visible priority items into the bottom bar, with **More** (`☰`) as the 5th slot to open the full admin-style sectioned menu:

| Priority | Title | Section | Gate (`permissions` / `operations` / `roles`) |
| :---: | :--- | :--- | :--- |
| **1** | **Dashboard** | `HOME` | Always visible (authenticated) |
| **2** | **Attendance** | `ATTENDANCE & REPORTING` | `ATTENDANCE_READ` or `LABOUR_ATTENDANCE_MARK` |
| **3** | **Daily Reports** | `ATTENDANCE & REPORTING` | `ATTENDANCE_READ` or `DAILY_SITE_REPORT_VIEW` / `LABOUR_DAILY_REPORT_SUBMIT` |
| **4** | **Site Wallet** | `FINANCE & WALLET` | `SITE_WALLET_VIEW` |
| **5** | **Leave** | `ATTENDANCE & REPORTING` | `LEAVE_READ` or `LEAVE_APPLY` |
| **6** | **Sites** | `ORGANIZATION` | `ORG_SITE_READ` |
| **7** | **Projects** | `ORGANIZATION` | `ORG_PROJECT_READ` |
| **8** | **Employees** | `ORGANIZATION` | `EMPLOYEE_READ` |

> **Why dynamic priority?** If a site worker doesn't have `SITE_WALLET_VIEW`, **Leave** automatically promotes into slot 4 so there are no dead/empty tabs in the bottom bar.

---

## 2. Full Admin Menu Mapping (`NAV_CONFIG` -> Flutter)

| Section | Menu Item | Route | Required Permission / Role / Operation |
| :--- | :--- | :--- | :--- |
| **HOME** | Dashboard | `/home` | Always visible |
| **HOME** | Analytical | `/analytical` | Always visible |
| **PLATFORM** | Companies | `/companies` | Role: `PLATFORM_ADMIN` |
| **PLATFORM** | Master Operations | `/operations` | Role: `PLATFORM_ADMIN` |
| **ORGANIZATION** | Head Offices | `/head-offices` | Permission: `ORG_HEAD_OFFICE_READ` |
| **ORGANIZATION** | Projects | `/projects` | Permission: `ORG_PROJECT_READ` |
| **ORGANIZATION** | Sites | `/sites` | Permission: `ORG_SITE_READ` |
| **ORGANIZATION** | Departments | `/departments` | Permission: `DEPARTMENT_READ` |
| **ORGANIZATION** | Employees | `/employees` | Permission: `EMPLOYEE_READ` |
| **ORGANIZATION** | Work Schedules | `/schedules` | Permission: `WORK_SCHEDULE_READ` |
| **ORGANIZATION** | Delegation Settings | `/delegations` | Permission: `ORG_COMPANY_UPDATE` |
| **ATTENDANCE & REPORTING** | Attendance | `/attendance` | Permission: `ATTENDANCE_READ` (or op `LABOUR_ATTENDANCE_MARK`) |
| **ATTENDANCE & REPORTING** | Daily Reports | `/daily-reports` | Permission: `ATTENDANCE_READ` (or op `DAILY_SITE_REPORT_VIEW`) |
| **ATTENDANCE & REPORTING** | Leave | `/leave` | Permission: `LEAVE_READ` or `LEAVE_APPLY` |
| **ATTENDANCE & REPORTING** | Attendance Policies | `/attendance-policies` | Permission: `ATTENDANCE_MANAGE` |
| **FINANCE & WALLET** | Site Wallet | `/wallet/site` | Permission: `SITE_WALLET_VIEW` |
| **FINANCE & WALLET** | Finance Wallets | `/wallet/finance` | Permission: `FINANCE_WALLET_READ` |

---

## 3. Flutter Implementation (`app_navigation.dart`)

```dart
import 'package:flutter/material.dart';
import 'access_context.dart'; // From FLUTTER-OPERATION-ACCESS-GUIDE.md

class AppNavItem {
  final String id;
  final String title;
  final IconData icon;
  final String route;
  final int? bottomPriority; // Lower number = higher priority in BottomNav
  final List<String> roles;
  final List<String> permissions;
  final List<String> operations;

  const AppNavItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.route,
    this.bottomPriority,
    this.roles = const [],
    this.permissions = const [],
    this.operations = const [],
  });

  bool isVisible(AccessController access) {
    if (!access.isLoaded) return false;
    final ctx = access.context!;

    // If no restrictions specified, item is visible to all authenticated users.
    if (roles.isEmpty && permissions.isEmpty && operations.isEmpty) {
      return true;
    }

    final roleMatch = roles.any(ctx.roles.contains);
    final permMatch = permissions.any(access.hasPermission);
    final opMatch = operations.any(access.hasOperation);

    return roleMatch || permMatch || opMatch;
  }
}

class AppNavSection {
  final String sectionTitle;
  final List<AppNavItem> items;

  const AppNavSection({
    required this.sectionTitle,
    required this.items,
  });
}

/// Mirrors Sarjan-construction-web/src/config/navigation.config.js
const List<AppNavSection> kAdminNavSections = [
  AppNavSection(
    sectionTitle: 'HOME',
    items: [
      AppNavItem(
        id: 'dashboard',
        title: 'Dashboard',
        icon: Icons.dashboard_outlined,
        route: '/home',
        bottomPriority: 1,
      ),
      AppNavItem(
        id: 'analytical',
        title: 'Analytical',
        icon: Icons.analytics_outlined,
        route: '/analytical',
      ),
    ],
  ),
  AppNavSection(
    sectionTitle: 'PLATFORM',
    items: [
      AppNavItem(
        id: 'companies',
        title: 'Companies',
        icon: Icons.business_outlined,
        route: '/companies',
        roles: ['PLATFORM_ADMIN'],
      ),
      AppNavItem(
        id: 'master_operations',
        title: 'Master Operations',
        icon: Icons.checklist_outlined,
        route: '/operations',
        roles: ['PLATFORM_ADMIN'],
      ),
    ],
  ),
  AppNavSection(
    sectionTitle: 'ORGANIZATION',
    items: [
      AppNavItem(
        id: 'head_offices',
        title: 'Head Offices',
        icon: Icons.apartment_outlined,
        route: '/head-offices',
        permissions: ['ORG_HEAD_OFFICE_READ'],
      ),
      AppNavItem(
        id: 'projects',
        title: 'Projects',
        icon: Icons.work_outline,
        route: '/projects',
        bottomPriority: 7,
        permissions: ['ORG_PROJECT_READ'],
      ),
      AppNavItem(
        id: 'sites',
        title: 'Sites',
        icon: Icons.location_on_outlined,
        route: '/sites',
        bottomPriority: 6,
        permissions: ['ORG_SITE_READ'],
      ),
      AppNavItem(
        id: 'departments',
        title: 'Departments',
        icon: Icons.account_tree_outlined,
        route: '/departments',
        permissions: ['DEPARTMENT_READ'],
      ),
      AppNavItem(
        id: 'employees',
        title: 'Employees',
        icon: Icons.people_outline,
        route: '/employees',
        bottomPriority: 8,
        permissions: ['EMPLOYEE_READ'],
      ),
      AppNavItem(
        id: 'work_schedules',
        title: 'Work Schedules',
        icon: Icons.calendar_month_outlined,
        route: '/schedules',
        permissions: ['WORK_SCHEDULE_READ'],
      ),
      AppNavItem(
        id: 'delegations',
        title: 'Delegation Settings',
        icon: Icons.admin_panel_settings_outlined,
        route: '/delegations',
        permissions: ['ORG_COMPANY_UPDATE'],
      ),
    ],
  ),
  AppNavSection(
    sectionTitle: 'ATTENDANCE & REPORTING',
    items: [
      AppNavItem(
        id: 'attendance',
        title: 'Attendance',
        icon: Icons.fact_check_outlined,
        route: '/attendance',
        bottomPriority: 2,
        permissions: ['ATTENDANCE_READ'],
        operations: ['LABOUR_ATTENDANCE_MARK'],
      ),
      AppNavItem(
        id: 'daily_reports',
        title: 'Daily Reports',
        icon: Icons.assessment_outlined,
        route: '/daily-reports',
        bottomPriority: 3,
        permissions: ['ATTENDANCE_READ'],
        operations: ['DAILY_SITE_REPORT_VIEW', 'LABOUR_DAILY_REPORT_SUBMIT'],
      ),
      AppNavItem(
        id: 'leave',
        title: 'Leave',
        icon: Icons.event_note_outlined,
        route: '/leave',
        bottomPriority: 5,
        permissions: ['LEAVE_READ', 'LEAVE_APPLY'],
      ),
      AppNavItem(
        id: 'attendance_policies',
        title: 'Attendance Policies',
        icon: Icons.verified_user_outlined,
        route: '/attendance-policies',
        permissions: ['ATTENDANCE_MANAGE'],
      ),
    ],
  ),
  AppNavSection(
    sectionTitle: 'FINANCE & WALLET',
    items: [
      AppNavItem(
        id: 'site_wallet',
        title: 'Site Wallet',
        icon: Icons.account_balance_wallet_outlined,
        route: '/wallet/site',
        bottomPriority: 4,
        permissions: ['SITE_WALLET_VIEW'],
      ),
      AppNavItem(
        id: 'finance_wallets',
        title: 'Finance Wallets',
        icon: Icons.account_balance_outlined,
        route: '/wallet/finance',
        permissions: ['FINANCE_WALLET_READ'],
      ),
    ],
  ),
];
```

---

## 4. Priority Bottom Bar + Admin Drawer Widget (`adaptive_nav_shell.dart`)

This shell:
1. Filters `kAdminNavSections` by `AccessController`.
2. Picks the top **4** `bottomPriority` items for the `NavigationBar` + adds a **More** tab as the 5th destination.
3. Uses a `Drawer` (or tapping **More**) to display the full admin-panel-style sectioned menu.

```dart
import 'package:flutter/material.dart';
import 'access_context.dart';
import 'app_navigation.dart';

class AdminStyleMobileShell extends StatefulWidget {
  final AccessController access;
  final String currentRoute;
  final ValueChanged<String> onNavigate;
  final Widget child;

  const AdminStyleMobileShell({
    super.key,
    required this.access,
    required this.currentRoute,
    required this.onNavigate,
    required this.child,
  });

  @override
  State<AdminStyleMobileShell> createState() => _AdminStyleMobileShellState();
}

class _AdminStyleMobileShellState extends State<AdminStyleMobileShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<AppNavSection> _visibleSections() {
    return kAdminNavSections
        .map((section) => AppNavSection(
              sectionTitle: section.sectionTitle,
              items: section.items
                  .where((item) => item.isVisible(widget.access))
                  .toList(),
            ))
        .where((section) => section.items.isNotEmpty)
        .toList();
  }

  List<AppNavItem> _priorityBottomItems(List<AppNavSection> sections) {
    final candidates = sections
        .expand((s) => s.items)
        .where((item) => item.bottomPriority != null)
        .toList()
      ..sort((a, b) => a.bottomPriority!.compareTo(b.bottomPriority!));

    // Keep top 4 priority items so the 5th slot is always "More"
    return candidates.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleSections = _visibleSections();
    final bottomItems = _priorityBottomItems(visibleSections);

    // Determine active bottom tab index; default to "More" (last index) if
    // the current route lives in the drawer.
    final matchedIndex =
        bottomItems.indexWhere((item) => item.route == widget.currentRoute);
    final selectedIndex =
        matchedIndex >= 0 ? matchedIndex : bottomItems.length;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(
          _resolveTitle(visibleSections, widget.currentRoute),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
      ),
      drawer: _buildAdminDrawer(context, visibleSections),
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          if (index == bottomItems.length) {
            // "More" tab opens the full admin-style menu drawer
            _scaffoldKey.currentState?.openDrawer();
            return;
          }
          widget.onNavigate(bottomItems[index].route);
        },
        destinations: [
          ...bottomItems.map(
            (item) => NavigationDestination(
              icon: Icon(item.icon),
              label: item.title,
            ),
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'More',
          ),
        ],
      ),
    );
  }

  Widget _buildAdminDrawer(
    BuildContext context,
    List<AppNavSection> sections,
  ) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text(
                'Sarjan Construction',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            for (final section in sections) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  section.sectionTitle,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
              ),
              for (final item in section.items)
                ListTile(
                  leading: Icon(item.icon),
                  title: Text(item.title),
                  selected: item.route == widget.currentRoute,
                  onTap: () {
                    Navigator.of(context).pop(); // Close drawer
                    widget.onNavigate(item.route);
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _resolveTitle(List<AppNavSection> sections, String route) {
    for (final s in sections) {
      for (final item in s.items) {
        if (item.route == route) return item.title;
      }
    }
    return 'Sarjan';
  }
}
```
