import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_date_formatter.dart';
import 'package:sarjan_construction/core/utils/app_validators.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/fuel_evidence_upload_field.dart';
import 'package:uuid/uuid.dart';

/// Wraps a fuel modal sheet body so it:
/// 1. Stays open while `bloc.state.isSubmitting` is true.
/// 2. Displays a loading spinner in the submit button during the API call.
/// 3. Keeps the sheet open and displays API errors inline on failure.
/// 4. Closes via `AppBottomSheet.pop` only after the API succeeds.
class _FuelSheetSubmitScope extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final Widget Function(
    BuildContext context,
    bool isSubmitting,
    VoidCallback markSubmitted,
    Widget? errorBanner,
  ) builder;

  const _FuelSheetSubmitScope({
    required this.bloc,
    required this.builder,
  });

  @override
  State<_FuelSheetSubmitScope> createState() => _FuelSheetSubmitScopeState();
}

class _FuelSheetSubmitScopeState extends State<_FuelSheetSubmitScope> {
  bool _awaitingResult = false;
  String? _localError;

  void _markSubmitted() {
    setState(() {
      _awaitingResult = true;
      _localError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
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
              _localError = state.errorMessage;
            });
          }
        },
        builder: (context, state) {
          final isSubmitting = state.isSubmitting;
          final Widget? errorBanner = _localError == null
              ? null
              : Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppPalette.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppPalette.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: AppPalette.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _localError!,
                          style: const TextStyle(
                            color: AppPalette.danger,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
          return widget.builder(
            context,
            isSubmitting,
            _markSubmitted,
            errorBanner,
          );
        },
      ),
    );
  }
}

Widget _submitButtonLabel({
  required bool isSubmitting,
  required String label,
  String loadingLabel = 'Saving...',
}) {
  if (!isSubmitting) return Text(label);
  return Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      ),
      const SizedBox(width: 8),
      Text(loadingLabel),
    ],
  );
}

class FuelManagementSheets {
  FuelManagementSheets._();

  static Future<void> openCreateStorage(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required String? siteId,
    required String? departmentId,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Create Fuel Storage Tank',
      subtitle: 'One-time setup per physical tank / bowser',
      icon: Icons.propane_tank_outlined,
      builder: (_) => _CreateStorageSheetBody(
        bloc: bloc,
        siteId: siteId,
        departmentId: departmentId,
      ),
    );
  }

  static Future<void> openOpeningBalance(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelStorage storage,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Post Opening Balance',
      subtitle: '${storage.code} • ${storage.name}',
      icon: Icons.play_circle_outline_rounded,
      builder: (_) => _OpeningBalanceSheetBody(bloc: bloc, storage: storage),
    );
  }

  static Future<void> openReceipt(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelStorage storage,
    FuelReceiptRecord? existing,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title:
          existing == null ? 'Record Fuel Delivery' : 'Update Delivery Draft',
      subtitle: '${storage.code} • ${storage.name}',
      icon: Icons.local_shipping_outlined,
      builder: (_) => _ReceiptSheetBody(
        bloc: bloc,
        storage: storage,
        existing: existing,
      ),
    );
  }

  static Future<void> openDiscardReceipt(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelReceiptRecord receipt,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Discard Delivery Draft',
      subtitle: '${receipt.actualQuantityLitres} L • ${receipt.supplierName ?? 'Supplier'}',
      icon: Icons.delete_outline_rounded,
      iconColor: AppPalette.danger,
      builder: (_) => _DiscardReceiptSheetBody(
        bloc: bloc,
        receipt: receipt,
      ),
    );
  }

  static Future<void> openTransfer(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelStorage source,
    required List<FuelStorage> destinations,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Tank-to-Tank Transfer',
      subtitle: 'From ${source.code} (${source.postedBalanceLitres} L)',
      icon: Icons.swap_horiz_rounded,
      builder: (_) => _TransferSheetBody(
        bloc: bloc,
        source: source,
        destinations: destinations,
      ),
    );
  }

  static Future<void> openPhysicalCount(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelStorage storage,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Physical Tank Count',
      subtitle: '${storage.code} • Book: ${storage.postedBalanceLitres} L',
      icon: Icons.straighten_rounded,
      builder: (_) => _PhysicalCountSheetBody(bloc: bloc, storage: storage),
    );
  }

  static Future<void> openAdjustment(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelStorage storage,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Stock Adjustment',
      subtitle: '${storage.code} • Book: ${storage.postedBalanceLitres} L',
      icon: Icons.tune_rounded,
      builder: (_) => _AdjustmentSheetBody(bloc: bloc, storage: storage),
    );
  }

  static Future<void> openFuelRequest(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required List<FuelStorage> storages,
    required List<MachineRecord> machines,
    String? initialStorageId,
    FuelRequestRecord? existing,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: existing == null ? 'New Fuel Request' : 'Edit Fuel Request',
      subtitle: existing?.requestCode ?? 'Non-direct machinery fuel request',
      icon: Icons.assignment_outlined,
      builder: (_) => _FuelRequestSheetBody(
        bloc: bloc,
        storages: storages,
        machines: machines,
        initialStorageId: initialStorageId,
        existing: existing,
      ),
    );
  }

  static Future<void> openDecideRequest(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelRequestRecord request,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Decide Fuel Request',
      subtitle:
          '${request.requestCode} • Requested ${request.requestedQuantityLitres} L',
      icon: Icons.rule_rounded,
      builder: (_) => _DecideFuelRequestSheetBody(bloc: bloc, request: request),
    );
  }

  static Future<void> openCloseRemainder(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelRequestRecord request,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Close Request Remainder',
      subtitle:
          '${request.requestCode} • Remaining ${request.remainingApprovedLitres} L',
      icon: Icons.done_all_rounded,
      builder: (_) =>
          _CloseRequestRemainderSheetBody(bloc: bloc, request: request),
    );
  }

  static Future<void> openFuelReturn(
    BuildContext context, {
    required MachineryFuelBloc bloc,
    required FuelStorage storage,
    required List<MachineRecord> machines,
  }) {
    return AppBottomSheet.showContent<void>(
      context,
      title: 'Record Fuel Return',
      subtitle: '${storage.code} • ${storage.name}',
      icon: Icons.keyboard_return_rounded,
      builder: (_) => _FuelReturnSheetBody(
        bloc: bloc,
        storage: storage,
        machines: machines,
      ),
    );
  }
}

