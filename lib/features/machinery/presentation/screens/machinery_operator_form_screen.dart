import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_validators.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:uuid/uuid.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

class MachineryOperatorFormScreen extends StatefulWidget {
  final MachineryOperatorRecord? existingOperator;
  final String? initialSiteId;

  const MachineryOperatorFormScreen({
    super.key,
    this.existingOperator,
    this.initialSiteId,
  });

  @override
  State<MachineryOperatorFormScreen> createState() =>
      _MachineryOperatorFormScreenState();
}

class _MachineryOperatorFormScreenState
    extends State<MachineryOperatorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _uuid = const Uuid();
  late String _idempotencyKey;
  int _currentStep = 0;

  // Managed fields
  final _displayNameController = TextEditingController();
  final _designationController = TextEditingController();
  final _tradeCategoryController = TextEditingController();
  final _joiningDateController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _engStartController = TextEditingController();
  final _engEndController = TextEditingController();
  final _remarksController = TextEditingController();

  // Optional document
  String _documentType = 'OPERATOR_LICENSE';
  final _docTitleController = TextEditingController();
  final _licenseNoController = TextEditingController();
  final _licenseAuthorityController = TextEditingController();
  final _licenseIssueController = TextEditingController();
  final _licenseExpiryController = TextEditingController();
  String? _licenseDocumentId;
  String? _licenseFileName;
  String? _licenseLocalPath;
  String? _licenseUrl;
  String? _licenseContentType;

  static const List<(String, String)> _kOperatorDocTypes = [
    ('OPERATOR_LICENSE', 'Operator Licence'),
    ('DRIVING_LICENSE', 'Driving Licence'),
    ('AADHAAR', 'Aadhaar'),
    ('PAN', 'PAN'),
    ('VOTER_ID', 'Voter ID'),
    ('PASSPORT', 'Passport'),
    ('TRADE_CERTIFICATE', 'Trade Certificate'),
    ('ACADEMIC_CERTIFICATE', 'Academic Certificate'),
    ('FITNESS_CERTIFICATE', 'Fitness Certificate'),
    ('POLICE_VERIFICATION', 'Police Verification'),
    ('EMPLOYMENT_CONTRACT', 'Employment Contract'),
    ('BANK_DETAILS', 'Bank Details'),
    ('OTHER', 'Other'),
  ];

  // Shared / Profile fields
  final _dobController = TextEditingController();
  final _currentAddrController = TextEditingController();
  final _permanentAddrController = TextEditingController();
  final _expStartController = TextEditingController();
  final _notesController = TextEditingController();

  OperatorEngagementType _engagementType = OperatorEngagementType.dailyWage;
  OperatorSourceKind _sourceKind = OperatorSourceKind.independentHire;

  bool _loadingOptions = true;
  bool _uploadingPhoto = false;
  bool _uploadingLicense = false;
  bool _submitting = false;
  String? _error;

  List<MachineOptionItem> _sites = const [];
  List<MachineOptionItem> _contractors = const [];

  String? _selectedSiteId;
  String? _managingDepartmentId;
  String? _selectedContractorId;

  String? _profilePhotoDocumentId;
  String? _uploadedFileName;
  String? _profilePhotoLocalPath;
  String? _profilePhotoUrl;

  bool get _isEdit => widget.existingOperator != null;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = _uuid.v4();
    _selectedSiteId = widget.initialSiteId;
    final op = widget.existingOperator;
    if (op != null) {
      _displayNameController.text = op.displayName;
      _designationController.text = op.designation ?? '';
      _tradeCategoryController.text = op.tradeCategory ?? '';
      _joiningDateController.text = op.joiningDate?.split('T').first ?? '';
      _phoneController.text = op.contactPhone ?? '';
      _emailController.text = op.contactEmail ?? '';
      _emergencyNameController.text = op.emergencyContactName ?? '';
      _emergencyPhoneController.text = op.emergencyContactPhone ?? '';
      _engagementType = OperatorEngagementType.fromApi(op.engagementType);
      _sourceKind = OperatorSourceKind.fromApi(op.sourceKind);
      _selectedSiteId = op.currentEngagement?.siteId ?? widget.initialSiteId;
      _selectedContractorId = op.currentEngagement?.contractorId;
      _engStartController.text =
          op.currentEngagement?.engagementStartDate?.split('T').first ?? '';
      _engEndController.text =
          op.currentEngagement?.engagementEndDate?.split('T').first ?? '';
      _remarksController.text = op.currentEngagement?.remarks ?? '';
      _dobController.text = op.dateOfBirth?.split('T').first ?? '';
      _currentAddrController.text = op.currentAddress ?? '';
      _permanentAddrController.text = op.permanentAddress ?? '';
      _expStartController.text = op.experienceStartDate?.split('T').first ?? '';
      _notesController.text = op.notes ?? '';
      _profilePhotoDocumentId = op.profilePhotoDocumentId;
      _profilePhotoUrl = op.profilePhotoUrl;
      final existingDoc = op.documents
          .where((d) => d.documentType.toUpperCase() != 'PHOTO')
          .firstOrNull;
      if (existingDoc != null) {
        _licenseDocumentId = existingDoc.documentId;
        if (_kOperatorDocTypes.any((t) => t.$1 == existingDoc.documentType)) {
          _documentType = existingDoc.documentType;
        }
        _docTitleController.text = existingDoc.title ?? '';
        _licenseNoController.text = existingDoc.documentNumber ?? '';
        _licenseAuthorityController.text = existingDoc.issuingAuthority ?? '';
        _licenseIssueController.text =
            existingDoc.issueDate?.split('T').first ?? '';
        _licenseExpiryController.text =
            existingDoc.expiryDate?.split('T').first ?? '';
        _licenseFileName =
            existingDoc.originalFileName ?? existingDoc.title;
        _licenseUrl = existingDoc.url;
        _licenseContentType = existingDoc.contentType;
      }
    }
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final onboardingRepo =
        ServiceLocator.instance.get<MachineryOnboardingRepository>();

    final sitesRes = await onboardingRepo.listSites();
    if (!mounted) return;
    sitesRes.fold((_) {}, (list) {
      _sites = list;
      if ((_selectedSiteId == null || _selectedSiteId!.isEmpty) &&
          list.isNotEmpty) {
        final user = context.read<AuthBloc>().state.user;
        final preferredSiteId = user?.primaryDepartment?.siteId ?? user?.siteId;
        if (preferredSiteId != null &&
            list.any((s) => s.id == preferredSiteId)) {
          _selectedSiteId = preferredSiteId;
        } else {
          _selectedSiteId = list.first.id;
        }
      }
    });

    final contractorsRes = await onboardingRepo.listContractors();
    if (!mounted) return;
    contractorsRes.fold((_) {}, (list) => _contractors = list);

    await _loadSiteScopedOptions(_selectedSiteId, onboardingRepo);

    if (mounted) {
      setState(() => _loadingOptions = false);
    }
  }

  Future<void> _loadSiteScopedOptions(
    String? siteId,
    MachineryOnboardingRepository onboardingRepo,
  ) async {
    if (siteId == null || siteId.isEmpty) return;
    final deptRes = await onboardingRepo.listDepartments(
      siteId: siteId,
      category: 'MACHINERY',
    );
    if (!mounted) return;
    deptRes.fold((_) {}, (List<MachineOptionItem> depts) {
      _managingDepartmentId = depts.isNotEmpty ? depts.first.id : null;
    });
  }

  Future<void> _onSiteChanged(String? siteId) async {
    setState(() {
      _selectedSiteId = siteId;
    });
    await _loadSiteScopedOptions(
      siteId,
      ServiceLocator.instance.get<MachineryOnboardingRepository>(),
    );
    if (mounted) setState(() {});
  }

  Future<void> _pickDate(
    TextEditingController controller,
    DateTime initial,
  ) async {
    final now = DateTime.now();
    final current = DateTime.tryParse(controller.text.trim()) ?? initial;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) {
      final y = picked.year.toString().padLeft(4, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      controller.text = '$y-$m-$d';
    }
  }

  Future<void> _pickAndUploadPhoto(
    ImageSource source, {
    required bool isLicense,
  }) async {
    final siteId = _selectedSiteId;
    if (siteId == null || siteId.isEmpty) {
      setState(() => _error = 'Please select a site first to upload file.');
      return;
    }
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: source, imageQuality: 80);
    if (xfile == null || !mounted) return;
    await _uploadFile(xfile.path, xfile.name, isLicense: isLicense);
  }

  Future<void> _pickAndUploadPdfOrFile() async {
    final siteId = _selectedSiteId;
    if (siteId == null || siteId.isEmpty) {
      setState(() => _error = 'Please select a site first to upload file.');
      return;
    }
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    final file = result?.files.single;
    final path = file?.path;
    if (path == null || !mounted) return;
    await _uploadFile(path, file!.name, isLicense: true);
  }

  Future<void> _uploadFile(
    String filePath,
    String fileName, {
    required bool isLicense,
  }) async {
    final siteId = _selectedSiteId;
    if (siteId == null || siteId.isEmpty) return;

    setState(() {
      if (isLicense) {
        _uploadingLicense = true;
      } else {
        _uploadingPhoto = true;
      }
      _error = null;
    });

    final onboardingRepo =
        ServiceLocator.instance.get<MachineryOnboardingRepository>();
    final res = await onboardingRepo.uploadSiteDocument(
      siteId: siteId,
      filePath: filePath,
      documentType: 'OTHER',
      title: fileName,
    );

    if (!mounted) return;
    res.fold(
      (failure) {
        setState(() {
          _uploadingPhoto = false;
          _uploadingLicense = false;
        });
        _showError('Upload failed: ${failure.message}');
      },
      (uploaded) => setState(() {
        if (isLicense) {
          _uploadingLicense = false;
          _licenseDocumentId = uploaded.documentId;
          _licenseFileName = fileName;
          _licenseLocalPath = filePath;
          if (_docTitleController.text.trim().isEmpty) {
            _docTitleController.text = fileName;
          }
        } else {
          _uploadingPhoto = false;
          _profilePhotoDocumentId = uploaded.documentId;
          _uploadedFileName = fileName;
          _profilePhotoLocalPath = filePath;
        }
      }),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _error = message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppPalette.danger,
      ),
    );
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      _showError('Please fill all required fields.');
      return;
    }

    final eName = _emergencyNameController.text.trim();
    final ePhone = _emergencyPhoneController.text.trim();
    if ((eName.isEmpty) != (ePhone.isEmpty)) {
      _showError(
        'Emergency contact name and phone must both be provided or both left empty.',
      );
      return;
    }

    if (!_isEdit) {
      if (_selectedSiteId == null || _selectedSiteId!.isEmpty) {
        _showError('Please select a site.');
        return;
      }
      if (_managingDepartmentId == null || _managingDepartmentId!.isEmpty) {
        _showError(
          'No active MACHINERY department found covering the selected site.',
        );
        return;
      }
      if (_sourceKind == OperatorSourceKind.contractorSupplied &&
          (_selectedContractorId == null || _selectedContractorId!.isEmpty)) {
        _showError('Please select a contractor.');
        return;
      }
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final documentsPayload = <Map<String, dynamic>>[
      if (_licenseDocumentId != null)
        {
          'documentId': _licenseDocumentId,
          'documentType': _documentType,
          'title': _docTitleController.text.trim().isNotEmpty
              ? _docTitleController.text.trim()
              : (_licenseFileName ?? 'Operator Document'),
          if (_licenseNoController.text.trim().isNotEmpty)
            'documentNumber': _licenseNoController.text.trim(),
          if (_licenseAuthorityController.text.trim().isNotEmpty)
            'issuingAuthority': _licenseAuthorityController.text.trim(),
          if (_licenseIssueController.text.trim().isNotEmpty)
            'issueDate': _licenseIssueController.text.trim(),
          if (_licenseExpiryController.text.trim().isNotEmpty)
            'expiryDate': _licenseExpiryController.text.trim(),
        },
    ];

    final repo = ServiceLocator.instance.get<MachineryOperatorRepository>();
    final res = _isEdit
        ? await repo.updateOperator(
            widget.existingOperator!.employeeId,
            expectedVersion: widget.existingOperator!.version,
            displayName: _displayNameController.text.trim(),
            engagementType: _engagementType.apiValue,
            designation: _designationController.text.trim(),
            tradeCategory: _tradeCategoryController.text.trim(),
            joiningDate: _joiningDateController.text.trim(),
            contactPhone: _phoneController.text.trim(),
            contactEmail: _emailController.text.trim(),
            emergencyContactName: _emergencyNameController.text.trim(),
            emergencyContactPhone: _emergencyPhoneController.text.trim(),
            dateOfBirth: _dobController.text.trim(),
            currentAddress: _currentAddrController.text.trim(),
            permanentAddress: _permanentAddrController.text.trim(),
            experienceStartDate: _expStartController.text.trim(),
            profilePhotoDocumentId: _profilePhotoDocumentId,
            notes: _notesController.text.trim(),
          )
        : await repo.createManagedOperator(
            displayName: _displayNameController.text.trim(),
            engagementType: _engagementType.apiValue,
            managingDepartmentId: _managingDepartmentId!,
            siteId: _selectedSiteId!,
            sourceKind: _sourceKind.apiValue,
            idempotencyKey: _idempotencyKey,
            designation: _designationController.text.trim(),
            tradeCategory: _tradeCategoryController.text.trim(),
            joiningDate: _joiningDateController.text.trim(),
            contactPhone: _phoneController.text.trim(),
            contactEmail: _emailController.text.trim(),
            emergencyContactName: _emergencyNameController.text.trim(),
            emergencyContactPhone: _emergencyPhoneController.text.trim(),
            dateOfBirth: _dobController.text.trim(),
            currentAddress: _currentAddrController.text.trim(),
            permanentAddress: _permanentAddrController.text.trim(),
            experienceStartDate: _expStartController.text.trim(),
            contractorId: _selectedContractorId,
            engagementStartDate: _engStartController.text.trim(),
            engagementEndDate: _engEndController.text.trim(),
            remarks: _remarksController.text.trim(),
            profilePhotoDocumentId: _profilePhotoDocumentId,
            documents: documentsPayload,
            notes: _notesController.text.trim(),
          );

    if (!mounted) return;
    res.fold(
      (failure) {
        setState(() => _submitting = false);
        _showError(failure.message);
      },
      (op) => Navigator.pop(context, op),
    );
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _designationController.dispose();
    _tradeCategoryController.dispose();
    _joiningDateController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _engStartController.dispose();
    _engEndController.dispose();
    _remarksController.dispose();
    _docTitleController.dispose();
    _licenseNoController.dispose();
    _licenseAuthorityController.dispose();
    _licenseIssueController.dispose();
    _licenseExpiryController.dispose();
    _dobController.dispose();
    _currentAddrController.dispose();
    _permanentAddrController.dispose();
    _expStartController.dispose();
    _scrollController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    final target = step.clamp(0, 2);
    setState(() => _currentStep = target);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_displayNameController.text.trim().isEmpty) {
        setState(() => _error = 'Full name is required before continuing.');
        return;
      }
      setState(() => _error = null);
      _goToStep(1);
      return;
    }
    if (_currentStep == 1) {
      if (!_isEdit &&
          _sourceKind == OperatorSourceKind.contractorSupplied &&
          (_selectedContractorId == null || _selectedContractorId!.isEmpty)) {
        setState(() => _error = 'Please select a contractor before continuing.');
        return;
      }
      setState(() => _error = null);
      _goToStep(2);
    }
  }

  Widget _buildStepIndicator(ThemeData theme, Color primary) {
    const labels = ['Identity', 'Work', 'Contact & Docs'];
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _goToStep(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (i > 0)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: i <= _currentStep
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: i <= _currentStep
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white
                                  .withValues(alpha: i <= _currentStep ? 1 : 0.5),
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: i < _currentStep
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: primary,
                                )
                              : Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: i == _currentStep
                                        ? primary
                                        : Colors.white,
                                  ),
                                ),
                        ),
                        if (i < labels.length - 1)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: i < _currentStep
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight:
                            i == _currentStep ? FontWeight.w800 : FontWeight.w500,
                        color: i <= _currentStep
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    const stepTitles = [
      'Personal & Photo',
      'Engagement & Role',
      'Contact, Address & Docs',
    ];

    return Scaffold(
      body: Column(
        children: [
          // Cohesive curved primary header with 3-step indicator matching Labour Registration.
          Container(
            decoration: BoxDecoration(
              color: primary,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(22),
              ),
            ),
            padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEdit
                                ? 'Edit Operator Profile'
                                : 'Register Operator',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16.5,
                              height: 1.15,
                            ),
                          ),
                          Text(
                            'Step ${_currentStep + 1} of 3 • ${stepTitles[_currentStep]}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildStepIndicator(theme, primary),
              ],
            ),
          ),
          if (_loadingOptions) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(
                horizontal: context.w(4),
                vertical: 14,
              ),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppPalette.danger.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppPalette.danger.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            color: AppPalette.danger,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    // STEP 1: Identity & Photo
                    if (_currentStep == 0) ...[
                      if (!_isEdit && _sites.isNotEmpty) ...[
                        DropdownButtonFormField<String?>(
                          isExpanded: true,
                          initialValue:
                              _sites.any((s) => s.id == _selectedSiteId)
                                  ? _selectedSiteId
                                  : null,
                          decoration: const InputDecoration(
                            labelText: 'Site *',
                            border: OutlineInputBorder(),
                          ),
                          items: _sites
                              .map(
                                (s) => DropdownMenuItem<String?>(
                                  value: s.id,
                                  child: Text(
                                    s.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: _onSiteChanged,
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _displayNameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'Full name is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _dobController,
                        readOnly: true,
                        onTap: () =>
                            _pickDate(_dobController, DateTime(1990, 1, 1)),
                        decoration: const InputDecoration(
                          labelText: 'Date of Birth (optional)',
                          hintText: 'YYYY-MM-DD',
                          suffixIcon: Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _expStartController,
                        readOnly: true,
                        onTap: () => _pickDate(
                          _expStartController,
                          DateTime(DateTime.now().year - 3),
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Experience Start Date (optional)',
                          hintText: 'YYYY-MM-DD',
                          suffixIcon: Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildUploadCard(
                        context,
                        isDark: isDark,
                        title: 'Profile Photo (Document Upload)',
                        uploading: _uploadingPhoto,
                        docId: _profilePhotoDocumentId,
                        fileName: _uploadedFileName,
                        localPath: _profilePhotoLocalPath,
                        networkUrl: _profilePhotoUrl,
                        onCamera: () => _pickAndUploadPhoto(
                          ImageSource.camera,
                          isLicense: false,
                        ),
                        onGallery: () => _pickAndUploadPhoto(
                          ImageSource.gallery,
                          isLicense: false,
                        ),
                      ),
                    ],
                    // STEP 2: Work & Engagement
                    if (_currentStep == 1) ...[
                      DropdownButtonFormField<OperatorEngagementType>(
                        isExpanded: true,
                        initialValue: _engagementType,
                        decoration: const InputDecoration(
                          labelText: 'Engagement Type *',
                          border: OutlineInputBorder(),
                        ),
                        items: OperatorEngagementType.values
                            .map(
                              (t) => DropdownMenuItem(
                                value: t,
                                child: Text(
                                  t.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _engagementType = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      if (!_isEdit) ...[
                        DropdownButtonFormField<OperatorSourceKind>(
                          isExpanded: true,
                          initialValue: _sourceKind,
                          decoration: const InputDecoration(
                            labelText: 'Source Kind *',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            OperatorSourceKind.companyEmployed,
                            OperatorSourceKind.independentHire,
                            OperatorSourceKind.contractorSupplied,
                          ]
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    s.label,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _sourceKind = val;
                                _selectedContractorId = null;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        if (_sourceKind ==
                            OperatorSourceKind.contractorSupplied)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: FormField<String?>(
                              initialValue: _selectedContractorId,
                              validator: (_) {
                                if (_sourceKind ==
                                        OperatorSourceKind.contractorSupplied &&
                                    (_selectedContractorId == null ||
                                        _selectedContractorId!.isEmpty)) {
                                  return 'Contractor is required';
                                }
                                return null;
                              },
                              builder: (state) {
                                final selected = _contractors
                                    .where((c) => c.id == _selectedContractorId)
                                    .firstOrNull;
                                final displayText = selected == null
                                    ? widget.existingOperator?.currentEngagement
                                        ?.contractorName
                                    : (selected.code != null &&
                                            selected.code!.isNotEmpty
                                        ? '${selected.name} (${selected.code})'
                                        : selected.name);
                                return InkWell(
                                  onTap: () async {
                                    final picked =
                                        await AppBottomSheet.show<String>(
                                      context,
                                      builder: (_) =>
                                          _SearchableContractorSheet(
                                        contractors: _contractors,
                                        selectedId: _selectedContractorId,
                                        onRefreshed: (updated) {
                                          if (mounted) {
                                            setState(
                                              () => _contractors = updated,
                                            );
                                          }
                                        },
                                      ),
                                    );
                                    if (picked != null && mounted) {
                                      setState(
                                        () => _selectedContractorId = picked,
                                      );
                                      state.didChange(picked);
                                    }
                                  },
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      labelText: 'Contractor *',
                                      border: const OutlineInputBorder(),
                                      errorText: state.errorText,
                                      suffixIcon: const Icon(
                                        Icons.search,
                                        size: 20,
                                      ),
                                    ),
                                    child: Text(
                                      displayText ?? 'Tap to search contractor',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: displayText == null
                                            ? Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant
                                            : null,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                      TextFormField(
                        controller: _designationController,
                        decoration: const InputDecoration(
                          labelText: 'Designation (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _tradeCategoryController,
                        decoration: const InputDecoration(
                          labelText: 'Trade Category (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _joiningDateController,
                        readOnly: true,
                        onTap: () => _pickDate(
                          _joiningDateController,
                          DateTime.now(),
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Joining Date (optional)',
                          hintText: 'YYYY-MM-DD',
                          suffixIcon: Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      if (!_isEdit) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _engStartController,
                          readOnly: true,
                          onTap: () => _pickDate(
                            _engStartController,
                            DateTime.now(),
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Engagement Start Date (optional)',
                            hintText: 'YYYY-MM-DD',
                            suffixIcon: Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _engEndController,
                          readOnly: true,
                          onTap: () => _pickDate(
                            _engEndController,
                            DateTime.now().add(const Duration(days: 180)),
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Engagement End Date (optional)',
                            hintText: 'YYYY-MM-DD',
                            suffixIcon: Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _remarksController,
                          decoration: const InputDecoration(
                            labelText: 'Engagement Remarks (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ],
                    // STEP 3: Contact, Address & Documents
                    if (_currentStep == 2) ...[
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (v) => AppValidators.phone(
                          v,
                          label: 'Contact phone',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Contact Phone (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => AppValidators.email(
                          v,
                          label: 'Contact email',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Contact Email (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emergencyNameController,
                        decoration: const InputDecoration(
                          labelText: 'Emergency Contact Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emergencyPhoneController,
                        keyboardType: TextInputType.phone,
                        validator: (v) => AppValidators.phone(
                          v,
                          label: 'Emergency contact phone',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Emergency Contact Phone',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _currentAddrController,
                        decoration: const InputDecoration(
                          labelText: 'Current Address',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _permanentAddrController,
                        decoration: const InputDecoration(
                          labelText: 'Permanent Address',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Notes (e.g. 5 yrs excavator experience)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      if (!_isEdit) ...[
                        const SizedBox(height: 12),
                        _buildUploadCard(
                          context,
                          isDark: isDark,
                          title: 'Operator Document (optional)',
                          uploading: _uploadingLicense,
                          docId: _licenseDocumentId,
                          fileName: _licenseFileName,
                          localPath: _licenseLocalPath,
                          networkUrl: _licenseUrl,
                          contentType: _licenseContentType,
                          onCamera: () => _pickAndUploadPhoto(
                            ImageSource.camera,
                            isLicense: true,
                          ),
                          onGallery: () => _pickAndUploadPhoto(
                            ImageSource.gallery,
                            isLicense: true,
                          ),
                          onPdf: _pickAndUploadPdfOrFile,
                          extra: Column(
                            children: [
                              const SizedBox(height: 10),
                              DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _documentType,
                                decoration: const InputDecoration(
                                  labelText: 'Document Type',
                                  border: OutlineInputBorder(),
                                ),
                                items: _kOperatorDocTypes
                                    .map(
                                      (t) => DropdownMenuItem<String>(
                                        value: t.$1,
                                        child: Text(
                                          t.$2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _documentType = val);
                                  }
                                },
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _docTitleController,
                                decoration: const InputDecoration(
                                  labelText: 'Document Title',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _licenseNoController,
                                decoration: const InputDecoration(
                                  labelText: 'Document Number',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _licenseAuthorityController,
                                decoration: const InputDecoration(
                                  labelText: 'Issuing Authority',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _licenseIssueController,
                                readOnly: true,
                                onTap: () => _pickDate(
                                  _licenseIssueController,
                                  DateTime.now(),
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Issue Date',
                                  hintText: 'YYYY-MM-DD',
                                  suffixIcon: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                  ),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _licenseExpiryController,
                                readOnly: true,
                                onTap: () => _pickDate(
                                  _licenseExpiryController,
                                  DateTime.now().add(
                                    const Duration(days: 365 * 5),
                                  ),
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Expiry Date',
                                  hintText: 'YYYY-MM-DD',
                                  suffixIcon: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                  ),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          // Sticky bottom Back / Next / Submit bar matching Labour Registration.
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              10,
              16,
              MediaQuery.paddingOf(context).bottom + 12,
            ),
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.35 : 0.55),
                ),
              ),
            ),
            child: Row(
              children: [
                if (_currentStep > 0) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _submitting
                          ? null
                          : () => _goToStep(_currentStep - 1),
                      icon: const Icon(Icons.arrow_back_rounded, size: 17),
                      label: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 2,
                  child: _currentStep < 2
                      ? AppButton(
                          text: 'Next Step',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: _nextStep,
                        )
                      : AppButton(
                          text: _isEdit ? 'Save Changes' : 'Create Operator',
                          icon: _isEdit
                              ? Icons.save_outlined
                              : Icons.person_add_alt_1_rounded,
                          isLoading: _submitting,
                          onPressed: (_submitting ||
                                  _uploadingPhoto ||
                                  _uploadingLicense)
                              ? null
                              : _submit,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard(
    BuildContext context, {
    required bool isDark,
    required String title,
    required bool uploading,
    required String? docId,
    required String? fileName,
    String? localPath,
    String? networkUrl,
    String? contentType,
    required VoidCallback onCamera,
    required VoidCallback onGallery,
    VoidCallback? onPdf,
    Widget? extra,
  }) {
    final theme = Theme.of(context);
    final isPdf = (contentType?.toLowerCase().contains('pdf') ?? false) ||
        (localPath ?? fileName ?? '').toLowerCase().endsWith('.pdf');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          if (uploading)
            const LinearProgressIndicator(minHeight: 2)
          else if (docId != null || (networkUrl != null && networkUrl.isNotEmpty))
            Row(
              children: [
                if (localPath != null && !isPdf)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(localPath),
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_outlined,
                          size: 32,
                        ),
                      ),
                    ),
                  )
                else if (networkUrl != null &&
                    networkUrl.isNotEmpty &&
                    !isPdf)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: AppCachedImage(imageUrl: 
                        networkUrl,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_outlined,
                          size: 32,
                        ),
                      ),
                    ),
                  )
                else if (isPdf)
                  const Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: Icon(
                      Icons.picture_as_pdf,
                      color: Colors.red,
                      size: 32,
                    ),
                  ),
                Expanded(
                  child: Text(
                    fileName != null
                        ? 'Uploaded: $fileName'
                        : (docId != null
                            ? 'Attached (${docId.substring(0, 8)}...)'
                            : 'Photo attached'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppPalette.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            )
          else
            Text(
              'No file selected',
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: uploading ? null : onCamera,
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: uploading ? null : onGallery,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Gallery'),
                ),
              ),
              if (onPdf != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: uploading ? null : onPdf,
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text('PDF'),
                  ),
                ),
              ],
            ],
          ),
          if (extra != null) extra,
        ],
      ),
    );
  }
}

class _SearchableContractorSheet extends StatefulWidget {
  final List<MachineOptionItem> contractors;
  final String? selectedId;
  final ValueChanged<List<MachineOptionItem>>? onRefreshed;

  const _SearchableContractorSheet({
    required this.contractors,
    this.selectedId,
    this.onRefreshed,
  });

  @override
  State<_SearchableContractorSheet> createState() =>
      _SearchableContractorSheetState();
}

class _SearchableContractorSheetState
    extends State<_SearchableContractorSheet> {
  final _searchController = TextEditingController();
  late List<MachineOptionItem> _contractors;
  String _query = '';
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _contractors = widget.contractors;
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    final res = await ServiceLocator.instance
        .get<MachineryOnboardingRepository>()
        .listContractors();
    if (!mounted) return;
    res.fold(
      (_) {},
      (list) {
        _contractors = list;
        widget.onRefreshed?.call(list);
      },
    );
    setState(() => _refreshing = false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _contractors.where((c) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return c.name.toLowerCase().contains(q) ||
          (c.code?.toLowerCase().contains(q) ?? false);
    }).toList();

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Select Contractor',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: _refreshing ? null : _refresh,
                  icon: _refreshing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  tooltip: 'Refresh contractors',
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search contractor by name or code...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('No contractors found.'))
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final c = filtered[index];
                        final isSelected = c.id == widget.selectedId;
                        return ListTile(
                          title: Text(c.name),
                          subtitle:
                              c.code != null && c.code!.isNotEmpty
                                  ? Text(c.code!)
                                  : null,
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: Theme.of(context).colorScheme.primary,
                                )
                              : null,
                          onTap: () => Navigator.pop(context, c.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
