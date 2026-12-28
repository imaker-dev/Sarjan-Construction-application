import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/auth/presentation/constants/auth_strings.dart';

class MfaOtpScreen extends StatefulWidget {
  const MfaOtpScreen({super.key});

  @override
  State<MfaOtpScreen> createState() => _MfaOtpScreenState();
}

class _MfaOtpScreenState extends State<MfaOtpScreen> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Timer? _expiryTimer;
  Timer? _resendTimer;
  int _expirySecondsLeft = 300;
  int _resendCooldownSeconds = 30;
  String? _activeMfaToken;

  @override
  void initState() {
    super.initState();
    final challenge = context.read<AuthBloc>().state.mfaChallenge;
    _startTimers(
      expirySeconds: challenge?.expiresInSeconds ?? 300,
      mfaToken: challenge?.mfaToken,
    );
  }

  void _startTimers({required int expirySeconds, String? mfaToken}) {
    _activeMfaToken = mfaToken;
    _expirySecondsLeft = expirySeconds;
    _resendCooldownSeconds = 30;

    _expiryTimer?.cancel();
    _expiryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_expirySecondsLeft <= 1) {
        setState(() => _expirySecondsLeft = 0);
        timer.cancel();
      } else {
        setState(() => _expirySecondsLeft--);
      }
    });

    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldownSeconds <= 1) {
        setState(() => _resendCooldownSeconds = 0);
        timer.cancel();
      } else {
        setState(() => _resendCooldownSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    _resendTimer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _submitOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
        MfaOtpSubmitted(code: _codeController.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AuthStrings.twoFactorVerification),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            context.read<AuthBloc>().add(const MfaCancelled());
          },
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            final newChallenge = state.mfaChallenge;
            if (newChallenge != null &&
                newChallenge.mfaToken != _activeMfaToken) {
              _startTimers(
                expirySeconds: newChallenge.expiresInSeconds,
                mfaToken: newChallenge.mfaToken,
              );
            }
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: theme.colorScheme.error,
                ),
              );
            } else if (state.infoMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.infoMessage!),
                  backgroundColor: theme.colorScheme.primary,
                ),
              );
            }
          },
          builder: (context, state) {
            final challenge = state.mfaChallenge;
            final maskedEmail =
                challenge?.maskedEmail ?? AuthStrings.yourEmailFallback;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.mark_email_read_outlined,
                          size: 64,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AuthStrings.enterVerificationCode,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AuthStrings.codeSentTo(maskedEmail),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  (_expirySecondsLeft == 0
                                          ? theme.colorScheme.error
                                          : theme.colorScheme.primary)
                                      .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _expirySecondsLeft == 0
                                  ? AuthStrings.codeExpiredResend
                                  : AuthStrings.expiresIn(
                                      _formatDuration(_expirySecondsLeft),
                                    ),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: _expirySecondsLeft == 0
                                    ? theme.colorScheme.error
                                    : theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        AppTextField(
                          controller: _codeController,
                          labelText: AuthStrings.sixDigitOtpLabel,
                          hintText: AuthStrings.otpHint,
                          prefixIcon: Icons.pin_outlined,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.length != 6) {
                              return AuthStrings.enterSixDigitOtpError;
                            }
                            return null;
                          },
                          onSubmitted: (_) => _submitOtp(),
                        ),
                        const SizedBox(height: 24),
                        AppButton(
                          text: AuthStrings.verifyAndSignIn,
                          isLoading: state.isLoading,
                          onPressed: _expirySecondsLeft == 0
                              ? null
                              : _submitOtp,
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed:
                              (_resendCooldownSeconds > 0 || state.isLoading)
                              ? null
                              : () {
                                  context.read<AuthBloc>().add(
                                    const MfaOtpResent(),
                                  );
                                },
                          child: Text(
                            _resendCooldownSeconds > 0
                                ? AuthStrings.resendCodeIn(
                                    _resendCooldownSeconds,
                                  )
                                : AuthStrings.resendVerificationCode,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