class _CreateStorageSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final String? siteId;
  final String? departmentId;

  const _CreateStorageSheetBody({
    required this.bloc,
    required this.siteId,
    required this.departmentId,
  });

  @override
  State<_CreateStorageSheetBody> createState() =>
      _CreateStorageSheetBodyState();
}

class _CreateStorageSheetBodyState extends State<_CreateStorageSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  final _capCtrl = TextEditingController();
  final _thresholdCtrl = TextEditingController(text: '500');
  final _recoveryCtrl = TextEditingController(text: '1500');
  FuelMeasurementMethod _method = FuelMeasurementMethod.dipRod;

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _locCtrl.dispose();
    _capCtrl.dispose();
    _thresholdCtrl.dispose();
    _recoveryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _codeCtrl,
            decoration: const InputDecoration(
              labelText: 'Tank Code *',
              hintText: 'TK-SITE1-01',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                AppValidators.requiredField(v, label: 'Tank code'),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Tank Name *',
              hintText: 'Site 1 Diesel Tank',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                AppValidators.requiredField(v, label: 'Tank name'),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _locCtrl,
            decoration: const InputDecoration(
              labelText: 'Location Description',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _capCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Measured Capacity (Litres) *',
              border: OutlineInputBorder(),
            ),
            validator: AppValidators.compose([
              (v) => AppValidators.requiredField(v, label: 'Capacity'),
              (v) => AppValidators.positiveNumber(v, label: 'Capacity'),
            ]),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<FuelMeasurementMethod>(
            initialValue: _method,
            decoration: const InputDecoration(
              labelText: 'Measurement Method *',
              border: OutlineInputBorder(),
            ),
            items: FuelMeasurementMethod.values
                .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _method = v);
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _thresholdCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Low Stock Alert (L)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      AppValidators.nonNegativeNumber(v, label: 'Alert level'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _recoveryCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Recovery Level (L)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => AppValidators.nonNegativeNumber(
                    v,
                    label: 'Recovery level',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          markSubmitted();
                          widget.bloc.add(
                            CreateFuelStorageRequested({
                              'siteId': widget.siteId,
                              'departmentId': widget.departmentId,
                              'code': _codeCtrl.text.trim(),
                              'name': _nameCtrl.text.trim(),
                              if (_locCtrl.text.trim().isNotEmpty)
                                'locationText': _locCtrl.text.trim(),
                              'measuredCapacityLitres':
                                  num.parse(_capCtrl.text.trim()),
                              'measurementMethod': _method.apiValue,
                              if (num.tryParse(_thresholdCtrl.text.trim()) !=
                                  null)
                                'lowStockThresholdLitres':
                                    num.parse(_thresholdCtrl.text.trim()),
                              if (num.tryParse(_recoveryCtrl.text.trim()) !=
                                  null)
                                'lowStockRecoveryLitres':
                                    num.parse(_recoveryCtrl.text.trim()),
                              'idempotencyKey': const Uuid().v4(),
                            }),
                          );
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label: 'Create Tank',
                    loadingLabel: 'Creating Tank...',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OpeningBalanceSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelStorage storage;

  const _OpeningBalanceSheetBody({required this.bloc, required this.storage});

  @override
  State<_OpeningBalanceSheetBody> createState() =>
      _OpeningBalanceSheetBodyState();
}

class _OpeningBalanceSheetBodyState extends State<_OpeningBalanceSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late FuelMeasurementMethod _method;
  List<FuelUploadedItem> _docs = const [];
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _method = widget.storage.measurementMethod;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUploading =
        _docs.any((e) => e.status == FuelUploadStatus.uploading);
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Observed Quantity (Litres) *',
              border: OutlineInputBorder(),
              suffixText: 'L',
            ),
            validator: (v) => AppValidators.nonNegativeNumber(
              v,
              required: true,
              label: 'Observed quantity',
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<FuelMeasurementMethod>(
            initialValue: _method,
            decoration: const InputDecoration(
              labelText: 'Measurement Method *',
              border: OutlineInputBorder(),
            ),
            items: FuelMeasurementMethod.values
                .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _method = v);
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _noteCtrl,
            decoration: const InputDecoration(
              labelText: 'Note',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          FuelEvidenceUploadField(
            label: 'Dip-Rod / Gauge Evidence Photos',
            siteId: widget.storage.siteId,
            allowMultiple: true,
            onChanged: (items) => setState(() {
              _docs = items;
              _inlineError = null;
            }),
          ),
          if (_inlineError != null) ...[
            const SizedBox(height: 6),
            Text(
              _inlineError!,
              style: const TextStyle(color: AppPalette.danger, fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isUploading || isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          if (_docs
                              .any((e) => e.status == FuelUploadStatus.failed)) {
                            setState(() {
                              _inlineError =
                                  'Retry or remove failed uploads first.';
                            });
                            return;
                          }
                          final docIds = _docs
                              .where(
                                (e) => e.status == FuelUploadStatus.uploaded,
                              )
                              .map((e) => e.documentId)
                              .whereType<String>()
                              .toList();
                          markSubmitted();
                          widget.bloc.add(
                            PostFuelOpeningBalanceRequested(
                              storageId: widget.storage.id,
                              body: {
                                'observedQuantityLitres':
                                    num.parse(_qtyCtrl.text.trim()),
                                'countedAt':
                                    DateTime.now().toUtc().toIso8601String(),
                                'measurementMethod': _method.apiValue,
                                if (docIds.isNotEmpty)
                                  'evidenceDocumentIds': docIds,
                                if (_noteCtrl.text.trim().isNotEmpty)
                                  'note': _noteCtrl.text.trim(),
                                'idempotencyKey': const Uuid().v4(),
                              },
                            ),
                          );
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label: isUploading
                        ? 'Uploading Photos...'
                        : 'Post Opening Balance',
                    loadingLabel: 'Posting Opening Balance...',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelStorage storage;
  final FuelReceiptRecord? existing;

  const _ReceiptSheetBody({
    required this.bloc,
    required this.storage,
    this.existing,
  });

  @override
  State<_ReceiptSheetBody> createState() => _ReceiptSheetBodyState();
}

class _ReceiptSheetBodyState extends State<_ReceiptSheetBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _actualCtrl;
  late final TextEditingController _statedCtrl;
  late final TextEditingController _supplierCtrl;
  late final TextEditingController _challanCtrl;
  late final TextEditingController _invoiceCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _vehicleCtrl;
  late final TextEditingController _discrepancyCtrl;
  late final TextEditingController _remarksCtrl;
  late DateTime _deliveredAt;
  List<FuelUploadedItem> _slipDocs = const [];
  List<FuelUploadedItem> _tankerPhotos = const [];
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _actualCtrl = TextEditingController(
      text: e?.actualQuantityLitres.toString() ?? '',
    );
    _statedCtrl = TextEditingController(
      text: e?.statedQuantityLitres?.toString() ?? '',
    );
    _supplierCtrl = TextEditingController(text: e?.supplierName ?? '');
    _challanCtrl = TextEditingController(text: e?.challanNumber ?? '');
    _invoiceCtrl = TextEditingController(text: e?.invoiceNumber ?? '');
    _priceCtrl = TextEditingController(text: e?.unitPriceInr?.toString() ?? '');
    _vehicleCtrl = TextEditingController(text: e?.vehicleRegistration ?? '');
    _discrepancyCtrl = TextEditingController(text: e?.discrepancyNote ?? '');
    _remarksCtrl = TextEditingController(text: e?.remarks ?? '');
    _deliveredAt = (e?.deliveredAt != null
            ? DateTime.tryParse(e!.deliveredAt)?.toLocal()
            : null) ??
        DateTime.now();
  }

  Future<void> _pickDeliveredAt() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _deliveredAt,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deliveredAt),
    );
    if (!mounted) return;
    setState(() {
      _deliveredAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _deliveredAt.hour,
        pickedTime?.minute ?? _deliveredAt.minute,
      );
    });
  }

  @override
  void dispose() {
    _actualCtrl.dispose();
    _statedCtrl.dispose();
    _supplierCtrl.dispose();
    _challanCtrl.dispose();
    _invoiceCtrl.dispose();
    _priceCtrl.dispose();
    _vehicleCtrl.dispose();
    _discrepancyCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUploading = [..._slipDocs, ..._tankerPhotos]
        .any((e) => e.status == FuelUploadStatus.uploading);
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: _pickDeliveredAt,
            borderRadius: BorderRadius.circular(8),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Delivered Date & Time *',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today_outlined),
              ),
              child: Text(
                AppDateFormatter.formatDisplayDateTime(_deliveredAt),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _actualCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Actual Received Quantity (L) *',
              border: OutlineInputBorder(),
            ),
            validator: AppValidators.compose([
              (v) => AppValidators.requiredField(v, label: 'Actual quantity'),
              (v) => AppValidators.positiveNumber(v, label: 'Actual quantity'),
            ]),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _statedCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Challan Stated Quantity (L)',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              return AppValidators.positiveNumber(v, label: 'Stated quantity');
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _supplierCtrl,
            decoration: const InputDecoration(
              labelText: 'Supplier Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _challanCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Challan No.',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _invoiceCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Invoice No.',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Unit Price (INR)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      AppValidators.nonNegativeNumber(v, label: 'Unit price'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _vehicleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tanker Vehicle Reg.',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _discrepancyCtrl,
            decoration: const InputDecoration(
              labelText: 'Discrepancy Note',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _remarksCtrl,
            decoration: const InputDecoration(
              labelText: 'Remarks',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          FuelEvidenceUploadField(
            label: 'Challan / Receipt Slip (PDF / Photo)',
            siteId: widget.storage.siteId,
            allowMultiple: true,
            allowPdf: true,
            initialDocumentIds:
                widget.existing?.receiptSlipDocumentIds ?? const [],
            initialDocuments:
                widget.existing?.receiptSlipDocuments ?? const [],
            onChanged: (items) => setState(() {
              _slipDocs = items;
              _inlineError = null;
            }),
          ),
          const SizedBox(height: 8),
          FuelEvidenceUploadField(
            label: 'Tanker Delivery Photos',
            siteId: widget.storage.siteId,
            allowMultiple: true,
            initialDocumentIds: widget.existing?.photoDocumentIds ?? const [],
            initialDocuments: widget.existing?.photoDocuments ?? const [],
            onChanged: (items) => setState(() {
              _tankerPhotos = items;
              _inlineError = null;
            }),
          ),
          if (_inlineError != null) ...[
            const SizedBox(height: 6),
            Text(
              _inlineError!,
              style: const TextStyle(color: AppPalette.danger, fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isUploading || isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          if ([..._slipDocs, ..._tankerPhotos].any(
                            (e) => e.status == FuelUploadStatus.failed,
                          )) {
                            setState(() {
                              _inlineError =
                                  'Retry or remove failed uploads first.';
                            });
                            return;
                          }
                          final slipIds = _slipDocs
                              .where(
                                (e) => e.status == FuelUploadStatus.uploaded,
                              )
                              .map((e) => e.documentId)
                              .whereType<String>()
                              .toList();
                          final photoIds = _tankerPhotos
                              .where(
                                (e) => e.status == FuelUploadStatus.uploaded,
                              )
                              .map((e) => e.documentId)
                              .whereType<String>()
                              .toList();
                          final body = <String, dynamic>{
                            'deliveredAt':
                                _deliveredAt.toUtc().toIso8601String(),
                            'actualQuantityLitres':
                                num.parse(_actualCtrl.text.trim()),
                            if (num.tryParse(_statedCtrl.text.trim()) != null)
                              'statedQuantityLitres':
                                  num.parse(_statedCtrl.text.trim()),
                            if (_supplierCtrl.text.trim().isNotEmpty)
                              'supplierName': _supplierCtrl.text.trim(),
                            if (_challanCtrl.text.trim().isNotEmpty)
                              'challanNumber': _challanCtrl.text.trim(),
                            if (_invoiceCtrl.text.trim().isNotEmpty)
                              'invoiceNumber': _invoiceCtrl.text.trim(),
                            if (num.tryParse(_priceCtrl.text.trim()) != null)
                              'unitPriceInr': num.parse(_priceCtrl.text.trim()),
                            if (_vehicleCtrl.text.trim().isNotEmpty)
                              'vehicleRegistration': _vehicleCtrl.text.trim(),
                            if (_discrepancyCtrl.text.trim().isNotEmpty)
                              'discrepancyNote': _discrepancyCtrl.text.trim(),
                            if (_remarksCtrl.text.trim().isNotEmpty)
                              'remarks': _remarksCtrl.text.trim(),
                            if (slipIds.isNotEmpty)
                              'receiptSlipDocumentIds': slipIds,
                            if (photoIds.isNotEmpty)
                              'photoDocumentIds': photoIds,
                            'idempotencyKey': const Uuid().v4(),
                          };
                          markSubmitted();
                          if (widget.existing == null) {
                            widget.bloc.add(
                              CreateFuelReceiptRequested(
                                storageId: widget.storage.id,
                                body: body,
                              ),
                            );
                          } else {
                            body['expectedVersion'] = widget.existing!.version;
                            widget.bloc.add(
                              UpdateFuelReceiptRequested(
                                receiptId: widget.existing!.id,
                                body: body,
                              ),
                            );
                          }
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label: isUploading
                        ? 'Uploading...'
                        : (widget.existing == null
                            ? 'Save Delivery Draft'
                            : 'Update Draft'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscardReceiptSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelReceiptRecord receipt;

  const _DiscardReceiptSheetBody({
    required this.bloc,
    required this.receipt,
  });

  @override
  State<_DiscardReceiptSheetBody> createState() =>
      _DiscardReceiptSheetBodyState();
}

class _DiscardReceiptSheetBodyState extends State<_DiscardReceiptSheetBody> {
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'This will cancel draft v${widget.receipt.version} without changing tank stock.',
          style: TextStyle(
            fontSize: 12.5,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Reason (Optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        _FuelSheetSubmitScope(
          bloc: widget.bloc,
          builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (errorBanner != null) errorBanner,
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppPalette.danger,
                ),
                onPressed: isSubmitting
                    ? null
                    : () {
                        markSubmitted();
                        widget.bloc.add(
                          DiscardFuelReceiptRequested(
                            receiptId: widget.receipt.id,
                            expectedVersion: widget.receipt.version,
                            reason: _reasonCtrl.text.trim().isEmpty
                                ? null
                                : _reasonCtrl.text.trim(),
                          ),
                        );
                      },
                child: _submitButtonLabel(
                  isSubmitting: isSubmitting,
                  label: 'Discard Draft',
                  loadingLabel: 'Discarding...',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TransferSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelStorage source;
  final List<FuelStorage> destinations;

  const _TransferSheetBody({
    required this.bloc,
    required this.source,
    required this.destinations,
  });

  @override
  State<_TransferSheetBody> createState() => _TransferSheetBodyState();
}

class _TransferSheetBodyState extends State<_TransferSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  late String _destId;

  @override
  void initState() {
    super.initState();
    _destId = widget.destinations.first.id;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _destId,
            decoration: const InputDecoration(
              labelText: 'Destination Tank *',
              border: OutlineInputBorder(),
            ),
            items: widget.destinations
                .map(
                  (s) => DropdownMenuItem(
                    value: s.id,
                    child: Text('${s.code} • ${s.name}'),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _destId = v);
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Quantity (Litres) *',
              border: OutlineInputBorder(),
            ),
            validator: AppValidators.compose([
              (v) => AppValidators.requiredField(v, label: 'Quantity'),
              (v) => AppValidators.positiveNumber(v, label: 'Quantity'),
            ]),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _reasonCtrl,
            decoration: const InputDecoration(
              labelText: 'Reason *',
              border: OutlineInputBorder(),
            ),
            validator: (v) => AppValidators.requiredField(v, label: 'Reason'),
          ),
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          markSubmitted();
                          widget.bloc.add(
                            CreateFuelTransferRequested({
                              'sourceStorageId': widget.source.id,
                              'destinationStorageId': _destId,
                              'quantityLitres': num.parse(_qtyCtrl.text.trim()),
                              'reasonText': _reasonCtrl.text.trim(),
                              'idempotencyKey': const Uuid().v4(),
                            }),
                          );
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label: 'Create Transfer Plan',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhysicalCountSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelStorage storage;

  const _PhysicalCountSheetBody({required this.bloc, required this.storage});

  @override
  State<_PhysicalCountSheetBody> createState() =>
      _PhysicalCountSheetBodyState();
}

class _PhysicalCountSheetBodyState extends State<_PhysicalCountSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late FuelMeasurementMethod _method;
  List<FuelUploadedItem> _docs = const [];

  @override
  void initState() {
    super.initState();
    _method = widget.storage.measurementMethod;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUploading =
        _docs.any((e) => e.status == FuelUploadStatus.uploading);
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Observed Quantity (Litres) *',
              border: OutlineInputBorder(),
            ),
            validator: (v) => AppValidators.nonNegativeNumber(
              v,
              required: true,
              label: 'Observed quantity',
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<FuelMeasurementMethod>(
            initialValue: _method,
            decoration: const InputDecoration(
              labelText: 'Measurement Method *',
              border: OutlineInputBorder(),
            ),
            items: FuelMeasurementMethod.values
                .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _method = v);
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _noteCtrl,
            decoration: const InputDecoration(
              labelText: 'Note',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          FuelEvidenceUploadField(
            label: 'Dip-Rod / Measurement Photos',
            siteId: widget.storage.siteId,
            allowMultiple: true,
            onChanged: (items) => setState(() => _docs = items),
          ),
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isUploading || isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final docIds = _docs
                              .where(
                                (e) => e.status == FuelUploadStatus.uploaded,
                              )
                              .map((e) => e.documentId)
                              .whereType<String>()
                              .toList();
                          markSubmitted();
                          widget.bloc.add(
                            SubmitFuelCountRequested(
                              storageId: widget.storage.id,
                              body: {
                                'countedAt':
                                    DateTime.now().toUtc().toIso8601String(),
                                'observedQuantityLitres':
                                    num.parse(_qtyCtrl.text.trim()),
                                'measurementMethod': _method.apiValue,
                                if (docIds.isNotEmpty)
                                  'evidenceDocumentIds': docIds,
                                if (_noteCtrl.text.trim().isNotEmpty)
                                  'note': _noteCtrl.text.trim(),
                                'idempotencyKey': const Uuid().v4(),
                              },
                            ),
                          );
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label: isUploading ? 'Uploading...' : 'Submit Count',
                    loadingLabel: 'Submitting Count...',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdjustmentSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelStorage storage;

  const _AdjustmentSheetBody({required this.bloc, required this.storage});

  @override
  State<_AdjustmentSheetBody> createState() => _AdjustmentSheetBodyState();
}

class _AdjustmentSheetBodyState extends State<_AdjustmentSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  FuelAdjustmentKind _kind = FuelAdjustmentKind.loss;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<FuelAdjustmentKind>(
            initialValue: _kind,
            decoration: const InputDecoration(
              labelText: 'Adjustment Kind *',
              border: OutlineInputBorder(),
            ),
            items: FuelAdjustmentKind.values
                .map((k) => DropdownMenuItem(value: k, child: Text(k.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _kind = v);
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Quantity Variance (Litres) *',
              border: OutlineInputBorder(),
            ),
            validator: AppValidators.compose([
              (v) => AppValidators.requiredField(v, label: 'Quantity'),
              (v) => AppValidators.positiveNumber(v, label: 'Quantity'),
            ]),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _reasonCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Reason * (min 10 chars)',
              border: OutlineInputBorder(),
            ),
            validator: AppValidators.compose([
              (v) => AppValidators.requiredField(v, label: 'Reason'),
              (v) => AppValidators.minLength(v, 10, label: 'Reason'),
            ]),
          ),
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          markSubmitted();
                          widget.bloc.add(
                            CreateFuelAdjustmentRequested(
                              storageId: widget.storage.id,
                              body: {
                                'kind': _kind.apiValue,
                                'quantityLitres':
                                    num.parse(_qtyCtrl.text.trim()),
                                'reasonText': _reasonCtrl.text.trim(),
                                'idempotencyKey': const Uuid().v4(),
                              },
                            ),
                          );
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label: 'Submit Adjustment',
                    loadingLabel: 'Submitting...',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FuelRequestSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final List<FuelStorage> storages;
  final List<MachineRecord> machines;
  final String? initialStorageId;
  final FuelRequestRecord? existing;

  const _FuelRequestSheetBody({
    required this.bloc,
    required this.storages,
    required this.machines,
    this.initialStorageId,
    this.existing,
  });

  @override
  State<_FuelRequestSheetBody> createState() => _FuelRequestSheetBodyState();
}

class _FuelRequestSheetBodyState extends State<_FuelRequestSheetBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _purposeCtrl;
  String? _storageId;
  String? _machineId;
  DateTime? _neededByAt;
  bool _isDraft = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _storageId =
        e?.storageId ?? widget.initialStorageId ?? widget.storages.firstOrNull?.id;
    _machineId = e?.machineId ?? widget.machines.firstOrNull?.id;
    _qtyCtrl = TextEditingController(
      text: e?.requestedQuantityLitres.toString() ?? '',
    );
    _purposeCtrl = TextEditingController(text: e?.purposeText ?? '');
    if (e?.neededByAt != null) {
      _neededByAt = DateTime.tryParse(e!.neededByAt!)?.toLocal();
    }
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _purposeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickNeededBy() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _neededByAt ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 90)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_neededByAt ?? now),
    );
    if (!mounted) return;
    setState(() {
      _neededByAt = DateTime(
        d.year,
        d.month,
        d.day,
        t?.hour ?? 9,
        t?.minute ?? 0,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: widget.storages.any((s) => s.id == _storageId)
                ? _storageId
                : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Storage Tank *',
              border: OutlineInputBorder(),
            ),
            items: widget.storages
                .map(
                  (s) => DropdownMenuItem(
                    value: s.id,
                    child: Text(
                      '${s.code} • ${s.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            validator: (v) => AppValidators.requiredField(v, label: 'Storage'),
            onChanged: (v) => setState(() => _storageId = v),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: widget.machines.any((m) => m.id == _machineId)
                ? _machineId
                : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Machine *',
              border: OutlineInputBorder(),
            ),
            items: widget.machines
                .map(
                  (m) => DropdownMenuItem(
                    value: m.id,
                    child: Text(
                      '${m.code} • ${m.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            validator: (v) => AppValidators.requiredField(v, label: 'Machine'),
            onChanged: (v) => setState(() => _machineId = v),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Requested Quantity (Litres) *',
              border: OutlineInputBorder(),
              suffixText: 'L',
            ),
            validator: AppValidators.compose([
              (v) => AppValidators.requiredField(v, label: 'Quantity'),
              (v) => AppValidators.positiveNumber(v, label: 'Quantity'),
            ]),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _purposeCtrl,
            maxLines: 2,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Purpose *',
              border: OutlineInputBorder(),
            ),
            validator: AppValidators.compose([
              (v) => AppValidators.requiredField(v, label: 'Purpose'),
              (v) => AppValidators.minLength(
                    v,
                    1,
                    max: 500,
                    label: 'Purpose',
                  ),
            ]),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _pickNeededBy,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Needed By (Optional)',
                border: const OutlineInputBorder(),
                suffixIcon: _neededByAt == null
                    ? const Icon(Icons.calendar_today_outlined)
                    : IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () => setState(() => _neededByAt = null),
                      ),
              ),
              child: Text(
                _neededByAt == null
                    ? 'Tap to select date & time'
                    : AppDateFormatter.formatDisplayDateTime(_neededByAt!),
              ),
            ),
          ),
          if (widget.existing == null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Save as Draft'),
              value: _isDraft,
              onChanged: (v) => setState(() => _isDraft = v),
            ),
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final body = <String, dynamic>{
                            'storageId': _storageId,
                            'machineId': _machineId,
                            'requestedQuantityLitres':
                                num.parse(_qtyCtrl.text.trim()),
                            'purposeText': _purposeCtrl.text.trim(),
                            if (_neededByAt != null)
                              'neededByAt':
                                  _neededByAt!.toUtc().toIso8601String(),
                            'idempotencyKey': const Uuid().v4(),
                          };
                          markSubmitted();
                          if (widget.existing == null) {
                            if (_isDraft) body['draft'] = true;
                            widget.bloc.add(CreateFuelRequestRequested(body));
                          } else {
                            body['expectedVersion'] = widget.existing!.version;
                            widget.bloc.add(
                              UpdateFuelRequestRequested(
                                requestId: widget.existing!.id,
                                body: body,
                              ),
                            );
                          }
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label: widget.existing == null
                        ? 'Submit Fuel Request'
                        : 'Save Changes',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecideFuelRequestSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelRequestRecord request;

  const _DecideFuelRequestSheetBody({
    required this.bloc,
    required this.request,
  });

  @override
  State<_DecideFuelRequestSheetBody> createState() =>
      _DecideFuelRequestSheetBodyState();
}

class _DecideFuelRequestSheetBodyState
    extends State<_DecideFuelRequestSheetBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _qtyCtrl;
  final _noteCtrl = TextEditingController();
  FuelRequestDecision _decision = FuelRequestDecision.approve;

  @override
  void initState() {
    super.initState();
    _qtyCtrl = TextEditingController(
      text: widget.request.requestedQuantityLitres.toString(),
    );
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<FuelRequestDecision>(
            initialValue: _decision,
            decoration: const InputDecoration(
              labelText: 'Decision *',
              border: OutlineInputBorder(),
            ),
            items: FuelRequestDecision.values
                .map((d) => DropdownMenuItem(value: d, child: Text(d.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _decision = v);
            },
          ),
          if (_decision == FuelRequestDecision.partiallyApprove) ...[
            const SizedBox(height: 10),
            TextFormField(
              controller: _qtyCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Approved Quantity (Litres) *',
                border: OutlineInputBorder(),
                suffixText: 'L',
              ),
              validator: AppValidators.compose([
                (v) =>
                    AppValidators.requiredField(v, label: 'Approved quantity'),
                (v) =>
                    AppValidators.positiveNumber(v, label: 'Approved quantity'),
              ]),
            ),
          ],
          const SizedBox(height: 10),
          TextFormField(
            controller: _noteCtrl,
            maxLines: 2,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Decision Note (Optional)',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                AppValidators.maxLength(v, 500, label: 'Decision note'),
          ),
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          markSubmitted();
                          widget.bloc.add(
                            DecideFuelRequestRequested(
                              requestId: widget.request.id,
                              body: {
                                'decision': _decision.apiValue,
                                'expectedVersion': widget.request.version,
                                if (_decision ==
                                    FuelRequestDecision.partiallyApprove)
                                  'approvedQuantityLitres':
                                      num.parse(_qtyCtrl.text.trim()),
                                if (_noteCtrl.text.trim().isNotEmpty)
                                  'decisionNote': _noteCtrl.text.trim(),
                                'idempotencyKey': const Uuid().v4(),
                              },
                            ),
                          );
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label: 'Submit Decision',
                    loadingLabel: 'Submitting...',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CloseRequestRemainderSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelRequestRecord request;

  const _CloseRequestRemainderSheetBody({
    required this.bloc,
    required this.request,
  });

  @override
  State<_CloseRequestRemainderSheetBody> createState() =>
      _CloseRequestRemainderSheetBodyState();
}

class _CloseRequestRemainderSheetBodyState
    extends State<_CloseRequestRemainderSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _reasonCtrl,
            maxLines: 2,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Closure Reason (Optional)',
              border: OutlineInputBorder(),
            ),
            validator: (v) => AppValidators.maxLength(v, 500, label: 'Reason'),
          ),
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          markSubmitted();
                          widget.bloc.add(
                            CloseFuelRequestRemainderRequested(
                              requestId: widget.request.id,
                              body: {
                                'expectedVersion': widget.request.version,
                                if (_reasonCtrl.text.trim().isNotEmpty)
                                  'reasonText': _reasonCtrl.text.trim(),
                                'idempotencyKey': const Uuid().v4(),
                              },
                            ),
                          );
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label: 'Close Remainder',
                    loadingLabel: 'Closing...',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FuelReturnSheetBody extends StatefulWidget {
  final MachineryFuelBloc bloc;
  final FuelStorage storage;
  final List<MachineRecord> machines;

  const _FuelReturnSheetBody({
    required this.bloc,
    required this.storage,
    required this.machines,
  });

  @override
  State<_FuelReturnSheetBody> createState() => _FuelReturnSheetBodyState();
}

class _FuelReturnSheetBodyState extends State<_FuelReturnSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  FuelReturnKind _kind = FuelReturnKind.machineReturn;
  late FuelMeasurementMethod _method;
  String? _machineId;
  List<FuelUploadedItem> _evidence = const [];
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _method = widget.storage.measurementMethod;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUploading =
        _evidence.any((e) => e.status == FuelUploadStatus.uploading);
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<FuelReturnKind>(
            initialValue: _kind,
            decoration: const InputDecoration(
              labelText: 'Return Kind *',
              border: OutlineInputBorder(),
            ),
            items: FuelReturnKind.values
                .map((k) => DropdownMenuItem(value: k, child: Text(k.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _kind = v);
            },
          ),
          const SizedBox(height: 10),
          if (_kind == FuelReturnKind.machineReturn) ...[
            DropdownButtonFormField<String?>(
              initialValue: _machineId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Machine (Optional)',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('None'),
                ),
                ...widget.machines.map(
                  (m) => DropdownMenuItem<String?>(
                    value: m.id,
                    child: Text(
                      '${m.code} • ${m.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _machineId = v),
            ),
            const SizedBox(height: 10),
          ],
          TextFormField(
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Return Quantity (Litres) *',
              border: OutlineInputBorder(),
              suffixText: 'L',
            ),
            validator: AppValidators.compose([
              (v) => AppValidators.requiredField(v, label: 'Quantity'),
              (v) => AppValidators.positiveNumber(v, label: 'Quantity'),
            ]),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<FuelMeasurementMethod>(
            initialValue: _method,
            decoration: const InputDecoration(
              labelText: 'Measurement Method *',
              border: OutlineInputBorder(),
            ),
            items: FuelMeasurementMethod.values
                .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _method = v);
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _reasonCtrl,
            maxLines: 2,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Reason *',
              border: OutlineInputBorder(),
            ),
            validator: AppValidators.compose([
              (v) => AppValidators.requiredField(v, label: 'Reason'),
              (v) => AppValidators.minLength(
                    v,
                    1,
                    max: 500,
                    label: 'Reason',
                  ),
            ]),
          ),
          const SizedBox(height: 8),
          FuelEvidenceUploadField(
            label: 'Return Measurement Evidence (max 20)',
            siteId: widget.storage.siteId,
            allowMultiple: true,
            allowPdf: true,
            onChanged: (items) => setState(() {
              _evidence = items;
              _inlineError = null;
            }),
          ),
          if (_inlineError != null) ...[
            const SizedBox(height: 6),
            Text(
              _inlineError!,
              style: const TextStyle(color: AppPalette.danger, fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),
          _FuelSheetSubmitScope(
            bloc: widget.bloc,
            builder: (ctx, isSubmitting, markSubmitted, errorBanner) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorBanner != null) errorBanner,
                FilledButton(
                  onPressed: isUploading || isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          if (_evidence.any(
                            (e) => e.status == FuelUploadStatus.failed,
                          )) {
                            setState(() {
                              _inlineError =
                                  'Retry or remove failed uploads first.';
                            });
                            return;
                          }
                          final docIds = _evidence
                              .where(
                                (e) => e.status == FuelUploadStatus.uploaded,
                              )
                              .map((e) => e.documentId)
                              .whereType<String>()
                              .take(20)
                              .toList();
                          markSubmitted();
                          widget.bloc.add(
                            CreateFuelReturnRequested({
                              'storageId': widget.storage.id,
                              'kind': _kind.apiValue,
                              'quantityLitres': num.parse(_qtyCtrl.text.trim()),
                              'measuredAt':
                                  DateTime.now().toUtc().toIso8601String(),
                              'measurementMethod': _method.apiValue,
                              'reasonText': _reasonCtrl.text.trim(),
                              if (_kind == FuelReturnKind.machineReturn &&
                                  _machineId != null &&
                                  _machineId!.isNotEmpty)
                                'machineId': _machineId,
                              if (docIds.isNotEmpty)
                                'evidenceDocumentIds': docIds,
                              'idempotencyKey': const Uuid().v4(),
                            }),
                          );
                        },
                  child: _submitButtonLabel(
                    isSubmitting: isSubmitting,
                    label:
                        isUploading ? 'Uploading...' : 'Submit Fuel Return',
                    loadingLabel: 'Submitting Return...',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
