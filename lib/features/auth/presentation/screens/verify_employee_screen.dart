import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/claim_cubit.dart';
import 'package:sarjan_construction/features/auth/presentation/constants/auth_strings.dart';

class VerifyEmployeeScreen extends StatelessWidget {
  final String? initialToken;

  const VerifyEmployeeScreen({super.key, this.initialToken});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = ClaimCubit(
          authRepository: context.read<AuthRepository>(),
        );
        final token = initialToken?.trim();
        if (token != null && token.isNotEmpty) {
          cubit.verifyToken(token);
        }
        return cubit;
      },
      child: _VerifyEmployeeView(
        hasInitialToken: (initialToken ?? '').trim().isNotEmpty,
      ),
    );
  }
}

class _VerifyEmployeeView extends StatefulWidget {
  final bool hasInitialToken;

  const _VerifyEmployeeView({required this.hasInitialToken});

  @override
  State<_VerifyEmployeeView> createState() => _VerifyEmployeeViewState();
}

class _VerifyEmployeeViewState extends State<_VerifyEmployeeView> {
  final _tokenController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _tokenFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _tokenController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AuthStrings.acceptInvitation),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/login');
            }
          },
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<ClaimCubit, ClaimState>(
          listener: (context, state) {
            if (state.step == ClaimStep.claimedAndAuthenticated &&
                state.authenticatedUser != null) {
              context
                  .read<AuthBloc>()
                  .add(AuthSessionCompleted(state.authenticatedUser!));
            } else if (state.step == ClaimStep.claimedMfaRequired) {
              context.go('/login');
            } else if (state.errorMessage != null &&
                state.step != ClaimStep.invalidOrExpired) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: theme.colorScheme.error,
                ),
              );
            }
          },
          builder: (context, state) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: switch (state.step) {
                    ClaimStep.verifying => const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text(AuthStrings.verifyingInvitation),
                        ],
                      ),
                    ClaimStep.invalidOrExpired => _InvalidClaimView(
                        message: state.errorMessage ??
                            AuthStrings.invalidInviteFallback,
                        onTryAnother: () {
                          _tokenController.clear();
                          context.read<ClaimCubit>().resetToManualEntry();
                        },
                        onBackToLogin: () => context.go('/login'),
                      ),
                    ClaimStep.readyToSetPassword ||
                    ClaimStep.submitting ||
                    ClaimStep.claimedAndAuthenticated ||
                    ClaimStep.claimedMfaRequired =>
                      _SetPasswordForm(
                        formKey: _passwordFormKey,
                        passwordController: _passwordController,
                        confirmPasswordController: _confirmPasswordController,
                        state: state,
                        onSubmit: () {
                          if (_passwordFormKey.currentState?.validate() ??
                              false) {
                            context.read<ClaimCubit>().acceptAndSignIn(
                                  password: _passwordController.text,
                                );
                          }
                        },
                      ),
                    ClaimStep.enterToken => Form(
                        key: _tokenFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Icon(
                              Icons.badge_outlined,
                              size: 56,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              AuthStrings.enterInvitationCode,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AuthStrings.enterInviteSubtitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 24),
                            AppTextField(
                              controller: _tokenController,
                              labelText: AuthStrings.invitationCodeLabel,
                              hintText: AuthStrings.invitationCodeHint,
                              prefixIcon: Icons.vpn_key_outlined,
                              textInputAction: TextInputAction.done,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return AuthStrings.enterInvitationCodeError;
                                }
                                return null;
                              },
                              onSubmitted: (_) {
                                if (_tokenFormKey.currentState?.validate() ??
                                    false) {
                                  context
                                      .read<ClaimCubit>()
                                      .verifyToken(_tokenController.text);
                                }
                              },
                            ),
                            const SizedBox(height: 24),
                            AppButton(
                              text: AuthStrings.verifyInvitation,
                              onPressed: () {
                                if (_tokenFormKey.currentState?.validate() ??
                                    false) {
                                  context
                                      .read<ClaimCubit>()
                                      .verifyToken(_tokenController.text);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InvalidClaimView extends StatelessWidget {
  final String message;
  final VoidCallback onTryAnother;
  final VoidCallback onBackToLogin;

  const _InvalidClaimView({
    required this.message,
    required this.onTryAnother,
    required this.onBackToLogin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.error_outline_rounded,
          size: 64,
          color: theme.colorScheme.error,
        ),
        const SizedBox(height: 16),
        Text(
          AuthStrings.invitationUnavailable,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 24),
        AppButton(
          text: AuthStrings.enterAnotherCode,
          onPressed: onTryAnother,
        ),
        const SizedBox(height: 12),
        AppButton(
          text: AuthStrings.backToSignIn,
          isOutlined: true,
          onPressed: onBackToLogin,
        ),
      ],
    );
  }
}

class _SetPasswordForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final ClaimState state;
  final VoidCallback onSubmit;

  const _SetPasswordForm({
    required this.formKey,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.state,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final verification = state.verification!;
    final isSubmitting = state.step == ClaimStep.submitting;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            elevation: 0,
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.25),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: theme.colorScheme.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    verification.companyName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    verification.adminDisplayName,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    verification.adminLoginId,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          AppTextField(
            controller: passwordController,
            labelText: AuthStrings.newPasswordLabel,
            hintText: AuthStrings.newPasswordHint,
            prefixIcon: Icons.lock_outline_rounded,
            isPassword: true,
            validator: (value) {
              final text = value ?? '';
              if (text.length < 8) {
                return AuthStrings.passwordMinError;
              }
              if (text.length > 128) {
                return AuthStrings.passwordMaxError;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: confirmPasswordController,
            labelText: AuthStrings.confirmPasswordLabel,
            hintText: AuthStrings.confirmPasswordHint,
            prefixIcon: Icons.lock_reset_rounded,
            isPassword: true,
            textInputAction: TextInputAction.done,
            validator: (value) {
              if (value != passwordController.text) {
                return AuthStrings.passwordsDoNotMatch;
              }
              return null;
            },
            onSubmitted: (_) => onSubmit(),
          ),
          const SizedBox(height: 24),
          AppButton(
            text: AuthStrings.activateAndSignIn,
            isLoading: isSubmitting,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}
