import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/router/app_navigation.dart';
import 'package:sarjan_construction/core/widgets/adaptive_nav_shell.dart';
import 'package:sarjan_construction/features/auth/domain/models/access_context.dart';

void main() {
  group('AppNavItem & Dynamic Priority Bottom Navigation', () {
    test('promotes Leave into slot 4 when SITE_WALLET_VIEW is absent', () {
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
        equals(['dashboard', 'attendance', 'daily_reports', 'leave']),
      );
    });

    test('includes Site Wallet in slot 4 when SITE_WALLET_VIEW is present', () {
      const access = AccessController(
        UserAccessContext(
          isCompanyScoped: false,
          roles: {'PROJECT_INCHARGE'},
          permissions: {'ATTENDANCE_READ', 'SITE_WALLET_VIEW', 'LEAVE_READ'},
          operations: {'DAILY_SITE_REPORT_VIEW'},
          assignments: [],
        ),
      );

      final sections = visibleNavSections(access);
      final bottom = priorityBottomNavItems(sections);

      expect(
        bottom.map((e) => e.id).toList(),
        equals(['dashboard', 'attendance', 'daily_reports', 'site_wallet']),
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
    testWidgets('renders top 4 priority tabs + More and opens sectioned Drawer',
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

      // 4 priority items + More = 5 NavigationDestinations
      expect(find.byType(NavigationDestination), findsNWidgets(5));
      expect(find.text('More'), findsOneWidget);
      expect(find.text('Attendance'), findsOneWidget);

      // Tap More to open the sectioned Drawer
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      final drawerSites = find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Sites'),
      );
      expect(find.text('ORGANIZATION'), findsOneWidget);
      expect(drawerSites, findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      await tester.tap(drawerSites);
      await tester.pumpAndSettle();
      expect(navigatedTo, equals('/sites'));
    });
  });
}
