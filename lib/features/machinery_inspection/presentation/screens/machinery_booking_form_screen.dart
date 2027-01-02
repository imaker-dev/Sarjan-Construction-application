import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/widgets/machine_photo_thumb.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';
import 'package:uuid/uuid.dart';

class _BookingAttachmentMeta {
  final String documentId;
  final String? linkId;
  final String title;
  final String fileName;
  final bool isPdf;

  const _BookingAttachmentMeta({
    required this.documentId,
    this.linkId,
    required this.title,
    required this.fileName,
    this.isPdf = false,
  });
}

class MachineryBookingFormScreen extends StatefulWidget {
  final AvailableMachineRef? initialMachine;
  final String? siteId;
  final String? initialCategoryId;
  final String? initialDepartmentId;
  final DateTime? initialStartAt;
  final DateTime? initialEndAt;
  final MachineryRequestItem? existingRequest;

  const MachineryBookingFormScreen({
    super.key,
    this.initialMachine,
    this.siteId,
    this.initialCategoryId,
    this.initialDepartmentId,
    this.initialStartAt,
    this.initialEndAt,
    this.existingRequest,
  });

  bool get isEditMode => existingRequest != null;

  @override
  State<MachineryBookingFormScreen> createState() =>
      _MachineryBookingFormScreenState();
}

