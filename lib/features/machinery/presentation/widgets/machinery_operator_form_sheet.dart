import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';

Future<MachineryOperatorRecord?> showMachineryOperatorFormSheet(
  BuildContext context, {
  MachineryOperatorRecord? existingOperator,
  String? initialSiteId,
}) {
  return showModalBottomSheet<MachineryOperatorRecord>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _MachineryOperatorFormSheet(
      existingOperator: existingOperator,
      initialSiteId: initialSiteId,
    ),
  );
}

class _MachineryOperatorFormSheet extends StatefulWidget {
  final MachineryOperatorRecord? existingOperator;
  final String? initialSiteId;

  const _MachineryOperatorFormSheet({
    this.existingOperator,
    this.initialSiteId,
  });

  @override
  State<_MachineryOperatorFormSheet> createState() =>
      _MachineryOperatorFormSheetState();
}

class _MachineryOperatorFormSheetState
    extends State<_MachineryOperatorFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _employeeIdController = TextEditingController();
  final _dobController = TextEditingController();
  final _currentAddrController = TextEditingController();
  final _permanentAddrController = TextEditingController();
  final _expStartController = TextEditingController();
  final _notesController = TextEditingController();

  bool _loadingOptions = true;
  bool _uploadingPhoto = false;
  bool _submitting = false;
  String? _error;

  List<MachineOptionItem> _sites = const [];
  List<MachineOptionItem> _employees = const [];
  String? _selectedSiteId;
  String? _selectedEmployeeId;
  String? _profilePhotoDocumentId;
  String? _uploadedFileName;

  bool get _isEdit => widget.existingOperator != null;

  @override
  void initState() {
    super.initState();
    _selectedSiteId = widget.initialSiteId;
    final op = widget.existingOperator;
    if (op != null) {
      _selectedEmployeeId = op.employeeId;
      _employeeIdController.text = op.employeeId;
      _dobController.text = op.dateOfBirth?.split('T').first ?? '';
      _currentAddrController.text = op.currentAddress ?? '';
      _permanentAddrController.text = op.permanentAddress ?? '';
      _expStartController.text = op.experienceStartDate?.split('T').first ?? '';
      _notesController.text = op.notes ?? '';
      _profilePhotoDocumentId = op.profilePhotoDocumentId;
    }
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final onboardingRepo =
        ServiceLocator.instance.get<MachineryOnboardingRepository>();
    final bookingRepo = ServiceLocator.instance.get<MachineryBookingRepository>();

    final sitesRes = await onboardingRepo.listSites();
    if (!mounted) return;
    sitesRes.fold((_) {}, (list) {
      _sites = list;
      if ((_selectedSiteId == null || _selectedSiteId!.isEmpty) &&
          list.isNotEmpty) {
        _selectedSiteId = list.first.id;
      }
    });

    if (!_isEdit) {
      final empRes = await bookingRepo.listEmployees(siteId: _selectedSiteId);
      if (!mounted) return;
      empRes.fold((_) {}, (list) => _employees = list);
    }

    if (mounted) {
      setState(() => _loadingOptions = false);
    }
  }

  Future<void> _reloadEmployeesForSite(String? siteId) async {
    if (_isEdit) return;
    final bookingRepo = ServiceLocator.instance.get<MachineryBookingRepository>();
    final empRes = await bookingRepo.listEmployees(siteId: siteId);
    if (!mounted) return;
    setState(() {
      empRes.fold((_) {}, (list) => _employees = list);
    });
  }

  Future<void> _pickDate(TextEditingController controller, DateTime initial) async {
    final now = DateTime.now();
    final current = DateTime.tryParse(controller.text.trim()) ?? initial;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null && mounted) {
      final y = picked.year.toString().padLeft(4, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      controller.text = '$y-$m-$d';
    }
  }

  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    final siteId = _selectedSiteId;
    if (siteId == null || siteId.isEmpty) {
      setState(() => _error = 'Please select a site first to upload photo.');
      return;
    }
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: source, imageQuality: 80);
    if (xfile == null || !mounted) return;

    setState(() {
      _uploadingPhoto = true;
      _error = null;
    });

    final onboardingRepo =
        ServiceLocator.instance.get<MachineryOnboardingRepository>();
    final res = await onboardingRepo.uploadSiteDocument(
      siteId: siteId,
      filePath: xfile.path,
      documentType: 'OTHER',
      title: xfile.name,
    );

    if (!mounted) return;
    res.fold(
      (failure) => setState(() {
        _uploadingPhoto = false;
        _error = 'Photo upload failed: ${failure.message}';
      }),
      (uploaded) => setState(() {
        _uploadingPhoto = false;
        _profilePhotoDocumentId = uploaded.documentId;
        _uploadedFileName = xfile.name;
      }),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    final repo = ServiceLocator.instance.get<MachineryOperatorRepository>();
    final res = _isEdit
        ? await repo.updateOperator(
            widget.existingOperator!.employeeId,
            expectedVersion: widget.existingOperator!.version,
            dateOfBirth: _dobController.text.trim(),
            currentAddress: _currentAddrController.text.trim(),
            permanentAddress: _permanentAddrController.text.trim(),
            profilePhotoDocumentId: _profilePhotoDocumentId,
            experienceStartDate: _expStartController.text.trim(),
            notes: _notesController.text.trim(),
          )
        : await repo.createOperator(
            employeeId: _employeeIdController.text.trim(),
            dateOfBirth: _dobController.text.trim(),
            currentAddress: _currentAddrController.text.trim(),
            permanentAddress: _permanentAddrController.text.trim(),
            profilePhotoDocumentId: _profilePhotoDocumentId,
            experienceStartDate: _expStartController.text.trim(),
            notes: _notesController.text.trim(),
          );

    if (!mounted) return;
    res.fold(
      (failure) => setState(() {
        _submitting = false;
        _error = failure.message;
      }),
      (op) => Navigator.pop(context, op),
    );
  }

  @override
  void dispose() {
    _employeeIdController.dispose();
    _dobController.dispose();
    _currentAddrController.dispose();
    _permanentAddrController.dispose();
    _expStartController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                _isEdit ? 'Edit Operator Profile' : 'Register Machinery Operator',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (_loadingOptions) ...[
                const LinearProgressIndicator(minHeight: 2),
                const SizedBox(height: 10),
              ],
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppPalette.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppPalette.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: AppPalette.danger,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (_sites.isNotEmpty) ...[
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: _sites.any((s) => s.id == _selectedSiteId)
                      ? _selectedSiteId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Site (for photo upload & employee filter)',
                    border: OutlineInputBorder(),
                  ),
                  items: _sites
                      .map(
                        (s) => DropdownMenuItem<String?>(
                          value: s.id,
                          child: Text(s.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selectedSiteId = val);
                    _reloadEmployeesForSite(val);
                  },
                ),
                const SizedBox(height: 12),
              ],
              if (!_isEdit) ...[
                if (_employees.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue:
                        _employees.any((e) => e.id == _selectedEmployeeId)
                            ? _selectedEmployeeId
                            : null,
                    decoration: const InputDecoration(
                      labelText: 'Select Employee *',
                      border: OutlineInputBorder(),
                    ),
                    items: _employees
                        .map(
                          (e) => DropdownMenuItem<String?>(
                            value: e.id,
                            child: Text(
                              e.code != null && e.code!.isNotEmpty
                                  ? '${e.name} (${e.code})'
                                  : e.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedEmployeeId = val;
                        _employeeIdController.text = val ?? '';
                      });
                    },
                    validator: (_) {
                      if (_employeeIdController.text.trim().isEmpty) {
                        return 'Please select an employee';
                      }
                      return null;
                    },
                  )
                else
                  TextFormField(
                    controller: _employeeIdController,
                    decoration: const InputDecoration(
                      labelText: 'Employee UUID *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Employee UUID is required';
                      }
                      return null;
                    },
                  ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dobController,
                      readOnly: true,
                      onTap: () =>
                          _pickDate(_dobController, DateTime(1990, 1, 1)),
                      decoration: const InputDecoration(
                        labelText: 'Date of Birth',
                        hintText: 'YYYY-MM-DD',
                        suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _expStartController,
                      readOnly: true,
                      onTap: () => _pickDate(
                        _expStartController,
                        DateTime(DateTime.now().year - 3),
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Experience Start',
                        hintText: 'YYYY-MM-DD',
                        suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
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
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.grey.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profile Photo (Document Upload)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (_uploadingPhoto)
                      const LinearProgressIndicator(minHeight: 2)
                    else if (_profilePhotoDocumentId != null)
                      Text(
                        _uploadedFileName != null
                            ? 'Uploaded: $_uploadedFileName'
                            : 'Photo attached (${_profilePhotoDocumentId!.substring(0, 8)}...)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppPalette.success,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else
                      Text(
                        'No profile photo selected',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _uploadingPhoto
                                ? null
                                : () => _pickAndUploadPhoto(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined, size: 16),
                            label: const Text('Camera'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _uploadingPhoto
                                ? null
                                : () =>
                                    _pickAndUploadPhoto(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined,
                                size: 16),
                            label: const Text('Gallery'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _submitting ? null : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed:
                          (_submitting || _uploadingPhoto) ? null : _submit,
                      child: _submitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_isEdit ? 'Save Changes' : 'Create Operator'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
