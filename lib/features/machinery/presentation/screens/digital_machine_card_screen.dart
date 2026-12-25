import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/operation_gate.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_qr_scanner_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machine_qr_card_widget.dart';

class DigitalMachineCardScreen extends StatefulWidget {
  final MachineRecord machine;
  final MachineQrCard? initialCard;

  const DigitalMachineCardScreen({
    super.key,
    required this.machine,
    this.initialCard,
  });

  @override
  State<DigitalMachineCardScreen> createState() =>
      _DigitalMachineCardScreenState();
}

class _DigitalMachineCardScreenState extends State<DigitalMachineCardScreen> {
  late final MachineOnboardingBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc =
        MachineOnboardingBloc(
            repository: ServiceLocator.instance
                .get<MachineryOnboardingRepository>(),
          )
          ..add(LoadMachineDetailRequested(widget.machine.id))
          ..add(LoadMachineQrCardRequested(widget.machine.id));
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  Future<String?> _promptReason(
    BuildContext context, {
    required String title,
    required String hint,
    int minLength = 1,
  }) async {
    final controller = TextEditingController();
    String? errorText;
    final confirmed = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Reason *',
              hintText: hint,
              errorText: errorText,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.length < minLength) {
                  setDialogState(
                    () => errorText = 'Enter at least $minLength characters',
                  );
                  return;
                }
                Navigator.of(ctx).pop(text);
              },
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    return confirmed;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<MachineOnboardingBloc, MachineOnboardingState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppPalette.danger,
              ),
            );
            _bloc.add(const ClearMachineOnboardingMessages());
          } else if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: AppPalette.success,
              ),
            );
            _bloc.add(const ClearMachineOnboardingMessages());
          }
        },
        builder: (context, state) {
          final machine = state.machine ?? widget.machine;
          final rawCard = state.qrCard ?? widget.initialCard;
          final card = rawCard?.withMachine(machine);
          final isDeactivated =
              machine.registerState == MachineRegisterState.deactivatedEntry;
          final nextRegisterState = isDeactivated
              ? MachineRegisterState.activeEntry
              : MachineRegisterState.deactivatedEntry;

          return Scaffold(
            appBar: AppBar(
              title: Column(
                children: [
                  const Text(
                    'Machine Digital Card',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    machine.code,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
              centerTitle: true,
              actions: [
                OperationGate(
                  operation: OperationKeys.machineryQrScan,
                  child: IconButton(
                    tooltip: 'Verify QR',
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MachineQrScannerScreen(),
                        ),
                      );
                    },
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () {
                    _bloc.add(LoadMachineDetailRequested(machine.id));
                    _bloc.add(LoadMachineQrCardRequested(machine.id));
                  },
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(4),
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.isQrBusy && card == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (card != null) ...[
                    MachineQrCardWidget(
                      card: card,
                      photoUrl: machine.primaryPhotoUrl,
                      onPrintPressed: state.isQrBusy
                          ? null
                          : () => _bloc.add(
                              LoadMachineQrCardRequested(machine.id),
                            ),
                    ),
                    if (card.qrValue != null && card.qrValue!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.06,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.2,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'QR Token',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    card.qrValue!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Copy QR Token',
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: card.qrValue!),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('QR token copied'),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ] else
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.qr_code_2_rounded,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No QR card issued yet for this machine.',
                            style: TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),
                  if (card == null)
                    OperationGate(
                      operation: OperationKeys.machineryQrGenerate,
                      child: AppButton(
                        text: 'Issue QR Card',
                        icon: Icons.qr_code_2_rounded,
                        isLoading: state.isQrBusy,
                        onPressed: state.isQrBusy
                            ? null
                            : () => _bloc.add(
                                IssueMachineQrRequested(machine.id),
                              ),
                      ),
                    )
                  else ...[
                    Row(
                      children: [
                        Expanded(
                          child: OperationGate(
                            operation: OperationKeys.machineryQrReissue,
                            child: AppButton(
                              text: 'Reissue QR',
                              icon: Icons.refresh_rounded,
                              isOutlined: true,
                              isLoading: state.isQrBusy,
                              onPressed: state.isQrBusy
                                  ? null
                                  : () async {
                                      final reason = await _promptReason(
                                        context,
                                        title: 'Reissue QR Card',
                                        hint: 'e.g. damaged sticker',
                                      );
                                      if (reason == null || !mounted) return;
                                      _bloc.add(
                                        ReissueMachineQrRequested(
                                          machineId: machine.id,
                                          reason: reason,
                                        ),
                                      );
                                    },
                            ),
                          ),
                        ),
                        if (!card.isRevoked) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: OperationGate(
                              operation: OperationKeys.machineryQrRevoke,
                              child: AppButton(
                                text: 'Revoke QR',
                                icon: Icons.block_rounded,
                                isOutlined: true,
                                isLoading: state.isQrBusy,
                                onPressed: state.isQrBusy
                                    ? null
                                    : () async {
                                        final reason = await _promptReason(
                                          context,
                                          title: 'Revoke QR Card',
                                          hint: 'Minimum 3 characters',
                                          minLength: 3,
                                        );
                                        if (reason == null || !mounted) return;
                                        _bloc.add(
                                          RevokeMachineQrRequested(
                                            machineId: machine.id,
                                            reason: reason,
                                          ),
                                        );
                                      },
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  OperationGate(
                    operation: isDeactivated
                        ? OperationKeys.machineryAssetActivate
                        : OperationKeys.machineryAssetDeactivate,
                    child: AppButton(
                      text: isDeactivated
                          ? 'Activate Register Entry'
                          : 'Deactivate Register Entry',
                      icon: isDeactivated
                          ? Icons.check_circle_outline_rounded
                          : Icons.pause_circle_outline_rounded,
                      isOutlined: true,
                      isLoading: state.isSubmitting,
                      onPressed: state.isSubmitting
                          ? null
                          : () async {
                              final reason = await _promptReason(
                                context,
                                title: isDeactivated
                                    ? 'Activate Machine Entry'
                                    : 'Deactivate Machine Entry',
                                hint: isDeactivated
                                    ? 'Reason for reactivation'
                                    : 'e.g. off-hired / long idle',
                              );
                              if (reason == null || !mounted) return;
                              _bloc.add(
                                UpdateMachineRegisterStateRequested(
                                  machineId: machine.id,
                                  expectedVersion: machine.version,
                                  registerState: nextRegisterState.apiValue,
                                  reason: reason,
                                ),
                              );
                            },
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'This digital machinery card is cryptographically tied to the registered asset in Sarjan Construction ERP.',
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