class _MachineryBookingFormScreenState
    extends State<MachineryBookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = ServiceLocator.instance.get<MachineryInspectionRepository>();
  final _docsRepo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
  final _dtFmt = DateFormat('dd MMM yyyy, hh:mm a');

  static const _purposes = <String>[
    'FOUNDATION_WORK',
    'EARTHWORK',
    'MATERIAL_HANDLING',
    'LIFTING',
    'TRANSPORT',
    'CONCRETE_WORK',
    'MAINTENANCE_SUPPORT',
    'OTHER',
  ];

  static const _priorities = <String>['LOW', 'NORMAL', 'HIGH', 'URGENT'];
  static const _capacityUnits = <String>[
    'TON',
    'KG',
    'CUM',
    'LITRE',
    'KVA',
    'KW',
    'HP',
  ];

  late final String _idempotencyKey;
  late String _siteId;
  String _selectionMode = 'MACHINE';
  String? _machineId;
  String? _categoryId;
  String? _requestingDepartmentId;
  String? _machineryDepartmentId;
  String _purpose = 'LIFTING';
  String _priority = 'NORMAL';
  bool _operatorRequired = true;
  String? _responsibleEmployeeId;
  String? _supervisorEmployeeId;
  DateTime? _requestedStartAt;
  DateTime? _requestedEndAt;

  final _workTitleCtrl = TextEditingController();
  final _workDescCtrl = TextEditingController();
  final _purposeDetailsCtrl = TextEditingController();
  final _prodMinutesCtrl = TextEditingController();
  final _workZoneCtrl = TextEditingController();
  final _workBlockCtrl = TextEditingController();
  final _workFloorCtrl = TextEditingController();
  final _workLandmarkCtrl = TextEditingController();
  final _gpsLatCtrl = TextEditingController();
  final _gpsLngCtrl = TextEditingController();
  final _gpsAccuracyCtrl = TextEditingController();
  final _workQtyCtrl = TextEditingController();
  final _workQtyUnitCtrl = TextEditingController();
  final _capValueCtrl = TextEditingController();
  String _capUnit = 'TON';
  final _attachmentReqCtrl = TextEditingController();
  final _attachmentReqCountCtrl = TextEditingController(text: '1');
  final _justificationCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  final List<String> _attachmentDocIds = [];
  final Map<String, _BookingAttachmentMeta> _attachmentMeta = {};
  final Map<String, Future<Uint8List?>> _thumbFutures = {};

  bool _loadingLookups = true;
  bool _saving = false;
  bool _submitting = false;
  bool _uploadingDoc = false;
  bool _capturingGps = false;
  bool _machineExpanded = false;

  List<NamedEntityRef> _departments = const [];
  List<NamedEntityRef> _categories = const [];
  List<NamedEntityRef> _team = const [];
  List<MachineAvailabilityItem> _machines = const [];

  String? get _selectedMachineCapacityUnit {
    if (_machineId == null || _machineId!.isEmpty) return null;
    final match = _machines.where((m) => m.machine.id == _machineId).firstOrNull;
    final unit = match?.machine.capacityUnit?.trim();
    return (unit == null || unit.isEmpty) ? null : unit;
  }

  bool get _selectedMachineHasNoCapacity {
    if (_selectionMode != 'MACHINE' ||
        _machineId == null ||
        _machineId!.isEmpty) {
      return false;
    }
    final match = _machines.where((m) => m.machine.id == _machineId).firstOrNull;
    if (match == null) return false;
    final unit = match.machine.capacityUnit?.trim();
    return unit == null || unit.isEmpty;
  }

  List<String> get _categoryCapacityUnits {
    if (_categoryId != null && _categoryId!.isNotEmpty) {
      final cat = _categories.where((c) => c.id == _categoryId).firstOrNull;
      if (cat != null && cat.capacityUnits.isNotEmpty) {
        return cat.capacityUnits;
      }
    }
    return _capacityUnits;
  }

  String? get _effectiveCapacityUnit {
    if (_selectionMode == 'MACHINE' &&
        _machineId != null &&
        _machineId!.isNotEmpty) {
      return _selectedMachineCapacityUnit;
    }
    final units = _categoryCapacityUnits;
    return units.contains(_capUnit) ? _capUnit : units.first;
  }

  @override
  void initState() {
    super.initState();
    _idempotencyKey = 'mreq-${const Uuid().v4()}';
    final user = context.read<AuthBloc>().state.user;
    final anchor = user?.resolveAttendanceAnchor();

    final existing = widget.existingRequest;
    if (existing != null) {
      _siteId = existing.siteId;
      _selectionMode = existing.selectionMode;
      _machineId = existing.machineId;
      _categoryId = existing.categoryId;
      _requestingDepartmentId = existing.requestingDepartmentId;
      _machineryDepartmentId = existing.machineryDepartmentId;
      _purpose = _purposes.contains(existing.purpose)
          ? existing.purpose
          : 'OTHER';
      _priority = _priorities.contains(existing.priority)
          ? existing.priority
          : 'NORMAL';
      _operatorRequired = existing.operatorRequired;
      _responsibleEmployeeId = existing.responsibleEmployeeId;
      _supervisorEmployeeId = existing.supervisorEmployeeId;
      _requestedStartAt = existing.requestedStartAt?.toLocal();
      _requestedEndAt = existing.requestedEndAt?.toLocal();

      _workTitleCtrl.text = existing.workTitle;
      _workDescCtrl.text = existing.workDescription ?? '';
      _purposeDetailsCtrl.text = existing.purposeDetails ?? '';
      _prodMinutesCtrl.text =
          existing.estimatedProductiveMinutes?.toString() ?? '';
      _workZoneCtrl.text = existing.workZone ?? '';
      _workBlockCtrl.text = existing.workBlock ?? '';
      _workFloorCtrl.text = existing.workFloor ?? '';
      _workLandmarkCtrl.text = existing.workLandmark ?? '';
      _gpsLatCtrl.text = existing.gpsLat?.toString() ?? '';
      _gpsLngCtrl.text = existing.gpsLng?.toString() ?? '';
      _gpsAccuracyCtrl.text = existing.gpsAccuracyM?.toString() ?? '';
      _workQtyCtrl.text = existing.workQuantity?.toString() ?? '';
      _workQtyUnitCtrl.text = existing.workQuantityUnit ?? '';
      if (existing.capacityRequirement != null) {
        _capValueCtrl.text = existing.capacityRequirement!.capacityValue
            .toString();
        if (_capacityUnits.contains(
          existing.capacityRequirement!.capacityUnit,
        )) {
          _capUnit = existing.capacityRequirement!.capacityUnit;
        }
      }
      if (existing.attachmentRequirement is Map) {
        final m = existing.attachmentRequirement as Map;
        final items = m['items'];
        if (items is List) {
          if (items.isNotEmpty &&
              items.first is Map &&
              (items.first as Map)['count'] != null) {
            _attachmentReqCountCtrl.text = (items.first as Map)['count']
                .toString();
          }
          if (items.isNotEmpty &&
              items.first is Map &&
              (items.first as Map)['count'] != null) {
            _attachmentReqCountCtrl.text = (items.first as Map)['count']
                .toString();
          }
          _attachmentReqCtrl.text = items
              .map((e) {
                if (e is Map) {
                  return (e['attachmentTypeKey'] ??
                          e['name'] ??
                          e['type'] ??
                          e['label'] ??
                          e.values.firstOrNull ??
                          '')
                      .toString();
                }
                return e.toString();
              })
              .where((s) => s.isNotEmpty)
              .join(', ');
        } else {
          _attachmentReqCtrl.text =
              (m['notes'] ??
                      m['description'] ??
                      m['name'] ??
                      m.values.firstOrNull ??
                      '')
                  .toString();
        }
      } else if (existing.attachmentRequirement != null) {
        _attachmentReqCtrl.text = existing.attachmentRequirement.toString();
      }
      _justificationCtrl.text = existing.justification ?? '';
      _remarksCtrl.text = existing.remarks ?? '';
      _attachmentDocIds.addAll(existing.attachmentDocumentIds);
    } else {
      _siteId =
          widget.siteId ??
          widget.initialMachine?.siteId ??
          anchor?.siteId ??
          '';
      if (widget.initialMachine != null) {
        _selectionMode = 'MACHINE';
        _machineId = widget.initialMachine!.id;
        _categoryId = widget.initialMachine!.categoryId;
      } else if (widget.initialCategoryId != null &&
          widget.initialCategoryId!.isNotEmpty) {
        _selectionMode = 'CATEGORY';
        _categoryId = widget.initialCategoryId;
      } else {
        _selectionMode = 'MACHINE';
      }
      _requestingDepartmentId =
          widget.initialDepartmentId ?? user?.primaryDepartment?.departmentId;
      _responsibleEmployeeId = user?.employeeId;

      final now = DateTime.now();
      _requestedStartAt =
          widget.initialStartAt?.toLocal() ??
          DateTime(
            now.year,
            now.month,
            now.day,
            8,
            0,
          ).add(const Duration(days: 1));
      _requestedEndAt =
          widget.initialEndAt?.toLocal() ??
          DateTime(
            now.year,
            now.month,
            now.day,
            17,
            0,
          ).add(const Duration(days: 1));
    }

    _workTitleCtrl.addListener(_onFormFieldChanged);
    _purposeDetailsCtrl.addListener(_onFormFieldChanged);
    _workQtyCtrl.addListener(_onFormFieldChanged);
    _workQtyUnitCtrl.addListener(_onFormFieldChanged);
    _gpsLatCtrl.addListener(_onFormFieldChanged);
    _gpsLngCtrl.addListener(_onFormFieldChanged);
    _capValueCtrl.addListener(_onFormFieldChanged);
    _prodMinutesCtrl.addListener(_onFormFieldChanged);
    _attachmentReqCtrl.addListener(_onFormFieldChanged);
    _attachmentReqCountCtrl.addListener(_onFormFieldChanged);
    _loadLookups();
  }

  void _onFormFieldChanged() {
    if (mounted) setState(() {});
  }

  bool get _isFormValid {
    if (_siteId.isEmpty) return false;
    if (_requestingDepartmentId == null || _requestingDepartmentId!.isEmpty) {
      return false;
    }
    if (_selectionMode == 'MACHINE' &&
        (_machineId == null || _machineId!.isEmpty)) {
      return false;
    }
    if (_selectionMode == 'CATEGORY' &&
        (_categoryId == null || _categoryId!.isEmpty)) {
      return false;
    }
    if (_workTitleCtrl.text.trim().isEmpty) return false;
    if (_purpose == 'OTHER' && _purposeDetailsCtrl.text.trim().isEmpty) {
      return false;
    }
    if (_requestedStartAt == null || _requestedEndAt == null) return false;
    if (!_requestedEndAt!.isAfter(_requestedStartAt!)) return false;
    final qtySet = _workQtyCtrl.text.trim().isNotEmpty;
    final unitSet = _workQtyUnitCtrl.text.trim().isNotEmpty;
    if (qtySet != unitSet) return false;
    if (qtySet && (double.tryParse(_workQtyCtrl.text.trim()) ?? -1) < 0) {
      return false;
    }
    final capSet = _capValueCtrl.text.trim().isNotEmpty;
    if (capSet && (double.tryParse(_capValueCtrl.text.trim()) ?? 0) <= 0) {
      return false;
    }
    final prodSet = _prodMinutesCtrl.text.trim().isNotEmpty;
    if (prodSet && (int.tryParse(_prodMinutesCtrl.text.trim()) ?? 0) <= 0) {
      return false;
    }
    final latSet = _gpsLatCtrl.text.trim().isNotEmpty;
    final lngSet = _gpsLngCtrl.text.trim().isNotEmpty;
    if (latSet != lngSet) return false;
    if (latSet &&
        (double.tryParse(_gpsLatCtrl.text.trim()) == null ||
            double.tryParse(_gpsLngCtrl.text.trim()) == null)) {
      return false;
    }
    if (_attachmentReqCtrl.text.trim().isNotEmpty) {
      final cnt = int.tryParse(_attachmentReqCountCtrl.text.trim());
      if (cnt == null || cnt < 1 || cnt > 50) return false;
    }
    if (_attachmentDocIds.length > 10) return false;
    return true;
  }

  @override
  void dispose() {
    _workTitleCtrl.removeListener(_onFormFieldChanged);
    _purposeDetailsCtrl.removeListener(_onFormFieldChanged);
    _workQtyCtrl.removeListener(_onFormFieldChanged);
    _workQtyUnitCtrl.removeListener(_onFormFieldChanged);
    _gpsLatCtrl.removeListener(_onFormFieldChanged);
    _gpsLngCtrl.removeListener(_onFormFieldChanged);
    _capValueCtrl.removeListener(_onFormFieldChanged);
    _prodMinutesCtrl.removeListener(_onFormFieldChanged);
    _attachmentReqCtrl.removeListener(_onFormFieldChanged);
    _attachmentReqCountCtrl.removeListener(_onFormFieldChanged);
    _workTitleCtrl.dispose();
    _workDescCtrl.dispose();
    _purposeDetailsCtrl.dispose();
    _prodMinutesCtrl.dispose();
    _workZoneCtrl.dispose();
    _workBlockCtrl.dispose();
    _workFloorCtrl.dispose();
    _workLandmarkCtrl.dispose();
    _gpsLatCtrl.dispose();
    _gpsLngCtrl.dispose();
    _gpsAccuracyCtrl.dispose();
    _workQtyCtrl.dispose();
    _workQtyUnitCtrl.dispose();
    _capValueCtrl.dispose();
    _attachmentReqCtrl.dispose();
    _attachmentReqCountCtrl.dispose();
    _justificationCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLookups() async {
    setState(() => _loadingLookups = true);
    try {
      final results = await Future.wait([
        if (_siteId.isNotEmpty)
          _repo.listSiteDepartments(_siteId)
        else
          Future.value(const <NamedEntityRef>[]),
        _repo.listMachineCategories(),
        if (_siteId.isNotEmpty)
          _repo.listSiteTeam(_siteId)
        else
          Future.value(const <NamedEntityRef>[]),
        _repo.listMachinesAvailability(
          siteId: _siteId.isNotEmpty ? _siteId : null,
          limit: 100,
        ),
        if (_siteId.isNotEmpty && _attachmentDocIds.isNotEmpty)
          _docsRepo.listRegisterDocuments(
            scopeType: RegisterScopeType.site,
            scopeId: _siteId,
          )
        else
          Future.value(const <SafetyDocument>[]),
      ]);
      if (!mounted) return;
      final depts = results[0] as List<NamedEntityRef>;
      final cats = results[1] as List<NamedEntityRef>;
      final team = results[2] as List<NamedEntityRef>;
      final avail =
          results[3]
              as ({List<MachineAvailabilityItem> items, String? nextCursor});
      final siteDocs = results[4] as List<SafetyDocument>;

      for (final d in siteDocs) {
        final docId = d.documentId.isNotEmpty ? d.documentId : d.id;
        if (_attachmentDocIds.contains(docId)) {
          final isPdf =
              (d.contentType ?? '').toLowerCase().contains('pdf') ||
              (d.fileName ?? '').toLowerCase().endsWith('.pdf');
          _attachmentMeta[docId] = _BookingAttachmentMeta(
            documentId: docId,
            linkId: d.id,
            title: d.title.isNotEmpty ? d.title : (d.fileName ?? docId),
            fileName: d.fileName ?? (d.title.isNotEmpty ? d.title : docId),
            isPdf: isPdf,
          );
        }
      }

      setState(() {
        _departments = depts;
        _categories = cats;
        _team = team;
        _machines = avail.items;
        if (_requestingDepartmentId != null &&
            !_departments.any((d) => d.id == _requestingDepartmentId)) {
          _requestingDepartmentId = _departments.isNotEmpty
              ? _departments.first.id
              : null;
        } else if (_requestingDepartmentId == null && _departments.isNotEmpty) {
          _requestingDepartmentId = _departments.first.id;
        }
        if (_responsibleEmployeeId != null &&
            !_team.any((e) => e.id == _responsibleEmployeeId)) {
          _responsibleEmployeeId = null;
        }
        if (_supervisorEmployeeId != null &&
            !_team.any((e) => e.id == _supervisorEmployeeId)) {
          _supervisorEmployeeId = null;
        }
        _loadingLookups = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingLookups = false);
    }
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initial =
        (isStart ? _requestedStartAt : _requestedEndAt) ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _requestedStartAt = combined;
        if (_requestedEndAt != null && !_requestedEndAt!.isAfter(combined)) {
          _requestedEndAt = combined.add(const Duration(hours: 4));
        }
      } else {
        _requestedEndAt = combined;
      }
    });
  }

  Future<void> _pickOrUploadAttachment() async {
    if (_attachmentDocIds.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 10 attachments allowed.')),
      );
      return;
    }
    if (_siteId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Site ID is required to attach files.')),
      );
      return;
    }

    final action = await showSpringModalBottomSheet<String>(
      context: context,
      isScrollControlled: false,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.upload_file_rounded),
              title: const Text('Upload New Document'),
              onTap: () => Navigator.pop(ctx, 'upload'),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open_rounded),
              title: const Text('Select from Site Documents'),
              onTap: () => Navigator.pop(ctx, 'pick'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;

    if (action == 'upload') {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      final file = picked?.files.singleOrNull;
      final path = file?.path;
      if (path == null || !mounted) return;

      setState(() => _uploadingDoc = true);
      try {
        final doc = await _docsRepo.uploadRegisterDocument(
          scopeType: RegisterScopeType.site,
          scopeId: _siteId,
          filePath: path,
          title: file?.name ?? 'Booking Attachment',
        );
        final docId = doc.documentId.isNotEmpty ? doc.documentId : doc.id;
        final fileName = doc.fileName ?? file?.name ?? docId;
        final isPdf =
            (doc.contentType ?? '').toLowerCase().contains('pdf') ||
            fileName.toLowerCase().endsWith('.pdf');
        if (!mounted) return;
        setState(() {
          if (!_attachmentDocIds.contains(docId)) {
            _attachmentDocIds.add(docId);
          }
          _attachmentReqCountCtrl.text =
              (_attachmentDocIds.isNotEmpty ? _attachmentDocIds.length : 1)
                  .clamp(1, 50)
                  .toString();
          _attachmentMeta[docId] = _BookingAttachmentMeta(
            documentId: docId,
            linkId: doc.id,
            title: doc.title.isNotEmpty ? doc.title : fileName,
            fileName: fileName,
            isPdf: isPdf,
          );
        });
      } catch (e) {
        if (!mounted) return;
        _showError('Upload failed: $e');
      } finally {
        if (mounted) setState(() => _uploadingDoc = false);
      }
      return;
    }

    setState(() => _uploadingDoc = true);
    List<SafetyDocument> siteDocs = const [];
    try {
      siteDocs = await _docsRepo.listRegisterDocuments(
        scopeType: RegisterScopeType.site,
        scopeId: _siteId,
      );
    } catch (e) {
      if (mounted) {
        _showError('Failed to load site documents: $e');
      }
    } finally {
      if (mounted) setState(() => _uploadingDoc = false);
    }
    if (!mounted) return;
    if (siteDocs.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No site documents found.')));
      return;
    }

    var docSearch = '';
    final selected = await showSpringModalBottomSheet<SafetyDocument>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final theme = Theme.of(ctx);
          final q = docSearch.trim().toLowerCase();
          final filteredDocs = q.isEmpty
              ? siteDocs
              : siteDocs.where((d) {
                  final title = d.title.toLowerCase();
                  final file = (d.fileName ?? '').toLowerCase();
                  final type = d.documentType.apiValue.toLowerCase();
                  return title.contains(q) ||
                      file.contains(q) ||
                      type.contains(q);
                }).toList();

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.78,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Select Site Document',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search documents...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: docSearch.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () =>
                                      setSheetState(() => docSearch = ''),
                                )
                              : null,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onChanged: (v) => setSheetState(() => docSearch = v),
                      ),
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: filteredDocs.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(24),
                              child: Text('No matching site documents'),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              itemCount: filteredDocs.length,
                              itemBuilder: (_, idx) {
                                final d = filteredDocs[idx];
                                final dId = d.documentId.isNotEmpty
                                    ? d.documentId
                                    : d.id;
                                final fName = d.fileName ?? d.title;
                                final isPdf =
                                    (d.contentType ?? '')
                                        .toLowerCase()
                                        .contains('pdf') ||
                                    fName.toLowerCase().endsWith('.pdf');
                                return ListTile(
                                  leading: _buildThumbLeading(
                                    docId: dId,
                                    isPdf: isPdf,
                                    linkId: d.id,
                                  ),
                                  title: Text(
                                    d.title.isNotEmpty
                                        ? d.title
                                        : (d.fileName ?? d.id),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    [
                                      d.documentType.apiValue,
                                      if (d.fileName != null &&
                                          d.fileName!.isNotEmpty)
                                        d.fileName!,
                                    ].join(' • '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Preview Document',
                                    icon: const Icon(
                                      Icons.visibility_outlined,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      _attachmentMeta[dId] =
                                          _BookingAttachmentMeta(
                                            documentId: dId,
                                            linkId: d.id,
                                            title: d.title.isNotEmpty
                                                ? d.title
                                                : fName,
                                            fileName: fName,
                                            isPdf: isPdf,
                                          );
                                      _previewAttachment(dId);
                                    },
                                  ),
                                  onTap: () => Navigator.pop(ctx, d),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    if (selected != null && mounted) {
      final docId = selected.documentId.isNotEmpty
          ? selected.documentId
          : selected.id;
      final fileName =
          selected.fileName ??
          (selected.title.isNotEmpty ? selected.title : docId);
      final isPdf =
          (selected.contentType ?? '').toLowerCase().contains('pdf') ||
          fileName.toLowerCase().endsWith('.pdf');
      setState(() {
        if (!_attachmentDocIds.contains(docId)) {
          _attachmentDocIds.add(docId);
        }
        _attachmentReqCountCtrl.text =
            (_attachmentDocIds.isNotEmpty ? _attachmentDocIds.length : 1)
                .clamp(1, 50)
                .toString();
        _attachmentMeta[docId] = _BookingAttachmentMeta(
          documentId: docId,
          linkId: selected.id,
          title: selected.title.isNotEmpty ? selected.title : fileName,
          fileName: fileName,
          isPdf: isPdf,
        );
      });
    }
  }

  Future<Uint8List> _fetchAttachmentBytes(String docId) async {
    var meta = _attachmentMeta[docId];
    var linkId = meta?.linkId;

    if ((linkId == null || linkId.isEmpty) && _siteId.isNotEmpty) {
      final docs = await _docsRepo.listRegisterDocuments(
        scopeType: RegisterScopeType.site,
        scopeId: _siteId,
      );
      for (final d in docs) {
        if (d.documentId == docId || d.id == docId) {
          linkId = d.id;
          final fileName = d.fileName ?? (d.title.isNotEmpty ? d.title : docId);
          final isPdf =
              (d.contentType ?? '').toLowerCase().contains('pdf') ||
              fileName.toLowerCase().endsWith('.pdf');
          meta = _BookingAttachmentMeta(
            documentId: docId,
            linkId: d.id,
            title: d.title.isNotEmpty ? d.title : fileName,
            fileName: fileName,
            isPdf: isPdf,
          );
          _attachmentMeta[docId] = meta;
          break;
        }
      }
    }

    if (_siteId.isEmpty || linkId == null || linkId.isEmpty) {
      throw Exception('Document preview is unavailable');
    }

    return _docsRepo.downloadRegisterDocumentBytes(
      scopeType: RegisterScopeType.site,
      scopeId: _siteId,
      linkId: linkId,
      disposition: 'inline',
    );
  }

  Future<Uint8List?> _getThumbFuture(String docId, {String? linkId}) {
    return _thumbFutures.putIfAbsent(docId, () async {
      try {
        if (_siteId.isEmpty) return null;
        if (linkId != null && linkId.isNotEmpty) {
          return await _docsRepo.downloadRegisterDocumentBytes(
            scopeType: RegisterScopeType.site,
            scopeId: _siteId,
            linkId: linkId,
            disposition: 'inline',
          );
        }
        return await _fetchAttachmentBytes(docId);
      } catch (_) {
        return null;
      }
    });
  }

  Widget _buildThumbLeading({
    required String docId,
    required bool isPdf,
    String? linkId,
  }) {
    final theme = Theme.of(context);
    if (isPdf) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.10),
        child: Icon(
          Icons.picture_as_pdf_outlined,
          size: 20,
          color: theme.colorScheme.primary,
        ),
      );
    }
    return FutureBuilder<Uint8List?>(
      future: _getThumbFuture(docId, linkId: linkId),
      builder: (_, snap) {
        final bytes = snap.data;
        if (bytes != null && bytes.isNotEmpty) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.memory(
              bytes,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(
                Icons.image_outlined,
                size: 22,
                color: theme.colorScheme.primary,
              ),
            ),
          );
        }
        return CircleAvatar(
          radius: 20,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.10),
          child: Icon(
            Icons.image_outlined,
            size: 20,
            color: theme.colorScheme.primary,
          ),
        );
      },
    );
  }

  Future<void> _previewAttachment(String docId) async {
    final meta = _attachmentMeta[docId];
    final title = meta?.title ?? 'Document';
    final fileName = meta?.fileName ?? '$docId.jpg';
    final isPdf = meta?.isPdf ?? false;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: title,
          fileName: fileName,
          isPdf: isPdf,
          isImage: !isPdf,
          fetchBytes: () => _fetchAttachmentBytes(docId),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _buildAttachmentRequirementItems() {
    final seen = <String>{};
    final fallbackCount = _attachmentDocIds.isNotEmpty
        ? _attachmentDocIds.length
        : 1;
    final count =
        (int.tryParse(_attachmentReqCountCtrl.text.trim()) ?? fallbackCount)
            .clamp(1, 50);
    final items = <Map<String, dynamic>>[];
    for (final raw in _attachmentReqCtrl.text.split(',')) {
      final key = raw.trim();
      if (key.isEmpty) continue;
      final clipped = key.length > 80 ? key.substring(0, 80) : key;
      if (seen.add(clipped)) {
        items.add(<String, dynamic>{
          'attachmentTypeKey': clipped,
          'count': count,
        });
      }
    }
    return items;
  }

  Future<void> _captureGps() async {
    setState(() => _capturingGps = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showError('Location services are disabled.');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _showError('Location permission denied.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _gpsLatCtrl.text = pos.latitude.toStringAsFixed(6);
        _gpsLngCtrl.text = pos.longitude.toStringAsFixed(6);
        if (pos.accuracy > 0) {
          _gpsAccuracyCtrl.text = pos.accuracy.toStringAsFixed(1);
        }
      });
    } catch (e) {
      if (mounted) _showError('Failed to capture GPS: $e');
    } finally {
      if (mounted) setState(() => _capturingGps = false);
    }
  }

  Map<String, dynamic> _buildCreatePayload() {
    final prodMins = int.tryParse(_prodMinutesCtrl.text.trim());
    final workQty = double.tryParse(_workQtyCtrl.text.trim());
    final capVal = double.tryParse(_capValueCtrl.text.trim());
    final gpsLat = double.tryParse(_gpsLatCtrl.text.trim());
    final gpsLng = double.tryParse(_gpsLngCtrl.text.trim());
    final gpsAcc = double.tryParse(_gpsAccuracyCtrl.text.trim());
    final attItems = _buildAttachmentRequirementItems();

    return <String, dynamic>{
      'siteId': _siteId,
      'requestingDepartmentId': _requestingDepartmentId,
      'selectionMode': _selectionMode,
      if (_selectionMode == 'MACHINE' && _machineId != null)
        'machineId': _machineId,
      if (_selectionMode == 'CATEGORY' && _categoryId != null)
        'categoryId': _categoryId,
      if (_machineryDepartmentId != null && _machineryDepartmentId!.isNotEmpty)
        'machineryDepartmentId': _machineryDepartmentId,
      'workTitle': _workTitleCtrl.text.trim(),
      if (_workDescCtrl.text.trim().isNotEmpty)
        'workDescription': _workDescCtrl.text.trim(),
      'purpose': _purpose,
      if (_purposeDetailsCtrl.text.trim().isNotEmpty)
        'purposeDetails': _purposeDetailsCtrl.text.trim(),
      'requestedStartAt': _requestedStartAt!.toUtc().toIso8601String(),
      'requestedEndAt': _requestedEndAt!.toUtc().toIso8601String(),
      if (prodMins != null) 'estimatedProductiveMinutes': prodMins,
      if (_workZoneCtrl.text.trim().isNotEmpty)
        'workZone': _workZoneCtrl.text.trim(),
      if (_workBlockCtrl.text.trim().isNotEmpty)
        'workBlock': _workBlockCtrl.text.trim(),
      if (_workFloorCtrl.text.trim().isNotEmpty)
        'workFloor': _workFloorCtrl.text.trim(),
      if (_workLandmarkCtrl.text.trim().isNotEmpty)
        'workLandmark': _workLandmarkCtrl.text.trim(),
      if (gpsLat != null && gpsLng != null) ...{
        'gpsLat': gpsLat,
        'gpsLng': gpsLng,
        if (gpsAcc != null && gpsAcc > 0) 'gpsAccuracyM': gpsAcc,
      },
      if (workQty != null && _workQtyUnitCtrl.text.trim().isNotEmpty) ...{
        'workQuantity': workQty,
        'workQuantityUnit': _workQtyUnitCtrl.text.trim(),
      },
      if (capVal != null &&
          capVal > 0 &&
          _effectiveCapacityUnit != null &&
          _effectiveCapacityUnit!.isNotEmpty)
        'capacityRequirement': {
          'capacityValue': capVal,
          'capacityUnit': _effectiveCapacityUnit,
        },
      if (attItems.isNotEmpty) 'attachmentRequirement': {'items': attItems},
      'operatorRequired': _operatorRequired,
      if (_responsibleEmployeeId != null && _responsibleEmployeeId!.isNotEmpty)
        'responsibleEmployeeId': _responsibleEmployeeId,
      if (_supervisorEmployeeId != null && _supervisorEmployeeId!.isNotEmpty)
        'supervisorEmployeeId': _supervisorEmployeeId,
      'priority': _priority,
      if (_justificationCtrl.text.trim().isNotEmpty)
        'justification': _justificationCtrl.text.trim(),
      if (_remarksCtrl.text.trim().isNotEmpty)
        'remarks': _remarksCtrl.text.trim(),
      if (_attachmentDocIds.isNotEmpty)
        'attachmentDocumentIds': List<String>.from(_attachmentDocIds),
      'idempotencyKey': _idempotencyKey,
    };
  }

  Map<String, dynamic> _buildPatchPayload(MachineryRequestItem existing) {
    final prodMins = int.tryParse(_prodMinutesCtrl.text.trim());
    final workQty = double.tryParse(_workQtyCtrl.text.trim());
    final capVal = double.tryParse(_capValueCtrl.text.trim());
    final gpsLat = double.tryParse(_gpsLatCtrl.text.trim());
    final gpsLng = double.tryParse(_gpsLngCtrl.text.trim());
    final gpsAcc = double.tryParse(_gpsAccuracyCtrl.text.trim());
    final attItems = _buildAttachmentRequirementItems();

    String? optStr(TextEditingController c) {
      final t = c.text.trim();
      return t.isEmpty ? null : t;
    }

    return <String, dynamic>{
      'expectedVersion': existing.version,
      'selectionMode': _selectionMode,
      if (_selectionMode == 'MACHINE') 'machineId': _machineId,
      if (_selectionMode == 'CATEGORY') 'categoryId': _categoryId,
      'machineryDepartmentId':
          (_machineryDepartmentId != null && _machineryDepartmentId!.isNotEmpty)
          ? _machineryDepartmentId
          : null,
      'workTitle': _workTitleCtrl.text.trim(),
      'workDescription': optStr(_workDescCtrl),
      'purpose': _purpose,
      'purposeDetails': optStr(_purposeDetailsCtrl),
      'requestedStartAt': _requestedStartAt!.toUtc().toIso8601String(),
      'requestedEndAt': _requestedEndAt!.toUtc().toIso8601String(),
      'estimatedProductiveMinutes': prodMins,
      'workZone': optStr(_workZoneCtrl),
      'workBlock': optStr(_workBlockCtrl),
      'workFloor': optStr(_workFloorCtrl),
      'workLandmark': optStr(_workLandmarkCtrl),
      'gpsLat': (gpsLat != null && gpsLng != null) ? gpsLat : null,
      'gpsLng': (gpsLat != null && gpsLng != null) ? gpsLng : null,
      'gpsAccuracyM':
          (gpsLat != null && gpsLng != null && gpsAcc != null && gpsAcc > 0)
          ? gpsAcc
          : null,
      'workQuantity':
          (workQty != null && _workQtyUnitCtrl.text.trim().isNotEmpty)
          ? workQty
          : null,
      'workQuantityUnit':
          (workQty != null && _workQtyUnitCtrl.text.trim().isNotEmpty)
          ? _workQtyUnitCtrl.text.trim()
          : null,
      'capacityRequirement': (capVal != null &&
              capVal > 0 &&
              _effectiveCapacityUnit != null &&
              _effectiveCapacityUnit!.isNotEmpty)
          ? {'capacityValue': capVal, 'capacityUnit': _effectiveCapacityUnit}
          : null,
      'attachmentRequirement': attItems.isNotEmpty ? {'items': attItems} : null,
      'operatorRequired': _operatorRequired,
      'responsibleEmployeeId': _responsibleEmployeeId,
      'supervisorEmployeeId': _supervisorEmployeeId,
      'priority': _priority,
      'justification': optStr(_justificationCtrl),
      'remarks': optStr(_remarksCtrl),
      'attachmentDocumentIds': List<String>.from(_attachmentDocIds),
    };
  }

  Future<void> _saveDraft({bool submitAfterSave = false}) async {
    if (!_formKey.currentState!.validate()) return;
    if (_siteId.isEmpty) {
      _showError('Active site is required.');
      return;
    }
    if (_requestingDepartmentId == null || _requestingDepartmentId!.isEmpty) {
      _showError('Please select a requesting department.');
      return;
    }
    if (_selectionMode == 'MACHINE' &&
        (_machineId == null || _machineId!.isEmpty)) {
      _showError('Please select a machine.');
      return;
    }
    if (_selectionMode == 'CATEGORY' &&
        (_categoryId == null || _categoryId!.isEmpty)) {
      _showError('Please select a machine category.');
      return;
    }
    if (_purpose == 'OTHER' && _purposeDetailsCtrl.text.trim().isEmpty) {
      _showError('Purpose Details is required when Purpose is OTHER.');
      return;
    }
    if (_requestedStartAt == null || _requestedEndAt == null) {
      _showError('Please select both start and end date/time.');
      return;
    }
    if (!_requestedEndAt!.isAfter(_requestedStartAt!)) {
      _showError('End time must be after start time.');
      return;
    }
    final prodMinsRaw = _prodMinutesCtrl.text.trim();
    if (prodMinsRaw.isNotEmpty) {
      final prodMins = int.tryParse(prodMinsRaw);
      final maxMins = _requestedEndAt!.difference(_requestedStartAt!).inMinutes;
      if (prodMins == null || prodMins <= 0 || prodMins > maxMins) {
        _showError(
          'Productive minutes must be between 1 and $maxMins for the selected window.',
        );
        return;
      }
    }
    final qtyRaw = _workQtyCtrl.text.trim();
    final qtyUnitRaw = _workQtyUnitCtrl.text.trim();
    if (qtyRaw.isNotEmpty != qtyUnitRaw.isNotEmpty) {
      _showError('Work Quantity and Unit must both be provided together.');
      return;
    }
    if (qtyRaw.isNotEmpty && ((double.tryParse(qtyRaw) ?? 0) <= 0)) {
      _showError('Work Quantity must be greater than 0.');
      return;
    }
    final latRaw = _gpsLatCtrl.text.trim();
    final lngRaw = _gpsLngCtrl.text.trim();
    final accRaw = _gpsAccuracyCtrl.text.trim();
    if (latRaw.isNotEmpty != lngRaw.isNotEmpty) {
      _showError('GPS Latitude and Longitude must both be provided together.');
      return;
    }
    if (accRaw.isNotEmpty) {
      if (latRaw.isEmpty || lngRaw.isEmpty) {
        _showError('GPS Accuracy requires both Latitude and Longitude.');
        return;
      }
      if ((double.tryParse(accRaw) ?? 0) <= 0) {
        _showError('GPS Accuracy must be greater than 0.');
        return;
      }
    }
    if (_responsibleEmployeeId != null &&
        _responsibleEmployeeId!.isNotEmpty &&
        _supervisorEmployeeId != null &&
        _supervisorEmployeeId!.isNotEmpty &&
        _responsibleEmployeeId == _supervisorEmployeeId) {
      _showError(
        'Responsible Employee and Supervisor Employee must be different.',
      );
      return;
    }

    setState(() {
      if (submitAfterSave) {
        _submitting = true;
      } else {
        _saving = true;
      }
    });
    try {
      final draft = widget.isEditMode
          ? await _repo.updateMachineryRequest(
              widget.existingRequest!.id,
              _buildPatchPayload(widget.existingRequest!),
            )
          : await _repo.createMachineryRequest(_buildCreatePayload());

      if (submitAfterSave) {
        final submitted = await _repo.submitMachineryRequest(
          draft.id,
          expectedVersion: draft.version,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Request ${submitted.code} submitted to Machinery queue.',
            ),
            backgroundColor: AppPalette.success,
          ),
        );
        Navigator.of(context).pop(submitted);
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditMode
                ? 'Draft ${draft.code} updated'
                : 'Draft ${draft.code} created',
          ),
          backgroundColor: AppPalette.success,
        ),
      );
      Navigator.of(context).pop(draft);
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _submitting = false;
        });
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppPalette.danger),
    );
  }

  Widget _buildSectionCard({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const Divider(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final busy = _saving || _submitting || _uploadingDoc;
    final canSubmit = !busy && _isFormValid;
    final selectedMachineItem = _machines
        .where((m) => m.machine.id == _machineId)
        .firstOrNull;
    final bannerMachine =
        widget.initialMachine ??
        selectedMachineItem?.machine ??
        (widget.existingRequest?.machine != null
            ? AvailableMachineRef(
                id: widget.existingRequest!.machine!.id,
                code: widget.existingRequest!.machine!.code ?? '',
                name: widget.existingRequest!.machine!.name,
              )
            : null);

    final isDark = theme.brightness == Brightness.dark;
    final topPad = MediaQuery.paddingOf(context).top;
    return Scaffold(
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border(
            top: BorderSide(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.45),
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.send_outlined,
                      size: 14,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Send to: ',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Machinery Department',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: canSubmit
                              ? () => _saveDraft(submitAfterSave: false)
                              : null,
                          child: _saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Save draft',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 44,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: _isFormValid
                                ? cs.primary
                                : cs.surfaceContainerHighest,
                            foregroundColor: _isFormValid
                                ? cs.onPrimary
                                : cs.onSurfaceVariant,
                            disabledBackgroundColor: cs.surfaceContainerHighest,
                            disabledForegroundColor: cs.onSurfaceVariant,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: canSubmit
                              ? () => _saveDraft(submitAfterSave: true)
                              : null,
                          icon: _submitting
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: cs.onPrimary,
                                  ),
                                )
                              : const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 17,
                                ),
                          label: const Text(
                            'Send request',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            padding: EdgeInsets.fromLTRB(14, topPad + 6, 14, 10),
            child: Row(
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
                        widget.isEditMode
                            ? 'Edit ${widget.existingRequest!.code}'
                            : 'Booking draft',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      Text(
                        widget.isEditMode
                            ? 'Update Draft (v${widget.existingRequest!.version})'
                            : 'Schedule equipment request',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.isEditMode
                        ? formatApiLabel(widget.existingRequest!.status)
                        : 'Draft',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_loadingLookups || _uploadingDoc)
            const LinearProgressIndicator(minHeight: 2.5),
          Expanded(
            child: Theme(
              data: theme.copyWith(
                cardTheme: CardThemeData(
                  color: theme.cardColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: cs.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
                ),
                inputDecorationTheme: theme.inputDecorationTheme.copyWith(
                  isDense: true,
                  filled: true,
                  fillColor: theme.cardColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  labelStyle: const TextStyle(fontSize: 12),
                  hintStyle: const TextStyle(fontSize: 12),
                ),
              ),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    if (_selectionMode == 'MACHINE' && bannerMachine != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: cs.outlineVariant.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: widget.initialMachine == null
                                  ? () => setState(
                                      () =>
                                          _machineExpanded = !_machineExpanded,
                                    )
                                  : null,
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    MachinePhotoThumb(
                                      photoDocumentId:
                                          bannerMachine.photoDocumentId,
                                      siteId: _siteId,
                                      size: 72,
                                      borderRadius: 10,
                                      enablePreview: true,
                                      previewTitle: bannerMachine.name,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            bannerMachine.name,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            [
                                              if (bannerMachine.code.isNotEmpty)
                                                bannerMachine.code,
                                              if (bannerMachine.capacityValue !=
                                                  null)
                                                '${bannerMachine.capacityValue} ${bannerMachine.capacityUnit ?? ''}'
                                                    .trim(),
                                              if (bannerMachine.categoryName !=
                                                      null &&
                                                  bannerMachine
                                                      .categoryName!
                                                      .isNotEmpty)
                                                bannerMachine.categoryName!,
                                            ].join(' • '),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: cs.onSurfaceVariant,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (selectedMachineItem?.site != null)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 3,
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.location_on_outlined,
                                                    size: 13,
                                                    color: cs.onSurfaceVariant,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(
                                                      selectedMachineItem!
                                                          .site!
                                                          .name,
                                                      style: theme
                                                          .textTheme
                                                          .labelSmall
                                                          ?.copyWith(
                                                            color: cs
                                                                .onSurfaceVariant,
                                                          ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (widget.initialMachine == null)
                                      Icon(
                                        _machineExpanded
                                            ? Icons.keyboard_arrow_up_rounded
                                            : Icons.keyboard_arrow_down_rounded,
                                        color: cs.onSurfaceVariant,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            if (_machineExpanded &&
                                widget.initialMachine == null) ...[
                              const Divider(height: 1),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: DropdownButtonFormField<String>(
                                  initialValue:
                                      _machines.any(
                                        (m) => m.machine.id == _machineId,
                                      )
                                      ? _machineId
                                      : null,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Change Machine *',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  items: _machines
                                      .map(
                                        (m) => DropdownMenuItem(
                                          value: m.machine.id,
                                          child: Text(
                                            '${m.machine.name} (${m.machine.code}) • ${formatApiLabel(m.availabilityNow)}',
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) => setState(() {
                                    _machineId = v;
                                    _machineExpanded = false;
                                  }),
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      _buildSectionCard(
                        theme: theme,
                        icon: Icons.precision_manufacturing_outlined,
                        title: _selectionMode == 'CATEGORY'
                            ? 'Machine Category'
                            : 'Select Machine',
                        children: [
                          if (_selectionMode == 'MACHINE')
                            DropdownButtonFormField<String>(
                              initialValue:
                                  _machines.any(
                                    (m) => m.machine.id == _machineId,
                                  )
                                  ? _machineId
                                  : null,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Machine *',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: _machines
                                  .map(
                                    (m) => DropdownMenuItem(
                                      value: m.machine.id,
                                      child: Text(
                                        '${m.machine.name} (${m.machine.code}) • ${formatApiLabel(m.availabilityNow)}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                setState(() {
                                  _machineId = v;
                                  final machUnit = _selectedMachineCapacityUnit;
                                  if (machUnit != null && machUnit.isNotEmpty) {
                                    _capUnit = machUnit;
                                  }
                                });
                              },
                            )
                          else
                            DropdownButtonFormField<String>(
                              initialValue:
                                  _categories.any((c) => c.id == _categoryId)
                                  ? _categoryId
                                  : null,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Category *',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: _categories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c.id,
                                      child: Text(
                                        c.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                setState(() {
                                  _categoryId = v;
                                  final catUnits = _categoryCapacityUnits;
                                  if (!catUnits.contains(_capUnit)) {
                                    _capUnit = catUnits.first;
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                    if (_requestedStartAt != null && _requestedEndAt != null)
                      Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.event_note_outlined,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Booking details',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _pickDateTime(isStart: true),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                    ),
                                    label: const Text('Edit'),
                                  ),
                                ],
                              ),
                              const Divider(height: 12),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Date'),
                                  const Spacer(),
                                  Text(
                                    DateFormat(
                                      'E, dd MMM yyyy',
                                    ).format(_requestedStartAt!),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time_rounded,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Time slot'),
                                  const Spacer(),
                                  Text(
                                    '${DateFormat('h:mm a').format(_requestedStartAt!)} – ${DateFormat('h:mm a').format(_requestedEndAt!)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.timer_outlined, size: 16),
                                  const SizedBox(width: 8),
                                  const Text('Duration'),
                                  const Spacer(),
                                  Builder(
                                    builder: (_) {
                                      final mins = _requestedEndAt!
                                          .difference(_requestedStartAt!)
                                          .inMinutes;
                                      final hrs = mins ~/ 60;
                                      final rem = mins % 60;
                                      final label = hrs > 0 && rem > 0
                                          ? '$hrs hr $rem min'
                                          : hrs > 0
                                          ? '$hrs hour${hrs > 1 ? 's' : ''}'
                                          : '$mins min';
                                      return Text(
                                        label,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    _buildSectionCard(
                      theme: theme,
                      icon: Icons.work_outline_rounded,
                      title: 'Work & Purpose',
                      children: [
                        TextFormField(
                          controller: _workTitleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Work Title *',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Work title is required'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _workDescCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Work Description',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _purpose,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Purpose *',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: _purposes
                                    .map(
                                      (p) => DropdownMenuItem(
                                        value: p,
                                        child: Text(
                                          formatApiLabel(p),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _purpose = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _priority,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Priority *',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: _priorities
                                    .map(
                                      (p) => DropdownMenuItem(
                                        value: p,
                                        child: Text(p),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _priority = v);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _purposeDetailsCtrl,
                          decoration: InputDecoration(
                            labelText: _purpose == 'OTHER'
                                ? 'Purpose Details *'
                                : 'Purpose Details',
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                          validator: (v) =>
                              _purpose == 'OTHER' &&
                                  (v == null || v.trim().isEmpty)
                              ? 'Required when Purpose is OTHER'
                              : null,
                        ),
                      ],
                    ),
                    _buildSectionCard(
                      theme: theme,
                      icon: Icons.schedule_rounded,
                      title: 'Schedule, Location & Quantity',
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                dense: true,
                                leading: const Icon(Icons.play_circle_outline),
                                title: const Text('Requested Start *'),
                                subtitle: Text(
                                  _requestedStartAt != null
                                      ? _dtFmt.format(_requestedStartAt!)
                                      : 'Select date & time',
                                ),
                                trailing: const Icon(
                                  Icons.edit_calendar_outlined,
                                ),
                                onTap: () => _pickDateTime(isStart: true),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                dense: true,
                                leading: const Icon(Icons.stop_circle_outlined),
                                title: const Text('Requested End *'),
                                subtitle: Text(
                                  _requestedEndAt != null
                                      ? _dtFmt.format(_requestedEndAt!)
                                      : 'Select date & time',
                                ),
                                trailing: const Icon(
                                  Icons.edit_calendar_outlined,
                                ),
                                onTap: () => _pickDateTime(isStart: false),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _prodMinutesCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Estimated Productive Minutes',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _workZoneCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Work Zone',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _workBlockCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Work Block',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _workFloorCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Work Floor',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _workLandmarkCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Work Landmark',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _gpsLatCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                      signed: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'GPS Lat',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _gpsLngCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                      signed: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'GPS Lng',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _gpsAccuracyCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Acc (m)',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Use Current GPS',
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
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _workQtyCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Work Quantity',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                validator: (v) {
                                  final t = v?.trim() ?? '';
                                  if (t.isEmpty &&
                                      _workQtyUnitCtrl.text.trim().isNotEmpty) {
                                    return 'Enter quantity';
                                  }
                                  if (t.isNotEmpty) {
                                    final n = double.tryParse(t);
                                    if (n == null || n < 0) {
                                      return 'Must be >= 0';
                                    }
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _workQtyUnitCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Work Quantity Unit',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                validator: (v) {
                                  final t = v?.trim() ?? '';
                                  if (t.isEmpty &&
                                      _workQtyCtrl.text.trim().isNotEmpty) {
                                    return 'Enter unit';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    _buildSectionCard(
                      theme: theme,
                      icon: Icons.engineering_outlined,
                      title: 'Requirements & Personnel',
                      children: [
                        if (_selectionMode == 'MACHINE' &&
                            _machineId != null &&
                            _selectedMachineHasNoCapacity)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              'Selected machine has no capacity unit declared; capacity requirement will be omitted.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange.shade800,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _capValueCtrl,
                                enabled: !(_selectionMode == 'MACHINE' &&
                                    _machineId != null &&
                                    _selectedMachineHasNoCapacity),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Capacity Requirement',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                validator: (v) {
                                  final t = v?.trim() ?? '';
                                  if (t.isEmpty) return null;
                                  final n = double.tryParse(t);
                                  if (n == null || n <= 0) return 'Must be > 0';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Builder(
                                builder: (context) {
                                  final isMachineLocked =
                                      _selectionMode == 'MACHINE' &&
                                      _machineId != null;
                                  final machUnit = _selectedMachineCapacityUnit;
                                  final unitOptions = isMachineLocked
                                      ? <String>[
                                          if (machUnit != null &&
                                              machUnit.isNotEmpty)
                                            machUnit
                                          else
                                            ..._capacityUnits,
                                        ]
                                      : _categoryCapacityUnits;
                                  final currentUnit =
                                      (isMachineLocked &&
                                          machUnit != null &&
                                          machUnit.isNotEmpty)
                                      ? machUnit
                                      : (unitOptions.contains(_capUnit)
                                            ? _capUnit
                                            : unitOptions.first);
                                  return DropdownButtonFormField<String>(
                                    initialValue: currentUnit,
                                    decoration: InputDecoration(
                                      labelText: isMachineLocked
                                          ? 'Unit (Locked)'
                                          : 'Unit',
                                      border: const OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    items: unitOptions
                                        .map(
                                          (u) => DropdownMenuItem(
                                            value: u,
                                            child: Text(u),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: isMachineLocked
                                        ? null
                                        : (v) {
                                            if (v != null) {
                                              setState(() => _capUnit = v);
                                            }
                                          },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _attachmentReqCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Attachment Requirement',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _attachmentReqCountCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Count (1-50)',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                validator: (v) {
                                  if (_attachmentReqCtrl.text.trim().isEmpty) {
                                    return null;
                                  }
                                  final n = int.tryParse(v?.trim() ?? '');
                                  if (n == null || n < 1 || n > 50) {
                                    return '1–50';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Operator Required'),
                          value: _operatorRequired,
                          onChanged: (v) =>
                              setState(() => _operatorRequired = v),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String?>(
                          initialValue:
                              _team.any((e) => e.id == _responsibleEmployeeId)
                              ? _responsibleEmployeeId
                              : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Responsible Employee',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('None'),
                            ),
                            ..._team.map(
                              (e) => DropdownMenuItem<String?>(
                                value: e.id,
                                child: Text(
                                  e.code != null && e.code!.isNotEmpty
                                      ? '${e.name} (${e.code})'
                                      : e.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _responsibleEmployeeId = v),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          initialValue:
                              _team.any((e) => e.id == _supervisorEmployeeId)
                              ? _supervisorEmployeeId
                              : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Supervisor Employee',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('None'),
                            ),
                            ..._team.map(
                              (e) => DropdownMenuItem<String?>(
                                value: e.id,
                                child: Text(
                                  e.code != null && e.code!.isNotEmpty
                                      ? '${e.name} (${e.code})'
                                      : e.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _supervisorEmployeeId = v),
                        ),
                      ],
                    ),
                    _buildSectionCard(
                      theme: theme,
                      icon: Icons.attach_file_rounded,
                      title: 'Justification, Remarks & Documents',
                      children: [
                        TextFormField(
                          controller: _justificationCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Justification',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _remarksCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Remarks',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Attachment Documents (${_attachmentDocIds.length}/10)',
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _uploadingDoc
                                  ? null
                                  : _pickOrUploadAttachment,
                              icon: const Icon(
                                Icons.attach_file_rounded,
                                size: 16,
                              ),
                              label: const Text('Attach'),
                            ),
                          ],
                        ),
                        if (_attachmentDocIds.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ..._attachmentDocIds.map((id) {
                            final meta = _attachmentMeta[id];
                            final title =
                                meta?.title ??
                                (id.length > 8
                                    ? 'Document (${id.substring(0, 8)})'
                                    : id);
                            final fileName = meta?.fileName ?? '';
                            final isPdf = meta?.isPdf ?? false;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                dense: true,
                                leading: _buildThumbLeading(
                                  docId: id,
                                  isPdf: isPdf,
                                  linkId: meta?.linkId,
                                ),
                                title: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: fileName.isNotEmpty
                                    ? Text(
                                        fileName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      )
                                    : null,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Preview Document',
                                      icon: const Icon(
                                        Icons.visibility_outlined,
                                        size: 20,
                                      ),
                                      onPressed: () => _previewAttachment(id),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove',
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () => setState(() {
                                        _attachmentDocIds.remove(id);
                                        _attachmentReqCountCtrl.text =
                                            (_attachmentDocIds.isNotEmpty
                                                    ? _attachmentDocIds.length
                                                    : 1)
                                                .clamp(1, 50)
                                                .toString();
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
