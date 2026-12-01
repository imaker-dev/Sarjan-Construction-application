import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/router/app_router.dart';
import 'package:sarjan_construction/core/widgets/operation_gate.dart';
import 'package:sarjan_construction/features/auth/domain/models/access_context.dart';
import 'package:sarjan_construction/features/auth/domain/models/auth_models.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';

class _StubAuthRepository implements AuthRepository {
  int refreshCalls = 0;
  AuthUser nextUser = const AuthUser(
    id: 'u1',
    name: 'Ramesh Patel',
    email: 'ramesh@sarjan.com',
    role: 'PROJECT_INCHARGE',
    operations: ['DAILY_SITE_REPORT_VIEW'],
  );

  @override
  Future<AuthUser> refreshCurrentUser({String? companyId}) async {
    refreshCalls++;
    return nextUser;
  }

  @override
  Future<void> acceptClaim({required String token, required String password}) async {}

  @override
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async =>
      'ok';

  @override
  Future<void> clearLocalSession() async {}

  @override
  Future<MfaStatus> disableMfa() async =>
      const MfaStatus(mfaEnabled: false);

  @override
  Future<MfaStatus> enableMfa({String? mfaToken, String? code}) async =>
      const MfaStatus(mfaEnabled: true, mfaType: 'EMAIL_OTP');

  @override
  Future<AuthUser?> getCurrentUser() async => nextUser;

  @override
  Future<MfaStatus> getMfaStatus() async =>
      const MfaStatus(mfaEnabled: false);

  @override
  Future<bool> isAuthenticated() async => true;

  @override
  Future<AuthAttemptResult> login({
    required String email,
    required String password,
    String? companyIdOverride,
  }) async =>
      AuthAttemptAuthenticated(nextUser);

  @override
  Future<void> logout() async {}

  @override
  Future<MfaChallenge> resendMfaOtp({required String mfaToken}) async =>
      const MfaChallenge(
        mfaToken: 't',
        mfaType: 'EMAIL_OTP',
        maskedEmail: 'r***@sarjan.com',
        expiresInSeconds: 300,
      );

  @override
  Future<MfaChallenge> setupMfa() async => const MfaChallenge(
        mfaToken: 't',
        mfaType: 'EMAIL_OTP',
        maskedEmail: 'r***@sarjan.com',
        expiresInSeconds: 300,
      );

  @override
  Future<ClaimVerification> verifyClaimToken({required String token}) async =>
      const ClaimVerification(
        valid: true,
        companyId: 'c1',
        companyCode: 'SARJAN-01',
        companyName: 'Sarjan Construction',
        adminLoginId: 'ramesh@sarjan.com',
        adminDisplayName: 'Ramesh Patel',
      );

  @override
  Future<AuthUser> verifyMfaOtp({
    required String mfaToken,
    required String code,
  }) async =>
      nextUser;
}

