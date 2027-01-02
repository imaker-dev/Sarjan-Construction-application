import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_theme.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_bloc.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/auth/presentation/constants/auth_strings.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
            LoginSubmitted(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          );
    }
  }

  InputDecoration _fieldDecoration({
    required ThemeData theme,
    required bool isDark,
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    final fillColor = isDark
        ? const Color(0xFF162336).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.86);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : const Color(0xFFCBD5E1).withValues(alpha: 0.9);
    final hintColor = isDark
        ? Colors.white.withValues(alpha: 0.58)
        : const Color(0xFF64748B);

    OutlineInputBorder border(Color color, {double width = 1.1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: hintColor, fontSize: 14),
      filled: true,
      fillColor: fillColor,
      prefixIcon: Icon(
        prefixIcon,
        color: theme.colorScheme.primary,
        size: 20,
      ),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: border(borderColor),
      enabledBorder: border(borderColor),
      focusedBorder: border(theme.colorScheme.primary, width: 1.8),
      errorBorder: border(theme.colorScheme.error),
      focusedErrorBorder: border(theme.colorScheme.error, width: 1.8),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Follow the device's system brightness on the login screen.
    // Once logged in, the app continues using the user's ThemeBloc setting.
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final colorTheme = context.select((ThemeBloc b) => b.state.colorTheme);
    final theme =
        isDark ? AppTheme.dark(colorTheme) : AppTheme.light(colorTheme);
    final bgAsset = isDark
        ? 'assets/images/login_bg_dark.jpg'
        : 'assets/images/login_bg_light.jpg';
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subtitleColor =
        isDark ? Colors.white.withValues(alpha: 0.78) : const Color(0xFF334155);
    final labelColor =
        isDark ? Colors.white.withValues(alpha: 0.92) : const Color(0xFF0F172A);
    final fieldTextColor = isDark ? Colors.white : const Color(0xFF0F172A);

    final gradientColors = isDark
        ? [
            const Color(0xFF0A1628).withValues(alpha: 0.18),
            const Color(0xFF0B1627).withValues(alpha: 0.84),
            const Color(0xFF0B1627).withValues(alpha: 0.90),
            const Color(0xFF0A1628).withValues(alpha: 0.50),
          ]
        : [
            Colors.white.withValues(alpha: 0.06),
            const Color(0xFFF3F6FA).withValues(alpha: 0.86),
            const Color(0xFFF3F6FA).withValues(alpha: 0.92),
            Colors.white.withValues(alpha: 0.22),
          ];

    return Theme(
      data: theme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
        backgroundColor: isDark ? const Color(0xFF0B1627) : const Color(0xFFF3F6FA),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed construction background photo (dark/light aware).
            Positioned.fill(
              child: Image.asset(
                bgAsset,
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
            // Soft atmospheric gradient scrim preserving top crane & bottom excavator.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: gradientColors,
                    stops: const [0.0, 0.30, 0.72, 1.0],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: BlocConsumer<AuthBloc, AuthState>(
                listener: (context, state) {
                  if (state.isAuthenticated) {
                    context.go('/main');
                  } else if (state.isMfaRequired) {
                    context.go('/mfa-verify');
                  } else if (state.errorMessage != null &&
                      (state.isFailure || state.isUnauthenticated)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.errorMessage!),
                        backgroundColor: theme.colorScheme.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 12),
                              Center(
                                child: Container(
                                  width: 78,
                                  height: 78,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: theme.colorScheme.primary
                                            .withValues(alpha: 0.22),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: SvgPicture.asset(
                                    'assets/images/logo-icon.svg',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                AppStrings.appTitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 28,
                                  letterSpacing: -0.3,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppStrings.loginSubtitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 13.5,
                                  color: subtitleColor,
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                AppStrings.loginIdLabel,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: labelColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                style: TextStyle(
                                  color: fieldTextColor,
                                  fontSize: 14.5,
                                ),
                                decoration: _fieldDecoration(
                                  theme: theme,
                                  isDark: isDark,
                                  hintText: AppStrings.loginIdHint,
                                  prefixIcon: Icons.person_outline_rounded,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return AppStrings.loginIdValidation;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 18),
                              Text(
                                AppStrings.passwordLabel,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: labelColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                style: TextStyle(
                                  color: fieldTextColor,
                                  fontSize: 14.5,
                                ),
                                onFieldSubmitted: (_) => _handleLogin(),
                                decoration: _fieldDecoration(
                                  theme: theme,
                                  isDark: isDark,
                                  hintText: AppStrings.passwordHint,
                                  prefixIcon: Icons.lock_outline_rounded,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: theme.colorScheme.primary,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return AppStrings.passwordValidation;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              AppButton(
                                text: AppStrings.signIn,
                                height: 50,
                                borderRadius: 12,
                                isLoading: state.isLoading,
                                onPressed: _handleLogin,
                              ),
                              const SizedBox(height: 14),
                              Center(
                                child: TextButton.icon(
                                  onPressed: state.isLoading
                                      ? null
                                      : () => context.push('/verify-employee'),
                                  icon: Icon(
                                    Icons.badge_outlined,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                                  label: Text(
                                    AuthStrings.activateInviteAccount,
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
