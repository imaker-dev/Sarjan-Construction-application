import 'dart:async';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machine_onboarding_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machine_document_preview.dart';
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
  bool _hasOdometer = false;

  final _nameController = TextEditingController();
  final _subcategoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _serialController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _engineNumberController = TextEditingController();
  final _chassisNumberController = TextEditingController();
  final _vendorEquipmentRefController = TextEditingController();
  final _capacityValueController = TextEditingController();
  final _capacityUnitController = TextEditingController();
  final _ratedPowerValueController = TextEditingController();
  final _ratedPowerUnitController = TextEditingController();
  final _hourMeterController = TextEditingController();
  final _odometerController = TextEditingController();
  final _readingAtController = TextEditingController();
  final _tankCapacityController = TextEditingController();
  final _workAreaController = TextEditingController();
  final _zoneController = TextEditingController();
  final _storageLocationController = TextEditingController();
  final _plannedArrivalAtController = TextEditingController();
  final _receivedAtController = TextEditingController();
  final _receiptReferenceController = TextEditingController();
  final _observedDamageController = TextEditingController();
  final _conditionRemarksController = TextEditingController();
  final _provenanceExplanationController = TextEditingController();
  String? _receivedByEmployeeId;
  final Map<String, TextEditingController> _specControllers = {};
  DateTime _readingAt = DateTime.now();

  // COMPANY_OWNED
  final _purchaseDateController = TextEditingController();
  String? _selectedSupplierId;
  final _supplierIdController = TextEditingController();
  final _invoiceNumberController = TextEditingController();
  final _purchaseAmountController = TextEditingController();
  final _purchaseCurrencyController = TextEditingController(text: 'INR');
  final _assetAccountingRefController = TextEditingController();
  final _warrantyStartController = TextEditingController();
  final _warrantyEndController = TextEditingController();
  final _serviceContactController = TextEditingController();

  // RENTED
  String? _selectedRentedProviderId;
  MachineBillingBasis _billingBasis = MachineBillingBasis.monthly;
  final _agreementReferenceController = TextEditingController();
  final _agreementStartController = TextEditingController();
  final _agreementEndController = TextEditingController();
  final _rateAmountController = TextEditingController();
  final _rateCurrencyController = TextEditingController(text: 'INR');
  final _minBillingQtyController = TextEditingController();
  final _minBillingUnitController = TextEditingController();
  final _overtimeTermsController = TextEditingController();
  final _mobilizationChargeController = TextEditingController();
  final _demobilizationChargeController = TextEditingController();
  final _depositAmountController = TextEditingController();
  final _includedOperatingLimitsController = TextEditingController();

  // PROVIDED (CLIENT_PROVIDED / SUBCONTRACTOR_PROVIDED)
  String? _selectedProvidedProviderId;
  String? _selectedProvidedContractorId;
  final _authorizationReferenceController = TextEditingController();
  final _availabilityStartController = TextEditingController();
  final _availabilityEndController = TextEditingController();

  // Shared Responsibilities (RENTED & PROVIDED)
  MachineResponsibility _fuelResponsibility = MachineResponsibility.owner;
  MachineResponsibility _operatorResponsibility = MachineResponsibility.owner;
  MachineResponsibility _maintenanceResponsibility =
      MachineResponsibility.vendor;
  MachineResponsibility _transportResponsibility = MachineResponsibility.vendor;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = const Uuid().v4();
    _bloc =
        MachineOnboardingBloc(
          repository: ServiceLocator.instance
              .get<MachineryOnboardingRepository>(),
        )..add(
          LoadMachineFormLookupsRequested(
            siteId: widget.existingMachine?.siteId,
            ownershipType:
                widget.existingMachine?.ownershipType ?? _ownershipType,
          ),
        );

    final m = widget.existingMachine;
    if (m != null) {
      _applyMachineToForm(m);
      _bloc.add(LoadMachineDetailRequested(m.id));
    } else {
      _receivedAtController.text = DateFormat(
        'yyyy-MM-dd',
      ).format(DateTime.now());
      _readingAtController.text = DateFormat(
        'yyyy-MM-dd HH:mm',
      ).format(_readingAt.toLocal());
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
    _hasOdometer = m.hasOdometer;
    _nameController.text = m.name;
    _subcategoryController.text = m.subcategory ?? '';
    _descriptionController.text = m.description ?? '';
    _manufacturerController.text = m.manufacturer;
    _modelController.text = m.model;
    if (m.manufacturingYear != null) {
      _yearController.text = '${m.manufacturingYear}';
    }
    _serialController.text = m.serialNumber;
    _registrationNumberController.text = m.registrationNumber ?? '';
    _engineNumberController.text = m.engineNumber ?? '';
    _chassisNumberController.text = m.chassisNumber ?? '';
    _vendorEquipmentRefController.text = m.vendorEquipmentRef ?? '';
    _capacityValueController.text = m.capacityValue ?? '';
    _capacityUnitController.text = m.capacityUnit ?? '';
    _ratedPowerValueController.text = m.ratedPowerValue ?? '';
    _ratedPowerUnitController.text = m.ratedPowerUnit ?? '';
    _hourMeterController.text = m.initialHourMeterReading ?? '';
    _odometerController.text = m.initialOdometerReading ?? '';
    _tankCapacityController.text = m.tankCapacityLitres ?? '';
    _workAreaController.text = m.workArea ?? '';
    _zoneController.text = m.zone ?? '';
    _storageLocationController.text = m.storageLocation ?? '';
    _plannedArrivalAtController.text = _toDateOnly(m.plannedArrivalAt);
    _receivedAtController.text = _toDateOnly(m.receivedAt);
    _receiptReferenceController.text = m.receiptReference ?? '';
    _observedDamageController.text = m.observedDamage ?? '';
    _conditionRemarksController.text = m.conditionRemarks ?? '';
    _provenanceExplanationController.text = m.provenanceExplanation ?? '';
    _receivedByEmployeeId = m.receivedByEmployeeId;
    if (m.specifications != null) {
      for (final entry in m.specifications!.entries) {
        _specControllers
                .putIfAbsent(entry.key, () => TextEditingController())
                .text =
            '${entry.value ?? ''}';
      }
    }
    if (m.receiptSource != null) {
      _receiptSource = m.receiptSource!;
    }
    if (m.initialCondition != null) {
      _initialCondition = m.initialCondition!;
    }
    if (m.readingAt != null) {
      _readingAt = DateTime.tryParse(m.readingAt!) ?? DateTime.now();
    }
    _readingAtController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(_readingAt.toLocal());
    if (m.owned != null) {
      _purchaseDateController.text = _toDateOnly(m.owned!.purchaseDate);
      _selectedSupplierId = m.owned!.supplierId;
      _supplierIdController.text = m.owned!.supplierId;
      _invoiceNumberController.text = m.owned!.invoiceNumber;
      _purchaseAmountController.text = m.owned!.purchaseAmount;
      _purchaseCurrencyController.text = m.owned!.purchaseCurrency;
      _assetAccountingRefController.text = m.owned!.assetAccountingRef ?? '';
      _warrantyStartController.text = _toDateOnly(m.owned!.warrantyStart);
      _warrantyEndController.text = _toDateOnly(m.owned!.warrantyEnd);
      _serviceContactController.text = m.owned!.serviceContact ?? '';
    }
    if (m.rented != null) {
      final r = m.rented!;
      _selectedRentedProviderId = r.rentalVendorId;
      _agreementReferenceController.text = r.agreementReference ?? '';
      _agreementStartController.text = _toDateOnly(r.agreementStart);
      _agreementEndController.text = _toDateOnly(r.agreementEnd);
      _rateAmountController.text = r.rateAmount ?? '';
      _rateCurrencyController.text = r.rateCurrency;
      _billingBasis = r.billingBasis ?? MachineBillingBasis.monthly;
      _minBillingQtyController.text = r.minimumBillingQuantity ?? '';
      _minBillingUnitController.text = r.minimumBillingUnit ?? '';
      _overtimeTermsController.text = r.overtimeTerms ?? '';
      _mobilizationChargeController.text = r.mobilizationCharge ?? '';
      _demobilizationChargeController.text = r.demobilizationCharge ?? '';
      _depositAmountController.text = r.depositAmount ?? '';
      _includedOperatingLimitsController.text = r.includedOperatingLimits ?? '';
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
      _selectedProvidedProviderId = p.providingVendorId;
      _selectedProvidedContractorId = p.providingContractorId;
      _authorizationReferenceController.text = p.authorizationReference ?? '';
      _availabilityStartController.text = _toDateOnly(p.availabilityStart);
      _availabilityEndController.text = _toDateOnly(p.availabilityEnd);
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
    _subcategoryController.dispose();
    _descriptionController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _serialController.dispose();
    _registrationNumberController.dispose();
    _engineNumberController.dispose();
    _chassisNumberController.dispose();
    _vendorEquipmentRefController.dispose();
    _capacityValueController.dispose();
    _capacityUnitController.dispose();
    _ratedPowerValueController.dispose();
    _ratedPowerUnitController.dispose();
    _hourMeterController.dispose();
    _odometerController.dispose();
    _readingAtController.dispose();
    _tankCapacityController.dispose();
    _workAreaController.dispose();
    _zoneController.dispose();
    _storageLocationController.dispose();
    _plannedArrivalAtController.dispose();
    _receivedAtController.dispose();
    _receiptReferenceController.dispose();
    _observedDamageController.dispose();
    _conditionRemarksController.dispose();
    _provenanceExplanationController.dispose();
    for (final ctrl in _specControllers.values) {
      ctrl.dispose();
    }
    _purchaseDateController.dispose();
    _supplierIdController.dispose();
    _invoiceNumberController.dispose();
    _purchaseAmountController.dispose();
    _purchaseCurrencyController.dispose();
    _assetAccountingRefController.dispose();
    _warrantyStartController.dispose();
    _warrantyEndController.dispose();
    _serviceContactController.dispose();
    _agreementReferenceController.dispose();
    _agreementStartController.dispose();
    _agreementEndController.dispose();
    _rateAmountController.dispose();
    _rateCurrencyController.dispose();
    _minBillingQtyController.dispose();
    _minBillingUnitController.dispose();
    _overtimeTermsController.dispose();
    _mobilizationChargeController.dispose();
    _demobilizationChargeController.dispose();
    _depositAmountController.dispose();
    _includedOperatingLimitsController.dispose();
    _authorizationReferenceController.dispose();
    _availabilityStartController.dispose();
    _availabilityEndController.dispose();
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
      _readingAtController.text = DateFormat(
        'yyyy-MM-dd HH:mm',
      ).format(_readingAt);
    });
  }

  String _resolvedCategoryId(MachineOnboardingState state) {
    if (state.categories.isNotEmpty) {
      return _selectedCategoryId ?? '';
    }
    return _categoryFallbackController.text.trim();
  }

  String? _opt(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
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
      assetAccountingRef: _opt(_assetAccountingRefController),
      warrantyStart: _opt(_warrantyStartController),
      warrantyEnd: _opt(_warrantyEndController),
      serviceContact: _opt(_serviceContactController),
    );
  }

  MachineRentedTerms? _buildRented() {
    if (_ownershipType != MachineOwnershipType.rented) return null;
    final minQty = _opt(_minBillingQtyController);
    final minUnit = _opt(_minBillingUnitController);
    return MachineRentedTerms(
      rentalVendorId: _selectedRentedProviderId ?? '',
      agreementReference: _opt(_agreementReferenceController),
      agreementStart: _opt(_agreementStartController),
      agreementEnd: _opt(_agreementEndController),
      rateAmount: _opt(_rateAmountController),
      rateCurrency: _opt(_rateCurrencyController) ?? 'INR',
      billingBasis: _billingBasis,
      minimumBillingQuantity: (minQty != null && minUnit != null)
          ? minQty
          : null,
      minimumBillingUnit: (minQty != null && minUnit != null) ? minUnit : null,
      overtimeTerms: _opt(_overtimeTermsController),
      mobilizationCharge: _opt(_mobilizationChargeController),
      demobilizationCharge: _opt(_demobilizationChargeController),
      depositAmount: _opt(_depositAmountController),
      fuelResponsibility: _fuelResponsibility,
      operatorResponsibility: _operatorResponsibility,
      maintenanceResponsibility: _maintenanceResponsibility,
      transportResponsibility: _transportResponsibility,
      includedOperatingLimits: _opt(_includedOperatingLimitsController),
    );
  }

  MachineProvidedTerms? _buildProvided() {
    if (!_ownershipType.isProvided) return null;
    final isClient = _ownershipType == MachineOwnershipType.clientProvided;
    return MachineProvidedTerms(
      providingVendorId: isClient ? _selectedProvidedProviderId : null,
      providingContractorId: isClient ? null : _selectedProvidedContractorId,
      authorizationReference: _opt(_authorizationReferenceController),
      availabilityStart: _opt(_availabilityStartController),
      availabilityEnd: _opt(_availabilityEndController),
      fuelResponsibility: _fuelResponsibility,
      operatorResponsibility: _operatorResponsibility,
      maintenanceResponsibility: _maintenanceResponsibility,
      transportResponsibility: _transportResponsibility,
    );
  }

  String? _resolvedReceivedByLabel() {
    try {
      final user = context.read<AuthBloc>().state.user;
      if (user != null && user.name.isNotEmpty) {
        final code = user.employeeCode;
        return (code != null && code.isNotEmpty)
            ? '${user.name} ($code)'
            : user.name;
      }
    } catch (_) {}
    return _resolvedReceivedByEmployeeId();
  }

  String? _resolvedReceivedByEmployeeId() {
    if (_receivedByEmployeeId != null && _receivedByEmployeeId!.isNotEmpty) {
      return _receivedByEmployeeId;
    }
    try {
      final empId = context.read<AuthBloc>().state.user?.employeeId;
      if (empId != null && empId.isNotEmpty) return empId;
    } catch (_) {}
    return null;
  }

  MachineOptionItem? _selectedCategory(MachineOnboardingState state) {
    final id = _selectedCategoryId;
    if (id == null) return null;
    for (final c in state.categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  void _applyCategoryDefaults(
    MachineOptionItem? category, {
    bool isInitial = false,
  }) {
    final app = category?.applicability;
    if (app != null && (widget.existingMachine == null || !isInitial)) {
      if (app.hasHourMeter != null) {
        _hasHourMeter = app.hasHourMeter!;
      }
      if (app.hasOdometer != null) {
        _hasOdometer = app.hasOdometer!;
      }
      if (app.hasFuelTank == false) {
        _tankCapacityController.clear();
      }
    }
    for (final field
        in category?.descriptorFields ?? const <CategoryDescriptorField>[]) {
      _specControllers.putIfAbsent(field.key, () => TextEditingController());
    }
  }

  Map<String, dynamic>? _buildSpecifications(
    MachineOnboardingState state,
    String categoryId,
  ) {
    final cat = state.categories
        .where((c) => c.id == categoryId)
        .cast<MachineOptionItem?>()
        .firstWhere((_) => true, orElse: () => null);
    if (cat == null || cat.descriptorFields.isEmpty) {
      return null;
    }
    final out = <String, dynamic>{};
    for (final field in cat.descriptorFields) {
      final raw = _specControllers[field.key]?.text.trim() ?? '';
      if (raw.isEmpty) continue;
      if (field.type == 'INTEGER' || field.type == 'INT') {
        out[field.key] = int.tryParse(raw) ?? raw;
      } else if (field.type == 'BOOLEAN' || field.type == 'BOOL') {
        out[field.key] = raw.toLowerCase() == 'true';
      } else {
        out[field.key] = raw;
      }
    }
    return out.isEmpty ? null : out;
  }

  String? _resolvedDepartmentId(MachineOnboardingState state) {
    if (_selectedDepartmentId != null && _selectedDepartmentId!.isNotEmpty) {
      return _selectedDepartmentId;
    }
    if (state.departments.isNotEmpty) {
      return state.departments.first.id;
    }
    try {
      final user = context.read<AuthBloc>().state.user;
      final primary = user?.primaryDepartment;
      if (primary != null &&
          primary.category?.toUpperCase() == 'MACHINERY' &&
          primary.departmentId.isNotEmpty) {
        return primary.departmentId;
      }
      if (user != null) {
        for (final dept in user.departments) {
          if (dept.category?.toUpperCase() == 'MACHINERY' &&
              dept.departmentId.isNotEmpty) {
            return dept.departmentId;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  String? _decimalMoneyValidator(String? v, {bool required = false}) {
    final trimmed = (v ?? '').trim();
    if (trimmed.isEmpty) {
      return required ? 'Required' : null;
    }
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(trimmed)) {
      return 'Max 2 decimals';
    }
    return null;
  }

  bool _validateForSubmit(MachineRecord machine, MachineOnboardingState state) {
    final missing = <String>[];
    if (_manufacturerController.text.trim().isEmpty) {
      missing.add('Manufacturer');
    }
    if (_receivedAtController.text.trim().isEmpty) {
      missing.add('Received Date');
    }
    if (_initialCondition.requiresDamageNote &&
        _observedDamageController.text.trim().isEmpty) {
      missing.add('Observed Damage');
    }
    final app = _selectedCategory(state)?.applicability;
    if (app != null) {
      if (app.hasRegistrationPlate == true &&
          _registrationNumberController.text.trim().isEmpty) {
        missing.add('Registration Number');
      }
      if (app.hasEngine == true &&
          _engineNumberController.text.trim().isEmpty) {
        missing.add('Engine Number');
      }
      if (app.hasChassis == true &&
          _chassisNumberController.text.trim().isEmpty) {
        missing.add('Chassis Number');
      }
      if (app.hasHourMeter == true &&
          (!_hasHourMeter || _hourMeterController.text.trim().isEmpty)) {
        missing.add('Initial Hour Meter Reading');
      }
      if (app.hasOdometer == true &&
          (!_hasOdometer || _odometerController.text.trim().isEmpty)) {
        missing.add('Initial Odometer Reading');
      }
      final usesFuel =
          _energyType == MachineEnergyType.diesel ||
          _energyType == MachineEnergyType.petrol ||
          _energyType == MachineEnergyType.cng ||
          _energyType == MachineEnergyType.hybrid;
      if (app.hasFuelTank == true &&
          usesFuel &&
          _tankCapacityController.text.trim().isEmpty) {
        missing.add('Tank Capacity (L)');
      }
    }
    if (machine.photos.isEmpty) {
      missing.add('At least 1 photo');
    } else if (!machine.photos.any((p) => p.isPrimary)) {
      missing.add('Primary photo');
    }
    if (missing.isNotEmpty) {
      debugPrint(
        '[SubmitValidation][${_ownershipType.apiValue}] '
        'missing=${missing.join(', ')}',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Required for submission: ${missing.join(', ')}'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return false;
    }
    return true;
  }

  void _saveDraft(MachineOnboardingState state) {
    final isValid = _formKey.currentState!.validate();
    final departmentId = _resolvedDepartmentId(state);
    final categoryId = _resolvedCategoryId(state);
    debugPrint(
      '[SaveDraft][${_ownershipType.apiValue}] valid=$isValid '
      'departmentId=$departmentId siteId=$_selectedSiteId '
      'categoryId=$categoryId',
    );
    if (!isValid) {
      debugPrint(
        '[SaveDraft][${_ownershipType.apiValue}][VALIDATION_ERROR] '
        'Form validation failed. Check highlighted fields.',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted validation errors.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }
    if (departmentId == null ||
        departmentId.isEmpty ||
        _selectedSiteId == null ||
        categoryId.isEmpty) {
      debugPrint(
        '[SaveDraft][${_ownershipType.apiValue}][VALIDATION_ERROR] '
        'Missing required scope: departmentId=$departmentId '
        'siteId=$_selectedSiteId categoryId=$categoryId',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Department, Site, and Category are required.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    final existing = state.machine ?? widget.existingMachine;
    final year = int.tryParse(_yearController.text.trim());
    final hasHourMeterForType =
        _ownershipType != MachineOwnershipType.subcontractorProvided &&
        _hasHourMeter;
    final hasOdometerForType =
        _ownershipType != MachineOwnershipType.rented && _hasOdometer;
    final hasTank =
        _energyType != MachineEnergyType.none &&
        _energyType != MachineEnergyType.manual;
    final hasReading = hasHourMeterForType || hasOdometerForType;
    final readingAtIso = hasReading
        ? _readingAt.toUtc().toIso8601String()
        : null;
    final isCompanyOwned = _ownershipType == MachineOwnershipType.companyOwned;
    final hasRegistration =
        isCompanyOwned ||
        _ownershipType == MachineOwnershipType.subcontractorProvided;
    final hasVendorEqRef =
        isCompanyOwned || _ownershipType == MachineOwnershipType.rented;
    final hasReceiptReference =
        _ownershipType != MachineOwnershipType.subcontractorProvided;
    final hasConditionRemarks = _ownershipType == MachineOwnershipType.rented;
    final capVal = isCompanyOwned ? _opt(_capacityValueController) : null;
    final capUnit = isCompanyOwned ? _opt(_capacityUnitController) : null;
    final powVal = isCompanyOwned ? _opt(_ratedPowerValueController) : null;
    final powUnit = isCompanyOwned ? _opt(_ratedPowerUnitController) : null;
    final specs = isCompanyOwned
        ? _buildSpecifications(state, categoryId)
        : null;
    final receivedByEmployeeId = _resolvedReceivedByEmployeeId();

    if (existing == null) {
      final payload = CreateMachinePayload(
        idempotencyKey: _idempotencyKey,
        departmentId: departmentId,
        siteId: _selectedSiteId!,
        categoryId: categoryId,
        ownershipType: _ownershipType,
        name: _nameController.text.trim(),
        subcategory: isCompanyOwned ? _opt(_subcategoryController) : null,
        description: isCompanyOwned ? _opt(_descriptionController) : null,
        manufacturer: _manufacturerController.text.trim(),
        model: _modelController.text.trim(),
        manufacturingYear: year,
        serialNumber: _serialController.text.trim(),
        registrationNumber: hasRegistration
            ? _opt(_registrationNumberController)
            : null,
        engineNumber: isCompanyOwned ? _opt(_engineNumberController) : null,
        chassisNumber: isCompanyOwned ? _opt(_chassisNumberController) : null,
        vendorEquipmentRef: hasVendorEqRef
            ? _opt(_vendorEquipmentRefController)
            : null,
        specifications: specs,
        capacityValue: (capVal != null && capUnit != null) ? capVal : null,
        capacityUnit: (capVal != null && capUnit != null) ? capUnit : null,
        ratedPowerValue: (powVal != null && powUnit != null) ? powVal : null,
        ratedPowerUnit: (powVal != null && powUnit != null) ? powUnit : null,
        energyType: _energyType,
        hasHourMeter: hasHourMeterForType,
        hasOdometer: hasOdometerForType,
        initialHourMeterReading: hasHourMeterForType
            ? _hourMeterController.text.trim()
            : null,
        initialOdometerReading: hasOdometerForType
            ? _odometerController.text.trim()
            : null,
        readingAt: readingAtIso,
        tankCapacityLitres: hasTank ? _opt(_tankCapacityController) : null,
        workArea: isCompanyOwned ? _opt(_workAreaController) : null,
        zone: isCompanyOwned ? _opt(_zoneController) : null,
        storageLocation: isCompanyOwned
            ? _opt(_storageLocationController)
            : null,
        plannedArrivalAt: isCompanyOwned
            ? _opt(_plannedArrivalAtController)
            : null,
        receivedAt: _receivedAtController.text.trim(),
        receiptSource: _receiptSource,
        receiptReference: hasReceiptReference
            ? _opt(_receiptReferenceController)
            : null,
        initialCondition: _initialCondition,
        observedDamage: _initialCondition.requiresDamageNote
            ? _opt(_observedDamageController)
            : null,
        conditionRemarks: hasConditionRemarks
            ? _opt(_conditionRemarksController)
            : null,
        receivedByEmployeeId: receivedByEmployeeId,
        provenanceExplanation: null,
        owned: _buildOwned(),
        rented: _buildRented(),
        provided: _buildProvided(),
      );
      debugPrint(
        '[SaveDraft][CREATE][${_ownershipType.apiValue}] '
        '${jsonEncode(payload.toJson())}',
      );
      _bloc.add(CreateMachineDraftRequested(payload));
    } else {
      final payload = UpdateMachinePayload(
        expectedVersion: existing.version,
        departmentId: departmentId,
        siteId: _selectedSiteId,
        categoryId: categoryId,
        ownershipType: _ownershipType,
        name: _nameController.text.trim(),
        subcategory: isCompanyOwned ? _opt(_subcategoryController) : null,
        description: isCompanyOwned ? _opt(_descriptionController) : null,
        manufacturer: _manufacturerController.text.trim(),
        model: _modelController.text.trim(),
        manufacturingYear: year,
        serialNumber: _serialController.text.trim(),
        registrationNumber: hasRegistration
            ? _opt(_registrationNumberController)
            : null,
        engineNumber: isCompanyOwned ? _opt(_engineNumberController) : null,
        chassisNumber: isCompanyOwned ? _opt(_chassisNumberController) : null,
        vendorEquipmentRef: hasVendorEqRef
            ? _opt(_vendorEquipmentRefController)
            : null,
        specifications: specs,
        capacityValue: (capVal != null && capUnit != null) ? capVal : null,
        capacityUnit: (capVal != null && capUnit != null) ? capUnit : null,
        ratedPowerValue: (powVal != null && powUnit != null) ? powVal : null,
        ratedPowerUnit: (powVal != null && powUnit != null) ? powUnit : null,
        energyType: _energyType,
        hasHourMeter: hasHourMeterForType,
        hasOdometer: hasOdometerForType,
        initialHourMeterReading: hasHourMeterForType
            ? _hourMeterController.text.trim()
            : null,
        initialOdometerReading: hasOdometerForType
            ? _odometerController.text.trim()
            : null,
        readingAt: readingAtIso,
        tankCapacityLitres: hasTank ? _opt(_tankCapacityController) : null,
        workArea: isCompanyOwned ? _opt(_workAreaController) : null,
        zone: isCompanyOwned ? _opt(_zoneController) : null,
        storageLocation: isCompanyOwned
            ? _opt(_storageLocationController)
            : null,
        plannedArrivalAt: isCompanyOwned
            ? _opt(_plannedArrivalAtController)
            : null,
        receivedAt: _receivedAtController.text.trim(),
        receiptSource: _receiptSource,
        receiptReference: hasReceiptReference
            ? _opt(_receiptReferenceController)
            : null,
        initialCondition: _initialCondition,
        observedDamage: _initialCondition.requiresDamageNote
            ? _opt(_observedDamageController)
            : null,
        conditionRemarks: hasConditionRemarks
            ? _opt(_conditionRemarksController)
            : null,
        receivedByEmployeeId: receivedByEmployeeId,
        provenanceExplanation: null,
        owned: _buildOwned(),
        rented: _buildRented(),
        provided: _buildProvided(),
      );
      debugPrint(
        '[SaveDraft][UPDATE:${existing.id}][${_ownershipType.apiValue}] '
        '${jsonEncode(payload.toJson())}',
      );
      _bloc.add(UpdateMachineDraftRequested(existing.id, payload));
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
        SnackBar(content: Text(loadError!), backgroundColor: AppPalette.danger),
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

    final confirmed = await AppBottomSheet.showContent<bool>(
      context,
      title: 'Attach Document',
      icon: Icons.attach_file_rounded,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final selectedType = docTypes.firstWhere(
            (t) => t.id == selectedTypeId,
            orElse: () => docTypes.first,
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => AppBottomSheet.pop<bool>(ctx, false),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (selectedType.requiresExpiry &&
                            expiryDateCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Expiry Date is required for this document type.',
                              ),
                              backgroundColor: AppPalette.danger,
                            ),
                          );
                          return;
                        }
                        AppBottomSheet.pop<bool>(ctx, true);
                      },
                      child: const Text('Select File & Upload'),
                    ),
                  ),
                ],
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
                  !state.departments.any(
                    (d) => d.id == _selectedDepartmentId,
                  ))) {
            _selectedDepartmentId = state.departments.first.id;
          }
          if (_selectedCategoryId == null && state.categories.isNotEmpty) {
            _selectedCategoryId = state.categories.first.id;
            _applyCategoryDefaults(state.categories.first, isInitial: true);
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
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
              centerTitle: true,
            ),
            body: state.isLoadingLookups && state.sites.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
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
                            initialValue:
                                state.categories.any(
                                  (c) => c.id == _selectedCategoryId,
                                )
                                ? _selectedCategoryId
                                : null,
                            decoration: const InputDecoration(
                              labelText: 'Machinery Category *',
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
                            onChanged: (v) {
                              setState(() {
                                _selectedCategoryId = v;
                                _applyCategoryDefaults(
                                  _selectedCategory(state),
                                );
                              });
                            },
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
                        DropdownButtonFormField<MachineOwnershipType>(
                          isExpanded: true,
                          initialValue: _ownershipType,
                          decoration: const InputDecoration(
                            labelText: 'Ownership Type *',
                            border: OutlineInputBorder(),
                          ),
                          items: MachineOwnershipType.values
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(t.label),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _ownershipType = val;
                                if (activeMachine == null) {
                                  switch (val) {
                                    case MachineOwnershipType.companyOwned:
                                      _receiptSource =
                                          MachineReceiptSource.purchase;
                                      _hasHourMeter = true;
                                      _hasOdometer = false;
                                      break;
                                    case MachineOwnershipType.rented:
                                      _receiptSource =
                                          MachineReceiptSource.rentalStart;
                                      _hasHourMeter = true;
                                      _hasOdometer = false;
                                      break;
                                    case MachineOwnershipType.clientProvided:
                                      _receiptSource =
                                          MachineReceiptSource.clientHandover;
                                      _hasHourMeter = true;
                                      _hasOdometer = true;
                                      break;
                                    case MachineOwnershipType
                                        .subcontractorProvided:
                                      _receiptSource =
                                          MachineReceiptSource.clientHandover;
                                      _hasHourMeter = false;
                                      _hasOdometer = true;
                                      break;
                                  }
                                }
                              });
                              _bloc.add(
                                LoadProvidersForOwnershipRequested(val),
                              );
                            }
                          },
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
                        if (_ownershipType ==
                            MachineOwnershipType.companyOwned) ...[
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: _subcategoryController,
                            labelText: 'Subcategory',
                            hintText: 'e.g. crawler_excavator',
                          ),
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: _descriptionController,
                            labelText: 'Description',
                            maxLines: 2,
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _manufacturerController,
                                labelText: 'Manufacturer',
                                hintText: 'e.g. Caterpillar',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AppTextField(
                                controller: _modelController,
                                labelText: 'Model',
                                hintText: 'e.g. 320D',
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
                                labelText: 'Manufacturing Year',
                                hintText: '2019',
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final trimmed = (v ?? '').trim();
                                  if (trimmed.isEmpty) return null;
                                  final yr = int.tryParse(trimmed);
                                  if (yr == null ||
                                      yr < 1900 ||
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
                                labelText: 'Serial Number',
                              ),
                            ),
                          ],
                        ),
                        if (_ownershipType ==
                            MachineOwnershipType.companyOwned) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _registrationNumberController,
                                  labelText: 'Registration No.',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppTextField(
                                  controller: _engineNumberController,
                                  labelText: 'Engine No.',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _chassisNumberController,
                                  labelText: 'Chassis No.',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppTextField(
                                  controller: _vendorEquipmentRefController,
                                  labelText: 'Vendor Equipment Ref',
                                ),
                              ),
                            ],
                          ),
                        ] else if (_ownershipType ==
                            MachineOwnershipType.rented) ...[
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: _vendorEquipmentRefController,
                            labelText: 'Vendor Equipment Ref',
                          ),
                        ] else if (_ownershipType ==
                            MachineOwnershipType.subcontractorProvided) ...[
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: _registrationNumberController,
                            labelText: 'Registration No.',
                          ),
                        ],
                        const SizedBox(height: 18),
                        const AppSectionHeader(
                          title: 'Technical & Receipt',
                          badge: 'Step 2',
                        ),
                        if (_ownershipType ==
                            MachineOwnershipType.companyOwned) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _capacityValueController,
                                  labelText: 'Capacity Value',
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    final hasUnit = _capacityUnitController.text
                                        .trim()
                                        .isNotEmpty;
                                    if (hasUnit &&
                                        (v == null || v.trim().isEmpty)) {
                                      return 'Value required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final cat = _selectedCategory(state);
                                    final baseUnits =
                                        (cat != null &&
                                                cat.capacityUnits.isNotEmpty)
                                            ? cat.capacityUnits
                                            : kStandardMachineryUnits;
                                    final current =
                                        _capacityUnitController.text.trim();
                                    final options = <String>{
                                      ...baseUnits,
                                      if (current.isNotEmpty) current,
                                    }.toList();
                                    return DropdownButtonFormField<String?>(
                                      isExpanded: true,
                                      initialValue: current.isNotEmpty
                                          ? current
                                          : null,
                                      decoration: const InputDecoration(
                                        labelText: 'Capacity Unit',
                                        border: OutlineInputBorder(),
                                      ),
                                      items: [
                                        const DropdownMenuItem<String?>(
                                          value: null,
                                          child: Text('None'),
                                        ),
                                        ...options.map(
                                          (u) => DropdownMenuItem<String?>(
                                            value: u,
                                            child: Text(
                                              u,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ],
                                      onChanged: (v) {
                                        setState(() {
                                          _capacityUnitController.text =
                                              v ?? '';
                                        });
                                      },
                                      validator: (v) {
                                        final hasVal = _capacityValueController
                                            .text
                                            .trim()
                                            .isNotEmpty;
                                        if (hasVal &&
                                            (v == null || v.trim().isEmpty)) {
                                          return 'Unit required';
                                        }
                                        return null;
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _ratedPowerValueController,
                                  labelText: 'Rated Power Value',
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    final hasUnit = _ratedPowerUnitController
                                        .text
                                        .trim()
                                        .isNotEmpty;
                                    if (hasUnit &&
                                        (v == null || v.trim().isEmpty)) {
                                      return 'Value required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final cat = _selectedCategory(state);
                                    final baseUnits =
                                        (cat != null &&
                                                cat.powerUnits.isNotEmpty)
                                            ? cat.powerUnits
                                            : kStandardMachineryUnits;
                                    final current =
                                        _ratedPowerUnitController.text.trim();
                                    final options = <String>{
                                      ...baseUnits,
                                      if (current.isNotEmpty) current,
                                    }.toList();
                                    return DropdownButtonFormField<String?>(
                                      isExpanded: true,
                                      initialValue: current.isNotEmpty
                                          ? current
                                          : null,
                                      decoration: const InputDecoration(
                                        labelText: 'Rated Power Unit',
                                        border: OutlineInputBorder(),
                                      ),
                                      items: [
                                        const DropdownMenuItem<String?>(
                                          value: null,
                                          child: Text('None'),
                                        ),
                                        ...options.map(
                                          (u) => DropdownMenuItem<String?>(
                                            value: u,
                                            child: Text(
                                              u,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ],
                                      onChanged: (v) {
                                        setState(() {
                                          _ratedPowerUnitController.text =
                                              v ?? '';
                                        });
                                      },
                                      validator: (v) {
                                        final hasVal =
                                            _ratedPowerValueController.text
                                                .trim()
                                                .isNotEmpty;
                                        if (hasVal &&
                                            (v == null || v.trim().isEmpty)) {
                                          return 'Unit required';
                                        }
                                        return null;
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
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
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() {
                                      _energyType = v;
                                      if (v == MachineEnergyType.none ||
                                          v == MachineEnergyType.manual) {
                                        _tankCapacityController.clear();
                                      }
                                    });
                                  }
                                },
                              ),
                            ),
                            if (_energyType != MachineEnergyType.none &&
                                _energyType != MachineEnergyType.manual &&
                                (_selectedCategory(
                                      state,
                                    )?.applicability?.hasFuelTank !=
                                    false)) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppTextField(
                                  controller: _tankCapacityController,
                                  labelText: 'Tank Capacity (L)',
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (_ownershipType !=
                                MachineOwnershipType.subcontractorProvided)
                              Expanded(
                                child: SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Hour Meter'),
                                  value: _hasHourMeter,
                                  onChanged: (v) =>
                                      setState(() => _hasHourMeter = v),
                                ),
                              ),
                            if (_ownershipType != MachineOwnershipType.rented)
                              Expanded(
                                child: SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Odometer'),
                                  value: _hasOdometer,
                                  onChanged: (v) =>
                                      setState(() => _hasOdometer = v),
                                ),
                              ),
                          ],
                        ),
                        if (_ownershipType !=
                                MachineOwnershipType.subcontractorProvided &&
                            _hasHourMeter) ...[
                          AppTextField(
                            controller: _hourMeterController,
                            labelText: 'Initial Hour Meter Reading *',
                            hintText: '1250.5',
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                                _ownershipType !=
                                        MachineOwnershipType
                                            .subcontractorProvided &&
                                    _hasHourMeter &&
                                    (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (_ownershipType != MachineOwnershipType.rented &&
                            _hasOdometer) ...[
                          AppTextField(
                            controller: _odometerController,
                            labelText: 'Initial Odometer Reading *',
                            hintText: '42000',
                            keyboardType: TextInputType.number,
                            validator: (v) =>
                                _ownershipType != MachineOwnershipType.rented &&
                                    _hasOdometer &&
                                    (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                          const SizedBox(height: 10),
                        ],
                        if ((_ownershipType !=
                                    MachineOwnershipType
                                        .subcontractorProvided &&
                                _hasHourMeter) ||
                            (_ownershipType != MachineOwnershipType.rented &&
                                _hasOdometer)) ...[
                          InkWell(
                            onTap: _pickReadingDateTime,
                            child: AbsorbPointer(
                              child: AppTextField(
                                controller: _readingAtController,
                                labelText: 'Meter Reading At *',
                                readOnly: true,
                                validator: (v) =>
                                    (_hasHourMeter || _hasOdometer) &&
                                        (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                            ),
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
                                    labelText: 'Received Date',
                                    readOnly: true,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child:
                                  DropdownButtonFormField<MachineReceiptSource>(
                                    isExpanded: true,
                                    initialValue: _receiptSource,
                                    decoration: const InputDecoration(
                                      labelText: 'Receipt Source *',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: MachineReceiptSource.values
                                        .map(
                                          (e) => DropdownMenuItem(
                                            value: e,
                                            child: Text(e.label),
                                          ),
                                        )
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
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _initialCondition = v);
                            }
                          },
                        ),
                        if (_initialCondition.requiresDamageNote) ...[
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: _observedDamageController,
                            labelText: 'Observed Damage *',
                            maxLines: 2,
                            validator: (v) =>
                                _initialCondition.requiresDamageNote &&
                                    (v == null || v.trim().isEmpty)
                                ? 'Required for Poor/Damaged condition'
                                : null,
                          ),
                        ],
                        if (_ownershipType == MachineOwnershipType.rented) ...[
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: _conditionRemarksController,
                            labelText: 'Condition Remarks',
                          ),
                        ],
                        if (_ownershipType ==
                            MachineOwnershipType.companyOwned) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () => _pickDate(
                                    _plannedArrivalAtController,
                                    allowFuture: true,
                                  ),
                                  child: AbsorbPointer(
                                    child: AppTextField(
                                      controller: _plannedArrivalAtController,
                                      labelText: 'Planned Arrival Date',
                                      readOnly: true,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppTextField(
                                  controller: _receiptReferenceController,
                                  labelText: 'Receipt Reference',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _workAreaController,
                                  labelText: 'Work Area',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppTextField(
                                  controller: _zoneController,
                                  labelText: 'Zone',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppTextField(
                                  controller: _storageLocationController,
                                  labelText: 'Storage Location',
                                ),
                              ),
                            ],
                          ),
                        ] else if (_ownershipType !=
                            MachineOwnershipType.subcontractorProvided) ...[
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: _receiptReferenceController,
                            labelText: 'Receipt Reference',
                          ),
                        ],
                        if (_resolvedReceivedByLabel() != null) ...[
                          const SizedBox(height: 10),
                          TextFormField(
                            initialValue: _resolvedReceivedByLabel(),
                            readOnly: true,
                            decoration: const InputDecoration(
                              labelText: 'Received By Employee',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                        if (_ownershipType ==
                                MachineOwnershipType.companyOwned &&
                            (_selectedCategory(
                                  state,
                                )?.descriptorFields.isNotEmpty ??
                                false)) ...[
                          const SizedBox(height: 12),
                          ..._selectedCategory(state)!.descriptorFields.map((
                            field,
                          ) {
                            final ctrl = _specControllers.putIfAbsent(
                              field.key,
                              () => TextEditingController(),
                            );
                            final label = field.required
                                ? '${field.label} *'
                                : field.label;
                            if (field.options.isNotEmpty) {
                              final current = ctrl.text.trim();
                              final initial = field.options.contains(current)
                                  ? current
                                  : null;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: initial,
                                  decoration: InputDecoration(
                                    labelText: label,
                                    border: const OutlineInputBorder(),
                                  ),
                                  items: field.options
                                      .map(
                                        (opt) => DropdownMenuItem(
                                          value: opt,
                                          child: Text(opt),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => ctrl.text = v);
                                    }
                                  },
                                  validator: field.required
                                      ? (v) => (v == null || v.trim().isEmpty)
                                            ? 'Required'
                                            : null
                                      : null,
                                ),
                              );
                            }
                            if (field.type == 'BOOLEAN' ||
                                field.type == 'BOOL') {
                              final current = ctrl.text.trim().toLowerCase();
                              final initial =
                                  current == 'true' || current == 'false'
                                  ? current
                                  : null;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: initial,
                                  decoration: InputDecoration(
                                    labelText: label,
                                    border: const OutlineInputBorder(),
                                  ),
                                  items: const ['true', 'false']
                                      .map(
                                        (opt) => DropdownMenuItem(
                                          value: opt,
                                          child: Text(
                                            opt == 'true' ? 'Yes' : 'No',
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => ctrl.text = v);
                                    }
                                  },
                                  validator: field.required
                                      ? (v) => (v == null || v.trim().isEmpty)
                                            ? 'Required'
                                            : null
                                      : null,
                                ),
                              );
                            }
                            final isNumeric =
                                field.type == 'DECIMAL' ||
                                field.type == 'NUMBER' ||
                                field.type == 'INTEGER' ||
                                field.type == 'INT';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: AppTextField(
                                controller: ctrl,
                                labelText: label,
                                keyboardType: isNumeric
                                    ? TextInputType.number
                                    : TextInputType.text,
                                validator: field.required
                                    ? (v) => (v == null || v.trim().isEmpty)
                                          ? 'Required'
                                          : null
                                    : null,
                              ),
                            );
                          }),
                        ],
                        const SizedBox(height: 18),
                        AppSectionHeader(
                          title: 'Ownership & Terms',
                          badge: _ownershipType.label,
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
                                onPressed: isBusy
                                    ? null
                                    : () => _saveDraft(state),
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
                                          final formValid = _formKey
                                              .currentState!
                                              .validate();
                                          if (!formValid) {
                                            debugPrint(
                                              '[Submit][${_ownershipType.apiValue}][VALIDATION_ERROR] '
                                              'Form validation failed.',
                                            );
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Please fix the highlighted validation errors.',
                                                ),
                                                backgroundColor:
                                                    AppPalette.danger,
                                              ),
                                            );
                                            return;
                                          }
                                          if (!_validateForSubmit(
                                            activeMachine,
                                            state,
                                          )) {
                                            return;
                                          }
                                          debugPrint(
                                            '[Submit][${_ownershipType.apiValue}] '
                                            'machineId=${activeMachine.id} '
                                            'expectedVersion=${activeMachine.version}',
                                          );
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
    MachineryProviderRole requiredRole,
  ) {
    final matching = all.where((p) => p.roles.contains(requiredRole)).toList();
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
    final validValue = items.any((p) => p.id == selectedId) ? selectedId : null;
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: validValue,
      hint: Text(
        isLoading
            ? 'Loading...'
            : (items.isEmpty ? 'No eligible provider' : 'Select'),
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
      final suppliers = _providersForRole(
        state.providers,
        MachineryProviderRole.supplier,
      );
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
                flex: 2,
                child: AppTextField(
                  controller: _purchaseAmountController,
                  labelText: 'Purchase Amount *',
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      _ownershipType == MachineOwnershipType.companyOwned
                      ? _decimalMoneyValidator(v, required: true)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: AppTextField(
                  controller: _purchaseCurrencyController,
                  labelText: 'Currency',
                  readOnly: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _assetAccountingRefController,
                  labelText: 'Asset Accounting Ref',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  controller: _serviceContactController,
                  labelText: 'Service Contact',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(_warrantyStartController),
                  child: AbsorbPointer(
                    child: AppTextField(
                      controller: _warrantyStartController,
                      labelText: 'Warranty Start',
                      readOnly: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () =>
                      _pickDate(_warrantyEndController, allowFuture: true),
                  child: AbsorbPointer(
                    child: AppTextField(
                      controller: _warrantyEndController,
                      labelText: 'Warranty End',
                      readOnly: true,
                      validator: (v) {
                        final endRaw = (v ?? '').trim();
                        final startRaw = _warrantyStartController.text.trim();
                        if (endRaw.isNotEmpty && startRaw.isNotEmpty) {
                          final end = DateTime.tryParse(endRaw);
                          final start = DateTime.tryParse(startRaw);
                          if (end != null &&
                              start != null &&
                              end.isBefore(start)) {
                            return 'Must be >= Start';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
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
                      .map(
                        (b) => DropdownMenuItem(value: b, child: Text(b.label)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _billingBasis = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppTextField(
                  controller: _agreementReferenceController,
                  labelText: 'Agreement Reference',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: AppTextField(
                  controller: _rateAmountController,
                  labelText: 'Rate Amount',
                  keyboardType: TextInputType.number,
                  validator: (v) => _decimalMoneyValidator(v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: AppTextField(
                  controller: _rateCurrencyController,
                  labelText: 'Currency',
                  readOnly: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _pickDate(_agreementStartController),
                  child: AbsorbPointer(
                    child: AppTextField(
                      controller: _agreementStartController,
                      labelText: 'Agreement Start',
                      readOnly: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () =>
                      _pickDate(_agreementEndController, allowFuture: true),
                  child: AbsorbPointer(
                    child: AppTextField(
                      controller: _agreementEndController,
                      labelText: 'Agreement End',
                      readOnly: true,
                      validator: (v) {
                        final endRaw = (v ?? '').trim();
                        final startRaw = _agreementStartController.text.trim();
                        if (endRaw.isNotEmpty && startRaw.isNotEmpty) {
                          final end = DateTime.tryParse(endRaw);
                          final start = DateTime.tryParse(startRaw);
                          if (end != null &&
                              start != null &&
                              !end.isAfter(start)) {
                            return 'Must be > Start';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _minBillingQtyController,
                  labelText: 'Min Billing Qty',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final hasUnit = _minBillingUnitController.text
                        .trim()
                        .isNotEmpty;
                    if (hasUnit && (v == null || v.trim().isEmpty)) {
                      return 'Qty required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  controller: _minBillingUnitController,
                  labelText: 'Min Billing Unit',
                  hintText: 'e.g. HOURS, DAYS',
                  validator: (v) {
                    final hasQty = _minBillingQtyController.text
                        .trim()
                        .isNotEmpty;
                    if (hasQty && (v == null || v.trim().isEmpty)) {
                      return 'Unit required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _mobilizationChargeController,
                  labelText: 'Mobilization Charge',
                  keyboardType: TextInputType.number,
                  validator: (v) => _decimalMoneyValidator(v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  controller: _demobilizationChargeController,
                  labelText: 'Demobilization Charge',
                  keyboardType: TextInputType.number,
                  validator: (v) => _decimalMoneyValidator(v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _depositAmountController,
                  labelText: 'Deposit Amount',
                  keyboardType: TextInputType.number,
                  validator: (v) => _decimalMoneyValidator(v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  controller: _overtimeTermsController,
                  labelText: 'Overtime Terms',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: _includedOperatingLimitsController,
            labelText: 'Included Operating Limits',
          ),
          const SizedBox(height: 10),
          _buildResponsibilityPickers(),
        ],
      );
    }

    final isClient = _ownershipType == MachineOwnershipType.clientProvided;
    final matchingProvided = state.providers
        .where(
          (p) =>
              p.roles.contains(MachineryProviderRole.client) ||
              p.roles.contains(MachineryProviderRole.otherProvider),
        )
        .toList();
    final providedVendors = matchingProvided.isNotEmpty
        ? matchingProvided
        : state.providers;
    final withContractor = state.providers
        .where((p) => p.contractorId != null && p.contractorId!.isNotEmpty)
        .toList();
    final subconProviders = withContractor.isNotEmpty
        ? withContractor
        : state.providers;
    return Column(
      children: [
        if (isClient)
          _buildProviderDropdown(
            label: 'Providing Client / Vendor *',
            items: providedVendors,
            selectedId: _selectedProvidedProviderId,
            onChanged: (v) => setState(() => _selectedProvidedProviderId = v),
            isRequired: isClient,
            isLoading: state.isLoadingLookups,
          )
        else
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue:
                subconProviders.any(
                  (p) =>
                      (p.contractorId ?? p.id) == _selectedProvidedContractorId,
                )
                ? _selectedProvidedContractorId
                : null,
            decoration: InputDecoration(
              labelText: 'Providing Contractor *',
              border: const OutlineInputBorder(),
              hintText: state.isLoadingLookups
                  ? 'Loading...'
                  : (subconProviders.isEmpty
                        ? 'No eligible contractor provider'
                        : 'Select subcontractor'),
            ),
            items: subconProviders
                .map(
                  (p) => DropdownMenuItem(
                    value: p.contractorId ?? p.id,
                    child: Text(
                      p.code.isNotEmpty ? '${p.name} (${p.code})' : p.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: subconProviders.isEmpty
                ? null
                : (v) => setState(() => _selectedProvidedContractorId = v),
            validator: !isClient && _ownershipType.isProvided
                ? (v) => (v == null || v.isEmpty) ? 'Required' : null
                : null,
          ),
        const SizedBox(height: 10),
        AppTextField(
          controller: _authorizationReferenceController,
          labelText: 'Authorization Reference',
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _pickDate(_availabilityStartController),
                child: AbsorbPointer(
                  child: AppTextField(
                    controller: _availabilityStartController,
                    labelText: 'Availability Start',
                    readOnly: true,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () =>
                    _pickDate(_availabilityEndController, allowFuture: true),
                child: AbsorbPointer(
                  child: AppTextField(
                    controller: _availabilityEndController,
                    labelText: 'Availability End',
                    readOnly: true,
                    validator: (v) {
                      final endRaw = (v ?? '').trim();
                      final startRaw = _availabilityStartController.text.trim();
                      if (endRaw.isNotEmpty && startRaw.isNotEmpty) {
                        final end = DateTime.tryParse(endRaw);
                        final start = DateTime.tryParse(startRaw);
                        if (end != null &&
                            start != null &&
                            end.isBefore(start)) {
                          return 'Must be >= Start';
                        }
                      }
                      return null;
                    },
                  ),
                ),
              ),
            ),
          ],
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
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'PRIMARY',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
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
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Primary',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                              ),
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
            label: Text('Attach Typed Document (${machine.documents.length})'),
          ),
        ),
        if (machine.documents.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...machine.documents.map(
            (doc) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                leading: Icon(
                  doc.isPdf
                      ? Icons.picture_as_pdf_outlined
                      : Icons.description_outlined,
                  size: 22,
                ),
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
                trailing: IconButton(
                  tooltip: doc.accessCleared == false
                      ? 'Access restricted'
                      : 'Preview document',
                  icon: Icon(
                    doc.accessCleared == false
                        ? Icons.lock_outline_rounded
                        : Icons.visibility_outlined,
                    color:
                        (doc.accessCleared != false &&
                            doc.url != null &&
                            doc.url!.isNotEmpty)
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                  ),
                  onPressed: () => openMachineDocumentPreview(
                    context,
                    machineId: machine.id,
                    siteId: machine.siteId,
                    doc: doc,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
