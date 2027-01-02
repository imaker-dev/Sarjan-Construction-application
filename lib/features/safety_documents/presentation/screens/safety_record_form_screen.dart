import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_event.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';
import 'package:uuid/uuid.dart';

class _AttachedEvidence {
  final String documentId;
  final String fileName;
  final String contentType;
  final int sizeBytes;
  final String? localPath;

  const _AttachedEvidence({
    required this.documentId,
    required this.fileName,
    this.contentType = '',
    this.sizeBytes = 0,
    this.localPath,
  });

  bool get isPdf =>
      contentType.toLowerCase().contains('pdf') ||
      fileName.toLowerCase().endsWith('.pdf');

  bool get isImage =>
      contentType.toLowerCase().startsWith('image/') ||
      fileName.toLowerCase().endsWith('.jpg') ||
      fileName.toLowerCase().endsWith('.jpeg') ||
      fileName.toLowerCase().endsWith('.png') ||
      fileName.toLowerCase().endsWith('.webp') ||
      fileName.toLowerCase().endsWith('.gif');
}

class SafetyRecordFormScreen extends StatefulWidget {
  final String siteId;
  final SafetyRecord? editingRecord;
  final DateTime? initialWorkDate;

  const SafetyRecordFormScreen({
    super.key,
    required this.siteId,
    this.editingRecord,
    this.initialWorkDate,
  });

  @override
  State<SafetyRecordFormScreen> createState() => _SafetyRecordFormScreenState();
}

class _SafetyRecordFormScreenState extends State<SafetyRecordFormScreen> {
  static const int _maxFileBytes = 10 * 1024 * 1024;
  static const int _maxEvidenceCount = 20;
  static const List<String> _shiftOptions = [
    'MORNING',
    'AFTERNOON',
    'EVENING',
    'NIGHT',
    'GENERAL',
  ];

  final _formKey = GlobalKey<FormState>();
  final _zoneCtrl = TextEditingController();
  final _floorCtrl = TextEditingController();
  final _activityCtrl = TextEditingController();
  final _mediaService = MediaUploadService();
  final _repo = ServiceLocator.instance.get<SafetyDocumentsRepository>();

  late final String _idempotencyKey;
  late DateTime _workDate;
  String? _shiftKey;
  String? _reportingDepartmentId;
  String? _contractorId;
  String _audienceMode = 'SITE';
  String? _audienceDepartmentId;
  final Set<String> _audienceEmployeeIds = {};

  List<SafetyRecordType> _recordTypes = const [];
  SafetyRecordType? _selectedType;
  bool _loadingTypes = false;
  bool _loadingDescriptor = false;

  List<Map<String, String>> _departments = const [];
  List<Map<String, String>> _contractors = const [];
  List<Map<String, String>> _employees = const [];

  final Map<String, dynamic> _dynamicValues = {};
  final Map<String, TextEditingController> _dynamicControllers = {};

  final List<_AttachedEvidence> _evidence = [];
  bool _uploadingEvidence = false;
  bool _awaitingSave = false;

  SafetyRecord? _activeRecord;
  bool get _isEditing => _activeRecord != null;
  bool get _isReturned =>
      _activeRecord?.status == SafetyRecordStatus.returned;

  @override
  void initState() {
    super.initState();
    _activeRecord = widget.editingRecord;
    final r = _activeRecord;
    _idempotencyKey =
        'srec-${const Uuid().v4().substring(0, 12)}-${DateTime.now().millisecondsSinceEpoch}';
    if (r != null) {
      _workDate = DateTime.tryParse(r.workDate) ?? DateTime.now();
      _shiftKey = (r.shiftKey ?? '').isNotEmpty ? r.shiftKey : null;
      _reportingDepartmentId = r.reportingDepartmentId ??
          _resolveDepartmentIdFromMe();
      _contractorId = r.contractorId;
      _zoneCtrl.text = r.zone ?? '';
      _floorCtrl.text = r.floor ?? '';
      _activityCtrl.text = r.workActivity ?? '';
      _audienceMode = r.audience.mode;
      _audienceDepartmentId = r.audience.departmentId;
      _audienceEmployeeIds.addAll(r.audience.employeeIds);
      _dynamicValues.addAll(r.values);
      if (r.documents.isNotEmpty) {
        for (final d in r.documents) {
          _evidence.add(
            _AttachedEvidence(
              documentId: d.documentId,
              fileName: d.fileName ?? d.title,
              contentType: d.contentType ?? '',
              sizeBytes: d.sizeBytes ?? 0,
            ),
          );
        }
      } else {
        for (var i = 0; i < r.documentIds.length; i++) {
          _evidence.add(
            _AttachedEvidence(
              documentId: r.documentIds[i],
              fileName: 'Evidence ${i + 1}',
            ),
          );
        }
      }
    } else {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final initDate = widget.initialWorkDate;
      _workDate = (initDate != null && !initDate.isAfter(today))
          ? DateTime(initDate.year, initDate.month, initDate.day)
          : today;
      _reportingDepartmentId = _resolveDepartmentIdFromMe();
    }
    _loadLookups();
  }

