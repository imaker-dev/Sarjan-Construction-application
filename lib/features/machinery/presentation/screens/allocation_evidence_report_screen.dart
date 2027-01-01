import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_observation_method.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';
import 'package:uuid/uuid.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

class AllocationEvidenceReportScreen extends StatefulWidget {
  final MachineryAllocationRecord allocation;
  final String siteId;
  final bool isCompletion;
  final bool? hasHourMeter;
  final bool? hasOdometer;

  const AllocationEvidenceReportScreen({
    super.key,
    required this.allocation,
    required this.siteId,
    required this.isCompletion,
    this.hasHourMeter,
    this.hasOdometer,
  });

  @override
  State<AllocationEvidenceReportScreen> createState() =>
      _AllocationEvidenceReportScreenState();
}

class _UploadedPhotoEntry {
  final String documentId;
  final String fileName;
  final String localPath;
  final String? url;
  String? linkId;
  String? contentType;
  Uint8List? bytes;
  final TextEditingController captionController;

  _UploadedPhotoEntry({
    required this.documentId,
    required this.fileName,
    required this.localPath,
    this.url,
    this.linkId,
    this.contentType,
    this.bytes,
    String? caption,
  }) : captionController = TextEditingController(text: caption ?? '');

  bool get isPdf =>
      (contentType?.toLowerCase().contains('pdf') ?? false) ||
      fileName.toLowerCase().endsWith('.pdf');

  bool get isImage =>
      !isPdf &&
      ((contentType?.toLowerCase().startsWith('image/') ?? false) ||
          fileName.toLowerCase().endsWith('.jpg') ||
          fileName.toLowerCase().endsWith('.jpeg') ||
          fileName.toLowerCase().endsWith('.png') ||
          fileName.toLowerCase().endsWith('.webp'));

  void dispose() {
    captionController.dispose();
  }
}

class _DamageEntry {
  final String description;
  final String severity;

  const _DamageEntry({
    required this.description,
    required this.severity,
  });
}

class _IssueEntry {
  final String description;
  final bool unresolved;

  const _IssueEntry({
    required this.description,
    this.unresolved = true,
  });
}

