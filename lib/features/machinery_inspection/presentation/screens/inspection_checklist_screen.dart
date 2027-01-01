import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/constants/machinery_inspection_strings.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/widgets/machine_photo_thumb.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';
import 'package:uuid/uuid.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

class _UploadedAttachment {
  final String documentId;
  final String? linkId;
  final String? url;
  final String fileName;
  final bool isImage;
  final bool isPdf;
  final String? documentTypeId;
  final String? documentTypeName;
  final String? documentNumber;
  final String? issueDate;
  final String? expiryDate;
  final String? remarks;

  const _UploadedAttachment({
    required this.documentId,
    this.linkId,
    this.url,
    required this.fileName,
    required this.isImage,
    this.isPdf = false,
    this.documentTypeId,
    this.documentTypeName,
    this.documentNumber,
    this.issueDate,
    this.expiryDate,
    this.remarks,
  });
}

class InspectionChecklistScreen extends StatefulWidget {
  final InspectionTaskItem task;
  final InspectionReportDetail initialReport;

  const InspectionChecklistScreen({
    super.key,
    required this.task,
    required this.initialReport,
  });

  @override
  State<InspectionChecklistScreen> createState() =>
      _InspectionChecklistScreenState();
}

class _InspectionChecklistScreenState extends State<InspectionChecklistScreen> {
  final _repo = ServiceLocator.instance.get<MachineryInspectionRepository>();
  final _machineryRepo = ServiceLocator.instance
      .get<MachineryOnboardingRepository>();
  final _safetyDocsRepo = ServiceLocator.instance
      .get<SafetyDocumentsRepository>();
  late InspectionReportDetail _report;
  final Map<String, ChecklistAnswerDraft> _answers = {};
  final Map<String, List<_UploadedAttachment>> _answerAttachments = {};
  final Map<String, List<_UploadedAttachment>> _damageAttachments = {};
  final Map<String, Future<Uint8List?>> _liveThumbFutures = {};
  List<MachineOptionItem>? _cachedDocTypes;

  // Meter & Fuel
  final _meterHoursCtrl = TextEditingController();
  final _meterKmCtrl = TextEditingController();
  String? _meterPhotoId;
  _UploadedAttachment? _meterAttachment;

  FuelObservationMethod _fuelMethod = FuelObservationMethod.notApplicable;
  final _fuelLitresCtrl = TextEditingController();
  final _fuelPctCtrl = TextEditingController();
  final _fuelGaugeCtrl = TextEditingController();
  final _fuelTankCapCtrl = TextEditingController();
  final _fuelNoteCtrl = TextEditingController();
  bool _fuelCapacityVerified = false;

  // General Condition
  bool _summaryExpanded = false;
  GeneralConditionRating _conditionRating = GeneralConditionRating.good;
  final _summaryCtrl = TextEditingController();
  final _conditionNotesCtrl = TextEditingController();

  // Damage, Document Findings, Adopt Keys
  final List<Map<String, dynamic>> _damageObservations = [];
  final List<Map<String, dynamic>> _documentFindings = [];
  final List<String> _adoptItemKeys = [];

  // Initial Receipt (only when purpose == INITIAL_RECEIPT)
  final _handoverAtCtrl = TextEditingController();
  final _handoverByCtrl = TextEditingController();
  List<NamedEntityRef>? _siteEmployees;
  bool _loadingSiteEmployees = false;
  final _receivedByEmpCtrl = TextEditingController();
  final _existingDamageNotesCtrl = TextEditingController();
  final _startingHourMeterCtrl = TextEditingController();
  final _startingOdometerCtrl = TextEditingController();
  final _discrepanciesCtrl = TextEditingController();
  final List<String> _arrivalPhotoIds = [];
  final List<String> _identityPlatePhotoIds = [];
  final List<String> _existingDamagePhotoIds = [];
  final List<String> _acknowledgementDocIds = [];
  final List<_UploadedAttachment> _arrivalAttachments = [];
  final List<_UploadedAttachment> _plateAttachments = [];
  final List<_UploadedAttachment> _existingDamageAttachments = [];
  final List<_UploadedAttachment> _ackAttachments = [];
  final List<Map<String, dynamic>> _accessories = [];

