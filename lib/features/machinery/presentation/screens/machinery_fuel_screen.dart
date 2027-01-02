import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_date_formatter.dart';
import 'package:sarjan_construction/core/utils/app_validators.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_fuel_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fuel_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/fuel_storage_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/fuel_evidence_upload_field.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/fuel_issue_actions_sheet.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/fuel_management_sheets.dart';
import 'package:uuid/uuid.dart';

class MachineryFuelScreen extends StatelessWidget {
  const MachineryFuelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MachineryFuelBloc(
        fuelRepository: ServiceLocator.instance.get<MachineryFuelRepository>(),
        onboardingRepository:
            ServiceLocator.instance.get<MachineryOnboardingRepository>(),
        operatorRepository:
            ServiceLocator.instance.get<MachineryOperatorRepository>(),
      )..add(const LoadFuelWorkspaceRequested()),
      child: const _MachineryFuelView(),
    );
  }
}

class _MachineryFuelView extends StatelessWidget {
  const _MachineryFuelView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;

    return DefaultTabController(
      length: 4,
      child: BlocConsumer<MachineryFuelBloc, MachineryFuelState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: AppPalette.success,
              ),
            );
            context
                .read<MachineryFuelBloc>()
                .add(const ClearMachineryFuelMessages());
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppPalette.danger,
              ),
            );
            context
                .read<MachineryFuelBloc>()
                .add(const ClearMachineryFuelMessages());
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: Column(
              children: [
                // Solid themed header + segmented tab bar
                Container(
                  color: primary,
                  padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Fuel Management',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  'Issues, requests, tanks & fills',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color:
                                        Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Tooltip(
                            message: 'Refresh',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: state.isLoading
                                  ? null
                                  : () => context
                                      .read<MachineryFuelBloc>()
                                      .add(
                                        LoadFuelWorkspaceRequested(
                                          siteId: state.selectedSiteId,
                                          storageId: state.selectedStorageId,
                                        ),
                                      ),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(
                                  Icons.refresh_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 38,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TabBar(
                          dividerColor: Colors.transparent,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(9),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          labelColor: primary,
                          unselectedLabelColor: Colors.white,
                          labelStyle: const TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w700,
                          ),
                          unselectedLabelStyle: const TextStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w600,
                          ),
                          labelPadding: EdgeInsets.zero,
                          tabs: const [
                            Tab(text: 'Tanks'),
                            Tab(text: 'Issue'),
                            Tab(text: 'Requests'),
                            Tab(text: 'Fills'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: state.isLoading &&
                          state.storages.isEmpty &&
                          state.sites.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : TabBarView(
                          children: [
                            _StoragesAndStockTab(state: state),
                            _DirectFuelIssueTab(state: state),
                            _FuelRequestsTab(state: state),
                            _FillsAndAckTab(state: state),
                          ],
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

// ---------------------------------------------------------------------------
// TAB 1: DIRECT FUEL ISSUE (STEP 0 + STEP 1 + STEP 2)
// ---------------------------------------------------------------------------

class _DirectFuelIssueTab extends StatefulWidget {
  final MachineryFuelState state;

  const _DirectFuelIssueTab({required this.state});

  @override
  State<_DirectFuelIssueTab> createState() => _DirectFuelIssueTabState();
}

class _DirectFuelIssueTabState extends State<_DirectFuelIssueTab> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  final _hourMeterCtrl = TextEditingController();
  final _odometerCtrl = TextEditingController();
  final _totalizerOpenCtrl = TextEditingController();
  final _totalizerCloseCtrl = TextEditingController();
  final _preFillValueCtrl = TextEditingController();
  final _postFillValueCtrl = TextEditingController();
  final _pumpRefCtrl = TextEditingController();
  final _slipNumberCtrl = TextEditingController();
  final _workLocCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  DateTime _dispensedAt = DateTime.now();
  String? _selectedMachineId;
  String? _selectedRecipientEmployeeId;
  String? _selectedOperatorEmployeeId;
  FuelLevelMethod? _preFillMethod;
  FuelLevelMethod? _postFillMethod;
  bool _fullTankIndicator = false;
  bool _offlineCaptured = false;
  bool _capturingGps = false;

  List<FuelUploadedItem> _hourMeterPhotos = const [];
  List<FuelUploadedItem> _odometerPhotos = const [];
  List<FuelUploadedItem> _preFillPhotos = const [];
  List<FuelUploadedItem> _postFillPhotos = const [];
  List<FuelUploadedItem> _fullTankPhotos = const [];
  List<FuelUploadedItem> _fillPhotos = const [];
  List<FuelUploadedItem> _dispenserPhotos = const [];

  String _idempotencyKey = const Uuid().v4();
  int _resetSeed = 0;
  bool _awaitingSubmitResult = false;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    _hourMeterCtrl.dispose();
    _odometerCtrl.dispose();
    _totalizerOpenCtrl.dispose();
    _totalizerCloseCtrl.dispose();
    _preFillValueCtrl.dispose();
    _postFillValueCtrl.dispose();
    _pumpRefCtrl.dispose();
    _slipNumberCtrl.dispose();
    _workLocCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  void _resetAfterSuccess() {
    _formKey.currentState?.reset();
    _qtyCtrl.clear();
    _reasonCtrl.clear();
    _hourMeterCtrl.clear();
    _odometerCtrl.clear();
    _totalizerOpenCtrl.clear();
    _totalizerCloseCtrl.clear();
    _preFillValueCtrl.clear();
    _postFillValueCtrl.clear();
    _pumpRefCtrl.clear();
    _slipNumberCtrl.clear();
    _workLocCtrl.clear();
    _latCtrl.clear();
    _lngCtrl.clear();
    _remarksCtrl.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _selectedMachineId = null;
      _selectedRecipientEmployeeId = null;
      _selectedOperatorEmployeeId = null;
      _dispensedAt = DateTime.now();
      _fullTankIndicator = false;
      _offlineCaptured = false;
      _preFillMethod = null;
      _postFillMethod = null;
      _hourMeterPhotos = const [];
      _odometerPhotos = const [];
      _preFillPhotos = const [];
      _postFillPhotos = const [];
      _fullTankPhotos = const [];
      _fillPhotos = const [];
      _dispenserPhotos = const [];
      _idempotencyKey = const Uuid().v4();
      _resetSeed++;
      _awaitingSubmitResult = false;
    });
  }

  bool get _hasAnyUploadInProgress {
    return [
      ..._hourMeterPhotos,
      ..._odometerPhotos,
      ..._preFillPhotos,
      ..._postFillPhotos,
      ..._fullTankPhotos,
      ..._fillPhotos,
      ..._dispenserPhotos,
    ].any((e) => e.status == FuelUploadStatus.uploading);
  }

  bool get _hasAnyFailedUpload {
    return [
      ..._hourMeterPhotos,
      ..._odometerPhotos,
      ..._preFillPhotos,
      ..._postFillPhotos,
      ..._fullTankPhotos,
      ..._fillPhotos,
      ..._dispenserPhotos,
    ].any((e) => e.status == FuelUploadStatus.failed);
  }

  Future<void> _pickDispensedDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dispensedAt,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dispensedAt),
    );
    if (!mounted) return;
    setState(() {
      _dispensedAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _dispensedAt.hour,
        pickedTime?.minute ?? _dispensedAt.minute,
      );
    });
  }

  Future<void> _captureGps() async {
    setState(() => _capturingGps = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission denied.')),
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      setState(() {
        _latCtrl.text = pos.latitude.toStringAsFixed(6);
        _lngCtrl.text = pos.longitude.toStringAsFixed(6);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to capture GPS: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _capturingGps = false);
    }
  }

  FuelLevelObservation? _buildLevelObservation(
    FuelLevelMethod? method,
    TextEditingController ctrl,
    List<FuelUploadedItem> photos,
  ) {
    if (method == null) return null;
    if (method == FuelLevelMethod.unknown) {
      return FuelLevelObservation(method: method);
    }
    final parsed = num.tryParse(ctrl.text.trim());
    final photoId = photos
        .where((e) => e.status == FuelUploadStatus.uploaded)
        .map((e) => e.documentId)
        .whereType<String>()
        .firstOrNull;
    final measuredAt = _dispensedAt.toUtc().toIso8601String();
    if (method == FuelLevelMethod.visualPercent) {
      return FuelLevelObservation(
        method: method,
        percentVisual: parsed,
        photoDocumentId: photoId,
        measuredAt: measuredAt,
      );
    }
    return FuelLevelObservation(
      method: method,
      quantityLitres: parsed,
      photoDocumentId: photoId,
      measuredAt: measuredAt,
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final storage = widget.state.selectedStorage;
    if (storage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a fuel storage tank first.')),
      );
      return;
    }
    if (!storage.isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tank is uninitialized. Post Opening Balance in Tanks tab first.',
          ),
        ),
      );
      return;
    }
    if (_hasAnyUploadInProgress) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wait for file uploads to complete.')),
      );
      return;
    }
    if (_hasAnyFailedUpload) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Retry or remove failed uploads before submitting.'),
        ),
      );
      return;
    }
    if (_selectedMachineId == null || _selectedMachineId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a machine to fuel.')),
      );
      return;
    }

    final fullTankPhotoId = _fullTankPhotos
        .where((e) => e.status == FuelUploadStatus.uploaded)
        .map((e) => e.documentId)
        .whereType<String>()
        .firstOrNull;
    if (_fullTankIndicator && fullTankPhotoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Full Tank Evidence photo is required when Full Tank is enabled.',
          ),
        ),
      );
      return;
    }

    final selectedMachine = widget.state.machines
        .where((m) => m.id == _selectedMachineId)
        .firstOrNull;
    final allowHourMeter = selectedMachine?.hasHourMeter ?? true;
    final allowOdometer = selectedMachine?.hasOdometer ?? false;

    final qty = num.parse(_qtyCtrl.text.trim());
    final openTot = num.tryParse(_totalizerOpenCtrl.text.trim());
    final closeTot = num.tryParse(_totalizerCloseCtrl.text.trim());

    final hourPhotoId = allowHourMeter
        ? _hourMeterPhotos
            .where((e) => e.status == FuelUploadStatus.uploaded)
            .map((e) => e.documentId)
            .whereType<String>()
            .firstOrNull
        : null;
    final odoPhotoId = allowOdometer
        ? _odometerPhotos
            .where((e) => e.status == FuelUploadStatus.uploaded)
            .map((e) => e.documentId)
            .whereType<String>()
            .firstOrNull
        : null;

    final payload = DirectFuelIssuePayload(
      storageId: storage.id,
      machineId: _selectedMachineId!,
      quantityLitres: qty,
      dispensedAt: _dispensedAt.toUtc().toIso8601String(),
      recipientEmployeeId: _selectedRecipientEmployeeId,
      operatorEmployeeId: _selectedOperatorEmployeeId,
      hourMeterReading:
          allowHourMeter ? num.tryParse(_hourMeterCtrl.text.trim()) : null,
      hourMeterPhotoDocumentId: hourPhotoId,
      odometerReading:
          allowOdometer ? num.tryParse(_odometerCtrl.text.trim()) : null,
      odometerPhotoDocumentId: odoPhotoId,
      preFillLevel: _buildLevelObservation(
        _preFillMethod,
        _preFillValueCtrl,
        _preFillPhotos,
      ),
      postFillLevel: _buildLevelObservation(
        _postFillMethod,
        _postFillValueCtrl,
        _postFillPhotos,
      ),
      fullTankIndicator: _fullTankIndicator ? true : null,
      fullTankEvidenceDocumentId: _fullTankIndicator ? fullTankPhotoId : null,
      pumpReference: _pumpRefCtrl.text.trim().isEmpty
          ? null
          : _pumpRefCtrl.text.trim(),
      totalizerOpeningLitres: openTot,
      totalizerClosingLitres: closeTot,
      slipVoucherNumber: _slipNumberCtrl.text.trim().isEmpty
          ? null
          : _slipNumberCtrl.text.trim(),
      photoDocumentIds: _fillPhotos
          .where((e) => e.status == FuelUploadStatus.uploaded)
          .map((e) => e.documentId)
          .whereType<String>()
          .take(20)
          .toList(),
      dispenserPhotoDocumentIds: _dispenserPhotos
          .where((e) => e.status == FuelUploadStatus.uploaded)
          .map((e) => e.documentId)
          .whereType<String>()
          .take(20)
          .toList(),
      workLocationText: _workLocCtrl.text.trim().isEmpty
          ? null
          : _workLocCtrl.text.trim(),
      geoLatitude: num.tryParse(_latCtrl.text.trim()),
      geoLongitude: num.tryParse(_lngCtrl.text.trim()),
      remarks:
          _remarksCtrl.text.trim().isEmpty ? null : _remarksCtrl.text.trim(),
      directIssueReason: _reasonCtrl.text.trim(),
      offlineCaptured: _offlineCaptured,
      idempotencyKey: _idempotencyKey,
    );

    setState(() => _awaitingSubmitResult = true);
    context
        .read<MachineryFuelBloc>()
        .add(SubmitDirectFuelIssueRequested(payload));
  }

  InputDecoration _compactDecoration(
    BuildContext context, {
    required String labelText,
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
    String? suffixText,
    bool alignLabelWithHint = false,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = theme.colorScheme.outlineVariant
        .withValues(alpha: isDark ? 0.4 : 0.75);
    final primary = theme.colorScheme.primary;
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      alignLabelWithHint: alignLabelWithHint,
      isDense: true,
      filled: true,
      fillColor: isDark
          ? Colors.white.withValues(alpha: 0.04)
          : theme.colorScheme.surfaceContainerLowest,
      labelStyle: TextStyle(
        fontSize: 12,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      hintStyle: TextStyle(
        fontSize: 12,
        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      prefixIcon: prefixIcon != null
          ? Icon(
              prefixIcon,
              size: 17,
              color: theme.colorScheme.onSurfaceVariant,
            )
          : null,
      prefixIconConstraints: prefixIcon != null
          ? const BoxConstraints(minWidth: 34, minHeight: 34)
          : null,
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixIcon != null
          ? const BoxConstraints(minWidth: 34, minHeight: 34)
          : null,
      suffixText: suffixText,
      suffixStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: primary, width: 1.3),
      ),
    );
  }

  BoxDecoration _sectionCardDecoration(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: theme.colorScheme.outlineVariant
            .withValues(alpha: isDark ? 0.32 : 0.6),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  Widget _buildFillLevelSection({
    required String prefix,
    required FuelLevelMethod? method,
    required ValueChanged<FuelLevelMethod?> onMethodChanged,
    required TextEditingController ctrl,
    required ValueChanged<List<FuelUploadedItem>> onPhotosChanged,
    required String? siteId,
  }) {
    final showNumeric = method != null && method != FuelLevelMethod.unknown;
    final isPercent = method == FuelLevelMethod.visualPercent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<FuelLevelMethod?>(
                initialValue: method,
                isExpanded: true,
                style: TextStyle(
                  fontSize: 12.8,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                decoration: _compactDecoration(
                  context,
                  labelText: '$prefix Method',
                ),
                items: [
                  const DropdownMenuItem<FuelLevelMethod?>(
                    value: null,
                    child: Text('None'),
                  ),
                  ...FuelLevelMethod.values.map(
                    (m) => DropdownMenuItem<FuelLevelMethod?>(
                      value: m,
                      child: Text(m.label),
                    ),
                  ),
                ],
                onChanged: onMethodChanged,
              ),
            ),
            if (showNumeric) ...[
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: ctrl,
                  style: const TextStyle(fontSize: 12.8),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: _compactDecoration(
                    context,
                    labelText: isPercent ? '$prefix (%) *' : '$prefix (L) *',
                  ),
                  validator: (v) => AppValidators.nonNegativeNumber(
                    v,
                    required: true,
                    label: isPercent ? '$prefix %' : '$prefix litres',
                    max: isPercent ? 100 : null,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (showNumeric) ...[
          const SizedBox(height: 6),
          FuelEvidenceUploadField(
            key: ValueKey('level_${prefix}_$_resetSeed'),
            label: '$prefix Level Photo (Optional)',
            siteId: siteId,
            allowMultiple: false,
            onChanged: onPhotosChanged,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final storage = state.selectedStorage;
    final selectedMachine =
        state.machines.where((m) => m.id == _selectedMachineId).firstOrNull;
    final showHourMeter = selectedMachine?.hasHourMeter ?? true;
    final showOdometer = selectedMachine?.hasOdometer ?? false;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return BlocListener<MachineryFuelBloc, MachineryFuelState>(
      listenWhen: (prev, curr) =>
          _awaitingSubmitResult &&
          ((prev.isSubmitting && !curr.isSubmitting) ||
              curr.successMessage != null ||
              curr.errorMessage != null),
      listener: (context, curr) {
        if (!_awaitingSubmitResult || curr.isSubmitting) return;
        if (curr.successMessage != null) {
          _resetAfterSuccess();
        } else if (curr.errorMessage != null) {
          setState(() => _awaitingSubmitResult = false);
        }
      },
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // Context selector + compact available stock strip overlapping header
            _OverlappingHeaderStrip(
              child: Container(
              padding: const EdgeInsets.all(10),
              decoration: _sectionCardDecoration(context),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue:
                        state.sites.any((s) => s.id == state.selectedSiteId)
                            ? state.selectedSiteId
                            : null,
                    isExpanded: true,
                    style: TextStyle(
                      fontSize: 12.8,
                      color: theme.colorScheme.onSurface,
                    ),
                    decoration: _compactDecoration(
                      context,
                      labelText: 'Site',
                      prefixIcon: Icons.location_city_outlined,
                    ),
                    items: state.sites
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              s.code != null && s.code!.isNotEmpty
                                  ? '${s.code} • ${s.name}'
                                  : s.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: state.isLoading
                        ? null
                        : (siteId) {
                            setState(() => _selectedMachineId = null);
                            context.read<MachineryFuelBloc>().add(
                                  LoadFuelWorkspaceRequested(siteId: siteId),
                                );
                          },
                  ),
                  if (state.isLoading) ...[
                    const SizedBox(height: 6),
                    const ClipRRect(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      child: LinearProgressIndicator(minHeight: 2.5),
                    ),
                  ],
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: state.storages
                            .any((s) => s.id == state.selectedStorageId)
                        ? state.selectedStorageId
                        : null,
                    isExpanded: true,
                    style: TextStyle(
                      fontSize: 12.8,
                      color: theme.colorScheme.onSurface,
                    ),
                    decoration: _compactDecoration(
                      context,
                      labelText: 'Fuel Storage / Tank',
                      prefixIcon: Icons.propane_tank_outlined,
                    ),
                    items: state.storages
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              '${s.code} • ${s.name} (${s.postedBalanceLitres} L)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: state.isLoading
                        ? null
                        : (storageId) {
                            if (storageId == null) return;
                            context
                                .read<MachineryFuelBloc>()
                                .add(SelectFuelStorageRequested(storageId));
                          },
                  ),
                  if (storage != null) ...[
                    const SizedBox(height: 8),
                    _StorageSummaryStrip(storage: storage),
                  ],
                ],
              ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

            // 1. Machine & Quantity
            Container(
              padding: const EdgeInsets.all(12),
              decoration: _sectionCardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.precision_manufacturing_rounded,
                        size: 16,
                        color: primary,
                      ),
                      const SizedBox(width: 7),
                      const Text(
                        '1. Machine & Quantity',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    key: ValueKey('issue_machine_$_resetSeed'),
                    initialValue: state.machines
                            .any((m) => m.id == _selectedMachineId)
                        ? _selectedMachineId
                        : null,
                    isExpanded: true,
                    style: TextStyle(
                      fontSize: 12.8,
                      color: theme.colorScheme.onSurface,
                    ),
                    decoration: _compactDecoration(
                      context,
                      labelText: 'Machine (Diesel / Fuel) *',
                      prefixIcon: Icons.precision_manufacturing_outlined,
                    ),
                    items: state.machines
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
                    validator: (v) =>
                        AppValidators.requiredField(v, label: 'Machine'),
                    onChanged: (val) => setState(() {
                      _selectedMachineId = val;
                      final machine = state.machines
                          .where((m) => m.id == val)
                          .firstOrNull;
                      if (machine != null && !machine.hasHourMeter) {
                        _hourMeterCtrl.clear();
                      }
                      if (machine != null && machine.hasOdometer != true) {
                        _odometerCtrl.clear();
                      }
                    }),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _qtyCtrl,
                    style: const TextStyle(fontSize: 12.8),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    decoration: _compactDecoration(
                      context,
                      labelText: 'Quantity Dispensed (Litres) *',
                      prefixIcon: Icons.numbers_rounded,
                      suffixText: 'L',
                    ),
                    validator: (v) {
                      final base = AppValidators.compose([
                        (s) =>
                            AppValidators.requiredField(s, label: 'Quantity'),
                        (s) => AppValidators.positiveNumber(
                              s,
                              label: 'Quantity',
                            ),
                      ])(v);
                      if (base != null) return base;
                      final entered = num.tryParse(v!.trim());
                      if (entered != null &&
                          storage != null &&
                          storage.isInitialized &&
                          entered > storage.postedBalanceLitres) {
                        return 'Exceeds tank balance (${storage.postedBalanceLitres} L)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickDispensedDateTime,
                    borderRadius: BorderRadius.circular(10),
                    child: InputDecorator(
                      decoration: _compactDecoration(
                        context,
                        labelText: 'Dispensed Date & Time *',
                        prefixIcon: Icons.calendar_today_outlined,
                      ),
                      child: Text(
                        AppDateFormatter.formatDisplayDateTime(_dispensedAt),
                        style: const TextStyle(fontSize: 12.8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _reasonCtrl,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: 500,
                    style: const TextStyle(fontSize: 12.8),
                    decoration: _compactDecoration(
                      context,
                      labelText: 'Direct Issue Reason * (10–500 chars)',
                      hintText:
                          'e.g. Emergency backup fill during unscheduled breakdown',
                      alignLabelWithHint: true,
                    ),
                    validator: AppValidators.compose([
                      (v) => AppValidators.requiredField(
                            v,
                            label: 'Direct issue reason',
                          ),
                      (v) => AppValidators.minLength(
                            v,
                            10,
                            max: 500,
                            label: 'Direct issue reason',
                          ),
                    ]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 2. Recipient & Operator (side-by-side compact row)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: _sectionCardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.groups_rounded, size: 16, color: primary),
                      const SizedBox(width: 7),
                      const Text(
                        '2. Recipient & Operator',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('issue_recipient_$_resetSeed'),
                          initialValue: state.employees.any(
                                  (e) => e.id == _selectedRecipientEmployeeId)
                              ? _selectedRecipientEmployeeId
                              : null,
                          isExpanded: true,
                          style: TextStyle(
                            fontSize: 12.4,
                            color: theme.colorScheme.onSurface,
                          ),
                          decoration: _compactDecoration(
                            context,
                            labelText: 'Recipient Employee *',
                            prefixIcon: Icons.badge_outlined,
                          ),
                          items: state.employees
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e.id,
                                  child: Text(
                                    e.code != null && e.code!.isNotEmpty
                                        ? '${e.code} • ${e.name}'
                                        : e.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          validator: (v) =>
                              AppValidators.requiredField(v, label: 'Recipient'),
                          onChanged: (val) => setState(
                            () => _selectedRecipientEmployeeId = val,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('issue_operator_$_resetSeed'),
                          initialValue: state.operators.any((o) =>
                                  o.employeeId == _selectedOperatorEmployeeId)
                              ? _selectedOperatorEmployeeId
                              : null,
                          isExpanded: true,
                          style: TextStyle(
                            fontSize: 12.4,
                            color: theme.colorScheme.onSurface,
                          ),
                          decoration: _compactDecoration(
                            context,
                            labelText: 'Machine Operator (Optional)',
                            prefixIcon: Icons.engineering_outlined,
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('None'),
                            ),
                            ...state.operators.map(
                              (o) => DropdownMenuItem(
                                value: o.employeeId,
                                child: Text(
                                  '${o.employeeCode} • ${o.displayName}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) => setState(
                            () => _selectedOperatorEmployeeId = val,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 3. Meters, Totalizer & Tank Levels (collapsible)
            Container(
              decoration: _sectionCardDecoration(context),
              child: Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  leading: Icon(Icons.speed_rounded, size: 19, color: primary),
                  title: const Text(
                    '3. Meters, Totalizer & Tank Levels',
                    style: TextStyle(
                      fontSize: 13.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Optional machine meters, dispenser totalizer & pre/post fill',
                    style: TextStyle(
                      fontSize: 11.2,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  children: [
                    if (showHourMeter) ...[
                      TextFormField(
                        controller: _hourMeterCtrl,
                        style: const TextStyle(fontSize: 12.8),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        decoration: _compactDecoration(
                          context,
                          labelText: 'Hour Meter Reading (hrs)',
                        ),
                        validator: (v) => AppValidators.nonNegativeNumber(
                          v,
                          label: 'Hour meter',
                        ),
                      ),
                      const SizedBox(height: 8),
                      FuelEvidenceUploadField(
                        key: ValueKey('issue_hr_photo_$_resetSeed'),
                        label: 'Hour Meter Photo',
                        siteId: state.selectedSiteId,
                        allowMultiple: false,
                        onChanged: (items) =>
                            setState(() => _hourMeterPhotos = items),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (showOdometer) ...[
                      TextFormField(
                        controller: _odometerCtrl,
                        style: const TextStyle(fontSize: 12.8),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        decoration: _compactDecoration(
                          context,
                          labelText: 'Odometer Reading (km)',
                        ),
                        validator: (v) => AppValidators.nonNegativeNumber(
                          v,
                          label: 'Odometer reading',
                        ),
                      ),
                      const SizedBox(height: 8),
                      FuelEvidenceUploadField(
                        key: ValueKey('issue_odo_photo_$_resetSeed'),
                        label: 'Odometer Photo',
                        siteId: state.selectedSiteId,
                        allowMultiple: false,
                        onChanged: (items) =>
                            setState(() => _odometerPhotos = items),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _totalizerOpenCtrl,
                            style: const TextStyle(fontSize: 12.8),
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            decoration: _compactDecoration(
                              context,
                              labelText: 'Totalizer Opening (L)',
                            ),
                            validator: (v) {
                              final closeEntered =
                                  _totalizerCloseCtrl.text.trim().isNotEmpty;
                              if ((v == null || v.trim().isEmpty) &&
                                  closeEntered) {
                                return 'Required with closing';
                              }
                              return AppValidators.nonNegativeNumber(
                                v,
                                label: 'Opening',
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _totalizerCloseCtrl,
                            style: const TextStyle(fontSize: 12.8),
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            decoration: _compactDecoration(
                              context,
                              labelText: 'Totalizer Closing (L)',
                            ),
                            validator: (v) {
                              final openEntered =
                                  _totalizerOpenCtrl.text.trim().isNotEmpty;
                              if ((v == null || v.trim().isEmpty) &&
                                  openEntered) {
                                return 'Required with opening';
                              }
                              if (v == null || v.trim().isEmpty) return null;
                              final numErr = AppValidators.nonNegativeNumber(
                                v,
                                label: 'Closing',
                              );
                              if (numErr != null) return numErr;
                              final openVal =
                                  num.tryParse(_totalizerOpenCtrl.text.trim());
                              final closeVal = num.tryParse(v.trim());
                              if (openVal != null &&
                                  closeVal != null &&
                                  closeVal < openVal) {
                                return 'Must be >= opening';
                              }
                              final qtyVal =
                                  num.tryParse(_qtyCtrl.text.trim());
                              if (openVal != null &&
                                  closeVal != null &&
                                  qtyVal != null) {
                                final delta = closeVal - openVal;
                                if ((delta - qtyVal).abs() > 0) {
                                  return 'Delta ($delta L) must match qty ($qtyVal L)';
                                }
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildFillLevelSection(
                      prefix: 'Pre-Fill',
                      method: _preFillMethod,
                      onMethodChanged: (v) => setState(() {
                        _preFillMethod = v;
                        if (v == null || v == FuelLevelMethod.unknown) {
                          _preFillValueCtrl.clear();
                        }
                      }),
                      ctrl: _preFillValueCtrl,
                      onPhotosChanged: (items) =>
                          setState(() => _preFillPhotos = items),
                      siteId: state.selectedSiteId,
                    ),
                    const SizedBox(height: 8),
                    _buildFillLevelSection(
                      prefix: 'Post-Fill',
                      method: _postFillMethod,
                      onMethodChanged: (v) => setState(() {
                        _postFillMethod = v;
                        if (v == null || v == FuelLevelMethod.unknown) {
                          _postFillValueCtrl.clear();
                        }
                      }),
                      ctrl: _postFillValueCtrl,
                      onPhotosChanged: (items) =>
                          setState(() => _postFillPhotos = items),
                      siteId: state.selectedSiteId,
                    ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Full Tank Indicator',
                        style: TextStyle(fontSize: 13),
                      ),
                      subtitle: _fullTankIndicator
                          ? const Text(
                              'Evidence photo required',
                              style: TextStyle(fontSize: 11),
                            )
                          : null,
                      value: _fullTankIndicator,
                      onChanged: (val) =>
                          setState(() => _fullTankIndicator = val),
                    ),
                    if (_fullTankIndicator)
                      FuelEvidenceUploadField(
                        key: ValueKey('issue_full_tank_$_resetSeed'),
                        label: 'Full Tank Evidence Photo *',
                        siteId: state.selectedSiteId,
                        allowMultiple: false,
                        onChanged: (items) =>
                            setState(() => _fullTankPhotos = items),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // 4. Evidence Photos, Dispenser & Location (collapsible)
            Container(
              decoration: _sectionCardDecoration(context),
              child: Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  leading: Icon(
                    Icons.add_a_photo_outlined,
                    size: 18,
                    color: primary,
                  ),
                  title: const Text(
                    '4. Evidence Photos, Dispenser & Location',
                    style: TextStyle(
                      fontSize: 13.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Slip number, photos, GPS coordinates & remarks',
                    style: TextStyle(
                      fontSize: 11.2,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  children: [
                    TextFormField(
                      controller: _pumpRefCtrl,
                      maxLength: 80,
                      style: const TextStyle(fontSize: 12.8),
                      decoration: _compactDecoration(
                        context,
                        labelText: 'Pump Reference',
                      ),
                      validator: (v) => AppValidators.maxLength(
                        v,
                        80,
                        label: 'Pump reference',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _slipNumberCtrl,
                      maxLength: 80,
                      style: const TextStyle(fontSize: 12.8),
                      decoration: _compactDecoration(
                        context,
                        labelText: 'Slip / Paper Voucher No.',
                      ),
                      validator: (v) =>
                          AppValidators.maxLength(v, 80, label: 'Slip number'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _workLocCtrl,
                      maxLength: 200,
                      style: const TextStyle(fontSize: 12.8),
                      decoration: _compactDecoration(
                        context,
                        labelText: 'Work Location',
                      ),
                      validator: (v) => AppValidators.maxLength(
                        v,
                        200,
                        label: 'Work location',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _latCtrl,
                            style: const TextStyle(fontSize: 12.8),
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            decoration: _compactDecoration(
                              context,
                              labelText: 'Latitude',
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return null;
                              return AppValidators.latitude(v);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _lngCtrl,
                            style: const TextStyle(fontSize: 12.8),
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            decoration: _compactDecoration(
                              context,
                              labelText: 'Longitude',
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return null;
                              return AppValidators.longitude(v);
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: 'Capture GPS',
                          onPressed: _capturingGps ? null : _captureGps,
                          icon: _capturingGps
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.my_location_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FuelEvidenceUploadField(
                      key: ValueKey('issue_fill_photos_$_resetSeed'),
                      label: 'Machine & Fuel Fill Photos (max 20)',
                      siteId: state.selectedSiteId,
                      allowMultiple: true,
                      onChanged: (items) =>
                          setState(() => _fillPhotos = items),
                    ),
                    const SizedBox(height: 8),
                    FuelEvidenceUploadField(
                      key: ValueKey('issue_dispenser_photos_$_resetSeed'),
                      label: 'Dispenser / Pump Meter Photos (max 20)',
                      siteId: state.selectedSiteId,
                      allowMultiple: true,
                      onChanged: (items) =>
                          setState(() => _dispenserPhotos = items),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _remarksCtrl,
                      minLines: 1,
                      maxLines: 3,
                      maxLength: 1000,
                      style: const TextStyle(fontSize: 12.8),
                      decoration: _compactDecoration(
                        context,
                        labelText: 'Remarks',
                      ),
                      validator: (v) =>
                          AppValidators.maxLength(v, 1000, label: 'Remarks'),
                    ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Offline Captured',
                        style: TextStyle(fontSize: 13),
                      ),
                      value: _offlineCaptured,
                      onChanged: (v) => setState(() => _offlineCaptured = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: state.isSubmitting ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: state.isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.local_gas_station_rounded, size: 19),
              label: Text(
                state.isSubmitting
                    ? 'Posting Fuel Issue...'
                    : 'Post Direct Issue',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 2: FUEL REQUESTS (SECTION 5)
// ---------------------------------------------------------------------------

class _FuelRequestsTab extends StatefulWidget {
  final MachineryFuelState state;

  const _FuelRequestsTab({required this.state});

  @override
  State<_FuelRequestsTab> createState() => _FuelRequestsTabState();
}

class _FuelRequestsTabState extends State<_FuelRequestsTab> {
  String _selectedFilter = 'ALL';

  String _formatStatusLabel(String raw) {
    return raw
        .toLowerCase()
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String _resolveMachineLabel(FuelRequestRecord req) {
    final inline = [req.machineCode, req.machineName]
        .where((e) => (e ?? '').isNotEmpty)
        .join(' • ');
    if (inline.isNotEmpty) return inline;
    final m =
        widget.state.machines.where((m) => m.id == req.machineId).firstOrNull;
    if (m != null) return '${m.code} • ${m.name}';
    return '';
  }

  String _resolveStorageLabel(FuelRequestRecord req) {
    final inline = [req.storageCode, req.storageName]
        .where((e) => (e ?? '').isNotEmpty)
        .join(' • ');
    if (inline.isNotEmpty) return inline;
    final s =
        widget.state.storages.where((s) => s.id == req.storageId).firstOrNull;
    if (s != null) return '${s.code} • ${s.name}';
    return '';
  }

  String _resolveRequesterLabel(FuelRequestRecord req) {
    final emp = widget.state.employees
        .where((e) => e.id == req.requesterEmployeeId)
        .firstOrNull;
    if (emp != null) return emp.name;
    return '';
  }

  bool _isPending(FuelRequestRecord r) =>
      r.status == 'SUBMITTED' || r.status == 'PENDING' || r.status == 'DRAFT';

  bool _isApproved(FuelRequestRecord r) =>
      r.status == 'APPROVED' || r.status == 'PARTIALLY_APPROVED';

  bool _isClosed(FuelRequestRecord r) =>
      r.status == 'ISSUED' ||
      r.status == 'COMPLETED' ||
      r.status == 'REJECTED' ||
      r.status == 'CANCELLED';

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final bloc = context.read<MachineryFuelBloc>();
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    final allRequests = state.requests;
    final pendingCount = allRequests.where(_isPending).length;
    final approvedCount = allRequests.where(_isApproved).length;
    final closedCount = allRequests.where(_isClosed).length;
    final filteredRequests = switch (_selectedFilter) {
      'PENDING' => allRequests.where(_isPending).toList(),
      'APPROVED' => allRequests.where(_isApproved).toList(),
      'CLOSED' => allRequests.where(_isClosed).toList(),
      _ => allRequests,
    };

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _OverlappingHeaderStrip(
          child: Row(
          children: [
            _FuelFilterCard(
              label: 'All',
              count: allRequests.length,
              icon: Icons.assignment_outlined,
              color: primary,
              selected: _selectedFilter == 'ALL',
              onTap: () => setState(() => _selectedFilter = 'ALL'),
            ),
            const SizedBox(width: 8),
            _FuelFilterCard(
              label: 'Pending',
              count: pendingCount,
              icon: Icons.schedule_rounded,
              color: AppPalette.warning,
              selected: _selectedFilter == 'PENDING',
              onTap: () => setState(() => _selectedFilter = 'PENDING'),
            ),
            const SizedBox(width: 8),
            _FuelFilterCard(
              label: 'Approved',
              count: approvedCount,
              icon: Icons.check_circle_outline_rounded,
              color: AppPalette.success,
              selected: _selectedFilter == 'APPROVED',
              onTap: () => setState(() => _selectedFilter = 'APPROVED'),
            ),
            const SizedBox(width: 8),
            _FuelFilterCard(
              label: 'Closed',
              count: closedCount,
              icon: Icons.task_alt_rounded,
              color: AppPalette.info,
              selected: _selectedFilter == 'CLOSED',
              onTap: () => setState(() => _selectedFilter = 'CLOSED'),
            ),
          ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
        Row(
          children: [
            const Text(
              'Fuel Requests',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${filteredRequests.length}',
                style: TextStyle(
                  color: primary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            FilledButton.tonalIcon(
              onPressed: state.storages.isEmpty || state.machines.isEmpty
                  ? null
                  : () => FuelManagementSheets.openFuelRequest(
                        context,
                        bloc: bloc,
                        storages: state.storages,
                        machines: state.machines,
                        initialStorageId: state.selectedStorageId,
                      ),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New Request', style: TextStyle(fontSize: 12.5)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (filteredRequests.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 40,
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.6),
                ),
                const SizedBox(height: 10),
                Text(
                  allRequests.isEmpty
                      ? 'No Fuel Requests'
                      : 'No Matching Requests',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  allRequests.isEmpty
                      ? 'No non-direct fuel requests for this site yet.'
                      : 'No fuel requests match the selected filter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          ...filteredRequests.map((req) {
            final isDraft = req.status == 'DRAFT';
            final isPendingDecision =
                req.status == 'SUBMITTED' || req.status == 'PENDING';
            final isApproved = req.status == 'APPROVED' ||
                req.status == 'PARTIALLY_APPROVED';
            final showActions = isDraft ||
                isPendingDecision ||
                (isApproved && req.remainingApprovedLitres > 0);
            final statusColor = switch (req.status) {
              'APPROVED' || 'COMPLETED' || 'ISSUED' => AppPalette.success,
              'REJECTED' || 'CANCELLED' => AppPalette.danger,
              'PARTIALLY_APPROVED' => AppPalette.warning,
              _ => primary,
            };
            final machineLabel = _resolveMachineLabel(req);
            final storageLabel = _resolveStorageLabel(req);
            final requesterLabel = _resolveRequesterLabel(req);

            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.35 : 0.65),
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        Colors.black.withValues(alpha: isDark ? 0.16 : 0.035),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.local_gas_station_rounded,
                            color: statusColor,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      req.requestCode,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      req.approvedQuantityLitres != null
                                          ? '${req.approvedQuantityLitres}/${req.requestedQuantityLitres} L'
                                          : '${req.requestedQuantityLitres} L',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (req.purposeText.isNotEmpty) ...[
                                const SizedBox(height: 1),
                                Text(
                                  req.purposeText,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StatusChip(
                          label: _formatStatusLabel(req.status),
                          color: statusColor,
                        ),
                      ],
                    ),
                    if (machineLabel.isNotEmpty ||
                        storageLabel.isNotEmpty ||
                        requesterLabel.isNotEmpty ||
                        (req.neededByAt != null &&
                            req.neededByAt!.isNotEmpty)) ...[
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          if (machineLabel.isNotEmpty)
                            _requestMetaChip(
                              theme,
                              Icons.precision_manufacturing_outlined,
                              machineLabel,
                            ),
                          if (storageLabel.isNotEmpty)
                            _requestMetaChip(
                              theme,
                              Icons.propane_tank_outlined,
                              storageLabel,
                            ),
                          if (requesterLabel.isNotEmpty)
                            _requestMetaChip(
                              theme,
                              Icons.person_outline_rounded,
                              requesterLabel,
                            ),
                          if (req.neededByAt != null &&
                              req.neededByAt!.isNotEmpty)
                            _requestMetaChip(
                              theme,
                              Icons.schedule_rounded,
                              AppDateFormatter.formatDateTimeFromIso(
                                req.neededByAt,
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (req.decisionNote != null &&
                        req.decisionNote!.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      _RequestMetaRow(
                        icon: Icons.notes_rounded,
                        text: req.decisionNote!,
                      ),
                    ],
                    if (showActions) ...[
                      const SizedBox(height: 8),
                      Divider(
                        height: 1,
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: isDark ? 0.3 : 0.55),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          if (isDraft || isPendingDecision)
                            Expanded(
                              child: SizedBox(
                                height: 32,
                                child: OutlinedButton.icon(
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () =>
                                          FuelManagementSheets.openFuelRequest(
                                            context,
                                            bloc: bloc,
                                            storages: state.storages,
                                            machines: state.machines,
                                            existing: req,
                                          ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 14,
                                  ),
                                  label: const Text('Edit'),
                                ),
                              ),
                            ),
                          if ((isDraft || isPendingDecision) &&
                              isPendingDecision)
                            const SizedBox(width: 8),
                          if (isPendingDecision)
                            Expanded(
                              child: SizedBox(
                                height: 32,
                                child: FilledButton.icon(
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => FuelManagementSheets
                                              .openDecideRequest(
                                            context,
                                            bloc: bloc,
                                            request: req,
                                          ),
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.rule_rounded,
                                    size: 14,
                                  ),
                                  label: const Text('Decide'),
                                ),
                              ),
                            ),
                          if (isApproved && req.remainingApprovedLitres > 0)
                            Expanded(
                              child: SizedBox(
                                height: 32,
                                child: OutlinedButton.icon(
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => FuelManagementSheets
                                              .openCloseRemainder(
                                            context,
                                            bloc: bloc,
                                            request: req,
                                          ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.done_all_rounded,
                                    size: 14,
                                  ),
                                  label: const Text('Close Remainder'),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
            ],
          ),
        ),
      ],
    );
  }
  Widget _requestMetaChip(ThemeData theme, IconData icon, String label) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2.5),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 3.5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestMetaRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RequestMetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 3: STORAGES & STOCK (PART 2 + FUEL RETURNS SECTION 6)
// ---------------------------------------------------------------------------

class _StoragesAndStockTab extends StatefulWidget {
  final MachineryFuelState state;

  const _StoragesAndStockTab({required this.state});

  @override
  State<_StoragesAndStockTab> createState() => _StoragesAndStockTabState();
}

class _StoragesAndStockTabState extends State<_StoragesAndStockTab> {
  String _selectedFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final bloc = context.read<MachineryFuelBloc>();
    final selectedStorage = state.selectedStorage;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    final allStorages = state.storages;
    final readyCount =
        allStorages.where((s) => s.isInitialized && !s.isLowStock).length;
    final lowStockCount = allStorages.where((s) => s.isLowStock).length;
    final setupCount = allStorages.where((s) => !s.isInitialized).length;
    final filteredStorages = switch (_selectedFilter) {
      'READY' =>
        allStorages.where((s) => s.isInitialized && !s.isLowStock).toList(),
      'LOW' => allStorages.where((s) => s.isLowStock).toList(),
      'SETUP' => allStorages.where((s) => !s.isInitialized).toList(),
      _ => allStorages,
    };

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _OverlappingHeaderStrip(
          child: Row(
          children: [
            _FuelFilterCard(
              label: 'All',
              count: allStorages.length,
              icon: Icons.propane_tank_outlined,
              color: primary,
              selected: _selectedFilter == 'ALL',
              onTap: () => setState(() => _selectedFilter = 'ALL'),
            ),
            const SizedBox(width: 8),
            _FuelFilterCard(
              label: 'Ready',
              count: readyCount,
              icon: Icons.check_circle_outline_rounded,
              color: AppPalette.success,
              selected: _selectedFilter == 'READY',
              onTap: () => setState(() => _selectedFilter = 'READY'),
            ),
            const SizedBox(width: 8),
            _FuelFilterCard(
              label: 'Low Stock',
              count: lowStockCount,
              icon: Icons.warning_amber_rounded,
              color: AppPalette.danger,
              selected: _selectedFilter == 'LOW',
              onTap: () => setState(() => _selectedFilter = 'LOW'),
            ),
            const SizedBox(width: 8),
            _FuelFilterCard(
              label: 'Setup',
              count: setupCount,
              icon: Icons.pending_outlined,
              color: AppPalette.warning,
              selected: _selectedFilter == 'SETUP',
              onTap: () => setState(() => _selectedFilter = 'SETUP'),
            ),
          ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
        _ContextSelectorCard(
          state: state,
          showStorageDropdown: false,
          onSiteChanged: (siteId) {
            bloc.add(LoadFuelWorkspaceRequested(siteId: siteId));
          },
          onStorageChanged: (storageId) {
            if (storageId == null) return;
            bloc.add(SelectFuelStorageRequested(storageId));
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Text(
              'Tanks & Bowsers',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${filteredStorages.length}',
                style: TextStyle(
                  color: primary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Spacer(),
            FilledButton.tonalIcon(
              onPressed: state.selectedSiteId == null ||
                      state.machineryDepartmentId == null ||
                      state.isLoading
                  ? null
                  : () => FuelManagementSheets.openCreateStorage(
                        context,
                        bloc: bloc,
                        siteId: state.selectedSiteId,
                        departmentId: state.machineryDepartmentId,
                      ),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New Tank'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (state.isLoading)
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text(
                    'Loading tanks & stock...',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          )
        else if (filteredStorages.isEmpty)
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.propane_tank_outlined,
                    size: 40,
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    allStorages.isEmpty
                        ? 'No Fuel Tanks Found'
                        : 'No Matching Tanks',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    allStorages.isEmpty
                        ? 'Tap "New Tank" to set up a fuel storage or bowser for this site.'
                        : 'No fuel tanks match the selected filter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...filteredStorages.map((s) {
            final isSelected = selectedStorage?.id == s.id;
            final accentColor = !s.isInitialized
                ? AppPalette.warning
                : (s.isLowStock ? AppPalette.danger : AppPalette.success);
            final cap = s.measuredCapacityLitres;
            final fillRatio = (cap != null && cap > 0)
                ? (s.postedBalanceLitres / cap).clamp(0.0, 1.0).toDouble()
                : 0.0;
            final canTransfer = state.storages.length >= 2 && s.isInitialized;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? primary
                      : (theme.colorScheme.outlineVariant
                          .withValues(alpha: isDark ? 0.35 : 0.65)),
                  width: isSelected ? 1.6 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primary.withValues(alpha: 0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => bloc.add(SelectFuelStorageRequested(s.id)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.propane_tank_rounded,
                              color: accentColor,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${s.code} • ${s.measurementMethod.label}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _StatusChip(
                                label: s.isInitialized
                                    ? 'Initialized'
                                    : 'Uninitialized',
                                color: s.isInitialized
                                    ? AppPalette.success
                                    : AppPalette.warning,
                              ),
                              if (s.isLowStock) ...[
                                const SizedBox(height: 4),
                                const _StatusChip(
                                  label: 'Low Stock',
                                  color: AppPalette.danger,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${s.postedBalanceLitres} L'
                            '${cap != null ? ' / $cap L' : ''}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.2,
                            ),
                          ),
                          if (cap != null && cap > 0)
                            Text(
                              '${(fillRatio * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 11.2,
                                fontWeight: FontWeight.w700,
                                color: accentColor,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: fillRatio,
                          minHeight: 5.5,
                          backgroundColor: isDark
                              ? Colors.white12
                              : Colors.grey.withValues(alpha: 0.16),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(accentColor),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (s.locationText != null &&
                          s.locationText!.isNotEmpty) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                s.locationText!,
                                style: TextStyle(
                                  fontSize: 11.2,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => FuelStorageDetailScreen(
                                  storage: s,
                                  machines: state.machines,
                                ),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: primary.withValues(
                              alpha: isDark ? 0.22 : 0.1,
                            ),
                            foregroundColor: primary,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: const Icon(
                            Icons.receipt_long_outlined,
                            size: 16,
                          ),
                          label: const Text('View Ledger & Summary'),
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(height: 8),
                        Divider(
                          height: 1,
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: isDark ? 0.3 : 0.55),
                        ),
                        const SizedBox(height: 8),
                        if (!s.isInitialized) ...[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppPalette.warning.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color:
                                    AppPalette.warning.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 18,
                                  color: AppPalette.warning,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Post opening balance once to activate deliveries, transfers, and issues for this tank.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () =>
                                  FuelManagementSheets.openOpeningBalance(
                                context,
                                bloc: bloc,
                                storage: s,
                              ),
                              icon: const Icon(
                                Icons.play_circle_outline_rounded,
                                size: 18,
                              ),
                              label: const Text('Set Opening Balance'),
                            ),
                          ),
                        ] else ...[
                          Text(
                            'Quick Tank Actions',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: _TankActionTile(
                                  icon: Icons.local_shipping_outlined,
                                  label: 'Tank Fueling',
                                  color: primary,
                                  onTap: () => FuelManagementSheets.openReceipt(
                                    context,
                                    bloc: bloc,
                                    storage: s,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: _TankActionTile(
                                  icon: Icons.swap_horiz_rounded,
                                  label: 'Transfer',
                                  color: const Color(0xFF0D9488),
                                  onTap: canTransfer
                                      ? () =>
                                          FuelManagementSheets.openTransfer(
                                            context,
                                            bloc: bloc,
                                            source: s,
                                            destinations: state.storages
                                                .where((t) => t.id != s.id)
                                                .toList(),
                                          )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: _TankActionTile(
                                  icon: Icons.straighten_rounded,
                                  label: 'Count',
                                  color: const Color(0xFF7C3AED),
                                  onTap: () =>
                                      FuelManagementSheets.openPhysicalCount(
                                    context,
                                    bloc: bloc,
                                    storage: s,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: _TankActionTile(
                                  icon: Icons.tune_rounded,
                                  label: 'Adjust',
                                  color: const Color(0xFFD97706),
                                  onTap: () =>
                                      FuelManagementSheets.openAdjustment(
                                    context,
                                    bloc: bloc,
                                    storage: s,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: _TankActionTile(
                                  icon: Icons.keyboard_return_rounded,
                                  label: 'Return',
                                  color: const Color(0xFF059669),
                                  onTap: () =>
                                      FuelManagementSheets.openFuelReturn(
                                    context,
                                    bloc: bloc,
                                    storage: s,
                                    machines: state.machines,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        if (selectedStorage != null && !state.isLoading) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.receipt_long_outlined, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Deliveries • ${selectedStorage.code}',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${state.receipts.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (state.receipts.isEmpty)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 28,
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No supplier deliveries recorded for ${selectedStorage.name}.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...state.receipts.map((r) {
              final statusColor = switch (r.status) {
                FuelReceiptStatus.posted => AppPalette.success,
                FuelReceiptStatus.discarded => AppPalette.danger,
                FuelReceiptStatus.draft => Colors.amber.shade700,
              };
              return Container(
                margin: const EdgeInsets.only(bottom: 9),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: isDark ? 0.35 : 0.65),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: isDark ? 0.16 : 0.035),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.local_shipping_outlined,
                              color: statusColor,
                              size: 17,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        r.supplierName ?? 'Supplier',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${r.actualQuantityLitres} L',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: statusColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  AppDateFormatter.formatDateTimeFromIso(
                                    r.deliveredAt,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.2,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          _StatusChip(
                            label: r.status.label,
                            color: statusColor,
                          ),
                        ],
                      ),
                      if ((r.challanNumber != null &&
                              r.challanNumber!.isNotEmpty) ||
                          (r.invoiceNumber != null &&
                              r.invoiceNumber!.isNotEmpty)) ...[
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 5,
                          runSpacing: 4,
                          children: [
                            if (r.challanNumber != null &&
                                r.challanNumber!.isNotEmpty)
                              _deliveryChip(
                                theme,
                                Icons.description_outlined,
                                'Challan ${r.challanNumber}',
                              ),
                            if (r.invoiceNumber != null &&
                                r.invoiceNumber!.isNotEmpty)
                              _deliveryChip(
                                theme,
                                Icons.receipt_outlined,
                                'Inv ${r.invoiceNumber}',
                              ),
                          ],
                        ),
                      ],
                      if (r.status == FuelReceiptStatus.draft) ...[
                        const SizedBox(height: 8),
                        Divider(
                          height: 1,
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: isDark ? 0.3 : 0.55),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 32,
                                child: OutlinedButton.icon(
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => FuelManagementSheets.openReceipt(
                                            context,
                                            bloc: bloc,
                                            storage: selectedStorage,
                                            existing: r,
                                          ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 11.8,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 13.5,
                                  ),
                                  label: const Text('Edit'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: SizedBox(
                                height: 32,
                                child: OutlinedButton(
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => FuelManagementSheets
                                              .openDiscardReceipt(
                                            context,
                                            bloc: bloc,
                                            receipt: r,
                                          ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppPalette.danger,
                                    side: BorderSide(
                                      color: AppPalette.danger
                                          .withValues(alpha: 0.45),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 11.8,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  child: const Text('Discard'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: SizedBox(
                                height: 32,
                                child: FilledButton(
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => bloc.add(
                                            PostFuelReceiptRequested(
                                              receiptId: r.id,
                                              expectedVersion: r.version,
                                            ),
                                          ),
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 11.8,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  child: const Text('Post Stock'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
            ],
          ),
        ),
      ],
    );
  }
  Widget _deliveryChip(ThemeData theme, IconData icon, String label) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2.5),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 3.5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 4: FILLS & ACKNOWLEDGEMENTS (STEP 3 + STEP 4 VOUCHER)
// ---------------------------------------------------------------------------

class _FillsAndAckTab extends StatefulWidget {
  final MachineryFuelState state;

  const _FillsAndAckTab({required this.state});

  @override
  State<_FillsAndAckTab> createState() => _FillsAndAckTabState();
}

class _FillsAndAckTabState extends State<_FillsAndAckTab> {
  bool _byTank = true;
  String _selectedAckFilter = 'ALL';
  String? _selectedMachineId;
  String? _lastAutoLoadedMachineId;

  @override
  void initState() {
    super.initState();
    _syncDefaultMachine();
  }

  @override
  void didUpdateWidget(covariant _FillsAndAckTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncDefaultMachine();
  }

  void _syncDefaultMachine() {
    if (_byTank) return;
    final machines = widget.state.machines;
    if (machines.isEmpty) return;
    final stillValid = machines.any((m) => m.id == _selectedMachineId);
    final targetId = stillValid ? _selectedMachineId! : machines.first.id;
    if (_selectedMachineId != targetId || _lastAutoLoadedMachineId != targetId) {
      _selectedMachineId = targetId;
      _lastAutoLoadedMachineId = targetId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<MachineryFuelBloc>().add(
              LoadMachineFuelHistoryRequested(machineId: targetId),
            );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final bloc = context.read<MachineryFuelBloc>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final validMachineId =
        state.machines.any((m) => m.id == _selectedMachineId)
            ? _selectedMachineId
            : state.machines.firstOrNull?.id;
    final records = _byTank ? state.storageIssues : state.machineFills;
    final confirmedCount = records
        .where((r) => r.acknowledgement == FuelAckStatus.confirmed)
        .length;
    final pendingCount = records
        .where((r) => r.acknowledgement == FuelAckStatus.pending)
        .length;
    final disputedCount = records
        .where((r) => r.acknowledgement == FuelAckStatus.disputed)
        .length;
    final filteredRecords = switch (_selectedAckFilter) {
      'CONFIRMED' => records
          .where((r) => r.acknowledgement == FuelAckStatus.confirmed)
          .toList(),
      'PENDING' => records
          .where((r) => r.acknowledgement == FuelAckStatus.pending)
          .toList(),
      'DISPUTED' => records
          .where((r) => r.acknowledgement == FuelAckStatus.disputed)
          .toList(),
      _ => records,
    };
    final isBusy = _byTank ? state.isLoading : (state.isLoadingFills || state.isLoading);

    return RefreshIndicator(
      onRefresh: () async {
        if (!_byTank && validMachineId != null) {
          bloc.add(LoadMachineFuelHistoryRequested(machineId: validMachineId));
        } else {
          bloc.add(
            LoadFuelWorkspaceRequested(
              siteId: state.selectedSiteId,
              storageId: state.selectedStorageId,
            ),
          );
        }
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _OverlappingHeaderStrip(
            child: Row(
              children: [
                _FuelFilterCard(
                  label: 'All',
                  count: records.length,
                  icon: Icons.receipt_long_outlined,
                  color: theme.colorScheme.primary,
                  selected: _selectedAckFilter == 'ALL',
                  onTap: () => setState(() => _selectedAckFilter = 'ALL'),
                ),
                const SizedBox(width: 8),
                _FuelFilterCard(
                  label: 'Confirmed',
                  count: confirmedCount,
                  icon: Icons.verified_outlined,
                  color: AppPalette.success,
                  selected: _selectedAckFilter == 'CONFIRMED',
                  onTap: () => setState(() => _selectedAckFilter = 'CONFIRMED'),
                ),
                const SizedBox(width: 8),
                _FuelFilterCard(
                  label: 'Pending',
                  count: pendingCount,
                  icon: Icons.schedule_rounded,
                  color: AppPalette.warning,
                  selected: _selectedAckFilter == 'PENDING',
                  onTap: () => setState(() => _selectedAckFilter = 'PENDING'),
                ),
                const SizedBox(width: 8),
                _FuelFilterCard(
                  label: 'Disputed',
                  count: disputedCount,
                  icon: Icons.report_problem_outlined,
                  color: AppPalette.danger,
                  selected: _selectedAckFilter == 'DISPUTED',
                  onTap: () => setState(() => _selectedAckFilter = 'DISPUTED'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: theme.colorScheme.outlineVariant
                    .withValues(alpha: isDark ? 0.32 : 0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.035),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<bool>(
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: WidgetStatePropertyAll(
                      TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  segments: const [
                    ButtonSegment(
                      value: true,
                      label: Text('By Tank'),
                      icon: Icon(Icons.propane_tank_outlined, size: 15),
                    ),
                    ButtonSegment(
                      value: false,
                      label: Text('By Machine'),
                      icon: Icon(
                        Icons.precision_manufacturing_outlined,
                        size: 15,
                      ),
                    ),
                  ],
                  selected: {_byTank},
                  onSelectionChanged: (set) {
                    setState(() => _byTank = set.first);
                    if (!set.first) {
                      _syncDefaultMachine();
                    }
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue:
                      state.sites.any((s) => s.id == state.selectedSiteId)
                          ? state.selectedSiteId
                          : null,
                  isExpanded: true,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: theme.colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Site',
                    labelStyle: const TextStyle(fontSize: 11.8),
                    prefixIcon:
                        const Icon(Icons.location_city_outlined, size: 17),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 34, minHeight: 34),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                  ),
                  items: state.sites
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(
                            s.code != null && s.code!.isNotEmpty
                                ? '${s.code} • ${s.name}'
                                : s.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: state.isLoading
                      ? null
                      : (siteId) {
                          setState(() {
                            _selectedMachineId = null;
                            _lastAutoLoadedMachineId = null;
                          });
                          bloc.add(LoadFuelWorkspaceRequested(siteId: siteId));
                        },
                ),
                const SizedBox(height: 8),
                if (_byTank)
                  DropdownButtonFormField<String>(
                    initialValue: state.storages
                            .any((s) => s.id == state.selectedStorageId)
                        ? state.selectedStorageId
                        : null,
                    isExpanded: true,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: theme.colorScheme.onSurface,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Fuel Storage / Tank',
                      labelStyle: const TextStyle(fontSize: 11.8),
                      prefixIcon:
                          const Icon(Icons.propane_tank_outlined, size: 17),
                      prefixIconConstraints:
                          const BoxConstraints(minWidth: 34, minHeight: 34),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                    items: state.storages
                        .map(
                          (s) => DropdownMenuItem<String>(
                            value: s.id,
                            child: Text(
                              '${s.code} • ${s.name}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: state.isLoading
                        ? null
                        : (storageId) {
                            if (storageId == null) return;
                            bloc.add(SelectFuelStorageRequested(storageId));
                          },
                  )
                else
                  Builder(
                    builder: (ctx) {
                      final selectedMachine = state.machines
                          .where((m) => m.id == validMachineId)
                          .firstOrNull;
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: state.machines.isEmpty
                            ? null
                            : () async {
                                final picked = await _showMachineSearchSheet(
                                  ctx,
                                  machines: state.machines,
                                  selectedId: validMachineId,
                                );
                                if (picked == null || !mounted) return;
                                setState(() {
                                  _selectedMachineId = picked.id;
                                  _lastAutoLoadedMachineId = picked.id;
                                });
                                bloc.add(
                                  LoadMachineFuelHistoryRequested(
                                    machineId: picked.id,
                                  ),
                                );
                              },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Machine',
                            labelStyle: const TextStyle(fontSize: 11.8),
                            prefixIcon: const Icon(
                              Icons.precision_manufacturing_outlined,
                              size: 17,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 34,
                              minHeight: 34,
                            ),
                            suffixIcon:
                                const Icon(Icons.search_rounded, size: 18),
                            suffixIconConstraints: const BoxConstraints(
                              minWidth: 34,
                              minHeight: 34,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            isDense: true,
                          ),
                          child: Text(
                            selectedMachine != null
                                ? '${selectedMachine.code} • ${selectedMachine.name}'
                                : 'Select machine',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: selectedMachine != null
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                if (isBusy) ...[
                  const SizedBox(height: 8),
                  const ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                    child: LinearProgressIndicator(minHeight: 3),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                _byTank ? 'Tank Issues' : 'Machine Fills',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${filteredRecords.length}',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (isBusy && records.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                ),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Loading fuel fills...', style: TextStyle(fontSize: 13)),
                ],
              ),
            )
          else if (filteredRecords.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_gas_station_outlined,
                    size: 40,
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    records.isEmpty
                        ? 'No Fuel Fills Found'
                        : 'No Matching Fills',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    records.isEmpty
                        ? (validMachineId != null
                            ? 'No fills recorded for the selected machine.'
                            : 'No diesel machines found for this site.')
                        : 'No fuel fills match the selected filter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          else
            ...filteredRecords.map((record) {
              final ackColor =
                  FuelIssueActionsSheet.ackColor(record.acknowledgement);
              final inlineMachine = [record.machineCode, record.machineName]
                  .where((e) => (e ?? '').isNotEmpty)
                  .join(' • ');
              final matchedMachine = inlineMachine.isEmpty
                  ? state.machines
                      .where((m) => m.id == record.machineId)
                      .firstOrNull
                  : null;
              final machineText = inlineMachine.isNotEmpty
                  ? inlineMachine
                  : (matchedMachine != null
                      ? '${matchedMachine.code} • ${matchedMachine.name}'
                      : '');
              final matchedStorage = (record.storageName ?? '').isEmpty
                  ? state.storages
                      .where((s) => s.id == record.storageId)
                      .firstOrNull
                  : null;
              final storageText = (record.storageName ?? '').isNotEmpty
                  ? record.storageName!
                  : (matchedStorage?.name ?? '');
              return Container(
                margin: const EdgeInsets.only(bottom: 9),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: isDark ? 0.35 : 0.65),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: isDark ? 0.16 : 0.035),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: ackColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.local_gas_station_rounded,
                              color: ackColor,
                              size: 17,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        record.voucherNumber.isNotEmpty
                                            ? record.voucherNumber
                                            : record.issueCode,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: ackColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${record.quantityLitres} L',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: ackColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  storageText.isNotEmpty
                                      ? '$storageText • ${AppDateFormatter.formatDateTimeFromIso(record.dispensedAt)}'
                                      : AppDateFormatter.formatDateTimeFromIso(
                                          record.dispensedAt,
                                        ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.2,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          _StatusChip(
                            label: record.acknowledgement.label,
                            color: ackColor,
                          ),
                        ],
                      ),
                      if (machineText.isNotEmpty ||
                          (record.recipientName != null &&
                              record.recipientName!.isNotEmpty) ||
                          (record.directIssueReason != null &&
                              record.directIssueReason!.isNotEmpty)) ...[
                        const SizedBox(height: 6),
                        if (machineText.isNotEmpty)
                          _RequestMetaRow(
                            icon: Icons.precision_manufacturing_outlined,
                            text: record.recipientName != null &&
                                    record.recipientName!.isNotEmpty
                                ? '$machineText • ${record.recipientName}'
                                : machineText,
                          ),
                        if (record.directIssueReason != null &&
                            record.directIssueReason!.isNotEmpty)
                          _RequestMetaRow(
                            icon: Icons.notes_rounded,
                            text: record.directIssueReason!,
                          ),
                      ],
                      const SizedBox(height: 7),
                      Divider(
                        height: 1,
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: isDark ? 0.3 : 0.55),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 32,
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    FuelIssueActionsSheet.showVoucher(
                                  context,
                                  record: record,
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 14,
                                ),
                                label: const Text('Voucher'),
                              ),
                            ),
                          ),
                          if (record.acknowledgement ==
                              FuelAckStatus.pending) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: SizedBox(
                                height: 32,
                                child: FilledButton.icon(
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () {
                                          FuelIssueActionsSheet.showAcknowledge(
                                            context,
                                            bloc: bloc,
                                            record: record,
                                            siteId: state.selectedSiteId,
                                          );
                                        },
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.verified_outlined,
                                    size: 14,
                                  ),
                                  label: const Text('Acknowledge'),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SHARED UI SUBWIDGETS
// ---------------------------------------------------------------------------

class _ContextSelectorCard extends StatelessWidget {
  final MachineryFuelState state;
  final bool showStorageDropdown;
  final ValueChanged<String?> onSiteChanged;
  final ValueChanged<String?> onStorageChanged;

  const _ContextSelectorCard({
    required this.state,
    this.showStorageDropdown = true,
    required this.onSiteChanged,
    required this.onStorageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: state.sites.any((s) => s.id == state.selectedSiteId)
                ? state.selectedSiteId
                : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Site',
              prefixIcon: Icon(Icons.location_city_outlined, size: 20),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: state.sites
                .map(
                  (s) => DropdownMenuItem(
                    value: s.id,
                    child: Text(
                      s.code != null && s.code!.isNotEmpty
                          ? '${s.code} • ${s.name}'
                          : s.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: state.isLoading ? null : onSiteChanged,
          ),
          if (state.isLoading) ...[
            const SizedBox(height: 8),
            const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              child: LinearProgressIndicator(minHeight: 3),
            ),
          ],
          if (showStorageDropdown) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue:
                  state.storages.any((s) => s.id == state.selectedStorageId)
                      ? state.selectedStorageId
                      : null,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Fuel Storage / Tank',
                prefixIcon: Icon(Icons.propane_tank_outlined, size: 20),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: state.storages
                  .map(
                    (s) => DropdownMenuItem(
                      value: s.id,
                      child: Text(
                        '${s.code} • ${s.name} (${s.postedBalanceLitres} L)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: state.isLoading ? null : onStorageChanged,
            ),
          ],
        ],
      ),
    );
  }
}

class _TankActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _TankActionTile({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final effectiveColor = enabled ? color : Colors.grey;
    return Material(
      color: effectiveColor.withValues(alpha: enabled ? 0.09 : 0.06),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 7),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: effectiveColor),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: enabled
                        ? Theme.of(context).colorScheme.onSurface
                        : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StorageSummaryStrip extends StatelessWidget {
  final FuelStorage storage;

  const _StorageSummaryStrip({required this.storage});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = !storage.isInitialized
        ? AppPalette.warning
        : (storage.isLowStock ? AppPalette.danger : AppPalette.success);
    final cap = storage.measuredCapacityLitres;
    final fillRatio = (cap != null && cap > 0)
        ? (storage.postedBalanceLitres / cap).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final pctLabel =
        (cap != null && cap > 0) ? '${(fillRatio * 100).round()}%' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: accentColor.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.propane_tank_rounded,
              color: accentColor,
              size: 17,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Available: ${storage.postedBalanceLitres} L'
                        '${cap != null ? ' / $cap L' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.2,
                        ),
                      ),
                    ),
                    if (pctLabel.isNotEmpty)
                      Text(
                        pctLabel,
                        style: TextStyle(
                          fontSize: 11.2,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                  ],
                ),
                if (cap != null && cap > 0) ...[
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: fillRatio,
                      minHeight: 5,
                      backgroundColor: Colors.grey.withValues(alpha: 0.18),
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    ),
                  ),
                ],
                const SizedBox(height: 3),
                Text(
                  '${storage.measurementMethod.label}'
                  '${storage.isInitialized ? '' : ' • Opening Balance Required'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.6,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  storage.isInitialized
                      ? (storage.isLowStock
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_rounded)
                      : Icons.pending_outlined,
                  size: 12,
                  color: accentColor,
                ),
                const SizedBox(width: 3),
                Text(
                  storage.isInitialized
                      ? (storage.isLowStock ? 'Low Stock' : 'Ready')
                      : 'Setup',
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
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

class _OverlappingHeaderStrip extends StatelessWidget {
  final Widget child;

  const _OverlappingHeaderStrip({required this.child});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 36,
          child: Container(
            decoration: BoxDecoration(
              color: primary,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(22),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
          child: child,
        ),
      ],
    );
  }
}

class _FuelFilterCard extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _FuelFilterCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = selected
        ? Color.alphaBlend(
            color.withValues(alpha: isDark ? 0.24 : 0.12),
            theme.cardColor,
          )
        : theme.cardColor;
    return Expanded(
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: selected
                    ? color
                    : theme.colorScheme.outlineVariant
                        .withValues(alpha: isDark ? 0.3 : 0.55),
                width: selected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: (selected ? color : Colors.black).withValues(
                    alpha: selected ? 0.14 : (isDark ? 0.18 : 0.04),
                  ),
                  blurRadius: 7,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: selected ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, size: 13.5, color: color),
                ),
                const SizedBox(height: 3),
                Text(
                  '$count',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? color : theme.colorScheme.onSurface,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.6,
                    fontWeight: FontWeight.w600,
                    color:
                        selected ? color : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

Future<MachineRecord?> _showMachineSearchSheet(
  BuildContext context, {
  required List<MachineRecord> machines,
  required String? selectedId,
}) {
  return AppBottomSheet.showContent<MachineRecord>(
    context,
    title: 'Select Machine',
    subtitle: '${machines.length} diesel machines available',
    icon: Icons.precision_manufacturing_outlined,
    scrollable: false,
    builder: (_) => _MachineSearchSheetBody(
      machines: machines,
      selectedId: selectedId,
    ),
  );
}

class _MachineSearchSheetBody extends StatefulWidget {
  final List<MachineRecord> machines;
  final String? selectedId;

  const _MachineSearchSheetBody({
    required this.machines,
    required this.selectedId,
  });

  @override
  State<_MachineSearchSheetBody> createState() =>
      _MachineSearchSheetBodyState();
}

class _MachineSearchSheetBodyState extends State<_MachineSearchSheetBody> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.machines
        : widget.machines.where((m) {
            return m.name.toLowerCase().contains(q) ||
                m.code.toLowerCase().contains(q) ||
                m.manufacturer.toLowerCase().contains(q) ||
                m.model.toLowerCase().contains(q);
          }).toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.52,
      child: Column(
        children: [
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search by code, name, or model...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'No matching machines found.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (ctx, i) {
                      final m = filtered[i];
                      final isSelected = m.id == widget.selectedId;
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.precision_manufacturing_outlined,
                          color: isSelected ? AppPalette.primary : null,
                        ),
                        title: Text(
                          '${m.code} • ${m.name}',
                          style: TextStyle(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          [m.manufacturer, m.model]
                              .where((e) => e.isNotEmpty)
                              .join(' '),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppPalette.primary,
                              )
                            : null,
                        onTap: () => AppBottomSheet.pop<MachineRecord>(ctx, m),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