class _AllocationEvidenceReportScreenState
    extends State<AllocationEvidenceReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  late final String _idempotencyKey;

  final _locationController = TextEditingController();
  final _gpsLatController = TextEditingController();
  final _gpsLngController = TextEditingController();
  final _hourMeterController = TextEditingController();
  final _odometerController = TextEditingController();
  final _fuelLevelController = TextEditingController(text: '75');
  final _remarksController = TextEditingController();
  final _engineOilConditionController = TextEditingController();
  final _engineOilNotesController = TextEditingController();
  final _hydraulicConditionController = TextEditingController();
  final _hydraulicNotesController = TextEditingController();
  final _coolantConditionController = TextEditingController();
  final _coolantNotesController = TextEditingController();

  // Completion fields
  final _workDescController = TextEditingController();
  final _completedQtyController = TextEditingController();
  final _completedQtyUnitController = TextEditingController();
  final List<_IssueEntry> _issues = [];
  String _completionState = 'COMPLETE';

  DateTime _observedAt = DateTime.now();
  String _fuelUnit = 'PERCENT';
  FuelObservationMethod _fuelMethod = FuelObservationMethod.visualPercent;
  String _engineOilLevel = 'NORMAL';
  String _hydraulicOilLevel = 'NORMAL';
  String _coolantLevel = 'NORMAL';

  final List<_UploadedPhotoEntry> _sitePhotos = [];
  final List<_UploadedPhotoEntry> _conditionPhotos = [];
  _UploadedPhotoEntry? _hourMeterPhoto;
  _UploadedPhotoEntry? _odometerPhoto;
  final List<_UploadedPhotoEntry> _supportingDocs = [];
  final List<_DamageEntry> _damages = [];

  bool _loadingInitial = true;
  bool _uploading = false;
  bool _fetchingGps = false;
  bool _draftSaved = false;
  bool _savingDraft = false;
  bool _submittingReport = false;
  String? _error;

  // Pinned policy / machine meter requirements
  late int _sitePhotosMin;
  late int _conditionPhotosMin;
  late bool _hourMeterRequired;
  late bool _hourMeterPhotoRequired;
  late bool _odometerRequired;
  late bool _odometerPhotoRequired;
  bool _engineOilRequired = false;
  bool _hydraulicOilRequired = false;
  bool _coolantRequired = false;
  bool _fuelRequired = false;
  String? _returnRemarks;

  bool get _isBusy =>
      _loadingInitial || _savingDraft || _submittingReport || _uploading;

  String get _reportKind =>
      widget.isCompletion ? 'completion-report' : 'pre-work-report';

  @override
  void initState() {
    super.initState();
    _idempotencyKey = const Uuid().v4();
    _sitePhotosMin = widget.isCompletion ? 2 : 1;
    _conditionPhotosMin = widget.isCompletion ? 0 : 2;
    _hourMeterRequired = widget.hasHourMeter ?? false;
    _hourMeterPhotoRequired = widget.hasHourMeter ?? false;
    _odometerRequired = widget.hasOdometer ?? false;
    _odometerPhotoRequired = widget.hasOdometer ?? false;
    _loadReportPolicy();
  }

  Future<void> _loadReportPolicy() async {
    final repo = ServiceLocator.instance.get<MachineryBookingRepository>();
    final res = await repo.getEvidenceReport(
      widget.allocation.id,
      reportKind: _reportKind,
    );
    if (!mounted) return;
    res.fold(
      (_) => setState(() => _loadingInitial = false),
      (data) async {
        final report = data['report'];
        if (report is! Map<String, dynamic>) {
          setState(() => _loadingInitial = false);
          return;
        }
        final pinned = report['pinnedPolicy'];
        if (pinned is Map<String, dynamic>) {
          final sectionKey = widget.isCompletion ? 'completion' : 'preWork';
          final policy = pinned[sectionKey];
          if (policy is Map<String, dynamic>) {
            if (widget.isCompletion) {
              _sitePhotosMin =
                  (policy['finishedPhotosMin'] as num?)?.toInt() ?? 2;
              _conditionPhotosMin =
                  (policy['conditionPhotosMin'] as num?)?.toInt() ?? 0;
            } else {
              _sitePhotosMin = (policy['sitePhotosMin'] as num?)?.toInt() ?? 1;
              _conditionPhotosMin =
                  (policy['conditionPhotosMin'] as num?)?.toInt() ?? 2;
            }
            _hourMeterRequired =
                policy['hourMeterRequired'] as bool? ?? _hourMeterRequired;
            _hourMeterPhotoRequired =
                policy['hourMeterPhotoRequired'] as bool? ??
                    _hourMeterPhotoRequired;
            _odometerRequired =
                policy['odometerRequired'] as bool? ?? _odometerRequired;
            _odometerPhotoRequired =
                policy['odometerPhotoRequired'] as bool? ??
                    _odometerPhotoRequired;
            _engineOilRequired = policy['engineOilRequired'] as bool? ?? false;
            _hydraulicOilRequired =
                policy['hydraulicOilRequired'] as bool? ?? false;
            _coolantRequired = policy['coolantRequired'] as bool? ?? false;
            _fuelRequired = policy['fuelRequired'] as bool? ?? false;
          }
        }

        final draft = report['draft'];
        final revisions = report['revisions'];
        Map<String, dynamic>? source;
        if (draft is Map<String, dynamic>) {
          source = draft;
          _draftSaved = true;
        } else if (revisions is List && revisions.isNotEmpty) {
          final last = revisions.last;
          if (last is Map<String, dynamic>) {
            source = last;
          }
        }

        if (source != null) {
          _hydrateFromReportData(source);
          await _resolveHydratedMedia();
        }
        if (widget.isCompletion &&
            widget.allocation.completionReviewStatus == 'RETURNED') {
          final revRes =
              await repo.getCompletionReview(widget.allocation.id);
          revRes.fold((_) {}, (summary) {
            for (final r in summary.reviews.reversed) {
              if (r.decision == 'RETURN_FOR_CORRECTION' ||
                  r.decision == 'DISPUTE_REQUIRE_CORRECTION') {
                if (r.remarks != null && r.remarks!.trim().isNotEmpty) {
                  _returnRemarks = r.remarks!.trim();
                  break;
                }
              }
            }
          });
        }
        if (mounted) {
          setState(() => _loadingInitial = false);
        }
      },
    );
  }

  Future<void> _resolveHydratedMedia() async {
    final allEntries = <_UploadedPhotoEntry>[
      ..._sitePhotos,
      ..._conditionPhotos,
      if (_hourMeterPhoto != null) _hourMeterPhoto!,
      if (_odometerPhoto != null) _odometerPhoto!,
      ..._supportingDocs,
    ];
    if (allEntries.isEmpty) return;

    final onboardingRepo =
        ServiceLocator.instance.get<MachineryOnboardingRepository>();
    final listRes = await onboardingRepo.listSiteDocuments(widget.siteId);
    if (!mounted) return;

    final byDocId = <String, Map<String, dynamic>>{};
    listRes.fold((_) {}, (items) {
      for (final item in items) {
        final docId = item['documentId']?.toString() ?? '';
        if (docId.isNotEmpty) {
          byDocId[docId] = item;
        }
      }
    });

    // Attach linkId, fileName, contentType to all entries
    void applyMeta(List<_UploadedPhotoEntry> list) {
      for (var i = 0; i < list.length; i++) {
        final e = list[i];
        final meta = byDocId[e.documentId];
        if (meta != null) {
          final linkId = meta['id']?.toString();
          final fileName = meta['fileName']?.toString() ??
              meta['title']?.toString() ??
              e.fileName;
          final contentType = meta['contentType']?.toString();
          final updated = _UploadedPhotoEntry(
            documentId: e.documentId,
            fileName: fileName,
            localPath: e.localPath,
            url: e.url,
            linkId: linkId,
            contentType: contentType,
            bytes: e.bytes,
            caption: e.captionController.text,
          );
          e.dispose();
          list[i] = updated;
        }
      }
    }

    applyMeta(_sitePhotos);
    applyMeta(_conditionPhotos);
    applyMeta(_supportingDocs);
    if (_hourMeterPhoto != null) {
      final meta = byDocId[_hourMeterPhoto!.documentId];
      if (meta != null) {
        final old = _hourMeterPhoto!;
        _hourMeterPhoto = _UploadedPhotoEntry(
          documentId: old.documentId,
          fileName: meta['fileName']?.toString() ??
              meta['title']?.toString() ??
              old.fileName,
          localPath: old.localPath,
          url: old.url,
          linkId: meta['id']?.toString(),
          contentType: meta['contentType']?.toString(),
          bytes: old.bytes,
        );
        old.dispose();
      }
    }
    if (_odometerPhoto != null) {
      final meta = byDocId[_odometerPhoto!.documentId];
      if (meta != null) {
        final old = _odometerPhoto!;
        _odometerPhoto = _UploadedPhotoEntry(
          documentId: old.documentId,
          fileName: meta['fileName']?.toString() ??
              meta['title']?.toString() ??
              old.fileName,
          localPath: old.localPath,
          url: old.url,
          linkId: meta['id']?.toString(),
          contentType: meta['contentType']?.toString(),
          bytes: old.bytes,
        );
        old.dispose();
      }
    }

    // Download preview bytes for hydrated photos
    final toFetch = <_UploadedPhotoEntry>[
      ..._sitePhotos,
      ..._conditionPhotos,
      if (_hourMeterPhoto != null) _hourMeterPhoto!,
      if (_odometerPhoto != null) _odometerPhoto!,
    ].where((e) => e.localPath.isEmpty && e.linkId != null && e.bytes == null);

    await Future.wait(
      toFetch.map((entry) async {
        final dlRes = await onboardingRepo.downloadSiteDocumentBytes(
          siteId: widget.siteId,
          linkId: entry.linkId!,
          disposition: 'inline',
        );
        dlRes.fold((_) {}, (bytes) => entry.bytes = bytes);
      }),
    );

    if (mounted) setState(() {});
  }

  Future<void> _previewEntry(_UploadedPhotoEntry entry) async {
    final onboardingRepo =
        ServiceLocator.instance.get<MachineryOnboardingRepository>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: entry.fileName,
          fileName: entry.fileName,
          isPdf: entry.isPdf,
          isImage: entry.isImage || (!entry.isPdf && entry.bytes != null),
          fetchBytes: () async {
            if (entry.localPath.isNotEmpty) {
              return File(entry.localPath).readAsBytes();
            }
            if (entry.bytes != null) {
              return entry.bytes!;
            }
            var linkId = entry.linkId;
            if (linkId == null || linkId.isEmpty) {
              final listRes =
                  await onboardingRepo.listSiteDocuments(widget.siteId);
              listRes.fold((_) {}, (items) {
                for (final item in items) {
                  if (item['documentId']?.toString() == entry.documentId) {
                    linkId = item['id']?.toString();
                    entry.linkId = linkId;
                    entry.contentType ??= item['contentType']?.toString();
                    break;
                  }
                }
              });
            }
            if (linkId == null || linkId!.isEmpty) {
              throw Exception('Document link not found for preview.');
            }
            final res = await onboardingRepo.downloadSiteDocumentBytes(
              siteId: widget.siteId,
              linkId: linkId!,
              disposition: 'inline',
            );
            return res.fold(
              (f) => throw Exception(f.message),
              (bytes) {
                entry.bytes = bytes;
                return bytes;
              },
            );
          },
        ),
      ),
    );
  }

  void _hydrateFromReportData(Map<String, dynamic> src) {
    final loc = src['workLocationText']?.toString();
    if (loc != null) _locationController.text = loc;

    final lat = src['gpsLat'];
    final lng = src['gpsLng'];
    if (lat != null) _gpsLatController.text = lat.toString();
    if (lng != null) _gpsLngController.text = lng.toString();

    final obsStr = src['observedAt']?.toString();
    if (obsStr != null && obsStr.isNotEmpty) {
      final parsed = DateTime.tryParse(obsStr)?.toLocal();
      if (parsed != null) _observedAt = parsed;
    }

    for (final p in _sitePhotos) {
      p.dispose();
    }
    _sitePhotos.clear();
    if (src['sitePhotos'] is List) {
      for (final item in src['sitePhotos'] as List) {
        if (item is Map<String, dynamic>) {
          final docId = item['documentId']?.toString() ?? '';
          if (docId.isEmpty) continue;
          _sitePhotos.add(
            _UploadedPhotoEntry(
              documentId: docId,
              fileName: 'Site Photo',
              localPath: '',
              url: item['url']?.toString(),
              caption: item['caption']?.toString(),
            ),
          );
        }
      }
    }

    for (final p in _conditionPhotos) {
      p.dispose();
    }
    _conditionPhotos.clear();
    if (src['conditionPhotos'] is List) {
      for (final item in src['conditionPhotos'] as List) {
        if (item is Map<String, dynamic>) {
          final docId = item['documentId']?.toString() ?? '';
          if (docId.isEmpty) continue;
          _conditionPhotos.add(
            _UploadedPhotoEntry(
              documentId: docId,
              fileName: 'Condition Photo',
              localPath: '',
              url: item['url']?.toString(),
              caption: item['caption']?.toString(),
            ),
          );
        }
      }
    }

    final hm = src['hourMeterReading']?.toString();
    if (hm != null) _hourMeterController.text = hm;
    final hmDoc = src['hourMeterPhotoDocumentId']?.toString();
    if (hmDoc != null && hmDoc.isNotEmpty) {
      _hourMeterPhoto?.dispose();
      _hourMeterPhoto = _UploadedPhotoEntry(
        documentId: hmDoc,
        fileName: 'Hour Meter Photo',
        localPath: '',
      );
    }

    final odo = src['odometerReading']?.toString();
    if (odo != null) _odometerController.text = odo;
    final odoDoc = src['odometerPhotoDocumentId']?.toString();
    if (odoDoc != null && odoDoc.isNotEmpty) {
      _odometerPhoto?.dispose();
      _odometerPhoto = _UploadedPhotoEntry(
        documentId: odoDoc,
        fileName: 'Odometer Photo',
        localPath: '',
      );
    }

    final fuel = src['fuelObservation'];
    if (fuel is Map<String, dynamic>) {
      if (fuel['level'] != null) {
        _fuelLevelController.text = fuel['level'].toString();
      }
      final unit = fuel['unit']?.toString();
      if (unit == 'PERCENT' || unit == 'LITRE') {
        _fuelUnit = unit!;
      }
      final methodStr = fuel['method']?.toString();
      if (methodStr != null) {
        for (final m in FuelObservationMethod.values) {
          if (m.apiValue == methodStr) {
            _fuelMethod = m;
            break;
          }
        }
      }
    }

    void hydrateFluid(
      dynamic raw,
      void Function(String) setLevel,
      TextEditingController condCtrl,
      TextEditingController notesCtrl,
    ) {
      if (raw is! Map<String, dynamic>) return;
      final lvl = raw['level']?.toString();
      if (lvl == 'NORMAL' || lvl == 'LOW' || lvl == 'CRITICAL') {
        setLevel(lvl!);
      }
      if (raw['condition'] != null) {
        condCtrl.text = raw['condition'].toString();
      }
      if (raw['notes'] != null) {
        notesCtrl.text = raw['notes'].toString();
      }
    }

    hydrateFluid(
      src['engineOilObservation'],
      (v) => _engineOilLevel = v,
      _engineOilConditionController,
      _engineOilNotesController,
    );
    hydrateFluid(
      src['hydraulicOilObservation'],
      (v) => _hydraulicOilLevel = v,
      _hydraulicConditionController,
      _hydraulicNotesController,
    );
    hydrateFluid(
      src['coolantObservation'],
      (v) => _coolantLevel = v,
      _coolantConditionController,
      _coolantNotesController,
    );

    _damages.clear();
    if (src['damageObservations'] is List) {
      for (final d in src['damageObservations'] as List) {
        if (d is Map<String, dynamic>) {
          final desc = d['description']?.toString() ?? '';
          final sev = d['severity']?.toString() ?? 'LOW';
          if (desc.isNotEmpty) {
            _damages.add(_DamageEntry(description: desc, severity: sev));
          }
        }
      }
    }

    if (src['remarks'] != null) {
      _remarksController.text = src['remarks'].toString();
    }

    for (final s in _supportingDocs) {
      s.dispose();
    }
    _supportingDocs.clear();
    if (src['supportingDocumentIds'] is List) {
      for (final id in src['supportingDocumentIds'] as List) {
        final docId = id?.toString() ?? '';
        if (docId.isNotEmpty) {
          _supportingDocs.add(
            _UploadedPhotoEntry(
              documentId: docId,
              fileName: 'Supporting Doc',
              localPath: '',
            ),
          );
        }
      }
    }

    if (widget.isCompletion) {
      final state = src['completionState']?.toString();
      if (state == 'COMPLETE' || state == 'PARTIAL' || state == 'NO_WORK') {
        _completionState = state!;
      }
      if (src['workDescription'] != null) {
        _workDescController.text = src['workDescription'].toString();
      }
      if (src['completedQuantity'] != null) {
        _completedQtyController.text = src['completedQuantity'].toString();
      }
      if (src['completedQuantityUnit'] != null) {
        _completedQtyUnitController.text =
            src['completedQuantityUnit'].toString();
      }
      _issues.clear();
      if (src['issues'] is List) {
        for (final rawIssue in src['issues'] as List) {
          if (rawIssue is Map<String, dynamic>) {
            final desc = rawIssue['description']?.toString().trim() ?? '';
            if (desc.isNotEmpty) {
              _issues.add(
                _IssueEntry(
                  description: desc,
                  unresolved: rawIssue['unresolved'] as bool? ?? true,
                ),
              );
            }
          }
        }
      } else if (src['issues'] is String &&
          (src['issues'] as String).trim().isNotEmpty) {
        _issues.add(
          _IssueEntry(
            description: (src['issues'] as String).trim(),
            unresolved: true,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _locationController.dispose();
    _gpsLatController.dispose();
    _gpsLngController.dispose();
    _hourMeterController.dispose();
    _odometerController.dispose();
    _fuelLevelController.dispose();
    _remarksController.dispose();
    _engineOilConditionController.dispose();
    _engineOilNotesController.dispose();
    _hydraulicConditionController.dispose();
    _hydraulicNotesController.dispose();
    _coolantConditionController.dispose();
    _coolantNotesController.dispose();
    _workDescController.dispose();
    _completedQtyController.dispose();
    _completedQtyUnitController.dispose();
    for (final p in _sitePhotos) {
      p.dispose();
    }
    for (final p in _conditionPhotos) {
      p.dispose();
    }
    _hourMeterPhoto?.dispose();
    _odometerPhoto?.dispose();
    for (final d in _supportingDocs) {
      d.dispose();
    }
    super.dispose();
  }

  Future<void> _pickObservedAt() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _observedAt.isAfter(now) ? now : _observedAt,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_observedAt),
    );
    if (pickedTime == null || !mounted) return;
    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
    if (combined.isAfter(DateTime.now())) {
      _showError('Observation time cannot be in the future.');
      return;
    }
    setState(() => _observedAt = combined);
  }

  Future<void> _fetchCurrentGps() async {
    setState(() => _fetchingGps = true);
    try {
      final locationService = ServiceLocator.instance.get<LocationService>();
      final coords = await locationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _gpsLatController.text = coords.latitude.toStringAsFixed(6);
        _gpsLngController.text = coords.longitude.toStringAsFixed(6);
      });
    } catch (e) {
      if (mounted) _showError('GPS error: $e');
    } finally {
      if (mounted) setState(() => _fetchingGps = false);
    }
  }

  Future<void> _uploadPhoto({
    required ImageSource source,
    required void Function(_UploadedPhotoEntry entry) onSuccess,
  }) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: source, imageQuality: 80);
    if (xfile == null || !mounted) return;

    await _uploadFile(
      xfile.path,
      xfile.name,
      onSuccess: onSuccess,
    );
  }

  Future<void> _uploadSupportingDoc() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    final file = result?.files.single;
    final path = file?.path;
    if (path == null || !mounted) return;
    await _uploadFile(
      path,
      file!.name,
      onSuccess: (entry) => setState(() => _supportingDocs.add(entry)),
    );
  }

  Future<void> _uploadFile(
    String filePath,
    String fileName, {
    String? caption,
    required void Function(_UploadedPhotoEntry entry) onSuccess,
  }) async {
    setState(() {
      _uploading = true;
      _error = null;
    });
    final onboardingRepo =
        ServiceLocator.instance.get<MachineryOnboardingRepository>();
    final res = await onboardingRepo.uploadSiteDocument(
      siteId: widget.siteId,
      filePath: filePath,
      documentType: 'OTHER',
      title: fileName,
    );
    if (!mounted) return;
    res.fold(
      (f) {
        setState(() => _uploading = false);
        _showError('Upload failed: ${f.message}');
      },
      (uploaded) {
        setState(() => _uploading = false);
        onSuccess(
          _UploadedPhotoEntry(
            documentId: uploaded.documentId,
            fileName: fileName,
            localPath: filePath,
            caption: caption,
          ),
        );
      },
    );
  }

  Future<void> _addDamageDialog() async {
    final result = await AppBottomSheet.showContent<_DamageEntry>(
      context,
      title: 'Add Damage Observation',
      icon: Icons.report_problem_outlined,
      builder: (_) => const _AddDamageDialog(),
    );
    if (result != null && mounted) {
      setState(() => _damages.add(result));
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _error = message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Map<String, dynamic> _buildPayload({required bool isSubmit}) {
    final hm = _hourMeterController.text.trim();
    final odo = _odometerController.text.trim();
    final lat = double.tryParse(_gpsLatController.text.trim());
    final lng = double.tryParse(_gpsLngController.text.trim());
    final fuelLvl = num.tryParse(_fuelLevelController.text.trim());
    final qty = num.tryParse(_completedQtyController.text.trim());
    final qtyUnit = _completedQtyUnitController.text.trim();

    final eoCond = _engineOilConditionController.text.trim();
    final eoNotes = _engineOilNotesController.text.trim();
    final hoCond = _hydraulicConditionController.text.trim();
    final hoNotes = _hydraulicNotesController.text.trim();
    final coCond = _coolantConditionController.text.trim();
    final coNotes = _coolantNotesController.text.trim();

    return <String, dynamic>{
      if (_locationController.text.trim().isNotEmpty)
        'workLocationText': _locationController.text.trim(),
      if (lat != null && lng != null) ...{
        'gpsLat': lat,
        'gpsLng': lng,
      },
      'observedAt': _observedAt.toUtc().toIso8601String(),
      'sitePhotos': _sitePhotos
          .map(
            (p) => <String, dynamic>{
              'documentId': p.documentId,
              if (p.captionController.text.trim().isNotEmpty)
                'caption': p.captionController.text.trim(),
            },
          )
          .toList(),
      'conditionPhotos': _conditionPhotos
          .map(
            (p) => <String, dynamic>{
              'documentId': p.documentId,
              if (p.captionController.text.trim().isNotEmpty)
                'caption': p.captionController.text.trim(),
            },
          )
          .toList(),
      if (hm.isNotEmpty) ...{
        'hourMeterReading': hm,
        'hourMeterUnit': 'HOURS',
      },
      if (_hourMeterPhoto != null)
        'hourMeterPhotoDocumentId': _hourMeterPhoto!.documentId,
      if (odo.isNotEmpty) ...{
        'odometerReading': odo,
        'odometerUnit': 'KM',
      } else
        'odometerReading': null,
      if (_odometerPhoto != null)
        'odometerPhotoDocumentId': _odometerPhoto!.documentId,
      if (fuelLvl != null)
        'fuelObservation': {
          'level': fuelLvl,
          'unit': _fuelUnit,
          'method': _fuelMethod.apiValue,
        },
      'engineOilObservation': {
        'level': _engineOilLevel,
        if (eoCond.isNotEmpty) 'condition': eoCond,
        if (eoNotes.isNotEmpty) 'notes': eoNotes,
      },
      'hydraulicOilObservation': {
        'level': _hydraulicOilLevel,
        if (hoCond.isNotEmpty) 'condition': hoCond,
        if (hoNotes.isNotEmpty) 'notes': hoNotes,
      },
      'coolantObservation': {
        'level': _coolantLevel,
        if (coCond.isNotEmpty) 'condition': coCond,
        if (coNotes.isNotEmpty) 'notes': coNotes,
      },
      'damageObservations': _damages
          .map(
            (d) => {
              'description': d.description,
              'severity': d.severity,
            },
          )
          .toList(),
      if (_remarksController.text.trim().isNotEmpty)
        'remarks': _remarksController.text.trim(),
      'supportingDocumentIds':
          _supportingDocs.map((d) => d.documentId).toList(),
      'contributorEmployeeIds': const <String>[],
      if (widget.isCompletion) ...{
        'completionState': _completionState,
        if (_workDescController.text.trim().isNotEmpty)
          'workDescription': _workDescController.text.trim(),
        if (qty != null && qtyUnit.isNotEmpty) ...{
          'completedQuantity': _completedQtyController.text.trim(),
          'completedQuantityUnit': qtyUnit,
        },
        'issues': _issues
            .map(
              (i) => {
                'description': i.description,
                'unresolved': i.unresolved,
              },
            )
            .toList(),
      },
      if (isSubmit) 'idempotencyKey': _idempotencyKey,
    };
  }

  bool _validateBeforeSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      _showError('Please fill all required fields.');
      return false;
    }
    if (_observedAt.isAfter(DateTime.now())) {
      _showError('Observation time cannot be in the future.');
      return false;
    }
    final latRaw = _gpsLatController.text.trim();
    final lngRaw = _gpsLngController.text.trim();
    if (latRaw.isNotEmpty || lngRaw.isNotEmpty) {
      final lat = double.tryParse(latRaw);
      final lng = double.tryParse(lngRaw);
      if (lat == null || lng == null) {
        _showError('Enter both GPS latitude and longitude.');
        return false;
      }
      if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
        _showError('GPS coordinates are out of valid range.');
        return false;
      }
    }
    final isNoWork = widget.isCompletion && _completionState == 'NO_WORK';
    if (!isNoWork) {
      if (_sitePhotos.length < _sitePhotosMin) {
        _showError(
          widget.isCompletion
              ? 'Completion report requires at least $_sitePhotosMin finished-site photo(s).'
              : 'Pre-work report requires at least $_sitePhotosMin site photo(s).',
        );
        return false;
      }
      if (_conditionPhotos.length < _conditionPhotosMin) {
        _showError(
          'At least $_conditionPhotosMin condition photo(s) are required.',
        );
        return false;
      }

      final hm = _hourMeterController.text.trim();
      if (_hourMeterRequired && hm.isEmpty) {
        _showError('Hour meter reading is required for this machine.');
        return false;
      }
      if (hm.isNotEmpty) {
        final hmVal = double.tryParse(hm);
        if (hmVal == null || hmVal < 0) {
          _showError('Enter a valid non-negative hour meter reading.');
          return false;
        }
        if (_hourMeterPhoto == null) {
          _showError(
            'Hour meter photo is required when hour meter reading is provided.',
          );
          return false;
        }
      } else if (_hourMeterPhotoRequired && _hourMeterPhoto == null) {
        _showError('Hour meter photo is required for this machine.');
        return false;
      }

      final odo = _odometerController.text.trim();
      if (_odometerRequired && odo.isEmpty) {
        _showError('Odometer reading is required for this machine.');
        return false;
      }
      if (odo.isNotEmpty) {
        final odoVal = double.tryParse(odo);
        if (odoVal == null || odoVal < 0) {
          _showError('Enter a valid non-negative odometer reading.');
          return false;
        }
        if (_odometerPhoto == null) {
          _showError(
            'Odometer photo is required when odometer reading is provided.',
          );
          return false;
        }
      } else if (_odometerPhotoRequired && _odometerPhoto == null) {
        _showError('Odometer photo is required for this machine.');
        return false;
      }

      if (_fuelRequired && _fuelLevelController.text.trim().isNotEmpty) {
        final fuelVal = num.tryParse(_fuelLevelController.text.trim());
        if (fuelVal == null || fuelVal < 0) {
          _showError('Enter a valid non-negative fuel level.');
          return false;
        }
      }
    } else {
      if (_remarksController.text.trim().length < 10) {
        _showError(
          'Remarks (at least 10 characters) are required for NO_WORK.',
        );
        return false;
      }
    }
    if (widget.isCompletion &&
        !isNoWork &&
        _workDescController.text.trim().length < 10) {
      _showError('Work description must be at least 10 characters.');
      return false;
    }
    return true;
  }

  Future<void> _saveDraft() async {
    if (!_validateBeforeSubmit()) return;
    setState(() {
      _savingDraft = true;
      _error = null;
    });
    final repo = ServiceLocator.instance.get<MachineryBookingRepository>();
    final res = await repo.saveEvidenceReportDraft(
      widget.allocation.id,
      reportKind: _reportKind,
      payload: _buildPayload(isSubmit: false),
    );
    if (!mounted) return;
    setState(() => _savingDraft = false);
    res.fold(
      (f) => _showError(f.message),
      (_) {
        setState(() => _draftSaved = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Draft saved. You can now submit the report.'),
            backgroundColor: Colors.green,
          ),
        );
      },
    );
  }

  Future<void> _submitReport() async {
    if (!_draftSaved) {
      _showError('Please save draft first before submitting.');
      return;
    }
    if (!_validateBeforeSubmit()) return;
    setState(() {
      _submittingReport = true;
      _error = null;
    });
    final repo = ServiceLocator.instance.get<MachineryBookingRepository>();
    final res = await repo.submitEvidenceReport(
      widget.allocation.id,
      reportKind: _reportKind,
      payload: _buildPayload(isSubmit: true),
    );
    if (!mounted) return;
    setState(() => _submittingReport = false);
    res.fold(
      (f) => _showError(f.message),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isCompletion
                  ? 'Completion report submitted.'
                  : 'Pre-work report submitted.',
            ),
            backgroundColor: Colors.green,
          ),
        );
        FocusManager.instance.primaryFocus?.unfocus();
        Navigator.pop(context, true);
      },
    );
  }

  String _formatObs(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isCompletion
        ? 'Completion Evidence Report'
        : 'Pre-Work Evidence Report';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          if (_loadingInitial || _uploading)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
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
                          color: Colors.red.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.red.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (widget.isCompletion) ...[
                      if (widget.allocation.completionReviewStatus ==
                          'RETURNED')
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.orange.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.replay_circle_filled_outlined,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Returned for correction — please update the evidence and submit a new revision.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (_returnRemarks != null &&
                                        _returnRemarks!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Reason: $_returnRemarks',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      _sectionCard(
                        title: 'Work Completion Details',
                        icon: Icons.task_alt_rounded,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: _completionState,
                            decoration: const InputDecoration(
                              labelText: 'Completion State *',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'COMPLETE',
                                child: Text('Complete'),
                              ),
                              DropdownMenuItem(
                                value: 'PARTIAL',
                                child: Text('Partial'),
                              ),
                              DropdownMenuItem(
                                value: 'NO_WORK',
                                child: Text('No Work'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _completionState = v);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _workDescController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Work Description (min 10 chars) *',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _completedQtyController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Completed Qty (optional)',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _completedQtyUnitController,
                                  decoration: const InputDecoration(
                                    labelText: 'Qty Unit (e.g. CUBIC_METRE)',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Issues (optional)',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () async {
                                  final issue =
                                      await AppBottomSheet.showContent<_IssueEntry>(
                                    context,
                                    title: 'Add Issue',
                                    icon: Icons.bug_report_outlined,
                                    builder: (_) => const _AddIssueDialog(),
                                  );
                                  if (issue != null && mounted) {
                                    setState(() => _issues.add(issue));
                                  }
                                },
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add Issue'),
                              ),
                            ],
                          ),
                          if (_issues.isNotEmpty)
                            ..._issues.asMap().entries.map(
                                  (e) => ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(
                                      e.value.unresolved
                                          ? Icons.warning_amber_rounded
                                          : Icons.check_circle_outline,
                                      color: e.value.unresolved
                                          ? Colors.orange
                                          : Colors.green,
                                      size: 20,
                                    ),
                                    title: Text(e.value.description),
                                    subtitle: Text(
                                      e.value.unresolved
                                          ? 'Unresolved'
                                          : 'Resolved',
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => setState(
                                        () => _issues.removeAt(e.key),
                                      ),
                                    ),
                                  ),
                                ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                    _sectionCard(
                      title: 'Location & Time',
                      icon: Icons.location_on_outlined,
                      children: [
                        TextFormField(
                          controller: _locationController,
                          decoration: const InputDecoration(
                            labelText:
                                'Work Location (e.g. Block A — excavation zone)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _gpsLatController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                  signed: true,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'GPS Lat (optional)',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _gpsLngController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                  signed: true,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'GPS Lng (optional)',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.outlined(
                              tooltip: 'Fetch Current GPS',
                              onPressed:
                                  _fetchingGps ? null : _fetchCurrentGps,
                              icon: _fetchingGps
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
                        ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: Colors.grey.shade400),
                          ),
                          title: const Text('Observed At'),
                          subtitle: Text(_formatObs(_observedAt)),
                          trailing: const Icon(Icons.schedule),
                          onTap: _pickObservedAt,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _sectionCard(
                      title: 'Photos',
                      icon: Icons.photo_camera_outlined,
                      children: [
                        _photoSection(
                          title: widget.isCompletion
                              ? 'Finished-Site Photos (min $_sitePhotosMin)${_sitePhotosMin > 0 ? ' *' : ''}'
                              : 'Site Photos (min $_sitePhotosMin)${_sitePhotosMin > 0 ? ' *' : ''}',
                          photos: _sitePhotos,
                          showCaptions: true,
                          onCamera: () => _uploadPhoto(
                            source: ImageSource.camera,
                            onSuccess: (e) =>
                                setState(() => _sitePhotos.add(e)),
                          ),
                          onGallery: () => _uploadPhoto(
                            source: ImageSource.gallery,
                            onSuccess: (e) =>
                                setState(() => _sitePhotos.add(e)),
                          ),
                          onRemove: (i) {
                            setState(() {
                              _sitePhotos.removeAt(i).dispose();
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        _photoSection(
                          title: _conditionPhotosMin > 0
                              ? 'Condition Photos (min $_conditionPhotosMin) *'
                              : 'Condition Photos (optional)',
                          photos: _conditionPhotos,
                          showCaptions: true,
                          onCamera: () => _uploadPhoto(
                            source: ImageSource.camera,
                            onSuccess: (e) =>
                                setState(() => _conditionPhotos.add(e)),
                          ),
                          onGallery: () => _uploadPhoto(
                            source: ImageSource.gallery,
                            onSuccess: (e) =>
                                setState(() => _conditionPhotos.add(e)),
                          ),
                          onRemove: (i) {
                            setState(() {
                              _conditionPhotos.removeAt(i).dispose();
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _sectionCard(
                      title: 'Meter Readings',
                      icon: Icons.speed_outlined,
                      children: [
                        TextFormField(
                          controller: _hourMeterController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: _hourMeterRequired
                                ? 'Hour Meter Reading (HOURS) *'
                                : 'Hour Meter Reading (HOURS, optional)',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _photoSection(
                          title: (_hourMeterRequired ||
                                  _hourMeterPhotoRequired ||
                                  _hourMeterController.text.trim().isNotEmpty)
                              ? 'Hour Meter Photo *'
                              : 'Hour Meter Photo (optional)',
                          photos:
                              _hourMeterPhoto != null ? [_hourMeterPhoto!] : [],
                          onCamera: () => _uploadPhoto(
                            source: ImageSource.camera,
                            onSuccess: (e) =>
                                setState(() => _hourMeterPhoto = e),
                          ),
                          onGallery: () => _uploadPhoto(
                            source: ImageSource.gallery,
                            onSuccess: (e) =>
                                setState(() => _hourMeterPhoto = e),
                          ),
                          onRemove: (_) =>
                              setState(() => _hourMeterPhoto = null),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _odometerController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: _odometerRequired
                                ? 'Odometer Reading (KM) *'
                                : 'Odometer Reading (KM, optional)',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _photoSection(
                          title: (_odometerRequired ||
                                  _odometerPhotoRequired ||
                                  _odometerController.text.trim().isNotEmpty)
                              ? 'Odometer Photo *'
                              : 'Odometer Photo (optional)',
                          photos:
                              _odometerPhoto != null ? [_odometerPhoto!] : [],
                          onCamera: () => _uploadPhoto(
                            source: ImageSource.camera,
                            onSuccess: (e) =>
                                setState(() => _odometerPhoto = e),
                          ),
                          onGallery: () => _uploadPhoto(
                            source: ImageSource.gallery,
                            onSuccess: (e) =>
                                setState(() => _odometerPhoto = e),
                          ),
                          onRemove: (_) =>
                              setState(() => _odometerPhoto = null),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _sectionCard(
                      title: 'Fuel & Fluid Observations',
                      icon: Icons.local_gas_station_outlined,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _fuelLevelController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: InputDecoration(
                                  labelText: _fuelRequired
                                      ? 'Fuel Level *'
                                      : 'Fuel Level (optional)',
                                  border: const OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _fuelUnit,
                                decoration: const InputDecoration(
                                  labelText: 'Unit',
                                  border: OutlineInputBorder(),
                                ),
                                items: const ['PERCENT', 'LITRE']
                                    .map(
                                      (u) => DropdownMenuItem(
                                        value: u,
                                        child: Text(u),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _fuelUnit = v);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<FuelObservationMethod>(
                          initialValue: _fuelMethod,
                          decoration: InputDecoration(
                            labelText: _fuelRequired
                                ? 'Fuel Observation Method *'
                                : 'Fuel Observation Method',
                            border: const OutlineInputBorder(),
                          ),
                          items: FuelObservationMethod.values
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(m.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _fuelMethod = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildFluidObservationCard(
                          title: _engineOilRequired
                              ? 'Engine Oil Observation *'
                              : 'Engine Oil Observation (optional)',
                          levelValue: _engineOilLevel,
                          onLevelChanged: (v) {
                            if (v != null) setState(() => _engineOilLevel = v);
                          },
                          conditionController: _engineOilConditionController,
                          conditionHint: 'e.g. No visible contamination',
                          notesController: _engineOilNotesController,
                          notesHint: 'e.g. Checked before start',
                        ),
                        const SizedBox(height: 10),
                        _buildFluidObservationCard(
                          title: _hydraulicOilRequired
                              ? 'Hydraulic Oil Observation *'
                              : 'Hydraulic Oil Observation (optional)',
                          levelValue: _hydraulicOilLevel,
                          onLevelChanged: (v) {
                            if (v != null) {
                              setState(() => _hydraulicOilLevel = v);
                            }
                          },
                          conditionController: _hydraulicConditionController,
                          conditionHint: 'e.g. No visible leakage',
                          notesController: _hydraulicNotesController,
                          notesHint: 'e.g. Visual check',
                        ),
                        const SizedBox(height: 10),
                        _buildFluidObservationCard(
                          title: _coolantRequired
                              ? 'Coolant Observation *'
                              : 'Coolant Observation (optional)',
                          levelValue: _coolantLevel,
                          onLevelChanged: (v) {
                            if (v != null) setState(() => _coolantLevel = v);
                          },
                          conditionController: _coolantConditionController,
                          conditionHint: 'e.g. Normal appearance',
                          notesController: _coolantNotesController,
                          notesHint: 'e.g. Checked before start',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _sectionCard(
                      title: 'Damage & Remarks',
                      icon: Icons.report_problem_outlined,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Damage Observations',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _addDamageDialog,
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Add'),
                            ),
                          ],
                        ),
                        if (_damages.isNotEmpty)
                          ..._damages.asMap().entries.map(
                                (e) => ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(e.value.description),
                                  subtitle:
                                      Text('Severity: ${e.value.severity}'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () =>
                                        setState(() => _damages.removeAt(e.key)),
                                  ),
                                ),
                              ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _remarksController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Remarks (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Supporting Docs (${_supportingDocs.length})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed:
                                  _uploading ? null : _uploadSupportingDoc,
                              icon: const Icon(Icons.attach_file, size: 18),
                              label: const Text('Attach'),
                            ),
                          ],
                        ),
                        if (_supportingDocs.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ..._supportingDocs.asMap().entries.map((entry) {
                            final doc = entry.value;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    doc.isPdf
                                        ? Icons.picture_as_pdf_outlined
                                        : Icons.insert_drive_file_outlined,
                                    size: 20,
                                    color: doc.isPdf
                                        ? Colors.redAccent
                                        : Colors.teal,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      doc.fileName,
                                      style: const TextStyle(fontSize: 12.5),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Preview',
                                    icon: const Icon(
                                      Icons.visibility_outlined,
                                      size: 19,
                                    ),
                                    onPressed: () => _previewEntry(doc),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 19,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _supportingDocs
                                            .removeAt(entry.key)
                                            .dispose();
                                      });
                                    },
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (!_draftSaved)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Save draft first to enable Submit Report.',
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
                          child: AppButton(
                            text: _draftSaved ? 'Draft Saved ✓' : 'Save Draft',
                            isOutlined: true,
                            isLoading: _savingDraft,
                            onPressed: _isBusy ? null : _saveDraft,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            text: 'Submit Report',
                            isLoading: _submittingReport,
                            onPressed:
                                (_isBusy || !_draftSaved) ? null : _submitReport,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFluidObservationCard({
    required String title,
    required String levelValue,
    required ValueChanged<String?> onLevelChanged,
    required TextEditingController conditionController,
    required String conditionHint,
    required TextEditingController notesController,
    required String notesHint,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: levelValue,
            decoration: const InputDecoration(
              labelText: 'Level',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: const ['NORMAL', 'LOW', 'CRITICAL']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: onLevelChanged,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: conditionController,
            decoration: InputDecoration(
              labelText: 'Condition (optional)',
              hintText: conditionHint,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: notesController,
            decoration: InputDecoration(
              labelText: 'Notes (optional)',
              hintText: notesHint,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoThumb(_UploadedPhotoEntry p) {
    Widget child;
    if (p.localPath.isNotEmpty) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(p.localPath),
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _savedPhotoPlaceholder(),
        ),
      );
    } else if (p.bytes != null) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          p.bytes!,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _savedPhotoPlaceholder(),
        ),
      );
    } else if (p.url != null && p.url!.isNotEmpty) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AppCachedImage(imageUrl: 
          p.url!,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _savedPhotoPlaceholder(),
        ),
      );
    } else {
      child = _savedPhotoPlaceholder();
    }
    return GestureDetector(
      onTap: () => _previewEntry(p),
      child: child,
    );
  }

  Widget _savedPhotoPlaceholder() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.teal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_done_outlined, size: 22, color: Colors.teal),
          SizedBox(height: 2),
          Text(
            'Saved',
            style: TextStyle(fontSize: 10, color: Colors.teal),
          ),
        ],
      ),
    );
  }

  Widget _photoSection({
    required String title,
    required List<_UploadedPhotoEntry> photos,
    required VoidCallback onCamera,
    required VoidCallback onGallery,
    required void Function(int index) onRemove,
    bool showCaptions = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title (${photos.length})',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          if (photos.isNotEmpty) ...[
            if (showCaptions)
              Column(
                children: photos.asMap().entries.map((entry) {
                  final p = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            _buildPhotoThumb(p),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: InkWell(
                                onTap: () => onRemove(entry.key),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(2),
                                  child: const Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: p.captionController,
                            decoration: InputDecoration(
                              labelText: 'Photo ${entry.key + 1} Caption',
                              hintText: 'Enter caption (optional)',
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: photos.asMap().entries.map((entry) {
                  final p = entry.value;
                  return Stack(
                    children: [
                      _buildPhotoThumb(p),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: InkWell(
                          onTap: () => onRemove(entry.key),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(2),
                            child: const Icon(
                              Icons.close,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _uploading ? null : onCamera,
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _uploading ? null : onGallery,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddDamageDialog extends StatefulWidget {
  const _AddDamageDialog();

  @override
  State<_AddDamageDialog> createState() => _AddDamageDialogState();
}

class _AddDamageDialogState extends State<_AddDamageDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  String _severity = 'LOW';

  @override
  void dispose() {
    _descCtrl.dispose();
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
            controller: _descCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Description (min 10 chars) *',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              if ((v?.trim().length ?? 0) < 10) {
                return 'Please enter at least 10 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _severity,
            decoration: const InputDecoration(
              labelText: 'Severity *',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'LOW', child: Text('Low')),
              DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
              DropdownMenuItem(value: 'HIGH', child: Text('High')),
              DropdownMenuItem(value: 'CRITICAL', child: Text('Critical')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _severity = v);
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => AppBottomSheet.pop<_DamageEntry>(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    if (!(_formKey.currentState?.validate() ?? false)) return;
                    AppBottomSheet.pop<_DamageEntry>(
                      context,
                      _DamageEntry(
                        description: _descCtrl.text.trim(),
                        severity: _severity,
                      ),
                    );
                  },
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddIssueDialog extends StatefulWidget {
  const _AddIssueDialog();

  @override
  State<_AddIssueDialog> createState() => _AddIssueDialogState();
}

class _AddIssueDialogState extends State<_AddIssueDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  bool _unresolved = true;

  @override
  void dispose() {
    _descCtrl.dispose();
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
            controller: _descCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Issue Description (min 5 chars) *',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              if ((v?.trim().length ?? 0) < 5) {
                return 'Please enter at least 5 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Unresolved'),
            value: _unresolved,
            onChanged: (v) => setState(() => _unresolved = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => AppBottomSheet.pop<_IssueEntry>(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    if (!(_formKey.currentState?.validate() ?? false)) return;
                    AppBottomSheet.pop<_IssueEntry>(
                      context,
                      _IssueEntry(
                        description: _descCtrl.text.trim(),
                        unresolved: _unresolved,
                      ),
                    );
                  },
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
