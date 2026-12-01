import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/widgets/adaptive_nav_shell.dart';
import 'package:sarjan_construction/features/auth/domain/models/access_context.dart';

void main() {
  group('AppNavItem & Dynamic Priority Bottom Navigation', () {
    test('promotes top 3 visible priority items into bottom bar alongside + and More', () {
      const access = AccessController(
        UserAccessContext(
          isCompanyScoped: false,
          roles: {'SITE_ENGINEER'},
          permissions: {'ATTENDANCE_READ', 'LEAVE_APPLY'},
          operations: {'DAILY_SITE_REPORT_VIEW'},
          assignments: [],
        ),
      );

      final sections = visibleNavSections(access);
      final bottom = priorityBottomNavItems(sections);

      expect(
        bottom.map((e) => e.id).toList(),
        equals(['dashboard', 'attendance', 'daily_reports']),
      );
    });

    test('promotes Leave into slot 3 when Daily Reports is absent', () {
      const access = AccessController(
        UserAccessContext(
          isCompanyScoped: false,
          roles: {'EMPLOYEE'},
          permissions: {'ATTENDANCE_RECORD', 'LEAVE_APPLY'},
          operations: {},
          assignments: [],
        ),
      );

      final sections = visibleNavSections(access);
      final bottom = priorityBottomNavItems(sections);

      expect(
        bottom.map((e) => e.id).toList(),
        equals(['dashboard', 'attendance', 'leave']),
      );
    });

    test('gates PLATFORM section to PLATFORM_ADMIN role only', () {
      const regularUser = AccessController(
        UserAccessContext(
          isCompanyScoped: true,
          roles: {'COMPANY_ADMIN'},
          permissions: {},
          operations: {},
          assignments: [],
        ),
      );
      const platformAdmin = AccessController(
        UserAccessContext(
          isCompanyScoped: true,
          roles: {'PLATFORM_ADMIN'},
          permissions: {},
          operations: {},
          assignments: [],
        ),
      );

      expect(
        visibleNavSections(regularUser).any((s) => s.sectionTitle == 'PLATFORM'),
        isFalse,
      );
      expect(
        visibleNavSections(platformAdmin)
            .any((s) => s.sectionTitle == 'PLATFORM'),
        isTrue,
      );
    });
  });

  group('AdminStyleMobileShell Widget Tests', () {
    testWidgets('renders top 3 priority tabs, center + quick-action, and More drawer',
        (tester) async {
      String? navigatedTo;
      const access = AccessController(
        UserAccessContext(
          isCompanyScoped: false,
          roles: {'SITE_ENGINEER'},
          permissions: {'ATTENDANCE_READ', 'ORG_SITE_READ'},
          operations: {'DAILY_SITE_REPORT_VIEW'},
          assignments: [],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AdminStyleMobileShell(
            access: access,
            currentRoute: '/home',
            userName: 'Ramesh Patel',
            companyName: 'Sarjan Construction',
            onNavigate: (route) => navigatedTo = route,
            child: const Center(child: Text('Body')),
          ),
        ),
      );

      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Attendance'), findsOneWidget);
      expect(find.text('Daily Reports'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
      expect(find.byKey(const Key('bottom_nav_quick_action')), findsOneWidget);

      // Tap center + button to open Quick Actions sheet
      await tester.tap(find.byKey(const Key('bottom_nav_quick_action')));
      await tester.pumpAndSettle();
      expect(find.text('Quick Actions'), findsOneWidget);
      Navigator.of(tester.element(find.text('Quick Actions'))).pop();
      await tester.pumpAndSettle();

      // Tap More to open the sectioned Drawer
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      final drawerSites = find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Sites'),
      );
      expect(find.text('ORGANIZATION'), findsOneWidget);
      expect(drawerSites, findsOneWidget);
      expect(find.text('Ramesh Patel'), findsOneWidget);

      await tester.tap(drawerSites);
      await tester.pumpAndSettle();
      expect(navigatedTo, equals('/sites'));
    });

    test('exposes Safety, Machinery, Workforce, Housekeeping, and Labour Transfer in menu', () {
      const access = AccessController(
        UserAccessContext(
          isCompanyScoped: false,
          roles: {'EMPLOYEE'},
          permissions: {},
          operations: {},
          assignments: [],
        ),
      );

      final sections = visibleNavSections(access);
      final opsSection = sections.firstWhere(
        (s) => s.sectionTitle == 'FIELD WORK',
      );
      expect(
        opsSection.items.map((e) => e.id).toList(),
        equals([
          'safety',
          'machinery',
          'workforce',
          'housekeeping',
          'labour_transfer',
        ]),
      );
    });
  });
}
