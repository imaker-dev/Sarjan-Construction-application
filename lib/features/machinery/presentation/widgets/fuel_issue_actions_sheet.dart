import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_date_formatter.dart';
import 'package:sarjan_construction/core/utils/app_validators.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_fuel_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/fuel_evidence_upload_field.dart';

class FuelAckSubmission {
  final FuelAckOutcome outcome;
  final num? acknowledgedQuantityLitres;
  final String? note;
  final List<String> evidenceDocumentIds;

  const FuelAckSubmission({
    required this.outcome,
    this.acknowledgedQuantityLitres,
    this.note,
    this.evidenceDocumentIds = const [],
  });
}

class FuelIssueActionsSheet {
  FuelIssueActionsSheet._();

  static Color ackColor(FuelAckStatus status) => switch (status) {
        FuelAckStatus.confirmed => AppPalette.success,
        FuelAckStatus.disputed => AppPalette.danger,
        FuelAckStatus.waived => AppPalette.warning,
        FuelAckStatus.pending => Colors.blueGrey,
      };

  static Future<void> showAcknowledge(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelFillRecord record,
    required String? siteId,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Acknowledge Fuel Issue',
      subtitle: '${record.voucherNumber} • ${record.quantityLitres} L',
      icon: Icons.verified_outlined,
      builder: (_) => _AcknowledgeSheetContent(
        bloc: bloc,
        record: record,
        siteId: siteId,
      ),
    );
  }

  static Future<void> showVoucher(
    BuildContext context, {
    required FuelFillRecord record,
  }) async {
    final repo = ServiceLocator.instance.get<MachineryFuelRepository>();
    await AppBottomSheet.showContent<void>(
      context,
      title: 'Fuel Issue Voucher',
      subtitle: record.voucherNumber.isNotEmpty
          ? record.voucherNumber
          : record.issueCode,
      icon: Icons.receipt_long_rounded,
      builder: (_) => FutureBuilder(
        future: repo.getIssueVoucher(record.issueId),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final result = snapshot.data;
          if (result == null) {
            return const Text('Unable to load voucher details.');
          }
          return result.fold(
            (failure) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                failure.message,
                style: const TextStyle(color: AppPalette.danger),
              ),
            ),
            (voucher) {
              final dispensedDisplay = AppDateFormatter.formatDateTimeFromIso(
                voucher.dispensedAt ?? record.dispensedAt,
              );
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _VoucherRow(
                    label: 'Voucher No.',
                    value: voucher.voucherNumber.isNotEmpty
                        ? voucher.voucherNumber
                        : record.voucherNumber,
                  ),
                  _VoucherRow(label: 'Dispensed At', value: dispensedDisplay),
                  _VoucherRow(
                    label: 'Quantity',
                    value: '${voucher.quantityLitres} L',
                  ),
                  _VoucherRow(
                    label: 'Storage Tank',
                    value: voucher.storageName ??
                        record.storageName ??
                        record.storageCode ??
                        '-',
                  ),
                  _VoucherRow(
                    label: 'Machine',
                    value: [
                      voucher.machineCode ?? record.machineCode,
                      voucher.machineName ?? record.machineName,
                    ].where((e) => (e ?? '').isNotEmpty).join(' • '),
                  ),
                  _VoucherRow(
                    label: 'Recipient',
                    value:
                        voucher.recipientName ?? record.recipientName ?? '-',
                  ),
                  _VoucherRow(
                    label: 'Acknowledgement',
                    value: FuelAckStatus.fromApi(
                      voucher.acknowledgement ?? record.acknowledgement.apiValue,
                    ).label,
                  ),
                  if ((voucher.directIssueReason ??
                              record.directIssueReason) !=
                          null &&
                      (voucher.directIssueReason ??
                              record.directIssueReason)!
                          .isNotEmpty)
                    _VoucherRow(
                      label: 'Direct Issue Reason',
                      value: (voucher.directIssueReason ??
                          record.directIssueReason)!,
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _AcknowledgeSheetContent extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelFillRecord record;
  final String? siteId;

  const _AcknowledgeSheetContent({
    required this.bloc,
    required this.record,
    required this.siteId,
  });

  @override
  State<_AcknowledgeSheetContent> createState() =>
      _AcknowledgeSheetContentState();
}

class _AcknowledgeSheetContentState extends State<_AcknowledgeSheetContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _qtyCtrl;
  final _noteCtrl = TextEditingController();
  FuelAckOutcome _outcome = FuelAckOutcome.confirmed;
  List<FuelUploadedItem> _uploadedItems = const [];
  String? _inlineError;
  bool _awaitingResult = false;
  late int _expectedVersion;
  late FuelAckStatus _currentAckStatus;
  bool _loadingIssue = false;

  @override
  void initState() {
    super.initState();
    _expectedVersion = widget.record.version;
    _currentAckStatus = widget.record.acknowledgement;
    _qtyCtrl = TextEditingController(
      text: widget.record.quantityLitres.toString(),
    );
    _refreshIssueVersion();
  }

  Future<void> _refreshIssueVersion() async {
    setState(() => _loadingIssue = true);
    final repo = ServiceLocator.instance.get<MachineryFuelRepository>();
    final res = await repo.getIssue(widget.record.issueId);
    if (!mounted) return;
    setState(() {
      _loadingIssue = false;
      res.fold(
        (_) {},
        (issue) {
          _expectedVersion = issue.version;
          _currentAckStatus = issue.acknowledgement;
        },
      );
    });
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUploading = _uploadedItems.any(
      (e) => e.status == FuelUploadStatus.uploading,
    );
    return BlocProvider.value(
      value: widget.bloc,
      child: BlocConsumer<MachineryFuelBloc, MachineryFuelState>(
        listenWhen: (prev, curr) =>
            _awaitingResult &&
            ((prev.isSubmitting && !curr.isSubmitting) ||
                curr.successMessage != null ||
                curr.errorMessage != null),
        listener: (context, state) {
          if (!_awaitingResult || state.isSubmitting) return;
          if (state.successMessage != null) {
            _awaitingResult = false;
            AppBottomSheet.pop<void>(context);
          } else if (state.errorMessage != null) {
            setState(() {
              _awaitingResult = false;
              _inlineError = state.errorMessage;
            });
          }
        },
        builder: (context, state) {
          final isSubmitting = state.isSubmitting;
          return Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<FuelAckOutcome>(
                  initialValue: _outcome,
                  decoration: const InputDecoration(
                    labelText: 'Acknowledgement Outcome *',
                    border: OutlineInputBorder(),
                  ),
                  items: FuelAckOutcome.values
                      .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e.label)),
                      )
                      .toList(),
                  onChanged: isSubmitting
                      ? null
                      : (val) {
                          if (val != null) setState(() => _outcome = val);
                        },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _qtyCtrl,
                  enabled: !isSubmitting,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Acknowledged Quantity (Litres)',
                    border: OutlineInputBorder(),
                    suffixText: 'L',
                  ),
                  validator: (v) => AppValidators.nonNegativeNumber(
                    v,
                    label: 'Acknowledged quantity',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteCtrl,
                  enabled: !isSubmitting,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    labelText: _outcome.requiresNote
                        ? 'Reason / Note * (min 10 chars)'
                        : 'Note (Optional)',
                    border: const OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  validator: (v) {
                    if (_outcome.requiresNote) {
                      return AppValidators.compose([
                        (s) => AppValidators.requiredField(s, label: 'Note'),
                        (s) => AppValidators.minLength(
                              s,
                              10,
                              max: 1000,
                              label: 'Note',
                            ),
                      ])(v);
                    }
                    return AppValidators.maxLength(v, 1000, label: 'Note');
                  },
                ),
                const SizedBox(height: 12),
                FuelEvidenceUploadField(
                  label: 'Supporting Evidence Photos / PDF (max 20)',
                  siteId: widget.siteId,
                  allowMultiple: true,
                  allowPdf: true,
                  onChanged: (items) {
                    setState(() {
                      _uploadedItems = items;
                      _inlineError = null;
                    });
                  },
                ),
                if (_inlineError != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppPalette.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppPalette.danger.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      _inlineError!,
                      style: const TextStyle(
                        color: AppPalette.danger,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: isUploading ||
                          isSubmitting ||
                          _loadingIssue ||
                          _currentAckStatus != FuelAckStatus.pending
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final failed = _uploadedItems.any(
                            (e) => e.status == FuelUploadStatus.failed,
                          );
                          if (failed) {
                            setState(() {
                              _inlineError =
                                  'Retry or remove failed uploads before continuing.';
                            });
                            return;
                          }
                          final docIds = _uploadedItems
                              .where(
                                (e) =>
                                    e.status == FuelUploadStatus.uploaded &&
                                    (e.documentId?.isNotEmpty ?? false),
                              )
                              .take(20)
                              .map((e) => e.documentId!)
                              .toList();
                          final parsedQty = num.tryParse(_qtyCtrl.text.trim());
                          setState(() {
                            _awaitingResult = true;
                            _inlineError = null;
                          });
                          widget.bloc.add(
                            AcknowledgeFuelIssueRequested(
                              issueId: widget.record.issueId,
                              outcome: _outcome.apiValue,
                              acknowledgedQuantityLitres: parsedQty,
                              note: _noteCtrl.text.trim().isEmpty
                                  ? null
                                  : _noteCtrl.text.trim(),
                              evidenceDocumentIds: docIds,
                              expectedVersion: _expectedVersion,
                            ),
                          );
                        },
                  icon: isSubmitting || _loadingIssue
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          isUploading
                              ? Icons.hourglass_top_rounded
                              : Icons.check_circle_outline_rounded,
                        ),
                  label: Text(
                    _loadingIssue
                        ? 'Checking Issue...'
                        : (isSubmitting
                            ? 'Submitting...'
                            : (isUploading
                                ? 'Uploading Evidence...'
                                : (_currentAckStatus != FuelAckStatus.pending
                                    ? 'Already ${_currentAckStatus.label}'
                                    : 'Submit Acknowledgement'))),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _VoucherRow extends StatelessWidget {
  final String label;
  final String value;

  const _VoucherRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
