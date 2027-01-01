import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_spacing.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/mfa_settings_cubit.dart';
import 'package:sarjan_construction/features/auth/presentation/constants/auth_strings.dart';

class MfaSetupDialog extends StatefulWidget {
  final String maskedEmail;

  const MfaSetupDialog({super.key, required this.maskedEmail});

  @override
  State<MfaSetupDialog> createState() => _MfaSetupDialogState();
}

class _MfaSetupDialogState extends State<MfaSetupDialog> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MfaSettingsCubit, MfaSettingsState>(
      builder: (context, state) {
        return AlertDialog(
          title: const Text(AuthStrings.verifyEmailOtp),
          content: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AuthStrings.verifyEmailOtpPrompt(widget.maskedEmail)),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _codeController,
                  labelText: AuthStrings.sixDigitCode,
                  hintText: '000000',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  validator: (value) {
                    if ((value?.trim() ?? '').length != 6) {
                      return AuthStrings.enter6DigitCode;
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: state.isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: const Text(AuthStrings.cancel),
            ),
            FilledButton(
              onPressed: state.isSubmitting
                  ? null
                  : () async {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      final ok = await context
                          .read<MfaSettingsCubit>()
                          .confirmEnable(code: _codeController.text.trim());
                      if (ok && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(AuthStrings.verifyAndEnable),
            ),
          ],
        );
      },
    );
  }
}
