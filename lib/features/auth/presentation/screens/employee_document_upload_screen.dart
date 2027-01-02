import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_card.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/constants/auth_strings.dart';

class _EmployeeDocumentTypeOption {
  final String value;
  final String label;
  final String description;

  const _EmployeeDocumentTypeOption({
    required this.value,
    required this.label,
    required this.description,
  });
}

const List<_EmployeeDocumentTypeOption> _kEmployeeDocumentTypes = [
  _EmployeeDocumentTypeOption(
    value: 'AADHAAR',
    label: 'Aadhaar',
    description: 'Aadhaar document',
  ),
  _EmployeeDocumentTypeOption(
    value: 'PAN',
    label: 'PAN',
    description: 'PAN document',
  ),
  _EmployeeDocumentTypeOption(
    value: 'VOTER_ID',
    label: 'Voter ID',
    description: 'Voter ID',
  ),
  _EmployeeDocumentTypeOption(
    value: 'PASSPORT',
    label: 'Passport',
    description: 'Passport',
  ),
  _EmployeeDocumentTypeOption(
    value: 'DRIVING_LICENSE',
    label: 'Driving Licence',
    description: 'Driving licence',
  ),
  _EmployeeDocumentTypeOption(
    value: 'OPERATOR_LICENSE',
    label: 'Operator Licence',
    description: 'Machine operator licence',
  ),
  _EmployeeDocumentTypeOption(
    value: 'TRADE_CERTIFICATE',
    label: 'Trade Certificate',
    description: 'Trade or skills certificate',
  ),
  _EmployeeDocumentTypeOption(
    value: 'ACADEMIC_CERTIFICATE',
    label: 'Academic Certificate',
    description: 'Educational certificate',
  ),
  _EmployeeDocumentTypeOption(
    value: 'FITNESS_CERTIFICATE',
    label: 'Fitness Certificate',
    description: 'Fitness certificate',
  ),
  _EmployeeDocumentTypeOption(
    value: 'POLICE_VERIFICATION',
    label: 'Police Verification',
    description: 'Police verification',
  ),
  _EmployeeDocumentTypeOption(
    value: 'EMPLOYMENT_CONTRACT',
    label: 'Employment Contract',
    description: 'Employment contract',
  ),
  _EmployeeDocumentTypeOption(
    value: 'BANK_DETAILS',
    label: 'Bank Details',
    description: 'Bank document',
  ),
  _EmployeeDocumentTypeOption(
    value: 'PHOTO',
    label: 'Photo',
    description: 'Photograph',
  ),
  _EmployeeDocumentTypeOption(
    value: 'OTHER',
    label: 'Other',
    description: 'Document that does not fit the listed types',
  ),
];

class EmployeeDocumentUploadScreen extends StatefulWidget {
  final String employeeId;
  final String? employeeName;
  final String? initialDocumentType;
  final bool useSelfEndpoint;
  final String? initialTitle;
  final String? initialDocumentNumber;
  final String? initialIssuingAuthority;
  final String? initialIssueDate;
  final String? initialExpiryDate;
  final String? screenTitle;

  const EmployeeDocumentUploadScreen({
    super.key,
    required this.employeeId,
    this.employeeName,
    this.initialDocumentType,
    this.useSelfEndpoint = false,
    this.initialTitle,
    this.initialDocumentNumber,
    this.initialIssuingAuthority,
    this.initialIssueDate,
    this.initialExpiryDate,
    this.screenTitle,
  });

  @override
  State<EmployeeDocumentUploadScreen> createState() =>
      _EmployeeDocumentUploadScreenState();
}