  /// Resolves `reportingDepartmentId` silently from `/auth/me` user data.
  String? _resolveDepartmentIdFromMe() {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) return null;
    final primaryId = user.primaryDepartment?.departmentId.trim();
    if (primaryId != null && primaryId.isNotEmpty) return primaryId;
    final siteMatch = user.departments
        .where((d) =>
            (d.siteId ?? '').trim() == widget.siteId.trim() &&
            d.departmentId.trim().isNotEmpty)
        .firstOrNull;
    if (siteMatch != null) return siteMatch.departmentId.trim();
    final flaggedPrimary = user.departments
        .where((d) => d.isPrimary && d.departmentId.trim().isNotEmpty)
        .firstOrNull;
    if (flaggedPrimary != null) return flaggedPrimary.departmentId.trim();
    final first = user.departments
        .where((d) => d.departmentId.trim().isNotEmpty)
        .firstOrNull;
    return first?.departmentId.trim();
  }

  @override
  void dispose() {
    _zoneCtrl.dispose();
    _floorCtrl.dispose();
    _activityCtrl.dispose();
    for (final c in _dynamicControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadLookups() async {
    setState(() => _loadingTypes = true);
    final cachedTypes = context.read<SafetyDocumentsBloc>().state.recordTypes;
    if (cachedTypes.isNotEmpty) {
      _recordTypes = cachedTypes;
      _matchInitialRecordType(cachedTypes);
    }

    try {
      final results = await Future.wait<dynamic>([
        _repo.listSubmittableRecordTypes(siteId: widget.siteId),
        _repo.listDepartments().catchError((_) => <Map<String, String>>[]),
        _repo
            .listContractors(siteId: widget.siteId)
            .catchError((_) => <Map<String, String>>[]),
        _repo
            .listEmployees(siteId: widget.siteId)
            .catchError((_) => <Map<String, String>>[]),
      ]);
      if (!mounted) return;
      final fetchedTypes = results[0] as List<SafetyRecordType>;
      setState(() {
        _recordTypes = fetchedTypes;
        _departments = results[1] as List<Map<String, String>>;
        _contractors = results[2] as List<Map<String, String>>;
        _employees = results[3] as List<Map<String, String>>;
        _loadingTypes = false;
      });
      _matchInitialRecordType(fetchedTypes);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingTypes = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load record types: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    }
  }

  void _matchInitialRecordType(List<SafetyRecordType> types) {
    if (types.isEmpty) return;
    SafetyRecordType? match;
    if (widget.editingRecord != null) {
      for (final t in types) {
        if (t.id == widget.editingRecord!.recordTypeId ||
            (widget.editingRecord!.recordTypeKey != null &&
                t.key == widget.editingRecord!.recordTypeKey)) {
          match = t;
          break;
        }
      }
    } else if (_selectedType == null) {
      match = types.first;
    }
    if (match != null) {
      _selectRecordType(match);
    }
  }

  Future<void> _selectRecordType(SafetyRecordType type) async {
    setState(() {
      _selectedType = type;
      _loadingDescriptor = type.fields.isEmpty;
    });
    _syncDynamicControllers(type.fields);
    if (type.fields.isNotEmpty) return;
    try {
      final detailed = await _repo.getRecordTypeDetail(type.id);
      if (!mounted || _selectedType?.id != type.id) return;
      setState(() {
        _selectedType = detailed;
        _loadingDescriptor = false;
      });
      _syncDynamicControllers(detailed.fields);
    } catch (_) {
      if (!mounted || _selectedType?.id != type.id) return;
      setState(() => _loadingDescriptor = false);
    }
  }

  void _syncDynamicControllers(List<SafetyRecordFieldDescriptor> fields) {
    for (final f in fields) {
      if (f.type == 'boolean') {
        if (f.required && !_dynamicValues.containsKey(f.key)) {
          _dynamicValues[f.key] = false;
        }
        continue;
      }
      if (f.type == 'select' || f.type == 'date') continue;
      final existing = _dynamicValues[f.key];
      final ctrl = _dynamicControllers.putIfAbsent(
        f.key,
        () => TextEditingController(
          text: existing != null ? existing.toString() : '',
        ),
      );
      if (existing != null && ctrl.text.isEmpty) {
        ctrl.text = existing.toString();
      }
    }
  }

  Future<void> _pickWorkDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _workDate.isAfter(today) ? today : _workDate,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (picked != null && mounted) {
      setState(() => _workDate = picked);
    }
  }

  Future<void> _pickAndUploadEvidence() async {
    if (_evidence.length >= _maxEvidenceCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 20 evidence files allowed per record.'),
          backgroundColor: AppPalette.warning,
        ),
      );
      return;
    }

    final choice = await AppBottomSheet.showOptions<String>(
      context,
      title: 'Attach Evidence',
      subtitle: 'JPEG, PNG, WEBP, GIF or PDF (max 10 MB)',
      icon: Icons.attach_file_rounded,
      options: const [
        AppBottomSheetOption(
          value: 'camera',
          label: 'Take Photo',
          icon: Icons.camera_alt_outlined,
        ),
        AppBottomSheetOption(
          value: 'gallery',
          label: 'Choose from Gallery',
          icon: Icons.photo_library_outlined,
        ),
        AppBottomSheetOption(
          value: 'file',
          label: 'Browse PDF / Image',
          icon: Icons.picture_as_pdf_outlined,
        ),
      ],
    );
    if (choice == null || !mounted) return;

    String? filePath;
    String? fileName;
    try {
      if (choice == 'camera' || choice == 'gallery') {
        final picker = ImagePicker();
        final xFile = await picker.pickImage(
          source:
              choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
          imageQuality: 85,
        );
        if (xFile != null) {
          filePath = xFile.path;
          fileName = xFile.name;
        }
      } else {
        final result = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'gif'],
        );
        if (result != null && result.files.single.path != null) {
          filePath = result.files.single.path!;
          fileName = result.files.single.name;
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not pick file: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    if (filePath == null || !mounted) return;
    final sizeBytes = await File(filePath).length();
    if (sizeBytes > _maxFileBytes) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File must be 10 MB or smaller.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    setState(() => _uploadingEvidence = true);
    try {
      final uploaded = await _mediaService.uploadSafetyEvidence(
        filePath: filePath,
        siteId: widget.siteId,
      );
      if (!mounted) return;
      setState(() {
        _evidence.add(
          _AttachedEvidence(
            documentId: uploaded.documentId,
            fileName: uploaded.fileName.isNotEmpty
                ? uploaded.fileName
                : (fileName ?? 'Evidence'),
            contentType: uploaded.contentType,
            sizeBytes:
                uploaded.sizeBytes > 0 ? uploaded.sizeBytes : sizeBytes,
            localPath: filePath,
          ),
        );
        _uploadingEvidence = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploadingEvidence = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    }
  }

  Map<String, dynamic> _collectValues() {
    final map = <String, dynamic>{};
    final fields = _selectedType?.fields ?? const [];
    for (final f in fields) {
      if (f.type == 'boolean') {
        if (_dynamicValues.containsKey(f.key)) {
          map[f.key] = _dynamicValues[f.key] == true;
        } else if (f.required) {
          map[f.key] = false;
        }
      } else if (f.type == 'select' || f.type == 'date') {
        final v = _dynamicValues[f.key];
        if (v != null && v.toString().trim().isNotEmpty) {
          map[f.key] = v.toString().trim();
        }
      } else if (f.type == 'number') {
        final raw = (_dynamicControllers[f.key]?.text ?? '').trim();
        if (raw.isNotEmpty) {
          final parsed = f.integerOnly ? int.tryParse(raw) : num.tryParse(raw);
          if (parsed != null) map[f.key] = parsed;
        }
      } else if (f.type == 'decimal') {
        final raw = (_dynamicControllers[f.key]?.text ?? '').trim();
        if (raw.isNotEmpty) {
          map[f.key] = raw;
        }
      } else {
        final raw = (_dynamicControllers[f.key]?.text ?? '').trim();
        if (raw.isNotEmpty) {
          map[f.key] = raw;
        }
      }
    }
    return map;
  }

  bool _validateBeforeSave({required bool submitNow}) {
    if (!_isEditing && _selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a record type.'),
          backgroundColor: AppPalette.warning,
        ),
      );
      return false;
    }
    if (_audienceMode == 'DEPARTMENT' &&
        (_audienceDepartmentId == null || _audienceDepartmentId!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an audience department.'),
          backgroundColor: AppPalette.warning,
        ),
      );
      return false;
    }
    if (_audienceMode == 'EMPLOYEES' && _audienceEmployeeIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one employee for audience.'),
          backgroundColor: AppPalette.warning,
        ),
      );
      return false;
    }
    if (submitNow && !(_formKey.currentState?.validate() ?? false)) {
      return false;
    }
    return true;
  }

  void _save({required bool submitNow}) {
    if (_uploadingEvidence) return;
    if (!_validateBeforeSave(submitNow: submitNow)) return;

    final workDateApi = DateFormat('yyyy-MM-dd').format(_workDate);
    final audience = SafetyRecordAudience(
      mode: _audienceMode,
      departmentId:
          _audienceMode == 'DEPARTMENT' ? _audienceDepartmentId : null,
      employeeIds: _audienceMode == 'EMPLOYEES'
          ? _audienceEmployeeIds.toList()
          : const [],
    );
    final values = _collectValues();
    final docIds = _evidence.map((e) => e.documentId).toList();
    final effectiveReportingDeptId =
        (_reportingDepartmentId != null && _reportingDepartmentId!.trim().isNotEmpty)
            ? _reportingDepartmentId!.trim()
            : _resolveDepartmentIdFromMe();

    _awaitingSave = true;
    final bloc = context.read<SafetyDocumentsBloc>();
    if (_isEditing) {
      final editing = _activeRecord!;
      bloc.add(
        UpdateSafetyRecordEvent(
          recordId: editing.id,
          request: UpdateSafetyRecordRequest(
            expectedVersion: editing.version,
            workDate: workDateApi,
            shiftKey: _shiftKey,
            reportingDepartmentId: effectiveReportingDeptId,
            contractorId: _contractorId,
            zone: _zoneCtrl.text.trim(),
            floor: _floorCtrl.text.trim(),
            workActivity: _activityCtrl.text.trim(),
            audience: audience,
            values: values,
            documentIds: docIds,
          ),
          submitAfterUpdate: submitNow,
          isResubmit: _isReturned,
        ),
      );
    } else {
      bloc.add(
        CreateSafetyRecordEvent(
          request: CreateSafetyRecordRequest(
            siteId: widget.siteId,
            recordTypeId: (_selectedType?.id ?? '').trim().isNotEmpty
                ? _selectedType!.id
                : null,
            recordTypeKey: (_selectedType?.id ?? '').trim().isEmpty
                ? _selectedType?.key
                : null,
            workDate: workDateApi,
            idempotencyKey: _idempotencyKey,
            shiftKey: _shiftKey,
            reportingDepartmentId: effectiveReportingDeptId,
            contractorId: _contractorId,
            zone: _zoneCtrl.text.trim(),
            floor: _floorCtrl.text.trim(),
            workActivity: _activityCtrl.text.trim(),
            audience: audience,
            values: values.isNotEmpty ? values : null,
            documentIds: docIds.isNotEmpty ? docIds : null,
          ),
          submitImmediately: submitNow,
        ),
      );
    }
  }

  Widget _buildSectionCard({
    required ThemeData theme,
    required String title,
    IconData? icon,
    required Widget child,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.45 : 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: theme.colorScheme.primary),
                const SizedBox(width: 7),
              ],
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildDynamicField(
    ThemeData theme,
    SafetyRecordFieldDescriptor field,
  ) {
    final labelText = field.required ? '${field.label} *' : field.label;

    if (field.type == 'boolean') {
      final val = _dynamicValues[field.key] == true;
      return SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(
          labelText,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        subtitle: field.description != null && field.description!.isNotEmpty
            ? Text(field.description!, style: const TextStyle(fontSize: 11.5))
            : null,
        value: val,
        onChanged: (v) => setState(() => _dynamicValues[field.key] = v),
      );
    }

    if (field.type == 'select' && field.options.isNotEmpty) {
      final current = _dynamicValues[field.key]?.toString();
      final validValue =
          field.options.any((o) => o.value == current) ? current : null;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: DropdownButtonFormField<String>(
          initialValue: validValue,
          decoration: InputDecoration(
            labelText: labelText,
            helperText: field.description,
            isDense: true,
          ),
          items: field.options
              .map(
                (o) => DropdownMenuItem<String>(
                  value: o.value,
                  child: Text(o.label, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _dynamicValues[field.key] = v),
          validator: (v) =>
              field.required && (v == null || v.isEmpty) ? 'Required' : null,
        ),
      );
    }

    if (field.type == 'date') {
      final current = _dynamicValues[field.key]?.toString() ?? '';
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: () async {
            final init = DateTime.tryParse(current) ?? DateTime.now();
            final picked = await showDatePicker(
              context: context,
              initialDate: init,
              firstDate: DateTime(2020),
              lastDate: DateTime(2035),
            );
            if (picked != null && mounted) {
              setState(() {
                _dynamicValues[field.key] =
                    DateFormat('yyyy-MM-dd').format(picked);
              });
            }
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: labelText,
              isDense: true,
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 17),
            ),
            child: Text(
              current.isNotEmpty
                  ? DateFormat('dd/MM/yyyy')
                      .format(DateTime.tryParse(current) ?? DateTime.now())
                  : 'Select date',
              style: TextStyle(
                fontSize: 13,
                color: current.isNotEmpty
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    final ctrl = _dynamicControllers.putIfAbsent(
      field.key,
      () => TextEditingController(
        text: _dynamicValues[field.key]?.toString() ?? '',
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: ctrl,
        maxLength: field.maxLength,
        maxLines: field.type == 'textarea' ? 3 : 1,
        keyboardType: field.type == 'number' || field.type == 'decimal'
            ? TextInputType.numberWithOptions(decimal: !field.integerOnly)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: field.placeholder,
          helperText: field.description,
          isDense: true,
          counterText: field.maxLength != null && field.maxLength! <= 300
              ? null
              : '',
        ),
        validator: (v) {
          final text = (v ?? '').trim();
          if (field.required && text.isEmpty) {
            return 'Required';
          }
          if (text.isEmpty) return null;
          if (field.maxLength != null && text.length > field.maxLength!) {
            return 'Max ${field.maxLength} characters';
          }
          if (field.type == 'number') {
            final parsed = num.tryParse(text);
            if (parsed == null) return 'Enter a valid number';
            if (field.integerOnly && int.tryParse(text) == null) {
              return 'Enter a whole number';
            }
            if (field.min != null && parsed < field.min!) {
              return 'Must be ≥ ${field.min}';
            }
            if (field.max != null && parsed > field.max!) {
              return 'Must be ≤ ${field.max}';
            }
          }
          if (field.type == 'decimal' &&
              !RegExp(r'^[+-]?\d+(\.\d+)?$').hasMatch(text)) {
            return 'Enter a valid decimal number';
          }
          return null;
        },
      ),
    );
  }

  Future<void> _pickAudienceEmployees() async {
    final temp = Set<String>.from(_audienceEmployeeIds);
    final selected = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(ctx).height * 0.65,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Select Employees',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, temp),
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: _employees.length,
                    itemBuilder: (_, idx) {
                      final emp = _employees[idx];
                      final id = emp['id'] ?? '';
                      final checked = temp.contains(id);
                      return CheckboxListTile(
                        value: checked,
                        title: Text(
                          emp['name'] ?? id,
                          style: const TextStyle(fontSize: 13.5),
                        ),
                        onChanged: (v) {
                          setSheetState(() {
                            if (v == true) {
                              if (temp.length < 50) temp.add(id);
                            } else {
                              temp.remove(id);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        _audienceEmployeeIds
          ..clear()
          ..addAll(selected);
      });
    }
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;

    return BlocConsumer<SafetyDocumentsBloc, SafetyDocumentsState>(
      listener: (context, state) {
        if (!_awaitingSave) return;
        if (!state.isSubmittingRecord) {
          if (state.recordActionSuccess != null) {
            _awaitingSave = false;
            final msg = state.recordActionSuccess!;
            final saved = state.lastSavedRecord;
            context
                .read<SafetyDocumentsBloc>()
                .add(const ClearSafetyRecordActionEvent());
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(msg),
                backgroundColor: AppPalette.success,
              ),
            );
            Navigator.of(context).pop(saved ?? true);
          } else if (state.recordActionError != null) {
            _awaitingSave = false;
            final msg = state.recordActionError!;
            final savedDraft = state.lastSavedRecord;
            if (savedDraft != null) {
              setState(() => _activeRecord = savedDraft);
            }
            context
                .read<SafetyDocumentsBloc>()
                .add(const ClearSafetyRecordActionEvent());
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(msg),
                backgroundColor: AppPalette.danger,
              ),
            );
          }
        }
      },
      builder: (context, state) {
        final busy = state.isSubmittingRecord || _uploadingEvidence;
        final title = _isEditing
            ? (_isReturned ? 'Fix & Resubmit' : 'Edit Draft Record')
            : 'New Safety Record';

        return Scaffold(
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                border: Border(
                  top: BorderSide(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.5),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: busy ? null : () => _save(submitNow: false),
                      child: const Text(
                        'Save Draft',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: busy ? null : () => _save(submitNow: true),
                      icon: state.isSubmittingRecord
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        _isReturned ? 'Resubmit' : 'Submit Record',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: Column(
            children: [
              Container(
                color: primary,
                padding: EdgeInsets.fromLTRB(12, topPad + 6, 12, 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Draft saved first, validated on submit',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      if (_isReturned &&
                          (_activeRecord?.returnReason ?? '')
                              .trim()
                              .isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppPalette.warning.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppPalette.warning.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: AppPalette.warning,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Returned: ${_activeRecord!.returnReason!}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppPalette.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      _buildSectionCard(
                        theme: theme,
                        title: 'Record Type & Date',
                        icon: Icons.assignment_outlined,
                        child: Column(
                          children: [
                            if (_loadingTypes && _recordTypes.isEmpty)
                              const LinearProgressIndicator(minHeight: 2)
                            else if (_isEditing)
                              InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Record Type',
                                  isDense: true,
                                ),
                                child: Text(
                                  _selectedType?.name ??
                                      _activeRecord!.displayTypeName,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            else
                              DropdownButtonFormField<String>(
                                initialValue: _selectedType?.id,
                                decoration: const InputDecoration(
                                  labelText: 'Record Type *',
                                  isDense: true,
                                ),
                                items: _recordTypes
                                    .map(
                                      (t) => DropdownMenuItem<String>(
                                        value: t.id,
                                        child: Text(
                                          t.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (id) {
                                  final matched = _recordTypes
                                      .where((t) => t.id == id)
                                      .firstOrNull;
                                  if (matched != null) {
                                    _selectRecordType(matched);
                                  }
                                },
                                validator: (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                              ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: _pickWorkDate,
                                    child: InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'Work Date *',
                                        isDense: true,
                                        suffixIcon: Icon(
                                          Icons.calendar_today_outlined,
                                          size: 16,
                                        ),
                                      ),
                                      child: Text(
                                        DateFormat('dd/MM/yyyy')
                                            .format(_workDate),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _shiftKey,
                                    decoration: const InputDecoration(
                                      labelText: 'Shift',
                                      isDense: true,
                                    ),
                                    items: _shiftOptions
                                        .map(
                                          (s) => DropdownMenuItem<String>(
                                            value: s,
                                            child: Text(s),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) =>
                                        setState(() => _shiftKey = v),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_loadingDescriptor)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: LinearProgressIndicator(minHeight: 2),
                        )
                      else if ((_selectedType?.fields ?? const []).isNotEmpty)
                        _buildSectionCard(
                          theme: theme,
                          title: 'Record Details',
                          icon: Icons.checklist_rounded,
                          child: Column(
                            children: _selectedType!.fields
                                .map((f) => _buildDynamicField(theme, f))
                                .toList(),
                          ),
                        ),
                      _buildSectionCard(
                        theme: theme,
                        title: 'Location & Context',
                        icon: Icons.location_on_outlined,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _zoneCtrl,
                                    maxLength: 120,
                                    decoration: const InputDecoration(
                                      labelText: 'Zone',
                                      hintText: 'e.g. Block C',
                                      isDense: true,
                                      counterText: '',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: _floorCtrl,
                                    maxLength: 60,
                                    decoration: const InputDecoration(
                                      labelText: 'Floor / Level',
                                      hintText: 'e.g. L2',
                                      isDense: true,
                                      counterText: '',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _activityCtrl,
                              maxLength: 200,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Work Activity',
                                hintText: 'Short activity summary',
                                isDense: true,
                              ),
                            ),
                            if (_contractors.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              DropdownButtonFormField<String>(
                                initialValue: _contractors.any(
                                  (c) => c['id'] == _contractorId,
                                )
                                    ? _contractorId
                                    : null,
                                decoration: const InputDecoration(
                                  labelText: 'Contractor (Optional)',
                                  isDense: true,
                                ),
                                items: _contractors
                                    .map(
                                      (c) => DropdownMenuItem<String>(
                                        value: c['id'],
                                        child: Text(
                                          c['name'] ?? '',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _contractorId = v),
                              ),
                            ],
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        theme: theme,
                        title: 'Audience',
                        icon: Icons.groups_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              children: ['SITE', 'DEPARTMENT', 'EMPLOYEES']
                                  .map((mode) {
                                final sel = _audienceMode == mode;
                                final label = mode == 'SITE'
                                    ? 'Site'
                                    : (mode == 'DEPARTMENT'
                                        ? 'Department'
                                        : 'Employees');
                                return ChoiceChip(
                                  label: Text(label),
                                  selected: sel,
                                  onSelected: (_) =>
                                      setState(() => _audienceMode = mode),
                                );
                              }).toList(),
                            ),
                            if (_audienceMode == 'DEPARTMENT' &&
                                _departments.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              DropdownButtonFormField<String>(
                                initialValue: _departments.any(
                                  (d) => d['id'] == _audienceDepartmentId,
                                )
                                    ? _audienceDepartmentId
                                    : null,
                                decoration: const InputDecoration(
                                  labelText: 'Target Department *',
                                  isDense: true,
                                ),
                                items: _departments
                                    .map(
                                      (d) => DropdownMenuItem<String>(
                                        value: d['id'],
                                        child: Text(
                                          d['name'] ?? '',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _audienceDepartmentId = v),
                              ),
                            ],
                            if (_audienceMode == 'EMPLOYEES') ...[
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: _employees.isEmpty
                                    ? null
                                    : _pickAudienceEmployees,
                                icon: const Icon(Icons.person_add_outlined,
                                    size: 18),
                                label: Text(
                                  _audienceEmployeeIds.isEmpty
                                      ? 'Select Employees'
                                      : '${_audienceEmployeeIds.length} Selected',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      _buildSectionCard(
                        theme: theme,
                        title: 'Evidence Files (${_evidence.length}/20)',
                        icon: Icons.attach_file_rounded,
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: _uploadingEvidence
                                  ? null
                                  : _pickAndUploadEvidence,
                              child: Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: primary.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (_uploadingEvidence)
                                      const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    else
                                      Icon(
                                        Icons.cloud_upload_outlined,
                                        color: primary,
                                        size: 20,
                                      ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _uploadingEvidence
                                          ? 'Uploading evidence...'
                                          : 'Upload Photo or PDF',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_evidence.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              for (var i = 0; i < _evidence.length; i++)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme.surfaceContainerHighest
                                        .withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      if (_evidence[i].localPath != null &&
                                          _evidence[i].isImage)
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.file(
                                            File(_evidence[i].localPath!),
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      else
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: (_evidence[i].isPdf
                                                    ? AppPalette.danger
                                                    : primary)
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                            _evidence[i].isPdf
                                                ? Icons.picture_as_pdf_outlined
                                                : Icons.image_outlined,
                                            size: 20,
                                            color: _evidence[i].isPdf
                                                ? AppPalette.danger
                                                : primary,
                                          ),
                                        ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _evidence[i].fileName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (_evidence[i].sizeBytes > 0)
                                              Text(
                                                _formatSize(
                                                  _evidence[i].sizeBytes,
                                                ),
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () => setState(
                                          () => _evidence.removeAt(i),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
