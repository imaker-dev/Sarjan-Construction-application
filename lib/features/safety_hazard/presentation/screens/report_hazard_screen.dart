import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/safety_hazard/data/datasources/hazard_remote_data_source.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_bloc.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_state.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/hazard_details_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_document_image.dart';
import 'package:uuid/uuid.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

class ReportHazardScreen extends StatefulWidget {
  final Hazard? initialDraft;
  final Hazard? editingHazard;

  const ReportHazardScreen({super.key, this.initialDraft, this.editingHazard});

  @override
  State<ReportHazardScreen> createState() => _ReportHazardScreenState();
}

class _ReportHazardScreenState extends State<ReportHazardScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _pendingIdempotencyKey;
  bool _awaitingSubmitResult = false;

  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _floorController;
  late final TextEditingController _zoneController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _immediateActionController;
  late final TextEditingController _timezoneController;
  late final TextEditingController _workActivityController;
  late final TextEditingController _linkedEquipmentController;
  late final TextEditingController _departmentIdController;
  late final TextEditingController _employeeIdsController;
  late final TextEditingController _employeeSearchController;
  String _employeeSearchQuery = '';

  HazardCategory _category = HazardCategory.workingAtHeight;
  HazardSeverity _severity = HazardSeverity.medium;
  String _audienceMode = 'SITE';
  String? _reportingDepartmentId;
  double? _gpsLat;
  double? _gpsLng;

  List<Map<String, String>> _siteDepartments = [];
  List<Map<String, String>> _siteTeam = [];
  List<Map<String, String>> _departmentMembers = [];
  final Set<String> _selectedEmployeeIds = {};
  bool _loadingDepartments = false;
  bool _loadingTeam = false;
  bool _loadingDeptMembers = false;
  String? _loadedDirectorySiteId;

  final List<String> _existingDocumentIds = [];
  final List<UploadedMediaFile> _uploadedMedia = [];
  bool _isUploadingPhoto = false;

  bool get _isEditing => widget.editingHazard != null;

  @override
  void initState() {
    super.initState();
    final d = widget.editingHazard ?? widget.initialDraft;
    _titleController = TextEditingController(text: d?.title ?? '');
    _locationController = TextEditingController(text: d?.exactLocation ?? '');
    _floorController = TextEditingController(text: d?.floor ?? '');
    _zoneController = TextEditingController(text: d?.zone ?? '');
    _descriptionController = TextEditingController(text: d?.description ?? '');
    _immediateActionController = TextEditingController(
      text: d?.immediateControls ?? '',
    );
    _timezoneController = TextEditingController(
      text: d?.observedTimezone ?? 'Asia/Kolkata',
    );
    _workActivityController = TextEditingController(
      text: d?.workActivity ?? '',
    );
    _linkedEquipmentController = TextEditingController(
      text: d?.linkedEquipment ?? '',
    );
    _departmentIdController = TextEditingController(
      text: d?.audienceDepartmentId ?? '',
    );
    _employeeIdsController = TextEditingController(
      text: d?.audienceEmployeeIds.join(', ') ?? '',
    );
    _employeeSearchController = TextEditingController();

    if (d != null) {
      _category = d.category;
      _severity = d.severity;
      final normalizedAudience = d.audienceMode.toUpperCase();
      _audienceMode =
          (normalizedAudience == 'DEPARTMENT' ||
              normalizedAudience == 'EMPLOYEES')
          ? normalizedAudience
          : 'SITE';
      _reportingDepartmentId = d.reportingDepartmentId;
      _gpsLat = d.gpsLat;
      _gpsLng = d.gpsLng;
      _selectedEmployeeIds.addAll(d.audienceEmployeeIds);
      _existingDocumentIds.addAll(d.documentIds);
    }
    _captureLocation();
  }

  Future<void> _captureLocation() async {
    if (_gpsLat != null && _gpsLng != null) return;
    try {
      final locSvc = ServiceLocator.instance.maybeGet<LocationService>();
      if (locSvc == null) return;
      final loc = await locSvc.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _gpsLat = loc.latitude;
        _gpsLng = loc.longitude;
      });
    } catch (_) {
      // GPS is optional
    }
  }

  Future<void> _ensureSiteDirectoriesLoaded(
    String? siteId, {
    bool force = false,
  }) async {
    String effectiveSiteId = (siteId ?? '').trim();
    if (effectiveSiteId.isEmpty) {
      try {
        final client = ServiceLocator.instance.maybeGet<ApiClient>();
        if (client != null) {
          final res = await client.get(AppUrls.sites);
          final decoded = jsonDecode(res.body);
          if (decoded is List && decoded.isNotEmpty) {
            final first = decoded.first;
            if (first is Map<String, dynamic>) {
              effectiveSiteId = (first['id'] ?? '').toString();
            }
          }
        }
      } catch (_) {}
    }

    if (!force &&
        effectiveSiteId.isNotEmpty &&
        _loadedDirectorySiteId == effectiveSiteId) {
      return;
    }
    if (effectiveSiteId.isNotEmpty) {
      _loadedDirectorySiteId = effectiveSiteId;
    }

    final ds = ServiceLocator.instance.maybeGet<HazardRemoteDataSource>();
    if (ds == null) return;

    if (mounted) {
      setState(() {
        _loadingDepartments = true;
        _loadingTeam = true;
      });
    }

    try {
      final depts = await ds.listSiteDepartments(effectiveSiteId);
      if (mounted) {
        setState(() {
          _siteDepartments = depts;
          _loadingDepartments = false;
        });
        final selectedDeptId = _departmentIdController.text.trim();
        if (_audienceMode == 'DEPARTMENT' && selectedDeptId.isNotEmpty) {
          await _loadDepartmentMembers(selectedDeptId);
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loadingDepartments = false);
    }

    if (effectiveSiteId.isNotEmpty) {
      try {
        final team = await ds.listSiteTeam(effectiveSiteId);
        if (mounted) {
          setState(() {
            _siteTeam = team;
            _loadingTeam = false;
          });
        }
      } catch (_) {
        if (mounted) setState(() => _loadingTeam = false);
      }
    } else {
      if (mounted) setState(() => _loadingTeam = false);
    }
  }

  Future<void> _loadDepartmentMembers(String departmentId) async {
    if (departmentId.isEmpty) return;
    final ds = ServiceLocator.instance.maybeGet<HazardRemoteDataSource>();
    if (ds == null) return;
    setState(() => _loadingDeptMembers = true);
    try {
      final members = await ds.listDepartmentMembers(departmentId);
      if (mounted) {
        setState(() {
          _departmentMembers = members;
          _loadingDeptMembers = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingDeptMembers = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _floorController.dispose();
    _zoneController.dispose();
    _descriptionController.dispose();
    _immediateActionController.dispose();
    _timezoneController.dispose();
    _workActivityController.dispose();
    _linkedEquipmentController.dispose();
    _departmentIdController.dispose();
    _employeeIdsController.dispose();
    _employeeSearchController.dispose();
    super.dispose();
  }

  String? _resolveSiteId(AuthUser user) {
    final anchor = user.resolveAttendanceAnchor();
    return anchor.siteId ?? user.siteId ?? user.primaryDepartment?.siteId;
  }

  List<String> _parseEmployeeIds() {
    if (_selectedEmployeeIds.isNotEmpty) {
      return _selectedEmployeeIds.toList();
    }
    return _employeeIdsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Hazard _buildHazardPayload(AuthUser user, {required bool isDraft}) {
    final siteId = _resolveSiteId(user) ?? '';
    final now = DateTime.now();
    final title = _titleController.text.trim();
    final deptId = _departmentIdController.text.trim();

    return Hazard(
      id: widget.initialDraft?.id ?? '',
      title: title.isNotEmpty ? title : 'Untitled Hazard Draft',
      category: _category,
      siteId: siteId.isNotEmpty ? siteId : null,
      site: siteId,
      workArea: _zoneController.text.trim().isNotEmpty
          ? _zoneController.text.trim()
          : _locationController.text.trim(),
      exactLocation: _locationController.text.trim(),
      description: _descriptionController.text.trim(),
      severity: _severity,
      priority: switch (_severity) {
        HazardSeverity.critical => HazardPriority.p1Immediate,
        HazardSeverity.high => HazardPriority.p2High,
        HazardSeverity.medium => HazardPriority.p3Normal,
        HazardSeverity.low => HazardPriority.p4Low,
      },
      reportedBy: user.name,
      reportedByRole: user.role,
      reportedAt: now,
      attachments: _uploadedMedia.map((m) => m.url).toList(),
      documentIds: _uploadedMedia.map((m) => m.documentId).toList(),
      immediateControls: _immediateActionController.text.trim(),
      reportingDepartmentId:
          _reportingDepartmentId ?? user.primaryDepartment?.departmentId,
      workActivity: _workActivityController.text.trim().isNotEmpty
          ? _workActivityController.text.trim()
          : null,
      linkedEquipment: _linkedEquipmentController.text.trim().isNotEmpty
          ? _linkedEquipmentController.text.trim()
          : null,
      floor: _floorController.text.trim().isNotEmpty
          ? _floorController.text.trim()
          : null,
      zone: _zoneController.text.trim().isNotEmpty
          ? _zoneController.text.trim()
          : null,
      gpsLat: _gpsLat,
      gpsLng: _gpsLng,
      observedAt: now,
      observedTimezone: _timezoneController.text.trim().isNotEmpty
          ? _timezoneController.text.trim()
          : 'Asia/Kolkata',
      audienceMode: _audienceMode,
      audienceDepartmentId: _audienceMode == 'DEPARTMENT' && deptId.isNotEmpty
          ? deptId
          : null,
      audienceEmployeeIds: _audienceMode == 'EMPLOYEES'
          ? _parseEmployeeIds()
          : const [],
      targetResolutionDate: now,
      workflowStatus: isDraft
          ? HazardWorkflowStatus.draft
          : HazardWorkflowStatus.reported,
      isDraft: isDraft,
    );
  }

  void _saveDraft(AuthUser user) {
    final draft = _buildHazardPayload(user, isDraft: true);
    context.read<HazardBloc>().add(SaveDraftEvent(draft));
    Navigator.of(context).pop();
  }

  Future<void> _pickAndUploadPhoto(AuthUser user) async {
    if (_isUploadingPhoto) return;
    final source = await showSpringModalBottomSheet<ImageSource>(
      context: context,
      isScrollControlled: false,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Take Photo'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (picked == null || !mounted) return;

    final resolvedSiteId = _resolveSiteId(user);
    setState(() => _isUploadingPhoto = true);
    try {
      final uploaded = await MediaUploadService().uploadImage(
        filePath: picked.path,
        siteId: resolvedSiteId,
      );
      if (!mounted) return;
      setState(() {
        _uploadedMedia.add(uploaded);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Photo upload failed: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  void _submitHazard(AuthUser user) {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            SafetyHazardStrings.pleaseCorrectTheHighlightedFieldsBeforeS,
          ),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    if (_audienceMode == 'DEPARTMENT' &&
        _departmentIdController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Department ID is required for DEPARTMENT audience.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    if (_audienceMode == 'EMPLOYEES' && _parseEmployeeIds().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter at least 1 Employee ID for EMPLOYEES audience.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    if (_existingDocumentIds.isEmpty && _uploadedMedia.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload at least 1 hazard photo.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    if (_isEditing) {
      final existing = widget.editingHazard!;
      final audience = <String, dynamic>{'mode': _audienceMode};
      final deptId = _departmentIdController.text.trim();
      if (_audienceMode == 'DEPARTMENT' && deptId.isNotEmpty) {
        audience['departmentId'] = deptId;
      } else if (_audienceMode == 'EMPLOYEES') {
        audience['employeeIds'] = _parseEmployeeIds();
      }
      final allDocIds = <String>[
        ..._existingDocumentIds,
        ..._uploadedMedia.map((m) => m.documentId),
      ];
      final resolvedSiteId = _resolveSiteId(user) ?? existing.siteId ?? '';
      final hasGps = _gpsLat != null && _gpsLng != null;
      final observedAtIso = (existing.observedAt ?? existing.reportedAt)
          .toUtc()
          .toIso8601String();
      final payload = <String, dynamic>{
        'expectedVersion': existing.version,
        if (resolvedSiteId.isNotEmpty) 'siteId': resolvedSiteId,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim(),
        'category': _category.apiCode,
        'severity': _severity.apiValue,
        if (_floorController.text.trim().isNotEmpty)
          'floor': _floorController.text.trim(),
        if (_zoneController.text.trim().isNotEmpty)
          'zone': _zoneController.text.trim(),
        if (hasGps) 'gpsLat': _gpsLat,
        if (hasGps) 'gpsLng': _gpsLng,
        'observedAt': observedAtIso,
        if (_timezoneController.text.trim().isNotEmpty)
          'observedTimezone': _timezoneController.text.trim(),
        if (_immediateActionController.text.trim().isNotEmpty)
          'immediateAction': _immediateActionController.text.trim(),
        if ((_reportingDepartmentId ?? '').isNotEmpty)
          'reportingDepartmentId': _reportingDepartmentId,
        'audience': audience,
        if (_linkedEquipmentController.text.trim().isNotEmpty)
          'linkedEquipment': _linkedEquipmentController.text.trim(),
        if (_workActivityController.text.trim().isNotEmpty)
          'workActivity': _workActivityController.text.trim(),
        'documentIds': allDocIds,
      };
      setState(() => _awaitingSubmitResult = true);
      context.read<HazardBloc>().add(
        UpdateHazardEvent(hazardId: existing.id, payload: payload),
      );
      return;
    }

    final hazard = _buildHazardPayload(user, isDraft: false);
    _pendingIdempotencyKey ??= const Uuid().v4();
    setState(() => _awaitingSubmitResult = true);
    context.read<HazardBloc>().add(
      ReportHazardEvent(hazard, idempotencyKey: _pendingIdempotencyKey),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    final bloc = context.read<HazardBloc>();
    final latestHazard =
        bloc.state.selectedHazard ??
        (bloc.state.allHazards.isNotEmpty ? bloc.state.allHazards.first : null);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: AppPalette.success,
              size: 28,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                SafetyHazardStrings.hazardReportedSuccessfully,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              SafetyHazardStrings.theHazardHasBeenLoggedIntoTheSiteRegisterAnd,
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppPalette.success.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Title: ${_titleController.text.trim()}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Severity: ${_severity.label} • Category: ${_category.apiCode}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (latestHazard != null)
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        HazardDetailsScreen(hazardId: latestHazard.id),
                  ),
                );
              },
              child: const Text(SafetyHazardStrings.viewDetails),
            ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text(SafetyHazardStrings.done),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final nowFormatted = DateFormat(
      'dd MMM yyyy, hh:mm a',
    ).format(DateTime.now());

    return BlocListener<HazardBloc, HazardState>(
      listenWhen: (prev, curr) =>
          _awaitingSubmitResult &&
          (curr.errorMessage != null || curr.successMessage != null),
      listener: (context, hazardState) {
        if (!_awaitingSubmitResult) return;
        if (hazardState.errorMessage != null) {
          setState(() => _awaitingSubmitResult = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(hazardState.errorMessage!),
              backgroundColor: AppPalette.danger,
            ),
          );
          context.read<HazardBloc>().add(const ClearHazardMessages());
        } else if (hazardState.successMessage != null) {
          final msg = hazardState.successMessage!;
          setState(() {
            _awaitingSubmitResult = false;
            _pendingIdempotencyKey = null;
          });
          context.read<HazardBloc>().add(const ClearHazardMessages());
          if (_isEditing) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg), backgroundColor: AppPalette.success),
            );
            Navigator.of(context).pop();
          } else {
            _showSuccessDialog(context);
          }
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          final currentUser = authState.user ?? const AuthUser.empty();
          final resolvedSiteId = _resolveSiteId(currentUser);
          if (_loadedDirectorySiteId == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _ensureSiteDirectoriesLoaded(resolvedSiteId);
            });
          }
          _reportingDepartmentId ??=
              currentUser.primaryDepartment?.departmentId;
          if (_audienceMode == 'DEPARTMENT' &&
              _departmentIdController.text.isEmpty &&
              (currentUser.primaryDepartment?.departmentId ?? '').isNotEmpty) {
            _departmentIdController.text =
                currentUser.primaryDepartment!.departmentId;
          }

          final primary = theme.colorScheme.primary;
          final topPad = MediaQuery.paddingOf(context).top;
          return Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(topPad + 56),
              child: Container(
                decoration: BoxDecoration(
                  color: primary,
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
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEditing
                                ? 'Edit Open Hazard'
                                : AppStrings.reportHazardTitle,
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
                            SafetyHazardStrings
                                .safetyHazardIdentificationResolutionLog,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_isEditing) ...[
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _saveDraft(currentUser),
                        child: Container(
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bookmark_border_rounded,
                                size: 15,
                                color: Colors.white,
                              ),
                              SizedBox(width: 4),
                              Text(
                                SafetyHazardStrings.draft,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            body: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E293B)
                          : theme.colorScheme.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: theme.colorScheme.primary.withValues(
                            alpha: 0.15,
                          ),
                          child: Icon(
                            Icons.person_rounded,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      currentUser.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.5,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      currentUser.role,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Observed: $nowFormatted',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildSectionHeader(
                    SafetyHazardStrings.sectionHazardIdentification,
                    Icons.warning_amber_rounded,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: _titleController,
                    labelText: SafetyHazardStrings.hazardTitle,
                    hintText: SafetyHazardStrings
                        .eGMissingSafetyNetUnderCantileverScaffold,
                    prefixIcon: Icons.title_rounded,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return SafetyHazardStrings.pleaseEnterHazardTitle;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildFieldLabel(SafetyHazardStrings.hazardCategory),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.3),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<HazardCategory>(
                        value: _category,
                        isExpanded: true,
                        items: HazardCategory.values.map((cat) {
                          return DropdownMenuItem<HazardCategory>(
                            value: cat,
                            child: Text(
                              cat.label,
                              style: const TextStyle(fontSize: 13.5),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _category = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildFieldLabel(SafetyHazardStrings.severityLevel),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.3),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<HazardSeverity>(
                        value: _severity,
                        isExpanded: true,
                        items: HazardSeverity.values.map((sev) {
                          return DropdownMenuItem<HazardSeverity>(
                            value: sev,
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: _severityColor(sev),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  sev.label,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: _severityColor(sev),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _severity = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _descriptionController,
                    labelText: SafetyHazardStrings.detailedHazardDescription,
                    hintText: SafetyHazardStrings
                        .describeTheUnsafeConditionEquipmentDefectO,
                    maxLines: 3,
                    prefixIcon: Icons.description_outlined,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return SafetyHazardStrings.pleaseDescribeTheHazard;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildSectionHeader(
                    SafetyHazardStrings.sectionLocationAndTiming,
                    Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: _locationController,
                    labelText: SafetyHazardStrings.exactLocationGridReference,
                    hintText: SafetyHazardStrings.locationHintExample,
                    prefixIcon: Icons.place_outlined,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return SafetyHazardStrings.pleaseEnterExactLocation;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _floorController,
                          labelText: SafetyHazardStrings.floorOptional,
                          hintText: SafetyHazardStrings.floorHintExample,
                          prefixIcon: Icons.layers_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: _zoneController,
                          labelText: SafetyHazardStrings.zoneOptional,
                          hintText: SafetyHazardStrings.zoneHintExample,
                          prefixIcon: Icons.map_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _timezoneController,
                    labelText: SafetyHazardStrings.observedTimezone,
                    hintText: 'Asia/Kolkata',
                    prefixIcon: Icons.schedule_rounded,
                  ),
                  const SizedBox(height: 20),
                  _buildSectionHeader(
                    SafetyHazardStrings.sectionImmediateActionAndAudience,
                    Icons.shield_outlined,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: _immediateActionController,
                    labelText: SafetyHazardStrings.immediateControlsActionTaken,
                    hintText: SafetyHazardStrings.immediateActionHintExample,
                    maxLines: 2,
                    prefixIcon: Icons.security_rounded,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _workActivityController,
                          labelText: 'Work Activity (Optional)',
                          hintText: 'e.g., Foundation Trenching',
                          prefixIcon: Icons.engineering_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: _linkedEquipmentController,
                          labelText: 'Linked Equipment (Optional)',
                          hintText: 'e.g., Excavator #3',
                          prefixIcon: Icons.precision_manufacturing_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildFieldLabel(SafetyHazardStrings.audienceModeLabel),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.3),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _audienceMode,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                            value: 'SITE',
                            child: Text(
                              'SITE — All authorized at site',
                              style: TextStyle(fontSize: 13.5),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'DEPARTMENT',
                            child: Text(
                              'DEPARTMENT — Specific department',
                              style: TextStyle(fontSize: 13.5),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'EMPLOYEES',
                            child: Text(
                              'EMPLOYEES — Specific employees',
                              style: TextStyle(fontSize: 13.5),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val == null) return;
                          setState(() => _audienceMode = val);
                          if (val == 'DEPARTMENT') {
                            if (_siteDepartments.isEmpty) {
                              _ensureSiteDirectoriesLoaded(
                                resolvedSiteId,
                                force: true,
                              );
                            } else if (_departmentIdController.text
                                .trim()
                                .isNotEmpty) {
                              _loadDepartmentMembers(
                                _departmentIdController.text.trim(),
                              );
                            }
                          } else if (val == 'EMPLOYEES' && _siteTeam.isEmpty) {
                            _ensureSiteDirectoriesLoaded(
                              resolvedSiteId,
                              force: true,
                            );
                          }
                        },
                      ),
                    ),
                  ),
                  if (_audienceMode == 'DEPARTMENT') ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildFieldLabel(SafetyHazardStrings.departmentIdLabel),
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          tooltip: 'Reload departments',
                          onPressed: () => _ensureSiteDirectoriesLoaded(
                            resolvedSiteId,
                            force: true,
                          ),
                        ),
                      ],
                    ),
                    if (_loadingDepartments)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: LinearProgressIndicator(),
                      )
                    else if (_siteDepartments.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.3),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value:
                                _siteDepartments.any(
                                  (d) =>
                                      d['id'] ==
                                      _departmentIdController.text.trim(),
                                )
                                ? _departmentIdController.text.trim()
                                : null,
                            hint: const Text(
                              'Select Department',
                              style: TextStyle(fontSize: 13.5),
                            ),
                            isExpanded: true,
                            items: _siteDepartments.map((dept) {
                              final sub = dept['subtitle'] ?? '';
                              return DropdownMenuItem<String>(
                                value: dept['id'],
                                child: Text(
                                  sub.isNotEmpty
                                      ? '${dept['name']} ($sub)'
                                      : dept['name']!,
                                  style: const TextStyle(fontSize: 13.5),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val == null) return;
                              setState(() {
                                _departmentIdController.text = val;
                              });
                              _loadDepartmentMembers(val);
                            },
                          ),
                        ),
                      ),
                      if (_loadingDeptMembers)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: LinearProgressIndicator(),
                        )
                      else if (_departmentMembers.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Department Members (${_departmentMembers.length})',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: _departmentMembers.map((m) {
                            return Chip(
                              label: Text(
                                m['name']!,
                                style: const TextStyle(fontSize: 11),
                              ),
                              visualDensity: VisualDensity.compact,
                            );
                          }).toList(),
                        ),
                      ],
                    ] else
                      AppTextField(
                        controller: _departmentIdController,
                        labelText: SafetyHazardStrings.departmentIdLabel,
                        hintText: 'No departments loaded — enter UUID',
                        prefixIcon: Icons.apartment_rounded,
                      ),
                  ],
                  if (_audienceMode == 'EMPLOYEES') ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildFieldLabel(
                          _selectedEmployeeIds.isEmpty
                              ? 'Select Employee *'
                              : 'Select Employee (1 selected)',
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          tooltip: 'Reload site team',
                          onPressed: () => _ensureSiteDirectoriesLoaded(
                            resolvedSiteId,
                            force: true,
                          ),
                        ),
                      ],
                    ),
                    if (_loadingTeam)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: LinearProgressIndicator(),
                      )
                    else ...[
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                              child: TextField(
                                controller: _employeeSearchController,
                                onChanged: (val) => setState(
                                  () => _employeeSearchQuery = val.trim(),
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                      'Search employees by name or role...',
                                  hintStyle: const TextStyle(fontSize: 12.5),
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 18,
                                  ),
                                  suffixIcon: _employeeSearchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.clear,
                                            size: 16,
                                          ),
                                          onPressed: () {
                                            _employeeSearchController.clear();
                                            setState(
                                              () => _employeeSearchQuery = '',
                                            );
                                          },
                                        )
                                      : null,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            if (_siteTeam.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  children: [
                                    const Text(
                                      'No site team members loaded.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    AppTextField(
                                      controller: _employeeIdsController,
                                      labelText:
                                          SafetyHazardStrings.employeeIdsLabel,
                                      hintText: 'Employee UUID',
                                      prefixIcon: Icons.people_outline_rounded,
                                    ),
                                  ],
                                ),
                              )
                            else
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 220,
                                ),
                                child: Builder(
                                  builder: (context) {
                                    final q = _employeeSearchQuery
                                        .toLowerCase();
                                    final filtered = q.isEmpty
                                        ? _siteTeam
                                        : _siteTeam.where((e) {
                                            final name = (e['name'] ?? '')
                                                .toLowerCase();
                                            final sub = (e['subtitle'] ?? '')
                                                .toLowerCase();
                                            return name.contains(q) ||
                                                sub.contains(q);
                                          }).toList();
                                    if (filtered.isEmpty) {
                                      return const Padding(
                                        padding: EdgeInsets.all(14),
                                        child: Text(
                                          'No matching employees found.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      );
                                    }
                                    return ListView.separated(
                                      shrinkWrap: true,
                                      itemCount: filtered.length,
                                      separatorBuilder: (_, __) =>
                                          const Divider(height: 1),
                                      itemBuilder: (context, idx) {
                                        final emp = filtered[idx];
                                        final id = emp['id']!;
                                        final selected = _selectedEmployeeIds
                                            .contains(id);
                                        final sub = emp['subtitle'] ?? '';
                                        return ListTile(
                                          dense: true,
                                          selected: selected,
                                          leading: Icon(
                                            selected
                                                ? Icons.radio_button_checked
                                                : Icons.radio_button_off,
                                            size: 20,
                                            color: selected
                                                ? theme.colorScheme.primary
                                                : Colors.grey,
                                          ),
                                          title: Text(
                                            emp['name']!,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: selected
                                                  ? FontWeight.bold
                                                  : FontWeight.w500,
                                            ),
                                          ),
                                          subtitle: sub.isNotEmpty
                                              ? Text(
                                                  sub,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                  ),
                                                )
                                              : null,
                                          onTap: () {
                                            setState(() {
                                              _selectedEmployeeIds.clear();
                                              if (!selected) {
                                                _selectedEmployeeIds.add(id);
                                              }
                                            });
                                          },
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 20),
                  _buildSectionHeader(
                    SafetyHazardStrings.sectionPhotoEvidenceRequired,
                    Icons.camera_alt_outlined,
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: _isUploadingPhoto
                        ? null
                        : () => _pickAndUploadPhoto(currentUser),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _uploadedMedia.isEmpty
                              ? theme.colorScheme.primary.withValues(alpha: 0.5)
                              : AppPalette.success.withValues(alpha: 0.5),
                        ),
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.04,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isUploadingPhoto)
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            Icon(
                              Icons.add_a_photo_rounded,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                          const SizedBox(width: 8),
                          Text(
                            _isUploadingPhoto
                                ? SafetyHazardStrings.uploadingPhoto
                                : SafetyHazardStrings.uploadHazardPhoto,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_existingDocumentIds.isNotEmpty ||
                      _uploadedMedia.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 82,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            _existingDocumentIds.length + _uploadedMedia.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          if (index < _existingDocumentIds.length) {
                            final docId = _existingDocumentIds[index];
                            return Stack(
                              children: [
                                HazardDocumentImage(
                                  hazardId: widget.editingHazard?.id ?? '',
                                  documentIdOrUrl: docId,
                                  width: 82,
                                  height: 82,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () =>
                                          _existingDocumentIds.removeAt(index),
                                    ),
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
                          }
                          final media =
                              _uploadedMedia[index -
                                  _existingDocumentIds.length];
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child:
                                    media.localPath != null &&
                                        File(media.localPath!).existsSync()
                                    ? Image.file(
                                        File(media.localPath!),
                                        width: 82,
                                        height: 82,
                                        fit: BoxFit.cover,
                                      )
                                    : AppCachedImage(imageUrl: 
                                        media.url,
                                        width: 82,
                                        height: 82,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 82,
                                          height: 82,
                                          color: Colors.grey.withValues(
                                            alpha: 0.2,
                                          ),
                                          child: const Icon(
                                            Icons.image_outlined,
                                          ),
                                        ),
                                      ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () => setState(
                                    () => _uploadedMedia.removeAt(
                                      index - _existingDocumentIds.length,
                                    ),
                                  ),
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
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      if (!_isEditing) ...[
                        Expanded(
                          flex: 1,
                          child: OutlinedButton(
                            onPressed: () => _saveDraft(currentUser),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(SafetyHazardStrings.saveDraft),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          text: _isEditing
                              ? 'Update Hazard'
                              : SafetyHazardStrings.submitHazard,
                          icon: _isEditing
                              ? Icons.save_rounded
                              : Icons.send_rounded,
                          isLoading: _awaitingSubmitResult,
                          onPressed: () => _submitHazard(currentUser),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );
  }

  Color _severityColor(HazardSeverity sev) {
    switch (sev) {
      case HazardSeverity.critical:
        return AppPalette.danger;
      case HazardSeverity.high:
        return const Color(0xFFEA580C);
      case HazardSeverity.medium:
        return const Color(0xFFD97706);
      case HazardSeverity.low:
        return AppPalette.success;
    }
  }
}
