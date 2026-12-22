import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';
import 'package:uuid/uuid.dart';

class AddMachineryScreen extends StatefulWidget {
  final MachineRecord? existingMachine;

  const AddMachineryScreen({super.key, this.existingMachine});

  @override
  State<AddMachineryScreen> createState() => _AddMachineryScreenState();
}

class _AddMachineryScreenState extends State<AddMachineryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  late final MachineOnboardingBloc _bloc;
  late final String _idempotencyKey;

  String? _selectedDepartmentId;
  String? _selectedSiteId;
  String? _selectedCategoryId;
  final _categoryFallbackController = TextEditingController();

  MachineOwnershipType _ownershipType = MachineOwnershipType.companyOwned;
  MachineEnergyType _energyType = MachineEnergyType.diesel;
  MachineReceiptSource _receiptSource = MachineReceiptSource.purchase;
  MachineCondition _initialCondition = MachineCondition.good;
  bool _hasHourMeter = true;

  final _nameController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _serialController = TextEditingController();
  final _hourMeterController = TextEditingController();
  final _readingAtController = TextEditingController();
  final _tankCapacityController = TextEditingController();
  final _receivedAtController = TextEditingController();
  DateTime _readingAt = DateTime.now();

  // COMPANY_OWNED
  final _purchaseDateController = TextEditingController();
  String? _selectedSupplierId;
  final _supplierIdController = TextEditingController();
  final _invoiceNumberController = TextEditingController();
  final _purchaseAmountController = TextEditingController();
  final _purchaseCurrencyController = TextEditingController(text: 'INR');

  // RENTED
  String? _selectedRentedProviderId;
  MachineBillingBasis _billingBasis = MachineBillingBasis.monthly;

  // PROVIDED (CLIENT_PROVIDED / SUBCONTRACTOR_PROVIDED)
  String? _selectedProvidedProviderId;

  // Shared Responsibilities (RENTED & PROVIDED)
  MachineResponsibility _fuelResponsibility = MachineResponsibility.owner;
  MachineResponsibility _operatorResponsibility = MachineResponsibility.owner;
  MachineResponsibility _maintenanceResponsibility =
      MachineResponsibility.vendor;
  MachineResponsibility _transportResponsibility =
      MachineResponsibility.vendor;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = const Uuid().v4();
    _bloc = MachineOnboardingBloc(
      repository: ServiceLocator.instance.get<MachineryOnboardingRepository>(),
    )..add(
        LoadMachineFormLookupsRequested(
          siteId: widget.existingMachine?.siteId,
        ),
      );

    final m = widget.existingMachine;
    if (m != null) {
      _applyMachineToForm(m);
      _bloc.add(LoadMachineDetailRequested(m.id));
    } else {
      _receivedAtController.text =
          DateFormat('yyyy-MM-dd').format(DateTime.now());
      _readingAtController.text =
          DateFormat('yyyy-MM-dd HH:mm').format(_readingAt.toLocal());
    }
  }

  bool _hydratedFromDetail = false;

  String _toDateOnly(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    return raw.split('T').first;
  }

  void _applyMachineToForm(MachineRecord m) {
    _selectedDepartmentId = m.departmentId;
    _selectedSiteId = m.siteId;
    _selectedCategoryId = m.categoryId;
    _categoryFallbackController.text = m.categoryId;
    _ownershipType = m.ownershipType;
    _energyType = m.energyType;
    _hasHourMeter = m.hasHourMeter;
    _nameController.text = m.name;
    _manufacturerController.text = m.manufacturer;
    _modelController.text = m.model;
    if (m.manufacturingYear != null) {
      _yearController.text = '${m.manufacturingYear}';
    }
    _serialController.text = m.serialNumber;
    _hourMeterController.text = m.initialHourMeterReading ?? '';
    _tankCapacityController.text = m.tankCapacityLitres ?? '';
    _receivedAtController.text = _toDateOnly(m.receivedAt);
    if (m.receiptSource != null) {
      _receiptSource = m.receiptSource!;
    }
    if (m.initialCondition != null) {
      _initialCondition = m.initialCondition!;
    }
    if (m.readingAt != null) {
      _readingAt = DateTime.tryParse(m.readingAt!) ?? DateTime.now();
    }
    _readingAtController.text =
        DateFormat('yyyy-MM-dd HH:mm').format(_readingAt.toLocal());
    if (m.owned != null) {
      _purchaseDateController.text = _toDateOnly(m.owned!.purchaseDate);
      _selectedSupplierId = m.owned!.supplierId;
      _supplierIdController.text = m.owned!.supplierId;
      _invoiceNumberController.text = m.owned!.invoiceNumber;
      _purchaseAmountController.text = m.owned!.purchaseAmount;
      _purchaseCurrencyController.text = m.owned!.purchaseCurrency;
    }
    if (m.rented != null) {
      final r = m.rented!;
      _selectedRentedProviderId = r.providerId;
      _billingBasis = r.billingBasis ?? MachineBillingBasis.monthly;
      _fuelResponsibility = r.fuelResponsibility ?? _fuelResponsibility;
      _operatorResponsibility =
          r.operatorResponsibility ?? _operatorResponsibility;
      _maintenanceResponsibility =
          r.maintenanceResponsibility ?? _maintenanceResponsibility;
      _transportResponsibility =
          r.transportResponsibility ?? _transportResponsibility;
    }
    if (m.provided != null) {
      final p = m.provided!;
      _selectedProvidedProviderId = p.providerId;
      _fuelResponsibility = p.fuelResponsibility ?? _fuelResponsibility;
      _operatorResponsibility =
          p.operatorResponsibility ?? _operatorResponsibility;
      _maintenanceResponsibility =
          p.maintenanceResponsibility ?? _maintenanceResponsibility;
      _transportResponsibility =
          p.transportResponsibility ?? _transportResponsibility;
    }
  }

  @override
  void dispose() {
    _categoryFallbackController.dispose();
    _nameController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _serialController.dispose();
    _hourMeterController.dispose();
    _readingAtController.dispose();
    _tankCapacityController.dispose();
    _receivedAtController.dispose();
    _purchaseDateController.dispose();
    _supplierIdController.dispose();
    _invoiceNumberController.dispose();
    _purchaseAmountController.dispose();
    _purchaseCurrencyController.dispose();
    _bloc.close();
    super.dispose();
  }

  Future<void> _pickDate(
    TextEditingController controller, {
    bool allowFuture = false,
  }) async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(controller.text) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: !allowFuture && initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1990),
      lastDate: allowFuture ? DateTime(2040) : now,
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _pickReadingDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _readingAt.isAfter(now) ? now : _readingAt,
      firstDate: DateTime(1990),
      lastDate: now,
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_readingAt.toLocal()),
    );
    if (pickedTime == null || !mounted) return;
    setState(() {
      _readingAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _readingAtController.text =
          DateFormat('yyyy-MM-dd HH:mm').format(_readingAt);
    });
  }

  String _resolvedCategoryId(MachineOnboardingState state) {
    if (state.categories.isNotEmpty) {
      return _selectedCategoryId ?? '';
    }
    return _categoryFallbackController.text.trim();
  }

  MachineOwnedTerms? _buildOwned() {
    if (_ownershipType != MachineOwnershipType.companyOwned) return null;
    return MachineOwnedTerms(
      purchaseDate: _purchaseDateController.text.trim(),
      supplierId: _selectedSupplierId ?? '',
      invoiceNumber: _invoiceNumberController.text.trim(),
      purchaseAmount: _purchaseAmountController.text.trim(),
      purchaseCurrency: _purchaseCurrencyController.text.trim().isEmpty
          ? 'INR'
          : _purchaseCurrencyController.text.trim(),
    );
  }

  MachineRentedTerms? _buildRented() {
    if (_ownershipType != MachineOwnershipType.rented) return null;
    return MachineRentedTerms(
      providerId: _selectedRentedProviderId ?? '',
      billingBasis: _billingBasis,
      fuelResponsibility: _fuelResponsibility,
      operatorResponsibility: _operatorResponsibility,
      maintenanceResponsibility: _maintenanceResponsibility,
      transportResponsibility: _transportResponsibility,
    );
  }

  MachineProvidedTerms? _buildProvided() {
    if (!_ownershipType.isProvided) return null;
    return MachineProvidedTerms(
      providerId: _selectedProvidedProviderId ?? '',
      fuelResponsibility: _fuelResponsibility,
      operatorResponsibility: _operatorResponsibility,
      maintenanceResponsibility: _maintenanceResponsibility,
      transportResponsibility: _transportResponsibility,
    );
  }

  void _saveDraft(MachineOnboardingState state) {
    if (!_formKey.currentState!.validate()) return;
    final categoryId = _resolvedCategoryId(state);
    if (_selectedDepartmentId == null ||
        _selectedSiteId == null ||
        categoryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Department, Site, and Category are required.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    final existing = state.machine ?? widget.existingMachine;
    final year = int.parse(_yearController.text.trim());

    if (existing == null) {
      _bloc.add(
        CreateMachineDraftRequested(
          CreateMachinePayload(
            idempotencyKey: _idempotencyKey,
            departmentId: _selectedDepartmentId!,
            siteId: _selectedSiteId!,
            categoryId: categoryId,
            ownershipType: _ownershipType,
            name: _nameController.text.trim(),
            manufacturer: _manufacturerController.text.trim(),
            model: _modelController.text.trim(),
            manufacturingYear: year,
            serialNumber: _serialController.text.trim(),
            energyType: _energyType,
            hasHourMeter: _hasHourMeter,
            initialHourMeterReading:
                _hasHourMeter ? _hourMeterController.text.trim() : null,
            readingAt:
                _hasHourMeter ? _readingAt.toUtc().toIso8601String() : null,
            tankCapacityLitres: _tankCapacityController.text.trim(),
            receivedAt: _receivedAtController.text.trim(),
            receiptSource: _receiptSource,
            initialCondition: _initialCondition,
            owned: _buildOwned(),
            rented: _buildRented(),
            provided: _buildProvided(),
          ),
        ),
      );
    } else {
      _bloc.add(
        UpdateMachineDraftRequested(
          existing.id,
          UpdateMachinePayload(
            expectedVersion: existing.version,
            departmentId: _selectedDepartmentId,
            siteId: _selectedSiteId,
            categoryId: categoryId,
            ownershipType: _ownershipType,
            name: _nameController.text.trim(),
            manufacturer: _manufacturerController.text.trim(),
            model: _modelController.text.trim(),
            manufacturingYear: year,
            serialNumber: _serialController.text.trim(),
            energyType: _energyType,
            hasHourMeter: _hasHourMeter,
            initialHourMeterReading:
                _hasHourMeter ? _hourMeterController.text.trim() : null,
            readingAt:
                _hasHourMeter ? _readingAt.toUtc().toIso8601String() : null,
            tankCapacityLitres: _tankCapacityController.text.trim(),
            receivedAt: _receivedAtController.text.trim(),
            receiptSource: _receiptSource,
            initialCondition: _initialCondition,
            owned: _buildOwned(),
            rented: _buildRented(),
            provided: _buildProvided(),
          ),
        ),
      );
    }
  }

  Future<void> _pickAndUploadPhoto(
    MachineRecord machine,
    ImageSource source,
  ) async {
    final file = await _imagePicker.pickImage(source: source, imageQuality: 85);
    if (file == null || !mounted) return;
    _bloc.add(
      UploadAndAttachPhotoRequested(
        machineId: machine.id,
        filePath: file.path,
        siteId: machine.siteId,
        sortOrder: machine.photos.length,
        markPrimary: machine.photos.isEmpty,
      ),
    );
  }

  Future<void> _pickAndAttachDocument(MachineRecord machine) async {
    final repo = ServiceLocator.instance.get<MachineryOnboardingRepository>();
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      ),
    );

    final typesRes = await repo.listDocumentTypes();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    List<MachineOptionItem> docTypes = const [];
    String? loadError;
    typesRes.fold(
      (failure) => loadError = failure.message,
      (items) => docTypes = items,
    );

    if (loadError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loadError!),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    if (docTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active machinery document types found.'),
          backgroundColor: AppPalette.warning,
        ),
      );
      return;
    }

    String selectedTypeId = docTypes.first.id;
    final numberCtrl = TextEditingController();
    final issueDateCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final expiryDateCtrl = TextEditingController();
    final remarksCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final selectedType = docTypes.firstWhere(
            (t) => t.id == selectedTypeId,
            orElse: () => docTypes.first,
          );
          return AlertDialog(
            title: const Text('Attach Document'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: selectedTypeId,
                    decoration: const InputDecoration(
                      labelText: 'Document Type *',
                      border: OutlineInputBorder(),
                    ),
                    items: docTypes
                        .map(
                          (t) => DropdownMenuItem(
                            value: t.id,
                            child: Text(t.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setDialogState(() => selectedTypeId = v);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: numberCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Document Number',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: issueDateCtrl,
                    readOnly: true,
                    onTap: () => _pickDate(issueDateCtrl),
                    decoration: const InputDecoration(
                      labelText: 'Issue Date (YYYY-MM-DD)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (selectedType.requiresExpiry) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: expiryDateCtrl,
                      readOnly: true,
                      onTap: () => _pickDate(expiryDateCtrl, allowFuture: true),
                      decoration: const InputDecoration(
                        labelText: 'Expiry Date (YYYY-MM-DD) *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: remarksCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Remarks',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (selectedType.requiresExpiry &&
                      expiryDateCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text('Expiry Date is required for this document type.'),
                        backgroundColor: AppPalette.danger,
                      ),
                    );
                    return;
                  }
                  Navigator.of(ctx).pop(true);
                },
                child: const Text('Select File & Upload'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed == true && mounted) {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      final path = result?.files.single.path;
      if (path != null && mounted) {
        _bloc.add(
          UploadAndAttachDocumentRequested(
            machineId: machine.id,
            filePath: path,
            siteId: machine.siteId,
            documentTypeId: selectedTypeId,
            documentNumber: numberCtrl.text.trim(),
            issueDate: issueDateCtrl.text.trim(),
            expiryDate: expiryDateCtrl.text.trim(),
            remarks: remarksCtrl.text.trim(),
          ),
        );
      }
    }
    numberCtrl.dispose();
    issueDateCtrl.dispose();
    expiryDateCtrl.dispose();
    remarksCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<MachineOnboardingBloc, MachineOnboardingState>(
        listener: (context, state) {
          if (widget.existingMachine != null &&
              !_hydratedFromDetail &&
              state.machine != null &&
              !state.isLoadingDetail) {
            _hydratedFromDetail = true;
            setState(() => _applyMachineToForm(state.machine!));
          }
          if (_selectedSiteId == null && state.sites.length == 1) {
            _selectedSiteId = state.sites.first.id;
            _bloc.add(LoadDepartmentsForSiteRequested(_selectedSiteId!));
          }
          if (state.departments.isNotEmpty &&
              (_selectedDepartmentId == null ||
                  !state.departments
                      .any((d) => d.id == _selectedDepartmentId))) {
            _selectedDepartmentId = state.departments.first.id;
          }
          if (_selectedCategoryId == null && state.categories.isNotEmpty) {
            _selectedCategoryId = state.categories.first.id;
          }
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppPalette.danger,
              ),
            );
          }
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: AppPalette.success,
              ),
            );
            final m = state.machine;
            if (m != null && !m.isEditable) {
              Navigator.of(context).pop(true);
            } else {
              _bloc.add(const ClearMachineOnboardingMessages());
            }
          }
        },
        builder: (context, state) {
          final activeMachine = state.machine ?? widget.existingMachine;
          final isBusy =
              state.isSaving || state.isUploadingEvidence || state.isSubmitting;

          return Scaffold(
            appBar: AppBar(
              title: Column(
                children: [
                  Text(
                    activeMachine == null
                        ? 'Register Machinery'
                        : 'Edit ${activeMachine.code}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (activeMachine != null)
                    Text(
                      '${activeMachine.status.label} • v${activeMachine.version}',
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                    ),
                ],
              ),
              centerTitle: true,
            ),
            body: state.isLoadingLookups && state.sites.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : Form(
                    key: _formKey,
                    child: ListView(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.w(4),
                        vertical: 14,
                      ),
                      children: [
                        if (state.errorMessage != null) ...[
                          _buildErrorBanner(state, activeMachine),
                          const SizedBox(height: 12),
                        ],
                        const AppSectionHeader(
                          title: 'Scope & Identity',
                          badge: 'Step 1',
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue:
                              state.sites.any((s) => s.id == _selectedSiteId)
                                  ? _selectedSiteId
                                  : null,
                          decoration: const InputDecoration(
                            labelText: 'Site *',
                            border: OutlineInputBorder(),
                          ),
                          items: state.sites
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(s.name),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            setState(() {
                              _selectedSiteId = v;
                              _selectedDepartmentId = null;
                            });
                            if (v != null && v.isNotEmpty) {
                              _bloc.add(LoadDepartmentsForSiteRequested(v));
                            }
                          },
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        if (state.categories.isNotEmpty)
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: state.categories.any(
                                    (c) => c.id == _selectedCategoryId)
                                ? _selectedCategoryId
                                : null,
                            decoration: const InputDecoration(
                              labelText: 'Machine Category *',
                              border: OutlineInputBorder(),
                            ),
                            items: state.categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedCategoryId = v),
                            validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                          )
                        else
                          AppTextField(
                            controller: _categoryFallbackController,
                            labelText: 'Category ID (UUID) *',
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: _nameController,
                          labelText: 'Machine Name *',
                          hintText: 'e.g. CAT 320 Excavator',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter machine name'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _manufacturerController,
                                labelText: 'Manufacturer *',
                                hintText: 'e.g. Caterpillar',
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AppTextField(
                                controller: _modelController,
                                labelText: 'Model *',
                                hintText: 'e.g. 320D',
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _yearController,
                                labelText: 'Manufacturing Year *',
                                hintText: '2019',
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final yr = int.tryParse((v ?? '').trim());
                                  if (yr == null ||
                                      yr < 1970 ||
                                      yr > DateTime.now().year + 1) {
                                    return 'Valid year';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AppTextField(
                                controller: _serialController,
                                labelText: 'Serial Number *',
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const AppSectionHeader(
                          title: 'Technical & Receipt',
                          badge: 'Step 2',
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<MachineEnergyType>(
                                isExpanded: true,
                                initialValue: _energyType,
                                decoration: const InputDecoration(
                                  labelText: 'Energy Type *',
                                  border: OutlineInputBorder(),
                                ),
                                items: MachineEnergyType.values
                                    .map((e) => DropdownMenuItem(
                                        value: e, child: Text(e.label)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _energyType = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AppTextField(
                                controller: _tankCapacityController,
                                labelText: 'Tank Capacity (L)',
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Has Hour Meter'),
                          value: _hasHourMeter,
                          onChanged: (v) => setState(() => _hasHourMeter = v),
                        ),
                        if (_hasHourMeter) ...[
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _hourMeterController,
                                  labelText: 'Initial Hour Meter Reading *',
                                  hintText: '1250.5',
                                  keyboardType: TextInputType.number,
                                  validator: (v) => _hasHourMeter &&
                                          (v == null || v.trim().isEmpty)
                                      ? 'Required'
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InkWell(
                                  onTap: _pickReadingDateTime,
                                  child: AbsorbPointer(
                                    child: AppTextField(
                                      controller: _readingAtController,
                                      labelText: 'Reading At *',
                                      readOnly: true,
                                      validator: (v) => _hasHourMeter &&
                                              (v == null || v.trim().isEmpty)
                                          ? 'Required'
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => _pickDate(_receivedAtController),
                                child: AbsorbPointer(
                                  child: AppTextField(
                                    controller: _receivedAtController,
                                    labelText: 'Received Date *',
                                    readOnly: true,
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Required'
                                            : null,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<MachineReceiptSource>(
                                isExpanded: true,
                                initialValue: _receiptSource,
                                decoration: const InputDecoration(
                                  labelText: 'Receipt Source *',
                                  border: OutlineInputBorder(),
                                ),
                                items: MachineReceiptSource.values
                                    .map((e) => DropdownMenuItem(
                                        value: e, child: Text(e.label)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _receiptSource = v);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<MachineCondition>(
                          isExpanded: true,
                          initialValue: _initialCondition,
                          decoration: const InputDecoration(
                            labelText: 'Initial Condition *',
                            border: OutlineInputBorder(),
                          ),
                          items: MachineCondition.values
                              .map((e) => DropdownMenuItem(
                                  value: e, child: Text(e.label)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _initialCondition = v);
                            }
                          },
                        ),
                        const SizedBox(height: 18),
                        const AppSectionHeader(
                          title: 'Ownership & Terms',
                          badge: 'Step 3',
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<MachineOwnershipType>(
                          isExpanded: true,
                          initialValue: _ownershipType,
                          decoration: const InputDecoration(
                            labelText: 'Ownership Type *',
                            border: OutlineInputBorder(),
                          ),
                          items: MachineOwnershipType.values
                              .map((t) => DropdownMenuItem(
                                  value: t, child: Text(t.label)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _ownershipType = val);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOwnershipFields(state),
                        const SizedBox(height: 18),
                        const AppSectionHeader(
                          title: 'Evidence (Photos & Documents)',
                          badge: 'Step 4',
                        ),
                        const SizedBox(height: 10),
                        if (activeMachine == null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Save the draft first to allocate a machine code and attach photos & typed documents.',
                              style: TextStyle(fontSize: 12),
                            ),
                          )
                        else
                          _buildEvidenceSection(context, activeMachine, state),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                text: activeMachine == null
                                    ? 'Save Draft'
                                    : 'Update Draft',
                                icon: Icons.save_outlined,
                                isOutlined: activeMachine != null,
                                isLoading: state.isSaving,
                                onPressed:
                                    isBusy ? null : () => _saveDraft(state),
                              ),
                            ),
                            if (activeMachine != null) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppButton(
                                  text: activeMachine.isReturned
                                      ? 'Resubmit'
                                      : 'Submit',
                                  icon: Icons.send_rounded,
                                  isLoading: state.isSubmitting,
                                  onPressed: isBusy
                                      ? null
                                      : () {
                                          if (activeMachine.isReturned) {
                                            _bloc.add(
                                              ResubmitMachineRequested(
                                                machineId: activeMachine.id,
                                                expectedVersion:
                                                    activeMachine.version,
                                              ),
                                            );
                                          } else {
                                            _bloc.add(
                                              SubmitMachineRequested(
                                                machineId: activeMachine.id,
                                                expectedVersion:
                                                    activeMachine.version,
                                              ),
                                            );
                                          }
                                        },
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildErrorBanner(
    MachineOnboardingState state,
    MachineRecord? activeMachine,
  ) {
    final isConflict = state.errorStatusCode == 409;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppPalette.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppPalette.danger.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state.errorMessage!,
            style: const TextStyle(fontSize: 12, color: AppPalette.danger),
          ),
          if (isConflict && activeMachine != null) ...[
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () =>
                  _bloc.add(LoadMachineDetailRequested(activeMachine.id)),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reload Latest Version'),
            ),
          ],
        ],
      ),
    );
  }

  List<MachineryProviderItem> _providersForRole(
    List<MachineryProviderItem> all,
    MachineryProviderRole preferredRole,
  ) {
    final matching =
        all.where((p) => p.roles.contains(preferredRole)).toList();
    return matching.isNotEmpty ? matching : all;
  }

  Widget _buildProviderDropdown({
    required String label,
    required List<MachineryProviderItem> items,
    required String? selectedId,
    required ValueChanged<String?> onChanged,
    required bool isRequired,
    required bool isLoading,
  }) {
    final validValue =
        items.any((p) => p.id == selectedId) ? selectedId : null;
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: validValue,
      hint: Text(
        isLoading
            ? 'Loading...'
            : (items.isEmpty ? 'No active providers' : 'Select'),
        overflow: TextOverflow.ellipsis,
      ),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: items
          .map(
            (p) => DropdownMenuItem(
              value: p.id,
              child: Text(
                p.code.isNotEmpty ? '${p.name} (${p.code})' : p.name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: items.isEmpty ? null : onChanged,
      validator: isRequired
          ? (v) => (v == null || v.isEmpty) ? 'Required' : null
          : null,
    );
  }

  Widget _buildOwnershipFields(MachineOnboardingState state) {
    if (_ownershipType == MachineOwnershipType.companyOwned) {
      final suppliers =
          _providersForRole(state.providers, MachineryProviderRole.supplier);
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(_purchaseDateController),
                  child: AbsorbPointer(
                    child: AppTextField(
                      controller: _purchaseDateController,
                      labelText: 'Purchase Date *',
                      readOnly: true,
                      validator: (v) =>
                          _ownershipType == MachineOwnershipType.companyOwned &&
                                  (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildProviderDropdown(
                  label: 'Supplier *',
                  items: suppliers,
                  selectedId: _selectedSupplierId,
                  onChanged: (v) => setState(() => _selectedSupplierId = v),
                  isRequired:
                      _ownershipType == MachineOwnershipType.companyOwned,
                  isLoading: state.isLoadingLookups,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _invoiceNumberController,
                  labelText: 'Invoice Number *',
                  validator: (v) =>
                      _ownershipType == MachineOwnershipType.companyOwned &&
                              (v == null || v.trim().isEmpty)
                          ? 'Required'
                          : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  controller: _purchaseAmountController,
                  labelText: 'Purchase Amount *',
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      _ownershipType == MachineOwnershipType.companyOwned &&
                              (v == null || v.trim().isEmpty)
                          ? 'Required'
                          : null,
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (_ownershipType == MachineOwnershipType.rented) {
      final rentalVendors = _providersForRole(
        state.providers,
        MachineryProviderRole.rentalVendor,
      );
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildProviderDropdown(
                  label: 'Rental Vendor *',
                  items: rentalVendors,
                  selectedId: _selectedRentedProviderId,
                  onChanged: (v) =>
                      setState(() => _selectedRentedProviderId = v),
                  isRequired: _ownershipType == MachineOwnershipType.rented,
                  isLoading: state.isLoadingLookups,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<MachineBillingBasis>(
                  isExpanded: true,
                  initialValue: _billingBasis,
                  decoration: const InputDecoration(
                    labelText: 'Billing Basis',
                    border: OutlineInputBorder(),
                  ),
                  items: MachineBillingBasis.values
                      .map((b) =>
                          DropdownMenuItem(value: b, child: Text(b.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _billingBasis = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildResponsibilityPickers(),
        ],
      );
    }

    final providedVendors = _providersForRole(
      state.providers,
      _ownershipType == MachineOwnershipType.clientProvided
          ? MachineryProviderRole.client
          : MachineryProviderRole.otherProvider,
    );
    return Column(
      children: [
        _buildProviderDropdown(
          label: 'Provider *',
          items: providedVendors,
          selectedId: _selectedProvidedProviderId,
          onChanged: (v) => setState(() => _selectedProvidedProviderId = v),
          isRequired: _ownershipType.isProvided,
          isLoading: state.isLoadingLookups,
        ),
        const SizedBox(height: 10),
        _buildResponsibilityPickers(),
      ],
    );
  }

  Widget _buildResponsibilityPickers() {
    Widget dropdown(
      String label,
      MachineResponsibility value,
      ValueChanged<MachineResponsibility> onChanged,
    ) {
      return DropdownButtonFormField<MachineResponsibility>(
        isExpanded: true,
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: MachineResponsibility.values
            .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: dropdown(
                'Fuel Responsibility',
                _fuelResponsibility,
                (v) => setState(() => _fuelResponsibility = v),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: dropdown(
                'Operator Responsibility',
                _operatorResponsibility,
                (v) => setState(() => _operatorResponsibility = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: dropdown(
                'Maintenance Resp.',
                _maintenanceResponsibility,
                (v) => setState(() => _maintenanceResponsibility = v),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: dropdown(
                'Transport Resp.',
                _transportResponsibility,
                (v) => setState(() => _transportResponsibility = v),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEvidenceSection(
    BuildContext context,
    MachineRecord machine,
    MachineOnboardingState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: state.isUploadingEvidence
                    ? null
                    : () => _pickAndUploadPhoto(machine, ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('Add Photo'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: state.isUploadingEvidence
                    ? null
                    : () => _pickAndUploadPhoto(machine, ImageSource.camera),
                icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                label: const Text('Camera'),
              ),
            ),
          ],
        ),
        if (state.isUploadingEvidence) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
        ],
        if (machine.photos.isNotEmpty) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: machine.photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final photo = machine.photos[index];
                return Stack(
                  children: [
                    MachineryImageThumbnail(
                      imagePath: photo.url,
                      width: 92,
                      height: 92,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    if (photo.isPrimary)
                      Positioned(
                        left: 4,
                        bottom: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'PRIMARY',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      )
                    else
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: InkWell(
                          onTap: () => _bloc.add(
                            SetPrimaryPhotoRequested(
                              machineId: machine.id,
                              photoId: photo.id,
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Primary',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 9),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: state.isUploadingEvidence
                ? null
                : () => _pickAndAttachDocument(machine),
            icon: const Icon(Icons.attach_file_rounded, size: 18),
            label: Text(
              'Attach Typed Document (${machine.documents.length})',
            ),
          ),
        ),
        if (machine.documents.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...machine.documents.map(
            (doc) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.description_outlined, size: 22),
                title: Text(
                  doc.documentTypeName ?? doc.documentTypeId,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  [
                    if (doc.documentNumber != null &&
                        doc.documentNumber!.isNotEmpty)
                      'No: ${doc.documentNumber}',
                    if (doc.issueDate != null && doc.issueDate!.isNotEmpty)
                      'Date: ${doc.issueDate!.split('T').first}',
                    if (doc.fileName != null && doc.fileName!.isNotEmpty)
                      doc.fileName!,
                    if (doc.remarks != null && doc.remarks!.isNotEmpty)
                      doc.remarks!,
                  ].join(' • '),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