void main() {
  group('UserAccessContext & AccessController', () {
    test('parses /auth/me JSON and evaluates operations, delegations, and scopes', () {
      const ctx = UserAccessContext(
        employeeId: 'emp-1',
        companyId: 'comp-1',
        isCompanyScoped: false,
        roles: {'PROJECT_INCHARGE'},
        permissions: {'EMPLOYEE_ONBOARD', 'ORG_SITE_CREATE'},
        operations: {'DAILY_SITE_REPORT_VIEW', 'ATTENDANCE_VIEW'},
        delegations: DelegationFlags(
          siteCreate: false,
          employeeOnboard: true,
          version: 3,
        ),
        assignments: [
          RoleAssignment(
            id: 'a1',
            roleKey: 'PROJECT_INCHARGE',
            roleName: 'Project Incharge',
            scopeType: 'PROJECT',
            projectId: 'proj-1',
            siteId: 'site-9',
          ),
        ],
      );

      final access = AccessController(ctx);
      expect(access.isLoaded, isTrue);
      expect(access.hasOperation(OperationKeys.dailySiteReportSubmit), isFalse);
      expect(access.hasOperation('DAILY_SITE_REPORT_VIEW'), isTrue);
      expect(access.hasAnyOperation(['NOPE', 'ATTENDANCE_VIEW']), isTrue);
      expect(access.hasAllOperations(['DAILY_SITE_REPORT_VIEW', 'ATTENDANCE_VIEW']), isTrue);

      expect(access.canOnboardEmployee(), isTrue);
      expect(access.canCreateSite(), isFalse);
      expect(access.assignedProjectIds, equals({'proj-1'}));
      expect(access.assignedSiteIds, equals({'site-9'}));
    });

    test('isCompanyScoped bypasses delegation switches when permission present', () {
      const ctx = UserAccessContext(
        isCompanyScoped: true,
        roles: {'COMPANY_ADMIN'},
        permissions: {'EMPLOYEE_MANAGE', 'ORG_SITE_CREATE'},
        operations: {},
        delegations: DelegationFlags(employeeOnboard: false, siteCreate: false),
        assignments: [],
      );
      const access = AccessController(ctx);
      expect(access.canOnboardEmployee(), isTrue);
      expect(access.canCreateSite(), isTrue);
    });
  });

  group('OperationGate & guardOperation', () {
    testWidgets('OperationGate renders child when allowed and fallback when denied', (tester) async {
      const allowedAccess = AccessController(
        UserAccessContext(
          isCompanyScoped: false,
          roles: {},
          permissions: {},
          operations: {OperationKeys.dailySiteReportSubmit},
          assignments: [],
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                OperationGate(
                  access: allowedAccess,
                  operation: OperationKeys.dailySiteReportSubmit,
                  child: Text('Submit Report'),
                ),
                OperationGate(
                  access: allowedAccess,
                  operation: OperationKeys.safetyHazardReport,
                  fallback: Text('No Safety Access'),
                  child: Text('Report Hazard'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Submit Report'), findsOneWidget);
      expect(find.text('Report Hazard'), findsNothing);
      expect(find.text('No Safety Access'), findsOneWidget);
    });

    test('guardOperation returns null when allowed and fallback route when denied', () {
      const access = AccessController(
        UserAccessContext(
          isCompanyScoped: false,
          roles: {},
          permissions: {},
          operations: {OperationKeys.taskView},
          assignments: [],
        ),
      );

      expect(
        AppRouter.guardOperation(
          access: access,
          requiredOperation: OperationKeys.taskView,
        ),
        isNull,
      );
      expect(
        AppRouter.guardOperation(
          access: access,
          requiredOperation: OperationKeys.safetyDashboardView,
        ),
        equals('/unauthorized'),
      );
    });
  });

  group('AuthBloc live access sync', () {
    test('throttles resume refresh and force-refreshes on 403 Forbidden', () async {
      final repo = _StubAuthRepository();
      final bloc = AuthBloc(
        authRepository: repo,
        refreshThrottle: const Duration(seconds: 30),
      );
      addTearDown(bloc.close);

      bloc.add(AuthSessionCompleted(repo.nextUser));
      await expectLater(
        bloc.stream,
        emits(isA<AuthState>().having((s) => s.isAuthenticated, 'auth', isTrue)),
      );

      // Throttled non-forced refresh right after login should be skipped
      bloc.add(const AccessContextRefreshRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(repo.refreshCalls, equals(0));

      // 403 Forbidden forces immediate /auth/me refresh and surfaces message
      repo.nextUser = const AuthUser(
        id: 'u1',
        name: 'Ramesh Patel',
        email: 'ramesh@sarjan.com',
        role: 'PROJECT_INCHARGE',
        operations: [],
      );
      bloc.add(const ForbiddenAccessDetected(
        errorCode: 'ACCESS_DENIED',
        message: 'You no longer have access to this action.',
      ));

      await expectLater(
        bloc.stream,
        emits(
          isA<AuthState>()
              .having((s) => s.access.hasOperation('DAILY_SITE_REPORT_VIEW'), 'hasOp', isFalse)
              .having((s) => s.errorMessage, 'err', contains('no longer have access')),
        ),
      );
      expect(repo.refreshCalls, equals(1));
    });
  });
}
