import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';

class AppNavItem {
  final String id;
  final String title;
  final IconData icon;
  final String route;
  final int? bottomPriority;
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
        title: 'Operations',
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
        title: 'Schedules',
        icon: Icons.calendar_month_outlined,
        route: '/schedules',
        permissions: ['WORK_SCHEDULE_READ'],
      ),
      AppNavItem(
        id: 'delegations',
        title: 'Permissions',
        icon: Icons.admin_panel_settings_outlined,
        route: '/delegations',
        permissions: ['ORG_COMPANY_UPDATE'],
      ),
    ],
  ),
  AppNavSection(
    sectionTitle: 'ATTENDANCE',
    items: [
      AppNavItem(
        id: 'attendance',
        title: 'Attendance',
        icon: Icons.fact_check_outlined,
        route: '/attendance',
        bottomPriority: 2,
        permissions: ['ATTENDANCE_READ', 'ATTENDANCE_RECORD'],
        operations: [
          'SELF_ATTENDANCE_PUNCH',
          'SELF_ATTENDANCE_VIEW',
          'SITE_ATTENDANCE_VIEW',
          'LABOUR_ATTENDANCE_MARK',
        ],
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
        title: 'Policies',
        icon: Icons.verified_user_outlined,
        route: '/attendance-policies',
        permissions: ['ATTENDANCE_MANAGE'],
      ),
    ],
  ),
  AppNavSection(
    sectionTitle: 'FIELD WORK',
    items: [
      AppNavItem(
        id: 'safety',
        title: 'Safety',
        icon: Icons.health_and_safety_outlined,
        route: '/safety',
      ),
      AppNavItem(
        id: 'machinery',
        title: 'Machinery',
        icon: Icons.precision_manufacturing_outlined,
        route: '/machinery',
      ),
      AppNavItem(
        id: 'workforce',
        title: 'Workforce',
        icon: Icons.groups_outlined,
        route: '/workforce',
      ),
      AppNavItem(
        id: 'housekeeping',
        title: 'Housekeeping',
        icon: Icons.cleaning_services_outlined,
        route: '/housekeeping',
      ),
      AppNavItem(
        id: 'labour_transfer',
        title: 'Labour Transfer',
        icon: Icons.swap_horiz_rounded,
        route: '/labour-transfer',
      ),
    ],
  ),
  AppNavSection(
    sectionTitle: 'FINANCE',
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
        title: 'Wallets',
        icon: Icons.account_balance_outlined,
        route: '/wallet/finance',
        permissions: ['FINANCE_WALLET_READ'],
      ),
    ],
  ),
];

AppNavItem? findNavItemByRoute(String route) {
  for (final section in kAdminNavSections) {
    for (final item in section.items) {
      if (item.route == route) return item;
    }
  }
  return null;
}
