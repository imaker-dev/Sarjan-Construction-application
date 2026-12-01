import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_bloc.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/auth/domain/models/auth_models.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/claim_cubit.dart';
import 'package:sarjan_construction/features/auth/presentation/screens/login_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/home_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/home/presentation/screens/theme_selection_screen.dart';
import 'package:sarjan_construction/features/safety_dashboard/data/repositories/safety_dashboard_repository_impl.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_bloc.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/bloc/safety_dashboard_event.dart';

import 'package:sarjan_construction/features/safety_dashboard/presentation/screens/safety_alerts_screen.dart';
import 'package:sarjan_construction/features/safety_dashboard/presentation/screens/today_activities_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  bool requireMfa = false;
  bool failClaimVerify = false;

  static const _sampleUser = AuthUser(
    id: '1',
    name: 'Admin',
    email: 'admin@sarjanconstruction.com',
    role: 'PROJECT_INCHARGE',
    companyId: 'comp-1',
    companyName: 'Sarjan Construction Pvt Ltd',
  );

  @override
  Future<AuthUser?> getCurrentUser() async => null;

  @override
  Future<bool> isAuthenticated() async => false;

  @override
  Future<AuthAttemptResult> login({
    required String email,
    required String password,
    String? companyIdOverride,
  }) async {
    if (requireMfa) {
      return const AuthAttemptMfaRequired(
        MfaChallenge(
          mfaToken: 'mfa-jwt-1',
          mfaType: 'EMAIL_OTP',
          maskedEmail: 'ad***@sarjanconstruction.com',
          expiresInSeconds: 300,
        ),
      );
    }
    return const AuthAttemptAuthenticated(_sampleUser);
  }

  @override
  Future<AuthUser> verifyMfaOtp({
    required String mfaToken,
    required String code,
  }) async {
    return _sampleUser;
  }

  @override
  Future<MfaChallenge> resendMfaOtp({required String mfaToken}) async {
    return const MfaChallenge(
      mfaToken: 'mfa-jwt-2',
      mfaType: 'EMAIL_OTP',
      maskedEmail: 'ad***@sarjanconstruction.com',
      expiresInSeconds: 300,
    );
  }

  @override
  Future<AuthUser> refreshCurrentUser({String? companyId}) async => _sampleUser;

  @override
  Future<void> logout() async {}

  @override
  Future<void> clearLocalSession() async {}

  @override
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async =>
      'Password changed successfully';

  @override
  Future<MfaStatus> getMfaStatus() async =>
      const MfaStatus(mfaEnabled: false, mfaType: null);

  @override
  Future<MfaChallenge> setupMfa() async => const MfaChallenge(
        mfaToken: 'setup-jwt',
        mfaType: 'EMAIL_OTP',
        maskedEmail: 'ad***@sarjanconstruction.com',
        expiresInSeconds: 300,
      );

  @override
  Future<MfaStatus> enableMfa({String? mfaToken, String? code}) async =>
      const MfaStatus(mfaEnabled: true, mfaType: 'EMAIL_OTP');

  @override
  Future<MfaStatus> disableMfa() async =>
      const MfaStatus(mfaEnabled: false, mfaType: null);

  @override
  Future<ClaimVerification> verifyClaimToken({required String token}) async {
    if (failClaimVerify) {
      throw const UnauthorizedException(
        message: 'claim code is invalid, expired, or used',
        errorCode: 'CLAIM_INVALID',
      );
    }
    return const ClaimVerification(
      valid: true,
      companyId: 'comp-1',
      companyCode: 'SARJAN-01',
      companyName: 'Sarjan Construction Pvt Ltd',
      adminLoginId: 'ramesh.patel@sarjan.com',
      adminDisplayName: 'Ramesh Patel',
    );
  }

  @override
  Future<void> acceptClaim({
    required String token,
    required String password,
  }) async {}
}

