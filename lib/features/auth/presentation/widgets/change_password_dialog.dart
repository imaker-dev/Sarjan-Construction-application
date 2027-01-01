import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_spacing.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/mfa_settings_cubit.dart';
import 'package:sarjan_construction/features/auth/presentation/constants/auth_strings.dart';

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MfaSettingsCubit, MfaSettingsState>(
      builder: (context, state) {
        return AlertDialog(
          title: const Text(AuthStrings.changePassword),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(
                    controller: _currentController,
                    labelText: AuthStrings.currentPassword,
                    isPassword: true,
                    validator: (v) => (v == null || v.isEmpty)
                        ? AuthStrings.requiredField
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    controller: _newController,
                    labelText: AuthStrings.newPasswordLabel,
                    isPassword: true,
                    validator: (v) {
                      if (v == null || v.length < 8) {
                        return AuthStrings.min8Chars;
                      }
                      if (v.length > 128) return AuthStrings.max128Chars;
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    controller: _confirmController,
                    labelText: AuthStrings.confirmNewPassword,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) => v != _newController.text
                        ? AuthStrings.passwordsDoNotMatch
                        : null,
                  ),
                ],
              ),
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
                      final err = await context
                          .read<MfaSettingsCubit>()
                          .changePassword(
                            currentPassword: _currentController.text,
                            newPassword: _newController.text,
                          );
                      if (err == null && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(AuthStrings.update),
            ),
          ],
        );
      },
    );
  }
}
