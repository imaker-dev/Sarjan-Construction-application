import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/widgets/app_card.dart';
import 'package:sarjan_construction/core/widgets/app_dialog.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/mfa_settings_cubit.dart';
import 'package:sarjan_construction/features/auth/presentation/constants/auth_strings.dart';
import 'package:sarjan_construction/features/auth/presentation/widgets/change_password_dialog.dart';
import 'package:sarjan_construction/features/auth/presentation/widgets/mfa_setup_dialog.dart';

class SecuritySettingsCard extends StatelessWidget {
  const SecuritySettingsCard({super.key});

  Future<void> _handleMfaToggle(
    BuildContext context,
    MfaSettingsState state,
  ) async {
    final cubit = context.read<MfaSettingsCubit>();
    if (state.mfaEnabled) {
      final confirmed = await AppDialogs.confirm(
        context,
        title: AuthStrings.disableTwoFactorTitle,
        message: AuthStrings.disableTwoFactorMessage,
        confirmLabel: AuthStrings.disableAction,
        isDestructive: true,
      );
      if (confirmed) {
        await cubit.disableMfa();
      }
      return;
    }

    final challenge = await cubit.initiateSetup();
    if (challenge == null || !context.mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: MfaSetupDialog(maskedEmail: challenge.maskedEmail),
      ),
    );
  }

  Future<void> _openChangePasswordDialog(BuildContext context) async {
    final cubit = context.read<MfaSettingsCubit>();
    await showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const ChangePasswordDialog(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<MfaSettingsCubit, MfaSettingsState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        } else if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: theme.colorScheme.primary,
            ),
          );
        }
      },
      builder: (context, state) {
        return AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text(
                  AuthStrings.twoFactorAuthentication,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  state.isLoading
                      ? AuthStrings.checkingMfaStatus
                      : state.mfaEnabled
                          ? AuthStrings.mfaEnabledWithType(
                              state.mfaType ?? AuthStrings.defaultMfaType,
                            )
                          : AuthStrings.mfaProtectedSubtitle,
                  style: theme.textTheme.bodySmall,
                ),
                secondary: Icon(
                  Icons.verified_user_outlined,
                  color: theme.colorScheme.primary,
                ),
                value: state.mfaEnabled,
                onChanged: (state.isLoading || state.isSubmitting)
                    ? null
                    : (_) => _handleMfaToggle(context, state),
              ),
              Divider(
                height: 1,
                color: theme.colorScheme.outline.withValues(alpha: 0.15),
              ),
              ListTile(
                leading: Icon(
                  Icons.lock_reset_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: const Text(
                  AuthStrings.changePassword,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: state.isSubmitting
                    ? null
                    : () => _openChangePasswordDialog(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
