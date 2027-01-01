import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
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
                    autovalidateMode: AutovalidateMode.onUserInteraction,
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
                        _OtpAutoAdvanceField(
                          controller: _codeController,
                          enabled: !state.isLoading && _expirySecondsLeft > 0,
                          onCompleted: (_) {
                            if (_expirySecondsLeft > 0 && !state.isLoading) {
                              _submitOtp();
                            }
                          },
                        ),
                        const SizedBox(height: 24),
                        PulseToConfirm(
                          trigger: _codeController.text.trim().length == 6,
                          child: AppButton(
                            text: AuthStrings.verifyAndSignIn,
                            isLoading: state.isLoading,
                            onPressed: _expirySecondsLeft == 0
                                ? null
                                : _submitOtp,
                          ),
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

class _OtpAutoAdvanceField extends StatefulWidget {
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onCompleted;

  const _OtpAutoAdvanceField({
    required this.controller,
    required this.enabled,
    required this.onCompleted,
  });

  @override
  State<_OtpAutoAdvanceField> createState() => _OtpAutoAdvanceFieldState();
}

class _OtpAutoAdvanceFieldState extends State<_OtpAutoAdvanceField> {
  static const int _length = 6;
  late final List<TextEditingController> _boxes;
  late final List<FocusNode> _nodes;
  int _focusedIndex = 0;

  @override
  void initState() {
    super.initState();
    _boxes = List.generate(_length, (_) => TextEditingController());
    _nodes = List.generate(
      _length,
      (i) => FocusNode()
        ..addListener(() {
          if (_nodes[i].hasFocus && mounted) {
            setState(() => _focusedIndex = i);
          }
        }),
    );
  }

  @override
  void dispose() {
    for (final c in _boxes) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _syncController({bool triggerComplete = false}) {
    final code = _boxes.map((b) => b.text).join();
    widget.controller.text = code;
    setState(() {});
    if (triggerComplete && code.length == _length) {
      widget.onCompleted(code);
    }
  }

  void _handleChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      for (var i = 0; i < _length; i++) {
        _boxes[i].text = i < digits.length ? digits[i] : '';
      }
      final nextFocus = digits.length >= _length ? _length - 1 : digits.length;
      _nodes[nextFocus].requestFocus();
      _syncController(triggerComplete: digits.length >= _length);
      return;
    }

    if (digits.isNotEmpty) {
      _boxes[index].text = digits;
      _boxes[index].selection = const TextSelection.collapsed(offset: 1);
      if (index + 1 < _length) {
        _nodes[index + 1].requestFocus();
      } else {
        _nodes[index].unfocus();
      }
      _syncController(triggerComplete: index == _length - 1);
    } else {
      if (index > 0) {
        _nodes[index - 1].requestFocus();
      }
      _syncController();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final cardBg = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;

    return FormField<String>(
      validator: (_) {
        final text = widget.controller.text.trim();
        if (text.length != _length) {
          return AuthStrings.enterSixDigitOtpError;
        }
        return null;
      },
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AuthStrings.sixDigitOtpLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: cs.onSurface.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_length, (i) {
                final hasDigit = _boxes[i].text.isNotEmpty;
                final isFocused = _focusedIndex == i && _nodes[i].hasFocus;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i == _length - 1 ? 0 : 8),
                    child: AnimatedContainer(
                      duration: AppMotion.effective(context, AppMotion.quick),
                      curve: AppMotion.easeMove,
                      height: 54,
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: field.hasError
                              ? cs.error
                              : (isFocused || hasDigit)
                              ? cs.primary
                              : cs.outlineVariant,
                          width: isFocused ? 2 : 1.2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: KeyboardListener(
                        focusNode: FocusNode(skipTraversal: true),
                        onKeyEvent: (event) {
                          if (event is KeyDownEvent &&
                              event.logicalKey ==
                                  LogicalKeyboardKey.backspace &&
                              _boxes[i].text.isEmpty &&
                              i > 0) {
                            _boxes[i - 1].clear();
                            _nodes[i - 1].requestFocus();
                            _syncController();
                          }
                        },
                        child: TextField(
                          controller: _boxes[i],
                          focusNode: _nodes[i],
                          enabled: widget.enabled,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (v) {
                            _handleChanged(i, v);
                            field.didChange(widget.controller.text);
                          },
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            if (field.hasError) ...[
              const SizedBox(height: 8),
              Text(
                field.errorText!,
                style: TextStyle(color: cs.error, fontSize: 12),
              ),
            ],
          ],
        );
      },
    );
  }
}