  bool _saving = false;
  bool _submitting = false;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _report = widget.initialReport;
    _hydrateFromDraft();
    for (final c in _watchedControllers) {
      c.addListener(_onDraftInputChanged);
    }
    debugPrint(
      '[Inspection][Template] purpose=${_report.purpose}, items=${_report.checklistItems.map((i) => '{"itemKey":"${i.key}","responseType":"${i.responseType}","naAllowed":${i.naAllowed},"required":${i.requiredField}}').toList()}',
    );
    unawaited(_resolveAttachmentsFromServer());
  }

  static _UploadedAttachment _placeholderAttachment(String documentId) {
    final shortId = documentId.length > 8
        ? documentId.substring(0, 8)
        : documentId;
    return _UploadedAttachment(
      documentId: documentId,
      fileName: 'Attachment ($shortId)',
      isImage: false,
      isPdf: false,
    );
  }

  _UploadedAttachment _fromSafetyDocument(SafetyDocument doc) {
    return _UploadedAttachment(
      documentId: doc.documentId,
      linkId: doc.id,
      fileName: (doc.fileName != null && doc.fileName!.isNotEmpty)
          ? doc.fileName!
          : doc.title,
      isImage: doc.isImage,
      isPdf: doc.isPdf,
      documentTypeName: doc.title.isNotEmpty ? doc.title : null,
      documentNumber: doc.documentNumber,
      issueDate: doc.issueDate?.toIso8601String().split('T').first,
    );
  }

  Future<void> _resolveAttachmentsFromServer() async {
    final siteId = widget.task.siteId;
    if (siteId == null || siteId.isEmpty) return;
    try {
      final docs = await _safetyDocsRepo.listRegisterDocuments(
        scopeType: RegisterScopeType.site,
        scopeId: siteId,
      );
      final byDocId = <String, SafetyDocument>{};
      for (final d in docs) {
        if (d.documentId.isNotEmpty) {
          byDocId[d.documentId] = d;
        }
      }
      if (!mounted || byDocId.isEmpty) return;

      _UploadedAttachment resolve(_UploadedAttachment current) {
        final match = byDocId[current.documentId];
        return match != null ? _fromSafetyDocument(match) : current;
      }

      setState(() {
        for (final entry in _answerAttachments.entries) {
          for (var i = 0; i < entry.value.length; i++) {
            entry.value[i] = resolve(entry.value[i]);
          }
        }
        if (_meterAttachment != null) {
          _meterAttachment = resolve(_meterAttachment!);
        }
        for (final entry in _damageAttachments.entries) {
          for (var i = 0; i < entry.value.length; i++) {
            entry.value[i] = resolve(entry.value[i]);
          }
        }
        for (var i = 0; i < _arrivalAttachments.length; i++) {
          _arrivalAttachments[i] = resolve(_arrivalAttachments[i]);
        }
        for (var i = 0; i < _plateAttachments.length; i++) {
          _plateAttachments[i] = resolve(_plateAttachments[i]);
        }
        for (var i = 0; i < _existingDamageAttachments.length; i++) {
          _existingDamageAttachments[i] = resolve(
            _existingDamageAttachments[i],
          );
        }
        for (var i = 0; i < _ackAttachments.length; i++) {
          _ackAttachments[i] = resolve(_ackAttachments[i]);
        }
      });
    } catch (_) {
      // Best-effort live resolution from site documents register.
    }
  }

  void _hydrateFromDraft() {
    final draft = _report.draftJson;
    final rawAnswers = draft['answers'];
    if (rawAnswers is List<dynamic>) {
      for (final a in rawAnswers.whereType<Map<String, dynamic>>()) {
        final parsed = ChecklistAnswerDraft.fromJson(a);
        if (parsed.itemKey.isNotEmpty) {
          _answers[parsed.itemKey] = parsed;
        }
      }
    } else if (rawAnswers is Map<String, dynamic>) {
      for (final entry in rawAnswers.entries) {
        if (entry.value is Map<String, dynamic>) {
          final map = Map<String, dynamic>.from(
            entry.value as Map<String, dynamic>,
          );
          map.putIfAbsent('itemKey', () => entry.key);
          final parsed = ChecklistAnswerDraft.fromJson(map);
          if (parsed.itemKey.isNotEmpty) {
            _answers[parsed.itemKey] = parsed;
          }
        }
      }
    }
    for (final item in _report.checklistItems) {
      _answers.putIfAbsent(
        item.key,
        () => ChecklistAnswerDraft(
          itemKey: item.key,
          measurementUnit: item.measurementUnit,
        ),
      );
    }
    for (final entry in _answers.entries) {
      if (entry.value.photoDocumentIds.isNotEmpty) {
        _answerAttachments[entry.key] = entry.value.photoDocumentIds
            .map(_placeholderAttachment)
            .toList();
      }
    }

    _meterHoursCtrl.text = (draft['meterReadingHours'] ?? '').toString();
    _meterKmCtrl.text = (draft['meterReadingKm'] ?? '').toString();
    _meterPhotoId = draft['meterEvidenceDocumentId']?.toString();
    if (_meterPhotoId != null && _meterPhotoId!.isNotEmpty) {
      _meterAttachment = _placeholderAttachment(_meterPhotoId!);
    }

    final fuel = draft['fuelObservation'] is Map<String, dynamic>
        ? draft['fuelObservation'] as Map<String, dynamic>
        : null;
    if (fuel != null) {
      _fuelMethod = FuelObservationMethod.fromApi(fuel['method']?.toString());
      _fuelLitresCtrl.text = (fuel['litres'] ?? '').toString();
      _fuelPctCtrl.text = (fuel['percentage'] ?? '').toString();
      _fuelGaugeCtrl.text = (fuel['gaugeText'] ?? '').toString();
      _fuelTankCapCtrl.text = (fuel['tankCapacityLitres'] ?? '').toString();
      _fuelNoteCtrl.text = (fuel['methodNote'] ?? '').toString();
      _fuelCapacityVerified = fuel['capacityVerified'] == true;
    }

    final gen = draft['generalCondition'] is Map<String, dynamic>
        ? draft['generalCondition'] as Map<String, dynamic>
        : null;
    if (gen != null) {
      _summaryCtrl.text = (gen['summary'] ?? '').toString();
      _conditionRating = GeneralConditionRating.fromApi(
        gen['conditionRating']?.toString(),
      );
      _conditionNotesCtrl.text = (gen['notes'] ?? '').toString();
    }

    final rawDamage = draft['damageObservations'] as List<dynamic>? ?? const [];
    _damageObservations.addAll(rawDamage.whereType<Map<String, dynamic>>());
    for (final d in _damageObservations) {
      final obsKey = (d['observationKey'] ?? '').toString();
      final docIds = (d['photoDocumentIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .where((id) => id.isNotEmpty)
          .toList();
      if (obsKey.isNotEmpty && docIds.isNotEmpty) {
        _damageAttachments[obsKey] = docIds
            .map(_placeholderAttachment)
            .toList();
      }
    }

    final rawDocFindings =
        draft['documentFindings'] as List<dynamic>? ?? const [];
    _documentFindings.addAll(rawDocFindings.whereType<Map<String, dynamic>>());

    final rawAdopt = draft['adoptItemKeys'] as List<dynamic>? ?? const [];
    _adoptItemKeys.addAll(rawAdopt.map((e) => e.toString()));

    final ir = draft['initialReceipt'] is Map<String, dynamic>
        ? draft['initialReceipt'] as Map<String, dynamic>
        : null;
    if (ir != null) {
      _handoverAtCtrl.text = (ir['handoverAt'] ?? '').toString();
      _handoverByCtrl.text = (ir['handoverByName'] ?? '').toString();
      _receivedByEmpCtrl.text = (ir['receivedByEmployeeId'] ?? '').toString();
      _existingDamageNotesCtrl.text = (ir['existingDamageNotes'] ?? '')
          .toString();
      _startingHourMeterCtrl.text = (ir['startingHourMeter'] ?? '').toString();
      _startingOdometerCtrl.text = (ir['startingOdometer'] ?? '').toString();
      _discrepanciesCtrl.text = (ir['discrepancies'] ?? '').toString();
      _arrivalPhotoIds.addAll(
        (ir['arrivalPhotoDocumentIds'] as List<dynamic>? ?? const []).map(
          (e) => e.toString(),
        ),
      );
      _arrivalAttachments.addAll(_arrivalPhotoIds.map(_placeholderAttachment));
      _identityPlatePhotoIds.addAll(
        (ir['identityPlatePhotoDocumentIds'] as List<dynamic>? ?? const []).map(
          (e) => e.toString(),
        ),
      );
      _plateAttachments.addAll(
        _identityPlatePhotoIds.map(_placeholderAttachment),
      );
      _existingDamagePhotoIds.addAll(
        (ir['existingDamagePhotoDocumentIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString()),
      );
      _existingDamageAttachments.addAll(
        _existingDamagePhotoIds.map(_placeholderAttachment),
      );
      _acknowledgementDocIds.addAll(
        (ir['acknowledgementDocumentIds'] as List<dynamic>? ?? const []).map(
          (e) => e.toString(),
        ),
      );
      _ackAttachments.addAll(
        _acknowledgementDocIds.map(_placeholderAttachment),
      );
      _accessories.addAll(
        (ir['accessories'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>(),
      );
    }
  }

  List<TextEditingController> get _watchedControllers => [
    _meterHoursCtrl,
    _meterKmCtrl,
    _fuelLitresCtrl,
    _fuelPctCtrl,
    _fuelGaugeCtrl,
    _fuelTankCapCtrl,
    _fuelNoteCtrl,
    _summaryCtrl,
    _conditionNotesCtrl,
    _handoverAtCtrl,
    _handoverByCtrl,
    _receivedByEmpCtrl,
    _existingDamageNotesCtrl,
    _startingHourMeterCtrl,
    _startingOdometerCtrl,
    _discrepanciesCtrl,
  ];

  void _onDraftInputChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final c in _watchedControllers) {
      c.removeListener(_onDraftInputChanged);
    }
    _meterHoursCtrl.dispose();
    _meterKmCtrl.dispose();
    _fuelLitresCtrl.dispose();
    _fuelPctCtrl.dispose();
    _fuelGaugeCtrl.dispose();
    _fuelTankCapCtrl.dispose();
    _fuelNoteCtrl.dispose();
    _summaryCtrl.dispose();
    _conditionNotesCtrl.dispose();
    _handoverAtCtrl.dispose();
    _handoverByCtrl.dispose();
    _receivedByEmpCtrl.dispose();
    _existingDamageNotesCtrl.dispose();
    _startingHourMeterCtrl.dispose();
    _startingOdometerCtrl.dispose();
    _discrepanciesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
    TextEditingController ctrl, {
    bool allowFuture = false,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final initial = DateTime.tryParse(ctrl.text.trim()) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: allowFuture ? DateTime(2100) : now,
    );
    if (picked != null) {
      ctrl.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<List<MachineOptionItem>> _loadDocTypes() async {
    if (_cachedDocTypes != null && _cachedDocTypes!.isNotEmpty) {
      return _cachedDocTypes!;
    }
    final res = await _machineryRepo.listDocumentTypes();
    List<MachineOptionItem> items = const [];
    res.fold((_) {}, (list) => items = list);
    if (items.isNotEmpty) {
      _cachedDocTypes = items;
    }
    return items;
  }

  Future<_UploadedAttachment?> _uploadPickedDocument({
    required MachineOptionItem selectedType,
    required String docNum,
    required String issueDate,
    required String expiryDate,
    required String remarks,
  }) async {
    final siteId = widget.task.siteId;
    if (siteId == null || siteId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Site ID is missing for this inspection task.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return null;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return null;

    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    final file = result?.files.singleOrNull;
    final path = file?.path;
    if (path == null || !mounted) return null;

    final ext = (file?.extension ?? path.split('.').last).toLowerCase();
    final isPdf = ext == 'pdf';
    final isImage = !isPdf;

    setState(() => _uploading = true);
    try {
      final uploadRes = await _machineryRepo.uploadSiteDocument(
        siteId: siteId,
        filePath: path,
        documentType: 'OTHER',
        title: selectedType.name,
        documentNumber: docNum,
        issueDate: issueDate,
      );

      if (!mounted) return null;

      _UploadedAttachment? attachment;
      String? uploadErr;
      uploadRes.fold((failure) => uploadErr = failure.message, (uploaded) {
        attachment = _UploadedAttachment(
          documentId: uploaded.documentId,
          linkId: uploaded.linkId,
          url: uploaded.url.isNotEmpty ? uploaded.url : null,
          fileName: uploaded.fileName.isNotEmpty
              ? uploaded.fileName
              : (file?.name ?? path.split('/').last),
          isImage: isImage,
          isPdf: isPdf,
          documentTypeId: selectedType.id,
          documentTypeName: selectedType.name,
          documentNumber: docNum.isNotEmpty ? docNum : null,
          issueDate: issueDate.isNotEmpty ? issueDate : null,
          expiryDate: expiryDate.isNotEmpty ? expiryDate : null,
          remarks: remarks.isNotEmpty ? remarks : null,
        );
      });

      if (uploadErr != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $uploadErr'),
            backgroundColor: AppPalette.danger,
          ),
        );
        return null;
      }
      return attachment;
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<Uint8List?> _fetchLiveBytesForAttachment(
    _UploadedAttachment att,
  ) async {
    final siteId = widget.task.siteId;
    var linkId = att.linkId;

    if ((linkId == null || linkId.isEmpty) &&
        (att.url == null || att.url!.isEmpty) &&
        siteId != null &&
        siteId.isNotEmpty) {
      try {
        final docs = await _safetyDocsRepo.listRegisterDocuments(
          scopeType: RegisterScopeType.site,
          scopeId: siteId,
        );
        for (final d in docs) {
          if (d.documentId == att.documentId) {
            linkId = d.id;
            break;
          }
        }
      } catch (_) {}
    }

    if (siteId != null &&
        siteId.isNotEmpty &&
        linkId != null &&
        linkId.isNotEmpty) {
      final res = await _machineryRepo.downloadSiteDocumentBytes(
        siteId: siteId,
        linkId: linkId,
        disposition: 'inline',
      );
      Uint8List? bytes;
      String? err;
      res.fold((f) => err = f.message, (b) => bytes = b);
      if (bytes != null) return bytes!;
      if (err != null) throw Exception(err);
    }

    if (att.url != null && att.url!.isNotEmpty) {
      final res = await http.get(Uri.parse(att.url!));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return res.bodyBytes;
      }
      throw Exception('HTTP ${res.statusCode}');
    }
    return null;
  }

  Future<void> _openAttachmentPreview(_UploadedAttachment att) async {
    final title =
        att.documentTypeName ??
        (att.fileName.isNotEmpty ? att.fileName : 'Document');
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: title,
          fileName: att.fileName,
          isPdf: att.isPdf,
          isImage: att.isImage,
          downloadUrl: att.url,
          fetchBytes: () async {
            final bytes = await _fetchLiveBytesForAttachment(att);
            if (bytes != null) return bytes;
            throw Exception('Document preview is unavailable');
          },
        ),
      ),
    );
  }

  Widget _buildAttachmentLeading(_UploadedAttachment att) {
    if (att.isPdf) {
      return const Icon(Icons.picture_as_pdf_outlined, size: 22);
    }
    if (att.isImage && att.url != null && att.url!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: AppCachedImage(imageUrl: 
          att.url!,
          width: 36,
          height: 36,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.description_outlined, size: 22),
        ),
      );
    }
    if (att.isImage && att.linkId != null && att.linkId!.isNotEmpty) {
      final future = _liveThumbFutures.putIfAbsent(
        att.documentId,
        () => _fetchLiveBytesForAttachment(att).catchError((_) => null),
      );
      return FutureBuilder<Uint8List?>(
        future: future,
        builder: (_, snap) {
          final bytes = snap.data;
          if (bytes != null && bytes.isNotEmpty) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.memory(
                bytes,
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_outlined, size: 22),
              ),
            );
          }
          return const Icon(Icons.image_outlined, size: 22);
        },
      );
    }
    return const Icon(Icons.description_outlined, size: 22);
  }

  Widget _buildAttachmentCard(
    _UploadedAttachment att, {
    VoidCallback? onRemove,
  }) {
    final subtitleParts = <String>[
      if (att.documentNumber != null && att.documentNumber!.isNotEmpty)
        'No: ${att.documentNumber}',
      if (att.issueDate != null && att.issueDate!.isNotEmpty)
        'Date: ${att.issueDate}',
      if (att.fileName.isNotEmpty) att.fileName,
      if (att.remarks != null && att.remarks!.isNotEmpty) att.remarks!,
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: _buildAttachmentLeading(att),
        title: Text(
          att.documentTypeName ??
              (att.fileName.isNotEmpty ? att.fileName : 'Attachment'),
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: subtitleParts.isNotEmpty
            ? Text(
                subtitleParts.join(' • '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Preview document',
              icon: Icon(
                Icons.visibility_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              onPressed: () => _openAttachmentPreview(att),
            ),
            if (onRemove != null)
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.delete_outline, size: 18),
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }

  Future<_UploadedAttachment?> _pickAndUploadFile({
    bool allowDocuments = true,
  }) async {
    bool showDocForm = false;
    bool loadingTypes = false;
    List<MachineOptionItem> docTypes = _cachedDocTypes ?? const [];
    String? selectedTypeId = docTypes.isNotEmpty ? docTypes.first.id : null;
    String? docError;
    final numberCtrl = TextEditingController();
    final issueDateCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final expiryDateCtrl = TextEditingController();
    final remarksCtrl = TextEditingController();

    final choice = await showSpringModalBottomSheet<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final selectedType = (docTypes.isNotEmpty && selectedTypeId != null)
              ? docTypes.firstWhere(
                  (t) => t.id == selectedTypeId,
                  orElse: () => docTypes.first,
                )
              : null;

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.camera_alt_outlined),
                      title: const Text('Capture Photo (Camera)'),
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        Navigator.pop(ctx, 'camera');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.photo_library_outlined),
                      title: const Text('Choose from Gallery'),
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        Navigator.pop(ctx, 'gallery');
                      },
                    ),
                    if (allowDocuments)
                      ListTile(
                        leading: const Icon(Icons.attach_file_rounded),
                        title: const Text(
                          'Browse Document / File (PDF, Image)',
                        ),
                        trailing: Icon(
                          showDocForm
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                        ),
                        onTap: () async {
                          setSheetState(() {
                            showDocForm = !showDocForm;
                            docError = null;
                          });
                          if (showDocForm &&
                              docTypes.isEmpty &&
                              !loadingTypes) {
                            setSheetState(() => loadingTypes = true);
                            final loaded = await _loadDocTypes();
                            if (ctx.mounted) {
                              setSheetState(() {
                                loadingTypes = false;
                                docTypes = loaded;
                                if (docTypes.isNotEmpty) {
                                  selectedTypeId = docTypes.first.id;
                                } else {
                                  docError =
                                      'No active machinery document types found.';
                                }
                              });
                            }
                          }
                        },
                      ),
                    if (allowDocuments && showDocForm)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (loadingTypes)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: LinearProgressIndicator(),
                              )
                            else if (docError != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(
                                  docError!,
                                  style: const TextStyle(
                                    color: AppPalette.danger,
                                  ),
                                ),
                              )
                            else ...[
                              DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: selectedTypeId,
                                decoration: const InputDecoration(
                                  labelText: 'Document Type *',
                                  isDense: true,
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
                                    setSheetState(() => selectedTypeId = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: numberCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Document Number (Optional)',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: issueDateCtrl,
                                readOnly: true,
                                onTap: () => _pickDate(issueDateCtrl),
                                decoration: const InputDecoration(
                                  labelText: 'Issue Date (Optional)',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              if (selectedType?.requiresExpiry == true) ...[
                                const SizedBox(height: 10),
                                TextField(
                                  controller: expiryDateCtrl,
                                  readOnly: true,
                                  onTap: () => _pickDate(
                                    expiryDateCtrl,
                                    allowFuture: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Expiry Date *',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              TextField(
                                controller: remarksCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Remarks (Optional)',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: () {
                                  if (selectedType == null) return;
                                  if (selectedType.requiresExpiry &&
                                      expiryDateCtrl.text.trim().isEmpty) {
                                    setSheetState(() {
                                      docError =
                                          'Expiry Date is required for this document type.';
                                    });
                                    return;
                                  }
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  Navigator.pop(ctx, 'file');
                                },
                                icon: const Icon(
                                  Icons.upload_file_rounded,
                                  size: 18,
                                ),
                                label: const Text('Select File & Upload'),
                              ),
                            ],
                          ],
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

    final selectedType = (docTypes.isNotEmpty && selectedTypeId != null)
        ? docTypes.firstWhere(
            (t) => t.id == selectedTypeId,
            orElse: () => docTypes.first,
          )
        : null;
    final docNum = numberCtrl.text.trim();
    final issueDate = issueDateCtrl.text.trim();
    final expiryDate = expiryDateCtrl.text.trim();
    final remarks = remarksCtrl.text.trim();

    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        numberCtrl.dispose();
        issueDateCtrl.dispose();
        expiryDateCtrl.dispose();
        remarksCtrl.dispose();
      }),
    );

    if (choice == null || !mounted) return null;

    if (choice == 'file' && selectedType != null) {
      return _uploadPickedDocument(
        selectedType: selectedType,
        docNum: docNum,
        issueDate: issueDate,
        expiryDate: expiryDate,
        remarks: remarks,
      );
    }

    FocusManager.instance.primaryFocus?.unfocus();
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null || !mounted) return null;

    final path = picked.path;
    final fileName = picked.name;
    final siteId = widget.task.siteId;
    setState(() => _uploading = true);
    try {
      if (siteId != null && siteId.isNotEmpty) {
        final uploadRes = await _machineryRepo.uploadSiteDocument(
          siteId: siteId,
          filePath: path,
          documentType: 'OTHER',
          title: fileName,
        );
        _UploadedAttachment? att;
        String? uploadErr;
        uploadRes.fold((f) => uploadErr = f.message, (uploaded) {
          final ct = uploaded.contentType.toLowerCase();
          final isPdf = ct.contains('pdf');
          att = _UploadedAttachment(
            documentId: uploaded.documentId,
            linkId: uploaded.linkId,
            url: uploaded.url.isNotEmpty ? uploaded.url : null,
            fileName: uploaded.fileName.isNotEmpty
                ? uploaded.fileName
                : fileName,
            isImage: !isPdf,
            isPdf: isPdf,
          );
        });
        if (uploadErr != null) {
          throw Exception(uploadErr);
        }
        return att;
      }

      final uploaded = await _repo.uploadPhoto(filePath: path, siteId: siteId);
      final ct = uploaded.contentType.toLowerCase();
      final isPdf = ct.contains('pdf');
      return _UploadedAttachment(
        documentId: uploaded.documentId,
        linkId: uploaded.linkId,
        url: uploaded.url.isNotEmpty ? uploaded.url : null,
        fileName: uploaded.fileName.isNotEmpty ? uploaded.fileName : fileName,
        isImage: !isPdf,
        isPdf: isPdf,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: AppPalette.danger,
          ),
        );
      }
      return null;
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Map<String, dynamic> _buildDraftPayload() {
    final fuelObs = FuelObservationDraft(
      method: _fuelMethod,
      litres: _fuelLitresCtrl.text,
      percentage: _fuelPctCtrl.text,
      gaugeText: _fuelGaugeCtrl.text,
      tankCapacityLitres: _fuelTankCapCtrl.text,
      capacityVerified: _fuelCapacityVerified,
      methodNote: _fuelNoteCtrl.text,
    ).toJson();

    final generalCond = <String, dynamic>{
      'conditionRating': _conditionRating.apiValue,
      if (_summaryCtrl.text.trim().isNotEmpty)
        'summary': _summaryCtrl.text.trim(),
      if (_conditionNotesCtrl.text.trim().isNotEmpty)
        'notes': _conditionNotesCtrl.text.trim(),
    };

    final payload = <String, dynamic>{
      'expectedVersion': _report.version,
      'answers': _answers.values.map((a) => a.toJson()).toList(),
      if (_meterHoursCtrl.text.trim().isNotEmpty)
        'meterReadingHours': _meterHoursCtrl.text.trim(),
      if (_meterKmCtrl.text.trim().isNotEmpty)
        'meterReadingKm': _meterKmCtrl.text.trim(),
      if (_meterPhotoId != null && _meterPhotoId!.isNotEmpty)
        'meterEvidenceDocumentId': _meterPhotoId,
      'fuelObservation': fuelObs,
      'generalCondition': generalCond,
      if (_damageObservations.isNotEmpty)
        'damageObservations': _damageObservations,
      if (_documentFindings.isNotEmpty) 'documentFindings': _documentFindings,
      if (_adoptItemKeys.isNotEmpty) 'adoptItemKeys': _adoptItemKeys,
    };

    if (_report.purpose == 'INITIAL_RECEIPT') {
      payload['initialReceipt'] = InitialReceiptDraft(
        handoverAt: _handoverAtCtrl.text,
        handoverByName: _handoverByCtrl.text,
        receivedByEmployeeId: _receivedByEmpCtrl.text,
        arrivalPhotoDocumentIds: _arrivalPhotoIds,
        identityPlatePhotoDocumentIds: _identityPlatePhotoIds,
        existingDamageNotes: _existingDamageNotesCtrl.text,
        existingDamagePhotoDocumentIds: _existingDamagePhotoIds,
        startingHourMeter: _startingHourMeterCtrl.text,
        startingOdometer: _startingOdometerCtrl.text,
        accessories: _accessories
            .map(InitialReceiptAccessoryDraft.fromJson)
            .toList(),
        discrepancies: _discrepanciesCtrl.text,
        acknowledgementDocumentIds: _acknowledgementDocIds,
      ).toJson();
    }

    return payload;
  }

  static final _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  Future<bool> _saveDraft({bool showToast = true}) async {
    for (final item in _report.checklistItems) {
      final ans = _answers[item.key];
      if (ans != null &&
          ans.answer == ChecklistAnswerStatus.notApplicable &&
          (ans.naExplanation ?? '').trim().length < 10) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'N/A Explanation (min 10 chars) is required for "${item.check}".',
            ),
            backgroundColor: AppPalette.danger,
          ),
        );
        return false;
      }
    }
    for (final entry in {
      'Meter Hours': _meterHoursCtrl.text.trim(),
      'Meter Km': _meterKmCtrl.text.trim(),
    }.entries) {
      if (entry.value.isNotEmpty) {
        final v = num.tryParse(entry.value);
        if (v == null || v < 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${entry.key} must be a non-negative number.'),
              backgroundColor: AppPalette.danger,
            ),
          );
          return false;
        }
      }
    }
    if (_fuelMethod == FuelObservationMethod.litres) {
      final litres = num.tryParse(_fuelLitresCtrl.text.trim());
      if (litres == null || litres < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fuel litres is required and must be >= 0.'),
            backgroundColor: AppPalette.danger,
          ),
        );
        return false;
      }
    }
    if (_fuelMethod == FuelObservationMethod.percentage) {
      final pct = num.tryParse(_fuelPctCtrl.text.trim());
      if (pct == null || pct < 0 || pct > 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fuel percentage is required (0–100).'),
            backgroundColor: AppPalette.danger,
          ),
        );
        return false;
      }
    }
    if (_fuelMethod == FuelObservationMethod.gaugeObservation) {
      final gauge = _fuelGaugeCtrl.text.trim();
      if (gauge.isEmpty || gauge.length > 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fuel gauge text is required (1–200 characters).'),
            backgroundColor: AppPalette.danger,
          ),
        );
        return false;
      }
    }
    if ((_fuelMethod == FuelObservationMethod.litres ||
            _fuelMethod == FuelObservationMethod.percentage ||
            _fuelMethod == FuelObservationMethod.gaugeObservation) &&
        _fuelTankCapCtrl.text.trim().isNotEmpty) {
      final cap = num.tryParse(_fuelTankCapCtrl.text.trim());
      if (cap == null || cap < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tank capacity must be a non-negative number.'),
            backgroundColor: AppPalette.danger,
          ),
        );
        return false;
      }
      if (!_fuelCapacityVerified) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please check "Tank Capacity Verified" when specifying tank capacity.',
            ),
            backgroundColor: AppPalette.danger,
          ),
        );
        return false;
      }
      final noteLen = _fuelNoteCtrl.text.trim().length;
      if (noteLen < 10 || noteLen > 500) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Fuel method note (10–500 chars) is required when tank capacity is set.',
            ),
            backgroundColor: AppPalette.danger,
          ),
        );
        return false;
      }
    }
    if (_report.purpose == 'INITIAL_RECEIPT') {
      final empId = _receivedByEmpCtrl.text.trim();
      if (empId.isNotEmpty && !_uuidRegex.hasMatch(empId)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Received By Employee ID must be a valid UUID.'),
            backgroundColor: AppPalette.danger,
          ),
        );
        return false;
      }
    }
    setState(() => _saving = true);
    try {
      final payload = _buildDraftPayload();
      debugPrint('[Inspection][DraftPayload] ${jsonEncode(payload)}');
      final updated = await _repo.saveReportDraft(_report.id, payload);
      if (mounted) {
        setState(() => _report = updated);
        if (showToast) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Draft saved.'),
              backgroundColor: AppPalette.success,
            ),
          );
        }
      }
      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Save failed: $e'),
            backgroundColor: AppPalette.danger,
          ),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _submit() async {
    final declCtrl = TextEditingController(
      text: MachineryInspectionStrings.defaultDeclaration,
    );
    final confirmed = await showPopoverDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(MachineryInspectionStrings.submitReport),
        content: TextField(
          controller: declCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Inspector Declaration *',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final saved = await _saveDraft(showToast: false);
    if (!saved || !mounted) return;

    setState(() => _submitting = true);
    try {
      await _repo.submitReport(
        _report.id,
        expectedVersion: _report.version,
        declarationText: declCtrl.text.trim(),
        observedAt: DateTime.now().toUtc().toIso8601String(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inspection report submitted for review!'),
            backgroundColor: AppPalette.success,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Submit failed: $e'),
            backgroundColor: AppPalette.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _addDamageObservation({int? editIndex}) async {
    final existing = editIndex != null ? _damageObservations[editIndex] : null;
    final obsKey = existing != null
        ? (existing['observationKey'] ?? '').toString()
        : 'obs-${const Uuid().v4().substring(0, 8)}';
    final descCtrl = TextEditingController(
      text: (existing?['description'] ?? '').toString(),
    );
    final actionCtrl = TextEditingController(
      text: (existing?['immediateAction'] ?? '').toString(),
    );
    DamageObservationSeverity severity = DamageObservationSeverity.fromApi(
      existing?['severity']?.toString(),
    );
    String? linkedItemKey = existing?['itemKey']?.toString();
    if (linkedItemKey != null &&
        !_report.checklistItems.any((i) => i.key == linkedItemKey)) {
      linkedItemKey = null;
    }
    final photos = List<String>.from(
      (existing?['photoDocumentIds'] as List<dynamic>? ?? const []).map(
        (e) => e.toString(),
      ),
    );
    final attachments = List<_UploadedAttachment>.from(
      _damageAttachments[obsKey] ?? const [],
    );
    bool uploading = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            editIndex != null
                ? 'Edit Damage Observation'
                : 'Add Damage Observation',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<DamageObservationSeverity>(
                  initialValue: severity,
                  decoration: const InputDecoration(
                    labelText: 'Severity',
                    isDense: true,
                  ),
                  items: DamageObservationSeverity.values
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(formatApiLabel(s.apiValue)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => severity = v);
                  },
                ),
                const SizedBox(height: 8),
                if (_report.checklistItems.isNotEmpty) ...[
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: linkedItemKey,
                    decoration: const InputDecoration(
                      labelText: 'Linked Item (Optional)',
                      isDense: true,
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('None'),
                      ),
                      ..._report.checklistItems.map(
                        (item) => DropdownMenuItem<String?>(
                          value: item.key,
                          child: Text(
                            item.check,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) => setDialogState(() => linkedItemKey = v),
                  ),
                  const SizedBox(height: 8),
                ],
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description (min 5 chars) *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: actionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Immediate Action',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                if (attachments.isNotEmpty) ...[
                  ...attachments.asMap().entries.map(
                    (entry) => _buildAttachmentCard(
                      entry.value,
                      onRemove: () {
                        setDialogState(() {
                          photos.remove(entry.value.documentId);
                          attachments.removeAt(entry.key);
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                if (uploading) ...[
                  const LinearProgressIndicator(minHeight: 3),
                  const SizedBox(height: 8),
                ],
                OutlinedButton.icon(
                  onPressed: uploading
                      ? null
                      : () async {
                          setDialogState(() => uploading = true);
                          try {
                            final res = await _pickAndUploadFile();
                            if (res != null && ctx.mounted) {
                              setDialogState(() {
                                photos.add(res.documentId);
                                attachments.add(res);
                              });
                            }
                          } finally {
                            if (ctx.mounted) {
                              setDialogState(() => uploading = false);
                            }
                          }
                        },
                  icon: const Icon(Icons.attach_file_rounded, size: 16),
                  label: Text('Attach Photo/File (${photos.length})'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                Navigator.pop(ctx);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (descCtrl.text.trim().length < 5) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please enter at least 5 characters for description.',
                      ),
                      backgroundColor: AppPalette.danger,
                    ),
                  );
                  return;
                }
                FocusManager.instance.primaryFocus?.unfocus();
                final entry = <String, dynamic>{
                  'observationKey': obsKey,
                  'severity': severity.apiValue,
                  'description': descCtrl.text.trim(),
                  'itemKey': linkedItemKey,
                  if (actionCtrl.text.trim().isNotEmpty)
                    'immediateAction': actionCtrl.text.trim(),
                  if (photos.isNotEmpty) 'photoDocumentIds': photos,
                };
                setState(() {
                  if (editIndex != null) {
                    _damageObservations[editIndex] = entry;
                  } else {
                    _damageObservations.add(entry);
                  }
                  if (attachments.isNotEmpty) {
                    _damageAttachments[obsKey] = attachments;
                  } else {
                    _damageAttachments.remove(obsKey);
                  }
                });
                Navigator.pop(ctx);
              },
              child: Text(editIndex != null ? 'Save' : 'Add'),
            ),
          ],
        ),
      ),
    );
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        descCtrl.dispose();
        actionCtrl.dispose();
      }),
    );
  }

  Future<void> _addDocumentFinding({int? editIndex}) async {
    final existing = editIndex != null ? _documentFindings[editIndex] : null;
    final existingKey = (existing?['documentTypeKey'] ?? '').toString();

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      ),
    );
    final typesRes = await _machineryRepo.listDocumentTypes();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    List<MachineOptionItem> docTypes = const [];
    typesRes.fold((_) {}, (items) => docTypes = items);

    String? selectedTypeId = docTypes.isNotEmpty ? docTypes.first.id : null;
    if (existingKey.isNotEmpty && docTypes.isNotEmpty) {
      for (final t in docTypes) {
        final codeKey = (t.code ?? '').trim().toLowerCase();
        final nameKey = t.name.trim().toLowerCase().replaceAll(
          RegExp(r'\s+'),
          '_',
        );
        if (codeKey == existingKey.toLowerCase() ||
            nameKey == existingKey.toLowerCase() ||
            t.id == existingKey) {
          selectedTypeId = t.id;
          break;
        }
      }
    }
    final typeCtrl = TextEditingController(text: existingKey);
    final remarksCtrl = TextEditingController(
      text: (existing?['remarks'] ?? '').toString(),
    );
    DocumentFindingStatus finding = DocumentFindingStatus.fromApi(
      existing?['finding']?.toString(),
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            editIndex != null
                ? 'Edit Document Finding'
                : 'Add Document Finding',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (docTypes.isNotEmpty)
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
                  )
                else
                  TextField(
                    controller: typeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Document Type Key (e.g. operator_manual) *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                const SizedBox(height: 8),
                DropdownButtonFormField<DocumentFindingStatus>(
                  initialValue: finding,
                  decoration: const InputDecoration(
                    labelText: 'Finding',
                    isDense: true,
                  ),
                  items: DocumentFindingStatus.values
                      .map(
                        (f) => DropdownMenuItem(
                          value: f,
                          child: Text(formatApiLabel(f.apiValue)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => finding = v);
                  },
                ),
                const SizedBox(height: 8),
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
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                Navigator.pop(ctx);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                String docTypeKey;
                if (docTypes.isNotEmpty && selectedTypeId != null) {
                  final selected = docTypes.firstWhere(
                    (t) => t.id == selectedTypeId,
                    orElse: () => docTypes.first,
                  );
                  docTypeKey =
                      (selected.code != null &&
                          selected.code!.trim().isNotEmpty)
                      ? selected.code!.trim().toLowerCase()
                      : selected.name.trim().toLowerCase().replaceAll(
                          RegExp(r'\s+'),
                          '_',
                        );
                } else {
                  docTypeKey = typeCtrl.text.trim();
                }
                if (docTypeKey.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Please select or enter a document type.'),
                      backgroundColor: AppPalette.danger,
                    ),
                  );
                  return;
                }
                final entry = <String, dynamic>{
                  'documentTypeKey': docTypeKey,
                  'finding': finding.apiValue,
                  if (remarksCtrl.text.trim().isNotEmpty)
                    'remarks': remarksCtrl.text.trim(),
                };
                setState(() {
                  if (editIndex != null) {
                    _documentFindings[editIndex] = entry;
                  } else {
                    _documentFindings.add(entry);
                  }
                });
                Navigator.pop(ctx);
              },
              child: Text(editIndex != null ? 'Save' : 'Add'),
            ),
          ],
        ),
      ),
    );
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        typeCtrl.dispose();
        remarksCtrl.dispose();
      }),
    );
  }

  Future<void> _addOrEditAccessory({int? editIndex}) async {
    final existing = editIndex != null ? _accessories[editIndex] : null;
    final itemCtrl = TextEditingController(
      text: (existing?['item'] ?? '').toString(),
    );
    final notesCtrl = TextEditingController(
      text: (existing?['notes'] ?? '').toString(),
    );
    bool present = existing?['present'] as bool? ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(editIndex != null ? 'Edit Accessory' : 'Add Accessory'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: itemCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Accessory Item (e.g. fire extinguisher) *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Present'),
                  value: present,
                  onChanged: (v) => setDialogState(() => present = v),
                ),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                Navigator.pop(ctx);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (itemCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter an accessory item name.'),
                      backgroundColor: AppPalette.danger,
                    ),
                  );
                  return;
                }
                FocusManager.instance.primaryFocus?.unfocus();
                final entry = <String, dynamic>{
                  'item': itemCtrl.text.trim(),
                  'present': present,
                  'notes': notesCtrl.text.trim().isNotEmpty
                      ? notesCtrl.text.trim()
                      : null,
                };
                setState(() {
                  if (editIndex != null) {
                    _accessories[editIndex] = entry;
                  } else {
                    _accessories.add(entry);
                  }
                });
                Navigator.pop(ctx);
              },
              child: Text(editIndex != null ? 'Save' : 'Add'),
            ),
          ],
        ),
      ),
    );
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        itemCtrl.dispose();
        notesCtrl.dispose();
      }),
    );
  }

  bool get _canSaveDraft {
    if (_answers.values.any(
      (a) =>
          a.answer != ChecklistAnswerStatus.pending ||
          (a.remarks?.trim().isNotEmpty ?? false) ||
          (a.naExplanation?.trim().isNotEmpty ?? false) ||
          (a.measurementValue?.trim().isNotEmpty ?? false) ||
          (a.text?.trim().isNotEmpty ?? false) ||
          a.photoDocumentIds.isNotEmpty,
    )) {
      return true;
    }
    if (_meterHoursCtrl.text.trim().isNotEmpty ||
        _meterKmCtrl.text.trim().isNotEmpty ||
        _summaryCtrl.text.trim().isNotEmpty ||
        _conditionNotesCtrl.text.trim().isNotEmpty ||
        _damageObservations.isNotEmpty ||
        _documentFindings.isNotEmpty) {
      return true;
    }
    return false;
  }

  bool _isItemValidForSubmit(ChecklistQuestionItem item) {
    final ans = _answers[item.key];
    if (item.requiredField &&
        (ans == null || ans.answer == ChecklistAnswerStatus.pending)) {
      return false;
    }
    if (ans != null &&
        ans.answer == ChecklistAnswerStatus.notApplicable &&
        item.naAllowed &&
        (ans.naExplanation == null || ans.naExplanation!.trim().length < 10)) {
      return false;
    }
    if (ans != null && ans.answer == ChecklistAnswerStatus.fail) {
      if (item.failRequiresRemarks && (ans.remarks?.trim().isEmpty ?? true)) {
        return false;
      }
      if (item.failRequiresPhotoCount > 0 &&
          ans.photoDocumentIds.length < item.failRequiresPhotoCount) {
        return false;
      }
    }
    if (item.requiredField &&
        ans != null &&
        ans.answer != ChecklistAnswerStatus.notApplicable) {
      if (item.responseType == 'MEASUREMENT' &&
          (ans.measurementValue == null ||
              ans.measurementValue!.trim().isEmpty)) {
        return false;
      }
      if (item.responseType == 'TEXT' &&
          (ans.text == null || ans.text!.trim().isEmpty)) {
        return false;
      }
      if (item.responseType == 'CHOICE' &&
          (ans.choice == null || ans.choice!.trim().isEmpty)) {
        return false;
      }
    }
    return true;
  }

  String? _itemValidationHint(
    ChecklistQuestionItem item,
    ChecklistAnswerDraft ans,
  ) {
    if (ans.answer == ChecklistAnswerStatus.notApplicable &&
        item.naAllowed &&
        (ans.naExplanation == null || ans.naExplanation!.trim().length < 10)) {
      return 'N/A explanation requires at least 10 characters';
    }
    if (ans.answer == ChecklistAnswerStatus.fail) {
      final missingRemarks =
          item.failRequiresRemarks && (ans.remarks?.trim().isEmpty ?? true);
      final missingPhotos =
          item.failRequiresPhotoCount > 0 &&
          ans.photoDocumentIds.length < item.failRequiresPhotoCount;
      final photoWord = item.failRequiresPhotoCount == 1 ? 'photo' : 'photos';
      if (missingRemarks && missingPhotos) {
        return 'Remarks and at least ${item.failRequiresPhotoCount} $photoWord are required for FAIL';
      }
      if (missingRemarks) return 'Remarks are required for FAIL';
      if (missingPhotos) {
        return 'At least ${item.failRequiresPhotoCount} $photoWord required for FAIL';
      }
    }
    return null;
  }

  bool get _canSubmitReport {
    for (final item in _report.checklistItems) {
      if (!_isItemValidForSubmit(item)) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final cardBg = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
    final busy = _saving || _submitting;
    final canSave = !busy && _canSaveDraft;
    final canSubmit = !busy && _canSubmitReport;

    return Scaffold(
      appBar: AppCommonAppBar(
        title: _report.code.isNotEmpty ? _report.code : 'Inspection Checklist',
        subtitle:
            '${widget.task.machine.name} • ${formatApiLabel(_report.purpose)}',
        badgeText: formatApiLabel(_report.status),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _canSaveDraft
                        ? cs.primary
                        : cs.onSurfaceVariant,
                    disabledForegroundColor: cs.onSurfaceVariant,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: canSave ? () => _saveDraft() : null,
                  icon: _saving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: const Text(MachineryInspectionStrings.saveDraft),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: PulseToConfirm(
                  trigger: _canSubmitReport,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _canSubmitReport
                          ? cs.primary
                          : cs.surfaceContainerHighest,
                      foregroundColor: _canSubmitReport
                          ? cs.onPrimary
                          : cs.onSurfaceVariant,
                      disabledBackgroundColor: cs.surfaceContainerHighest,
                      disabledForegroundColor: cs.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: canSubmit ? _submit : null,
                    icon: _submitting
                        ? SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: cs.onPrimary,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text(
                      MachineryInspectionStrings.submitReport,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          if (_uploading) const LinearProgressIndicator(minHeight: 3),
          Expanded(
            child: Theme(
              data: theme.copyWith(
                cardTheme: CardThemeData(
                  color: cardBg,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: cs.outlineVariant),
                  ),
                ),
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildReportSummaryCard(theme, cs),
                  if (widget.task.instructions != null &&
                      widget.task.instructions!.trim().isNotEmpty)
                    _buildInstructionsBanner(
                      theme,
                      cs,
                      widget.task.instructions!,
                    ),
                  _buildProgressCard(theme, cs),
                  Text(
                    'Checklist Items (${_report.checklistItems.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._report.checklistItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    final ans = _answers[item.key]!;
                    final attachments =
                        _answerAttachments[item.key] ?? const [];
                    final options = <ChecklistAnswerStatus>[
                      ChecklistAnswerStatus.pass,
                      ChecklistAnswerStatus.fail,
                      if (item.responseType == 'PASS_FAIL_ATTENTION')
                        ChecklistAnswerStatus.attention,
                      if (item.naAllowed) ChecklistAnswerStatus.notApplicable,
                    ];
                    final answerColor = _answerToneColor(ans.answer, cs);
                    final validationHint = _itemValidationHint(item, ans);
                    return StaggerListRow(
                      index: index,
                      child: AnimatedContainer(
                        duration: AppMotion.effective(context, AppMotion.quick),
                        curve: AppMotion.easeMove,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: ans.answer == ChecklistAnswerStatus.pending
                                ? cs.outlineVariant
                                : cs.primary,
                            width: ans.answer == ChecklistAnswerStatus.pending
                                ? 1
                                : 1.5,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 26,
                                    height: 26,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color:
                                          ans.answer ==
                                              ChecklistAnswerStatus.pending
                                          ? cs.surfaceContainerHighest
                                          : answerColor.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            ans.answer ==
                                                ChecklistAnswerStatus.pending
                                            ? cs.onSurfaceVariant
                                            : answerColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      item.check,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            height: 1.3,
                                          ),
                                    ),
                                  ),
                                  if (item.requiredField) ...[
                                    const SizedBox(width: 6),
                                    _metaBadge(
                                      cs,
                                      'Required',
                                      color: AppPalette.danger,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  _metaBadge(cs, formatApiLabel(item.section)),
                                  _metaBadge(
                                    cs,
                                    formatApiLabel(item.severity),
                                    color: item.severity == 'CRITICAL'
                                        ? AppPalette.danger
                                        : item.severity == 'MAJOR' ||
                                              item.severity == 'HIGH'
                                        ? AppPalette.warning
                                        : null,
                                  ),
                                  if (item.holdEffect.isNotEmpty &&
                                      item.holdEffect != 'NONE')
                                    _metaBadge(
                                      cs,
                                      formatApiLabel(item.holdEffect),
                                      color: AppPalette.danger,
                                      icon: Icons.pan_tool_alt_outlined,
                                    ),
                                  if (item.competency != null &&
                                      item.competency!.isNotEmpty)
                                    _metaBadge(
                                      cs,
                                      formatApiLabel(item.competency!),
                                      icon: Icons.verified_user_outlined,
                                    ),
                                  if (item.originScopeLevel != null &&
                                      item.originScopeLevel!.isNotEmpty)
                                    _metaBadge(
                                      cs,
                                      [
                                        formatApiLabel(item.originScopeLevel!),
                                        if (item.originTemplateKey != null &&
                                            item.originTemplateKey!.isNotEmpty)
                                          formatApiLabel(
                                            item.originTemplateKey!,
                                          ),
                                      ].join(' • '),
                                    ),
                                  if (item.legalStanding != null &&
                                      item.legalStanding!.isNotEmpty)
                                    _metaBadge(
                                      cs,
                                      formatApiLabel(item.legalStanding!),
                                    ),
                                  if (item.failRequiresRemarks ||
                                      item.failRequiresPhotoCount > 0)
                                    _metaBadge(
                                      cs,
                                      [
                                        'On Fail:',
                                        if (item.failRequiresRemarks) 'Remarks',
                                        if (item.failRequiresPhotoCount > 0)
                                          '${item.failRequiresPhotoCount} Photo${item.failRequiresPhotoCount > 1 ? 's' : ''}',
                                      ].join(' '),
                                      color: cs.secondary,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (item.responseType == 'MEASUREMENT')
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: TextFormField(
                                        initialValue: ans.measurementValue,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          labelText:
                                              'Value (${item.measurementUnit ?? 'unit'})',
                                          isDense: true,
                                          border: const OutlineInputBorder(),
                                        ),
                                        onChanged: (v) {
                                          setState(() {
                                            ans.measurementValue = v;
                                            ans.answer = v.trim().isNotEmpty
                                                ? ChecklistAnswerStatus.pass
                                                : ChecklistAnswerStatus.pending;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        initialValue:
                                            ans.measurementUnit ??
                                            item.measurementUnit ??
                                            '',
                                        decoration: const InputDecoration(
                                          labelText: 'Unit',
                                          isDense: true,
                                          border: OutlineInputBorder(),
                                        ),
                                        onChanged: (v) =>
                                            ans.measurementUnit = v,
                                      ),
                                    ),
                                  ],
                                )
                              else if (item.responseType == 'TEXT')
                                TextFormField(
                                  initialValue: ans.text,
                                  decoration: const InputDecoration(
                                    labelText: 'Response',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (v) {
                                    setState(() {
                                      ans.text = v;
                                      ans.answer = v.trim().isNotEmpty
                                          ? ChecklistAnswerStatus.pass
                                          : ChecklistAnswerStatus.pending;
                                    });
                                  },
                                )
                              else if (item.responseType == 'CHOICE' &&
                                  item.choices.isNotEmpty)
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: item.choices.map((c) {
                                    final selected = ans.choice == c;
                                    return ChoiceChip(
                                      label: Text(formatApiLabel(c)),
                                      selected: selected,
                                      onSelected: (_) {
                                        setState(() {
                                          ans.choice = c;
                                          ans.answer =
                                              ChecklistAnswerStatus.pass;
                                        });
                                      },
                                      visualDensity: VisualDensity.compact,
                                    );
                                  }).toList(),
                                )
                              else
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: options.map((opt) {
                                    final selected = ans.answer == opt;
                                    final tone = _answerToneColor(opt, cs);
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () =>
                                          setState(() => ans.answer = opt),
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 160,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cardBg,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: selected
                                                ? cs.primary
                                                : cs.outlineVariant,
                                            width: selected ? 1.8 : 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              _answerIcon(opt),
                                              size: 16,
                                              color: selected
                                                  ? tone
                                                  : cs.onSurfaceVariant,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              opt.apiValue.replaceAll('_', ' '),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: selected
                                                    ? FontWeight.w700
                                                    : FontWeight.w600,
                                                color: selected
                                                    ? tone
                                                    : cs.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              if (validationHint != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cardBg,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppPalette.danger,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        size: 15,
                                        color: AppPalette.danger,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          validationHint,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppPalette.danger,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (item.naAllowed &&
                                  (item.responseType == 'MEASUREMENT' ||
                                      item.responseType == 'TEXT' ||
                                      item.responseType == 'CHOICE')) ...[
                                const SizedBox(height: 6),
                                FilterChip(
                                  label: const Text('NOT APPLICABLE'),
                                  selected:
                                      ans.answer ==
                                      ChecklistAnswerStatus.notApplicable,
                                  onSelected: (isNa) {
                                    setState(() {
                                      if (isNa) {
                                        ans.answer =
                                            ChecklistAnswerStatus.notApplicable;
                                      } else {
                                        ans.answer =
                                            ChecklistAnswerStatus.pending;
                                      }
                                    });
                                  },
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                              const SizedBox(height: 8),
                              TextFormField(
                                key: ValueKey(
                                  '${item.key}_note_${ans.answer == ChecklistAnswerStatus.notApplicable}',
                                ),
                                initialValue:
                                    ans.answer ==
                                        ChecklistAnswerStatus.notApplicable
                                    ? ans.naExplanation
                                    : ans.remarks,
                                decoration: InputDecoration(
                                  labelText:
                                      ans.answer ==
                                          ChecklistAnswerStatus.notApplicable
                                      ? 'N/A Explanation (min 10 chars) *'
                                      : (item.failRequiresRemarks &&
                                                ans.answer ==
                                                    ChecklistAnswerStatus.fail
                                            ? 'Remarks (Required for FAIL) *'
                                            : 'Remarks (Optional)'),
                                  isDense: true,
                                  border: const OutlineInputBorder(),
                                ),
                                onChanged: (v) {
                                  setState(() {
                                    if (ans.answer ==
                                        ChecklistAnswerStatus.notApplicable) {
                                      ans.naExplanation = v;
                                    } else {
                                      ans.remarks = v;
                                    }
                                  });
                                },
                              ),
                              const SizedBox(height: 6),
                              if (attachments.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Column(
                                    children: attachments
                                        .asMap()
                                        .entries
                                        .map(
                                          (entry) => _buildAttachmentCard(
                                            entry.value,
                                            onRemove: () {
                                              setState(() {
                                                ans.photoDocumentIds.remove(
                                                  entry.value.documentId,
                                                );
                                                attachments.removeAt(entry.key);
                                              });
                                            },
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              Row(
                                children: [
                                  TextButton.icon(
                                    onPressed: () async {
                                      final res = await _pickAndUploadFile();
                                      if (res != null && mounted) {
                                        setState(() {
                                          ans.photoDocumentIds.add(
                                            res.documentId,
                                          );
                                          _answerAttachments
                                              .putIfAbsent(item.key, () => [])
                                              .add(res);
                                        });
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.attach_file_rounded,
                                      size: 16,
                                    ),
                                    label: Text(
                                      'Photos / Files (${ans.photoDocumentIds.length})',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.speed_outlined,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Meter & Fuel Observation',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _meterHoursCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Meter Hours',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _meterKmCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Meter Km',
                                    isDense: true,
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (_meterAttachment != null)
                            _buildAttachmentCard(
                              _meterAttachment!,
                              onRemove: () {
                                setState(() {
                                  _meterPhotoId = null;
                                  _meterAttachment = null;
                                });
                              },
                            ),
                          TextButton.icon(
                            onPressed: () async {
                              final res = await _pickAndUploadFile();
                              if (res != null && mounted) {
                                setState(() {
                                  _meterPhotoId = res.documentId;
                                  _meterAttachment = res;
                                });
                              }
                            },
                            icon: const Icon(
                              Icons.attach_file_rounded,
                              size: 16,
                            ),
                            label: Text(
                              _meterPhotoId != null
                                  ? 'Replace Meter Photo / Doc'
                                  : 'Add Meter Photo / Doc',
                            ),
                          ),
                          const Divider(height: 18),
                          DropdownButtonFormField<FuelObservationMethod>(
                            initialValue: _fuelMethod,
                            decoration: const InputDecoration(
                              labelText: 'Fuel Observation Method',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            items: FuelObservationMethod.values
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(formatApiLabel(m.apiValue)),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _fuelMethod = v);
                            },
                          ),
                          const SizedBox(height: 8),
                          if (_fuelMethod == FuelObservationMethod.litres) ...[
                            TextField(
                              controller: _fuelLitresCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Litres *',
                                hintText: 'e.g. 180.5',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ] else if (_fuelMethod ==
                              FuelObservationMethod.percentage) ...[
                            TextField(
                              controller: _fuelPctCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Percentage (0–100%) *',
                                hintText: 'e.g. 75',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ] else if (_fuelMethod ==
                              FuelObservationMethod.gaugeObservation) ...[
                            TextField(
                              controller: _fuelGaugeCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Gauge Text (1–200 chars) *',
                                hintText: 'e.g. 3/4 full',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (_fuelMethod == FuelObservationMethod.litres ||
                              _fuelMethod == FuelObservationMethod.percentage ||
                              _fuelMethod ==
                                  FuelObservationMethod.gaugeObservation) ...[
                            TextField(
                              controller: _fuelTankCapCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Tank Capacity (L, Optional)',
                                hintText: 'e.g. 400',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              value: _fuelCapacityVerified,
                              onChanged: (v) => setState(
                                () => _fuelCapacityVerified = v ?? false,
                              ),
                              title: Text(
                                _fuelTankCapCtrl.text.trim().isNotEmpty
                                    ? 'Tank Capacity Verified *'
                                    : 'Tank Capacity Verified',
                              ),
                            ),
                          ],
                          TextField(
                            controller: _fuelNoteCtrl,
                            decoration: InputDecoration(
                              labelText: _fuelTankCapCtrl.text.trim().isNotEmpty
                                  ? 'Method Note (min 10 chars) *'
                                  : 'Fuel Method Note (Optional)',
                              hintText:
                                  'e.g. Verified from OEM spec plate on tank side',
                              isDense: true,
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.fact_check_outlined,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'General Condition',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 18),
                          DropdownButtonFormField<GeneralConditionRating>(
                            initialValue: _conditionRating,
                            decoration: const InputDecoration(
                              labelText: 'Condition Rating',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            items: GeneralConditionRating.values
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(formatApiLabel(c.apiValue)),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _conditionRating = v);
                              }
                            },
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _summaryCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Condition Summary',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _conditionNotesCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Condition Notes',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.report_problem_outlined,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Damage Observations (${_damageObservations.length})',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _addDamageObservation,
                                icon: const Icon(Icons.add, size: 16),
                                label: const Text('Add'),
                              ),
                            ],
                          ),
                          if (_damageObservations.isNotEmpty)
                            const Divider(height: 12),
                          ..._damageObservations.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final d = entry.value;
                            final obsKey = (d['observationKey'] ?? '')
                                .toString();
                            final atts =
                                _damageAttachments[obsKey] ??
                                const <_UploadedAttachment>[];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ListTile(
                                  dense: true,
                                  onTap: () =>
                                      _addDamageObservation(editIndex: idx),
                                  title: Text(
                                    (d['description'] ?? '').toString(),
                                  ),
                                  subtitle: Text(
                                    [
                                      formatApiLabel(
                                        (d['severity'] ?? '').toString(),
                                      ),
                                      if ((d['immediateAction'] ?? '')
                                          .toString()
                                          .isNotEmpty)
                                        d['immediateAction'].toString(),
                                    ].join(' • '),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (atts.isNotEmpty)
                                        IconButton(
                                          tooltip: 'Preview attachment',
                                          icon: Icon(
                                            Icons.visibility_outlined,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          ),
                                          onPressed: () =>
                                              _openAttachmentPreview(
                                                atts.first,
                                              ),
                                        ),
                                      IconButton(
                                        tooltip: 'Edit',
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                        onPressed: () => _addDamageObservation(
                                          editIndex: idx,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete',
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _damageObservations.removeAt(idx);
                                            _damageAttachments.remove(obsKey);
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                if (atts.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 12,
                                      bottom: 6,
                                    ),
                                    child: Column(
                                      children: atts
                                          .asMap()
                                          .entries
                                          .map(
                                            (attEntry) => _buildAttachmentCard(
                                              attEntry.value,
                                              onRemove: () {
                                                setState(() {
                                                  final list =
                                                      _damageAttachments[obsKey];
                                                  if (list != null) {
                                                    final removed = list
                                                        .removeAt(attEntry.key);
                                                    final ids =
                                                        d['photoDocumentIds']
                                                            as List?;
                                                    ids?.remove(
                                                      removed.documentId,
                                                    );
                                                  }
                                                });
                                              },
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.description_outlined,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Document Findings (${_documentFindings.length})',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _addDocumentFinding,
                                icon: const Icon(Icons.add, size: 16),
                                label: const Text('Add'),
                              ),
                            ],
                          ),
                          if (_documentFindings.isNotEmpty)
                            const Divider(height: 12),
                          ..._documentFindings.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final dfItem = entry.value;
                            return ListTile(
                              dense: true,
                              onTap: () => _addDocumentFinding(editIndex: idx),
                              title: Text(
                                formatApiLabel(
                                  (dfItem['documentTypeKey'] ?? '').toString(),
                                ),
                              ),
                              subtitle: Text(
                                [
                                  formatApiLabel(
                                    (dfItem['finding'] ?? '').toString(),
                                  ),
                                  if ((dfItem['remarks'] ?? '')
                                      .toString()
                                      .isNotEmpty)
                                    dfItem['remarks'].toString(),
                                ].join(' • '),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Edit',
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                    ),
                                    onPressed: () =>
                                        _addDocumentFinding(editIndex: idx),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _documentFindings.removeAt(idx);
                                      });
                                    },
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  if (_report.purpose == 'INITIAL_RECEIPT') ...[
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Initial Receipt Details',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _handoverAtCtrl,
                              readOnly: true,
                              onTap: () async {
                                FocusManager.instance.primaryFocus?.unfocus();
                                final now = DateTime.now();
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: now,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2100),
                                );
                                if (picked != null) {
                                  setState(() {
                                    _handoverAtCtrl.text = picked
                                        .toUtc()
                                        .toIso8601String();
                                  });
                                }
                              },
                              decoration: const InputDecoration(
                                labelText: 'Handover At (ISO UTC)',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _handoverByCtrl,
                              readOnly: true,
                              onTap: _openHandoverEmployeePicker,
                              decoration: InputDecoration(
                                labelText: 'Handover By Name',
                                hintText: 'Select site employee',
                                isDense: true,
                                border: const OutlineInputBorder(),
                                suffixIcon: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_handoverByCtrl.text.isNotEmpty)
                                      IconButton(
                                        tooltip: 'Clear',
                                        icon: const Icon(Icons.clear, size: 18),
                                        onPressed: () => setState(() {
                                          _handoverByCtrl.clear();
                                          _receivedByEmpCtrl.clear();
                                        }),
                                      ),
                                    const Padding(
                                      padding: EdgeInsets.only(right: 8),
                                      child: Icon(
                                        Icons.arrow_drop_down_rounded,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _startingHourMeterCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Starting Hour Meter',
                                      isDense: true,
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _startingOdometerCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Starting Odometer',
                                      isDense: true,
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _existingDamageNotesCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Existing Damage Notes',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _discrepanciesCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Discrepancies',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Accessories (${_accessories.length})',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _addOrEditAccessory,
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text('Add'),
                                ),
                              ],
                            ),
                            ..._accessories.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final acc = entry.value;
                              final isPresent = acc['present'] == true;
                              return ListTile(
                                dense: true,
                                onTap: () =>
                                    _addOrEditAccessory(editIndex: idx),
                                title: Text((acc['item'] ?? '').toString()),
                                subtitle: Text(
                                  [
                                    isPresent ? 'Present' : 'Missing',
                                    if ((acc['notes'] ?? '')
                                        .toString()
                                        .isNotEmpty)
                                      acc['notes'].toString(),
                                  ].join(' • '),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    setState(() => _accessories.removeAt(idx));
                                  },
                                ),
                              );
                            }),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final res = await _pickAndUploadFile();
                                    if (res != null && mounted) {
                                      setState(() {
                                        _arrivalPhotoIds.add(res.documentId);
                                        _arrivalAttachments.add(res);
                                      });
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    'Arrival (${_arrivalPhotoIds.length})',
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final res = await _pickAndUploadFile();
                                    if (res != null && mounted) {
                                      setState(() {
                                        _identityPlatePhotoIds.add(
                                          res.documentId,
                                        );
                                        _plateAttachments.add(res);
                                      });
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.badge_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    'Plate (${_identityPlatePhotoIds.length})',
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final res = await _pickAndUploadFile();
                                    if (res != null && mounted) {
                                      setState(() {
                                        _existingDamagePhotoIds.add(
                                          res.documentId,
                                        );
                                        _existingDamageAttachments.add(res);
                                      });
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.report_problem_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    'Existing Damage (${_existingDamagePhotoIds.length})',
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final res = await _pickAndUploadFile();
                                    if (res != null && mounted) {
                                      setState(() {
                                        _acknowledgementDocIds.add(
                                          res.documentId,
                                        );
                                        _ackAttachments.add(res);
                                      });
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.attach_file_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    'Ack Docs (${_acknowledgementDocIds.length})',
                                  ),
                                ),
                              ],
                            ),
                            if (_arrivalAttachments.isNotEmpty ||
                                _plateAttachments.isNotEmpty ||
                                _existingDamageAttachments.isNotEmpty ||
                                _ackAttachments.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              ..._arrivalAttachments.map(
                                (att) => _buildAttachmentCard(
                                  att,
                                  onRemove: () => setState(() {
                                    _arrivalPhotoIds.remove(att.documentId);
                                    _arrivalAttachments.remove(att);
                                  }),
                                ),
                              ),
                              ..._plateAttachments.map(
                                (att) => _buildAttachmentCard(
                                  att,
                                  onRemove: () => setState(() {
                                    _identityPlatePhotoIds.remove(
                                      att.documentId,
                                    );
                                    _plateAttachments.remove(att);
                                  }),
                                ),
                              ),
                              ..._existingDamageAttachments.map(
                                (att) => _buildAttachmentCard(
                                  att,
                                  onRemove: () => setState(() {
                                    _existingDamagePhotoIds.remove(
                                      att.documentId,
                                    );
                                    _existingDamageAttachments.remove(att);
                                  }),
                                ),
                              ),
                              ..._ackAttachments.map(
                                (att) => _buildAttachmentCard(
                                  att,
                                  onRemove: () => setState(() {
                                    _acknowledgementDocIds.remove(
                                      att.documentId,
                                    );
                                    _ackAttachments.remove(att);
                                  }),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportSummaryCard(ThemeData theme, ColorScheme cs) {
    final df = DateFormat('dd MMM yyyy, hh:mm a');
    final task = widget.task;
    final cardBg = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _summaryExpanded ? cs.primary : cs.outlineVariant,
          width: _summaryExpanded ? 1.4 : 1,
        ),
      ),
      child: AccordionGlide(
        expanded: _summaryExpanded,
        onToggle: () => setState(() => _summaryExpanded = !_summaryExpanded),
        header: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MachinePhotoThumb(
              imageUrl: task.machine.primaryPhotoUrl,
              size: 80,
              borderRadius: 12,
              enablePreview: true,
              previewTitle: task.machine.name,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.machine.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      task.machine.code,
                      if (task.machine.categoryName != null)
                        task.machine.categoryName!,
                      formatApiLabel(_report.purpose),
                    ].join(' • '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (_report.code.isNotEmpty)
                        _metaBadge(cs, _report.code, color: cs.primary),
                      _metaBadge(
                        cs,
                        formatApiLabel(_report.status),
                        color: cs.secondary,
                      ),
                      if (task.origin.isNotEmpty)
                        _metaBadge(cs, formatApiLabel(task.origin)),
                      if (task.assignmentMode.isNotEmpty)
                        _metaBadge(cs, formatApiLabel(task.assignmentMode)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.siteName != null && task.siteName!.isNotEmpty)
                _summaryInfoRow(
                  theme,
                  'Site',
                  task.siteName!,
                  icon: Icons.location_on_outlined,
                ),
              if (task.backingDepartmentName != null)
                _summaryInfoRow(
                  theme,
                  'Backing Dept',
                  task.backingDepartmentName!,
                  icon: Icons.apartment_outlined,
                ),
              if (task.assignedDepartmentName != null)
                _summaryInfoRow(
                  theme,
                  'Assigned Dept',
                  task.assignedDepartmentName!,
                  icon: Icons.groups_outlined,
                ),
              if (task.leadName != null)
                _summaryInfoRow(
                  theme,
                  'Lead',
                  '${task.leadName}${task.callerRole != null ? ' (${formatApiLabel(task.callerRole!)})' : ''}',
                  icon: Icons.person_outline_rounded,
                ),
              if (_report.currentRevision != null)
                _summaryInfoRow(
                  theme,
                  'Revision',
                  'Rev ${_report.currentRevision} • v${_report.version}',
                  icon: Icons.history_rounded,
                ),
              if (_report.resolvedAt != null)
                _summaryInfoRow(
                  theme,
                  'Resolved At',
                  df.format(_report.resolvedAt!.toLocal()),
                  icon: Icons.schedule_rounded,
                ),
              if (task.dueAt != null)
                _summaryInfoRow(
                  theme,
                  'Due At',
                  df.format(task.dueAt!.toLocal()),
                  icon: Icons.event_outlined,
                ),
              if (task.deadlineAt != null)
                _summaryInfoRow(
                  theme,
                  'Deadline',
                  df.format(task.deadlineAt!.toLocal()),
                  icon: Icons.flag_outlined,
                ),
              if (task.instructions != null &&
                  task.instructions!.trim().isNotEmpty)
                _summaryInfoRow(
                  theme,
                  'Instructions',
                  task.instructions!,
                  icon: Icons.notes_rounded,
                  isLast: true,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryInfoRow(
    ThemeData theme,
    String label,
    String value, {
    IconData? icon,
    bool isLast = false,
  }) {
    final cs = theme.colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: cs.primary),
                const SizedBox(width: 8),
              ],
              SizedBox(
                width: 96,
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6)),
      ],
    );
  }

  Widget _metaBadge(
    ColorScheme cs,
    String label, {
    Color? color,
    IconData? icon,
  }) {
    final tone = color ?? cs.onSurfaceVariant;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? Colors.black : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color ?? cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: tone),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: tone,
            ),
          ),
        ],
      ),
    );
  }

  Color _answerToneColor(ChecklistAnswerStatus status, ColorScheme cs) {
    switch (status) {
      case ChecklistAnswerStatus.pass:
        return AppPalette.success;
      case ChecklistAnswerStatus.fail:
        return AppPalette.danger;
      case ChecklistAnswerStatus.attention:
        return AppPalette.warning;
      case ChecklistAnswerStatus.notApplicable:
        return cs.onSurfaceVariant;
      case ChecklistAnswerStatus.pending:
        return cs.primary;
    }
  }

  IconData _answerIcon(ChecklistAnswerStatus status) {
    switch (status) {
      case ChecklistAnswerStatus.pass:
        return Icons.check_circle_outline_rounded;
      case ChecklistAnswerStatus.fail:
        return Icons.cancel_outlined;
      case ChecklistAnswerStatus.attention:
        return Icons.warning_amber_rounded;
      case ChecklistAnswerStatus.notApplicable:
        return Icons.block_outlined;
      case ChecklistAnswerStatus.pending:
        return Icons.radio_button_unchecked;
    }
  }

  Widget _buildInstructionsBanner(
    ThemeData theme,
    ColorScheme cs,
    String instructions,
  ) {
    final cardBg = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.warning),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.assignment_late_outlined,
            color: AppPalette.warning,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Inspection Instructions',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  instructions,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(ThemeData theme, ColorScheme cs) {
    final total = _report.checklistItems.length;
    final validCount = _report.checklistItems
        .where(_isItemValidForSubmit)
        .length;
    final progress = total == 0 ? 1.0 : validCount / total;
    final allReady = _canSubmitReport;
    final tone = allReady ? AppPalette.success : cs.primary;
    final cardBg = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: allReady ? AppPalette.success : cs.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                allReady ? Icons.verified_rounded : Icons.checklist_rtl_rounded,
                size: 18,
                color: tone,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  allReady
                      ? 'All required items ready to submit'
                      : 'Complete required items to enable Submit',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tone,
                  ),
                ),
              ),
              BadgePop(
                valueKey: validCount,
                child: Text(
                  '$validCount / $total',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: tone,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: cs.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(tone),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openHandoverEmployeePicker() async {
    final siteId = widget.task.siteId ?? widget.task.machine.siteId ?? '';
    var search = '';
    String? loadError;

    await showSpringModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> loadEmployees() async {
            if (_loadingSiteEmployees) return;
            setSheetState(() {
              _loadingSiteEmployees = true;
              loadError = null;
            });
            try {
              final list = await _repo.listSiteTeam(siteId);
              if (!mounted) return;
              setState(() => _siteEmployees = list);
            } catch (e) {
              loadError = e.toString();
            } finally {
              if (ctx.mounted) {
                setSheetState(() => _loadingSiteEmployees = false);
              }
            }
          }

          if (_siteEmployees == null &&
              !_loadingSiteEmployees &&
              loadError == null) {
            Future.microtask(loadEmployees);
          }

          final theme = Theme.of(ctx);
          final cs = theme.colorScheme;
          final employees = _siteEmployees ?? const <NamedEntityRef>[];
          final q = search.trim().toLowerCase();
          final filtered = q.isEmpty
              ? employees
              : employees.where((e) {
                  final nameMatch = e.name.toLowerCase().contains(q);
                  final codeMatch = (e.code ?? '').toLowerCase().contains(q);
                  return nameMatch || codeMatch;
                }).toList();

          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(ctx).height * 0.68,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Select Handover Employee',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Refresh',
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                          onPressed: _loadingSiteEmployees
                              ? null
                              : loadEmployees,
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      autofocus: false,
                      decoration: InputDecoration(
                        hintText: 'Search by name or employee code...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        isDense: true,
                        border: const OutlineInputBorder(),
                        suffixIcon: search.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () =>
                                    setSheetState(() => search = ''),
                              )
                            : null,
                      ),
                      onChanged: (v) => setSheetState(() => search = v),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: _loadingSiteEmployees && employees.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : loadError != null && employees.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Failed to load employees: $loadError',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  OutlinedButton(
                                    onPressed: loadEmployees,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            )
                          : filtered.isEmpty
                          ? const Center(
                              child: Text('No matching site employees found.'),
                            )
                          : ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, idx) {
                                final emp = filtered[idx];
                                final isSelected =
                                    _handoverByCtrl.text.trim() == emp.name;
                                return ListTile(
                                  dense: true,
                                  leading: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: cs.primary.withValues(
                                      alpha: 0.12,
                                    ),
                                    child: Text(
                                      emp.name.isNotEmpty
                                          ? emp.name[0].toUpperCase()
                                          : 'E',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    emp.name,
                                    style: TextStyle(
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                                  ),
                                  subtitle:
                                      emp.code != null && emp.code!.isNotEmpty
                                      ? Text(emp.code!)
                                      : null,
                                  trailing: isSelected
                                      ? Icon(
                                          Icons.check_circle_rounded,
                                          color: cs.primary,
                                          size: 20,
                                        )
                                      : null,
                                  onTap: () {
                                    setState(() {
                                      _handoverByCtrl.text = emp.name;
                                      _receivedByEmpCtrl.text = emp.id;
                                    });
                                    Navigator.pop(ctx);
                                  },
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
  }
}