class _EmployeeDocumentUploadScreenState
    extends State<EmployeeDocumentUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _documentNumberController = TextEditingController();
  final _issuingAuthorityController = TextEditingController();
  final _issueDateController = TextEditingController();
  final _expiryDateController = TextEditingController();

  String _documentType = 'TRADE_CERTIFICATE';
  String? _filePath;
  String? _fileName;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDocumentType?.trim().toUpperCase();
    if (initial != null &&
        _kEmployeeDocumentTypes.any((opt) => opt.value == initial)) {
      _documentType = initial;
    }
    if (widget.initialTitle != null && widget.initialTitle!.isNotEmpty) {
      _titleController.text = widget.initialTitle!;
    }
    if (widget.initialDocumentNumber != null &&
        widget.initialDocumentNumber!.isNotEmpty) {
      _documentNumberController.text = widget.initialDocumentNumber!;
    }
    if (widget.initialIssuingAuthority != null &&
        widget.initialIssuingAuthority!.isNotEmpty) {
      _issuingAuthorityController.text = widget.initialIssuingAuthority!;
    }
    if (widget.initialIssueDate != null &&
        widget.initialIssueDate!.isNotEmpty) {
      _issueDateController.text = widget.initialIssueDate!.split('T').first;
    }
    if (widget.initialExpiryDate != null &&
        widget.initialExpiryDate!.isNotEmpty) {
      _expiryDateController.text = widget.initialExpiryDate!.split('T').first;
    }
    _titleController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_onFormChanged);
    _titleController.dispose();
    _documentNumberController.dispose();
    _issuingAuthorityController.dispose();
    _issueDateController.dispose();
    _expiryDateController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_submitting &&
      _filePath != null &&
      _filePath!.isNotEmpty &&
      _titleController.text.trim().isNotEmpty;

  Future<void> _pickPdfOrFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'gif'],
    );
    final file = result?.files.singleOrNull;
    final path = file?.path;
    if (path == null || !mounted) return;
    setState(() {
      _filePath = path;
      _fileName = file?.name ?? path.split('/').last;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _filePath = picked.path;
      _fileName = picked.name;
    });
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final initial = DateTime.tryParse(controller.text.trim()) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_filePath == null || _filePath!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a PDF or image file.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final repo = ServiceLocator.instance.get<AuthRepository>();
      if (widget.useSelfEndpoint) {
        await repo.uploadMyDocument(
          filePath: _filePath!,
          documentType: _documentType,
          title: _titleController.text.trim(),
          documentNumber: _documentNumberController.text.trim(),
          issuingAuthority: _issuingAuthorityController.text.trim(),
          issueDate: _issueDateController.text.trim(),
          expiryDate: _expiryDateController.text.trim(),
        );
      } else {
        await repo.uploadEmployeeDocument(
          employeeId: widget.employeeId,
          filePath: _filePath!,
          documentType: _documentType,
          title: _titleController.text.trim(),
          documentNumber: _documentNumberController.text.trim(),
          issuingAuthority: _issuingAuthorityController.text.trim(),
          issueDate: _issueDateController.text.trim(),
          expiryDate: _expiryDateController.text.trim(),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AuthStrings.documentUploadedSuccess)),
      );
      Navigator.of(context).pop(true);
    } on ServerException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppPalette.danger),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppPalette.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isImage =
        _filePath != null && !_filePath!.toLowerCase().endsWith('.pdf');

    return Scaffold(
      appBar: AppCommonAppBar(
        title: widget.screenTitle ?? AuthStrings.uploadDocument,
        subtitle: widget.employeeName,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: PulseToConfirm(
            trigger: _canSubmit,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _canSubmit
                    ? cs.primary
                    : cs.surfaceContainerHighest,
                foregroundColor: _canSubmit
                    ? cs.onPrimary
                    : cs.onSurfaceVariant,
                disabledBackgroundColor: cs.surfaceContainerHighest,
                disabledForegroundColor: cs.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _canSubmit ? _submit : null,
              icon: _submitting
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: cs.onPrimary,
                      ),
                    )
                  : const Icon(Icons.cloud_upload_outlined, size: 20),
              label: Text(
                _submitting ? 'Uploading...' : AuthStrings.uploadDocument,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Document File *',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select a PDF or image (JPG, PNG, WEBP)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _submitting ? null : _pickPdfOrFile,
                        icon: const Icon(Icons.attach_file_rounded, size: 18),
                        label: const Text('Choose File / PDF'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _submitting
                            ? null
                            : () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Camera'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _submitting
                            ? null
                            : () => _pickImage(ImageSource.gallery),
                        icon: const Icon(
                          Icons.photo_library_outlined,
                          size: 18,
                        ),
                        label: const Text('Gallery'),
                      ),
                    ],
                  ),
                  if (_filePath != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(
                          alpha: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          if (isImage)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.file(
                                File(_filePath!),
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.image_outlined,
                                  color: cs.primary,
                                ),
                              ),
                            )
                          else
                            const Icon(
                              Icons.picture_as_pdf_rounded,
                              color: AppPalette.danger,
                              size: 32,
                            ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _fileName ?? _filePath!.split('/').last,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove file',
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: _submitting
                                ? null
                                : () => setState(() {
                                    _filePath = null;
                                    _fileName = null;
                                  }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Document Details',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _documentType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Document Type *',
                      border: OutlineInputBorder(),
                    ),
                    items: _kEmployeeDocumentTypes
                        .map(
                          (opt) => DropdownMenuItem<String>(
                            value: opt.value,
                            child: Text(
                              '${opt.label} — ${opt.description}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _submitting
                        ? null
                        : (val) {
                            if (val != null) {
                              setState(() => _documentType = val);
                            }
                          },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titleController,
                    enabled: !_submitting,
                    decoration: const InputDecoration(
                      labelText: 'Title *',
                      hintText: 'e.g. Machine inspection training certificate',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Title is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _documentNumberController,
                    enabled: !_submitting,
                    decoration: const InputDecoration(
                      labelText: 'Document Number (Optional)',
                      hintText: 'e.g. CERT-12345',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _issuingAuthorityController,
                    enabled: !_submitting,
                    decoration: const InputDecoration(
                      labelText: 'Issuing Authority (Optional)',
                      hintText: 'Issuing organization name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _issueDateController,
                          readOnly: true,
                          enabled: !_submitting,
                          onTap: () => _pickDate(_issueDateController),
                          decoration: InputDecoration(
                            labelText: 'Issue Date (Optional)',
                            hintText: 'YYYY-MM-DD',
                            border: const OutlineInputBorder(),
                            suffixIcon: _issueDateController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () => setState(
                                      () => _issueDateController.clear(),
                                    ),
                                  )
                                : const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _expiryDateController,
                          readOnly: true,
                          enabled: !_submitting,
                          onTap: () => _pickDate(_expiryDateController),
                          decoration: InputDecoration(
                            labelText: 'Expiry Date (Optional)',
                            hintText: 'YYYY-MM-DD',
                            border: const OutlineInputBorder(),
                            suffixIcon: _expiryDateController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () => setState(
                                      () => _expiryDateController.clear(),
                                    ),
                                  )
                                : const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