void main() {
  group('AppUrls Configuration Tests', () {
    test('AppUrls contains valid dev, staging, prod URLs and auth/claim endpoints', () {
      expect(AppUrls.devBaseUrl, contains('/api/v1'));
      expect(AppUrls.stagingBaseUrl, contains('staging-api'));
      expect(AppUrls.prodBaseUrl, contains('api.sarjanconstruction.com'));

      expect(AppUrls.login, equals('/auth/login'));
      expect(AppUrls.mfaVerify, equals('/auth/mfa/verify'));
      expect(AppUrls.mfaSendOtp, equals('/auth/mfa/send-otp'));
      expect(AppUrls.mfaStatus, equals('/auth/mfa/status'));
      expect(AppUrls.mfaSetup, equals('/auth/mfa/setup'));
      expect(AppUrls.mfaEnable, equals('/auth/mfa/enable'));
      expect(AppUrls.mfaDisable, equals('/auth/mfa/disable'));
      expect(AppUrls.claimVerify, equals('/auth/claim/verify'));
      expect(AppUrls.claimAccept, equals('/auth/claim'));
    });
  });

  group('Multi-Color Themes Tests', () {
    test('Themes match extracted PDF brand tokens', () {
      final violet = AppColorTheme.fromName('violet');
      expect(violet, equals(AppColorTheme.violet));
      expect(violet.primary, equals(const Color(0xFF753CEF)));
      expect(violet.secondary, equals(const Color(0xFFB63CEF)));

      final blue = AppColorTheme.fromName('blue');
      expect(blue.primary, equals(const Color(0xFF5D87FF)));

      final emerald = AppColorTheme.fromName('emerald');
      expect(emerald.primary, equals(const Color(0xFF10B981)));

      final rose = AppColorTheme.fromName('rose');
      expect(rose.primary, equals(const Color(0xFFE11D48)));

      final orange = AppColorTheme.fromName('orange');
      expect(orange.primary, equals(const Color(0xFFF97316)));

      expect(AppColorTheme.values.length, equals(5));

      final fallback = AppColorTheme.fromName('unknown');
      expect(fallback, equals(AppColorTheme.violet));
    });
  });

  group('HomeScreen & SizeUtil Tests', () {
    testWidgets('HomeScreen renders Sarjan Construction branding', (tester) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>.value(value: themeBloc),
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<SafetyDashboardBloc>.value(value: safetyBloc),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      expect(find.text('Sarjan Construction'), findsOneWidget);
    });

    testWidgets('SizeUtil provides dynamic height, width and padding', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      late double calculatedW;
      late double calculatedH;
      late EdgeInsets calculatedPadding;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              calculatedW = context.w(50);
              calculatedH = context.h(25);
              calculatedPadding = context.pAll(5);
              return Container();
            },
          ),
        ),
      );

      expect(calculatedW, equals(400.0));
      expect(calculatedH, equals(300.0));
      expect(calculatedPadding, equals(const EdgeInsets.all(40.0)));
    });
  });

  group('Reusable Dynamic Widgets Tests', () {
    testWidgets('AppButton renders and handles tap and loading state', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'Click Me',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Click Me'), findsOneWidget);
      await tester.tap(find.text('Click Me'));
      expect(tapped, isTrue);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'Click Me',
              isLoading: true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('AppTextField renders and handles password toggle', (tester) async {
      final controller = TextEditingController(text: 'secret');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppTextField(
              controller: controller,
              labelText: 'Password',
              isPassword: true,
            ),
          ),
        ),
      );

      expect(find.text('Password'), findsOneWidget);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('LoginScreen renders with branding, textfields, submit, and invite CTA', (tester) async {
      final authBloc = AuthBloc(authRepository: _FakeAuthRepository());
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const LoginScreen(),
          ),
        ),
      );

      expect(find.text('Sarjan Construction'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Have an invite code? Activate account'), findsOneWidget);
    });
  });

  group('AuthBloc MFA & ClaimCubit Tests', () {
    test('AuthBloc transitions through MFA challenge and OTP verification', () async {
      final repo = _FakeAuthRepository()..requireMfa = true;
      final bloc = AuthBloc(authRepository: repo);
      addTearDown(bloc.close);

      bloc.add(const LoginSubmitted(email: 'a@b.com', password: 'pw'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AuthState>().having((s) => s.status, 'status', AuthStatus.mfaRequired),
        ),
      );

      bloc.add(const MfaOtpSubmitted(code: '123456'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<AuthState>().having((s) => s.status, 'status', AuthStatus.authenticated),
        ),
      );
    });

    test('ClaimCubit verifies token and completes claim + auto-login', () async {
      final repo = _FakeAuthRepository();
      final cubit = ClaimCubit(authRepository: repo);
      addTearDown(cubit.close);

      await cubit.verifyToken('a1b2c3');
      expect(cubit.state.step, equals(ClaimStep.readyToSetPassword));
      expect(cubit.state.verification?.companyName, equals('Sarjan Construction Pvt Ltd'));

      await cubit.acceptAndSignIn(password: 'StrongPassword@123');
      expect(cubit.state.step, equals(ClaimStep.claimedAndAuthenticated));
      expect(cubit.state.token, isEmpty);
      expect(cubit.state.authenticatedUser, isNotNull);
    });

    test('ClaimCubit handles invalid/expired token cleanly', () async {
      final repo = _FakeAuthRepository()..failClaimVerify = true;
      final cubit = ClaimCubit(authRepository: repo);
      addTearDown(cubit.close);

      await cubit.verifyToken('expired-token');
      expect(cubit.state.step, equals(ClaimStep.invalidOrExpired));
      expect(cubit.state.errorMessage, contains('invalid or expired'));
    });
  });

  group('Theme Selection UI Tests', () {
    testWidgets('ThemeSelectionScreen renders all 5 theme banners with ACTIVE/SELECT labels', (tester) async {
      final themeBloc = ThemeBloc();
      addTearDown(themeBloc.close);

      await tester.pumpWidget(
        BlocProvider<ThemeBloc>.value(
          value: themeBloc,
          child: const MaterialApp(
            home: ThemeSelectionScreen(),
          ),
        ),
      );

      expect(find.text('SELECT THEME'), findsOneWidget);
      expect(find.text('VIOLET'), findsOneWidget);
      expect(find.text('BLUE'), findsOneWidget);
      expect(find.text('EMERALD'), findsOneWidget);
      expect(find.text('ROSE'), findsOneWidget);
      expect(find.text('ORANGE'), findsOneWidget);
      expect(find.text('ACTIVE'), findsOneWidget);

      await tester.tap(find.text('EMERALD'));
      await tester.pumpAndSettle();

      expect(themeBloc.state.colorTheme, equals(AppColorTheme.emerald));
    });

    testWidgets('SettingsTab shows Color Theme container and opens ThemeSelectionScreen', (tester) async {
      final themeBloc = ThemeBloc();
      final authBloc = AuthBloc(authRepository: _FakeAuthRepository());
      addTearDown(themeBloc.close);
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>.value(value: themeBloc),
            BlocProvider<AuthBloc>.value(value: authBloc),
          ],
          child: const MaterialApp(
            home: SettingsTab(),
          ),
        ),
      );

      expect(find.text('Color Theme'), findsOneWidget);
      expect(find.text('Active: Violet (Default)'), findsOneWidget);

      await tester.tap(find.text('Color Theme'));
      await tester.pumpAndSettle();

      expect(find.byType(ThemeSelectionScreen), findsOneWidget);
      expect(find.text('SELECT THEME'), findsOneWidget);
    });

    testWidgets('MainNavScreen renders all 5 bottom navigation tabs', (tester) async {
      final themeBloc = ThemeBloc();
      final authBloc = AuthBloc(authRepository: _FakeAuthRepository());
      final safetyBloc = SafetyDashboardBloc(repository: SafetyDashboardRepositoryImpl())
        ..add(const LoadSafetyDashboard());

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>.value(value: themeBloc),
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<SafetyDashboardBloc>.value(value: safetyBloc),
          ],
          child: const MaterialApp(
            home: MainNavScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check all 5 tabs exist
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Workforce'), findsOneWidget);
      expect(find.text('Safety'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);

      // Check Safety Dashboard header content
      expect(find.byIcon(Icons.qr_code_scanner_rounded), findsWidgets);
      expect(find.text('Raise SOS Alert'), findsOneWidget);
      expect(find.text('Key Site KPIs'), findsOneWidget);
    });
  });
}
