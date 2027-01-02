import 'dart:io';
import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_document_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_bloc.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_state.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

class EngineerResolutionScreen extends StatefulWidget {
  final String hazardId;

  const EngineerResolutionScreen({super.key, required this.hazardId});

  @override
  State<EngineerResolutionScreen> createState() =>
      _EngineerResolutionScreenState();
}

class _EngineerResolutionScreenState extends State<EngineerResolutionScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _workCompletedController;
  late final TextEditingController _resolutionNotesController;
  late final TextEditingController _rootCauseNotesController;

  String _selectedRootCause = 'Unsafe Physical Condition';
  late DateTime _completionDate;
  bool _returnToWorkRequested = true;

  final List<String> _afterPhotos = [];
  final List<UploadedMediaFile> _uploadedAfterMedia = [];
  final List<UploadedMediaFile> _uploadedSupportingDocs = [];
  bool _isUploadingPhoto = false;
  bool _isUploadingSupportingDoc = false;
  bool _awaitingSubmitResult = false;

  final List<String> _rootCauses = [
    'Unsafe Physical Condition',
    'Subcontractor Non-compliance',
    'Standard Operating Procedure Not Followed',
    'Inadequate Training or Supervision',
    'Equipment Wear & Tear / Component Failure',
    'Inclement Weather / Environmental Hazard',
    'Material Rigging / Scaffolding Defect',
    'Other / Unforeseen Condition',
  ];

  @override
  void initState() {
    super.initState();
    _workCompletedController = TextEditingController();
    _resolutionNotesController = TextEditingController();
    _rootCauseNotesController = TextEditingController();
    _completionDate = DateTime.now();

    final state = context.read<HazardBloc>().state;
    final h = state.allHazards.firstWhere(
      (item) => item.id == widget.hazardId,
      orElse: () =>
          state.selectedHazard ??
          Hazard(
            id: widget.hazardId,
            title: '',
            category: HazardCategory.workingAtHeight,
            site: '',
            workArea: '',
            exactLocation: '',
            description: '',
            severity: HazardSeverity.medium,
            priority: HazardPriority.p3Normal,
            reportedBy: '',
            reportedByRole: '',
            reportedAt: DateTime.now(),
            immediateControls: '',
            targetResolutionDate: DateTime.now(),
          ),
    );

    if (h.resolution != null) {
      _workCompletedController.text = h.resolution!.workCompleted;
      _resolutionNotesController.text = h.resolution!.resolutionNotes;
      if (h.resolution!.rootCause != null) {
        _selectedRootCause = h.resolution!.rootCause!;
      }
      _completionDate = h.resolution!.completionDate;
    }
  }

  @override
  void dispose() {
    _workCompletedController.dispose();
    _resolutionNotesController.dispose();
    _rootCauseNotesController.dispose();
    super.dispose();
  }

  Future<void> _pickCompletionDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _completionDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_completionDate),
      );
      if (pickedTime != null) {
        setState(() {
          _completionDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _pickAndUploadMedia(
    Hazard hazard, {
    required bool isAfterPhoto,
  }) async {
    final source = await showSpringModalBottomSheet<ImageSource>(
      context: context,
      isScrollControlled: false,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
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

    setState(() {
      if (isAfterPhoto) {
        _isUploadingPhoto = true;
      } else {
        _isUploadingSupportingDoc = true;
      }
    });
    try {
      final uploaded = await MediaUploadService().uploadImage(
        filePath: picked.path,
        siteId: hazard.siteId,
        projectId: hazard.projectId,
      );
      if (!mounted) return;
      setState(() {
        if (isAfterPhoto) {
          _uploadedAfterMedia.add(uploaded);
          _afterPhotos.add(uploaded.url);
        } else {
          _uploadedSupportingDocs.add(uploaded);
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${isAfterPhoto ? 'Photo' : 'Attachment'} upload failed: $e',
          ),
          backgroundColor: AppPalette.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          if (isAfterPhoto) {
            _isUploadingPhoto = false;
          } else {
            _isUploadingSupportingDoc = false;
          }
        });
      }
    }
  }

  void _submitResolution(Hazard hazard, AuthUser user) {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            SafetyHazardStrings.pleaseFillAllMandatoryResolutionFields,
          ),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    final allDocumentIds = <String>{
      ..._uploadedAfterMedia.map((m) => m.documentId),
      ..._uploadedSupportingDocs.map((d) => d.documentId),
    }.where((id) => id.isNotEmpty).toList();

    if (allDocumentIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please upload at least 1 photo or supporting document.',
          ),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    final notesText = [
      _workCompletedController.text.trim(),
      if (_resolutionNotesController.text.trim().isNotEmpty)
        _resolutionNotesController.text.trim(),
    ].join('\n').trim();

    if (notesText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resolution notes are required.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    setState(() => _awaitingSubmitResult = true);
    context.read<HazardBloc>().add(
      SubmitHazardResolutionApiEvent(
        hazardId: hazard.id,
        notes: notesText,
        documentIds: allDocumentIds,
        expectedVersion: hazard.version,
      ),
    );
  }

  void _showRequestInfoDialog(Hazard hazard, AuthUser user) {
    final textController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline_rounded, color: AppPalette.info),
            SizedBox(width: 8),
            Text(SafetyHazardStrings.requestMoreInformation),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send inquiry to reporter (${hazard.reportedBy}):',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: textController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: SafetyHazardStrings
                    .eGPleaseClarifyExactColumnCoordinatesOrAtt,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(SafetyHazardStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (textController.text.trim().isNotEmpty) {
                context.read<HazardBloc>().add(
                  RequestMoreInfoEvent(
                    hazardId: hazard.id,
                    query: textController.text.trim(),
                    requestedBy: user.name,
                    requestedByRole: user.role,
                  ),
                );
                Navigator.of(ctx).pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.info,
              foregroundColor: Colors.white,
            ),
            child: const Text(SafetyHazardStrings.sendInquiry),
          ),
        ],
      ),
    );
  }

  void _showHistoryModal(Hazard hazard) {
    showSpringModalBottomSheet<void>(
      context: context,
      builder: (_) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.history_rounded),
                const SizedBox(width: 8),
                Text(
                  'Audit Trail: ${hazard.id}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: hazard.timeline.length,
                itemBuilder: (ctx, i) {
                  final e = hazard.timeline[i];
                  return ListTile(
                    leading: const Icon(Icons.check_circle_outline, size: 18),
                    title: Text(
                      e.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${e.description}\nBy: ${e.actorName} (${e.actorRole}) • ${DateFormat('dd MMM yyyy, hh:mm a').format(e.timestamp)}',
                    ),
                    isThreeLine: true,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocListener<HazardBloc, HazardState>(
      listener: (context, state) {
        if (!_awaitingSubmitResult) return;
        if (state.errorMessage != null) {
          setState(() => _awaitingSubmitResult = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppPalette.danger,
            ),
          );
          context.read<HazardBloc>().add(const ClearHazardMessages());
        } else if (!state.isSubmitting && state.successMessage != null) {
          final msg = state.successMessage!;
          setState(() => _awaitingSubmitResult = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppPalette.success),
          );
          context.read<HazardBloc>().add(const ClearHazardMessages());
          Navigator.of(context).pop();
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          final currentUser = authState.user ?? const AuthUser.empty();

          return BlocBuilder<HazardBloc, HazardState>(
            builder: (context, state) {
              final hazard = state.allHazards.firstWhere(
                (h) => h.id == widget.hazardId,
                orElse: () =>
                    state.selectedHazard ??
                    Hazard(
                      id: widget.hazardId,
                      title: '',
                      category: HazardCategory.workingAtHeight,
                      site: '',
                      workArea: '',
                      exactLocation: '',
                      description: '',
                      severity: HazardSeverity.critical,
                      priority: HazardPriority.p1Immediate,
                      reportedBy: '',
                      reportedByRole: '',
                      reportedAt: DateTime.now(),
                      immediateControls: '',
                      targetResolutionDate: DateTime.now(),
                    ),
              );

              return Scaffold(
                appBar: AppBar(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Flexible(
                            child: Text(
                              AppStrings.engineerResolutionTitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              AppStrings.screenIdSafety026,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Ticket: ${hazard.displayCode} • ${hazard.site}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.history_rounded),
                      tooltip: SafetyHazardStrings.viewHistory,
                      onPressed: () => _showHistoryModal(hazard),
                    ),
                  ],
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
                          color: const Color(
                            0xFF3B82F6,
                          ).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(
                              0xFF3B82F6,
                            ).withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: AppPalette.info,
                              size: 22,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                SafetyHazardStrings
                                    .workflowNoticeSubmittingAResolutionUpdat,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      _buildSectionTitle(
                        SafetyHazardStrings.originalHazardReference,
                        Icons.description_outlined,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(context)
                                .colorScheme
                                .outlineVariant
                                .withValues(alpha: isDark ? 0.35 : 0.45),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: isDark ? 0.18 : 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    hazard.displayCode,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.danger.withValues(
                                      alpha: 0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    hazard.severity.label.toUpperCase(),
                                    style: const TextStyle(
                                      color: AppPalette.danger,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              hazard.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              hazard.description,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                            const Divider(height: 16),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${hazard.workArea} • ${hazard.exactLocation}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (hazard.immediateControls.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Immediate controls in place: ${hazard.immediateControls}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontStyle: FontStyle.italic,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      _buildSectionTitle(
                        'Corrective Action & Work Completed',
                        Icons.build_rounded,
                      ),
                      const SizedBox(height: 8),

                      AppTextField(
                        controller: _workCompletedController,
                        labelText: SafetyHazardStrings.workCompleted,
                        hintText: SafetyHazardStrings
                            .detailPhysicalRepairsInstallationsReRiggin,
                        maxLines: 4,
                        prefixIcon: Icons.handyman_outlined,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return SafetyHazardStrings
                                .pleaseDescribeTheWorkCompletedToResolveThi;
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      _buildFieldLabel(
                        SafetyHazardStrings.rootCauseAnalysisMandatorySop,
                      ),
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
                            value: _selectedRootCause,
                            isExpanded: true,
                            items: _rootCauses.map((rc) {
                              return DropdownMenuItem<String>(
                                value: rc,
                                child: Text(
                                  rc,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedRootCause = val);
                              }
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      AppTextField(
                        controller: _resolutionNotesController,
                        labelText: SafetyHazardStrings
                            .resolutionNotesPreventiveMeasures,
                        hintText: SafetyHazardStrings
                            .preventiveRecommendationsSupplierWarningsS,
                        maxLines: 3,
                        prefixIcon: Icons.note_alt_outlined,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return SafetyHazardStrings
                                .pleaseAddResolutionNotesAndPreventiveActio;
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      _buildFieldLabel(
                        SafetyHazardStrings.beforeAfterPhotoEvidence1,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 110,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.04)
                                    : Colors.red.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.3),
                                ),
                              ),
                              child:
                                  (hazard.documentIds.isNotEmpty ||
                                      hazard.attachments.isNotEmpty)
                                  ? HazardDocumentImage(
                                      hazardId: hazard.id,
                                      documentIdOrUrl:
                                          hazard.documentIds.isNotEmpty
                                          ? hazard.documentIds.first
                                          : hazard.attachments.first,
                                      width: double.infinity,
                                      height: 110,
                                      borderRadius: BorderRadius.circular(9),
                                    )
                                  : const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.broken_image_outlined,
                                          color: Colors.red,
                                          size: 30,
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          SafetyHazardStrings.beforeReported,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                        ),
                                        Text(
                                          SafetyHazardStrings
                                              .initialEvidencePhoto,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          Expanded(
                            child: InkWell(
                              onTap: _isUploadingPhoto
                                  ? null
                                  : () => _pickAndUploadMedia(
                                      hazard,
                                      isAfterPhoto: true,
                                    ),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                height: 110,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.04)
                                      : Colors.green.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _uploadedAfterMedia.isEmpty
                                        ? AppPalette.danger.withValues(
                                            alpha: 0.5,
                                          )
                                        : Colors.green.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: _isUploadingPhoto
                                    ? const Center(
                                        child: SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    : (_uploadedAfterMedia.isNotEmpty
                                          ? Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                if (_uploadedAfterMedia
                                                            .last
                                                            .localPath !=
                                                        null &&
                                                    File(
                                                      _uploadedAfterMedia
                                                          .last
                                                          .localPath!,
                                                    ).existsSync())
                                                  Image.file(
                                                    File(
                                                      _uploadedAfterMedia
                                                          .last
                                                          .localPath!,
                                                    ),
                                                    fit: BoxFit.cover,
                                                  )
                                                else
                                                  AppCachedImage(imageUrl: 
                                                    _uploadedAfterMedia
                                                        .last
                                                        .url,
                                                    fit: BoxFit.cover,
                                                  ),
                                                Positioned(
                                                  bottom: 4,
                                                  right: 4,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black54,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      '${_uploadedAfterMedia.length} +',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          : Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .check_circle_outline_rounded,
                                                  color: Colors.green,
                                                  size: 30,
                                                ),
                                                const SizedBox(height: 6),
                                                const Text(
                                                  SafetyHazardStrings
                                                      .afterResolution,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.green,
                                                  ),
                                                ),
                                                Text(
                                                  'Tap to Upload Photo *',
                                                  style: TextStyle(
                                                    fontSize: 9.5,
                                                    color: theme
                                                        .colorScheme
                                                        .primary,
                                                  ),
                                                ),
                                              ],
                                            )),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      _buildFieldLabel(SafetyHazardStrings.completionDateTime),
                      InkWell(
                        onTap: _pickCompletionDate,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.grey.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.event_available_rounded,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  DateFormat(
                                    'dd MMMM yyyy, hh:mm a',
                                  ).format(_completionDate),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      _buildFieldLabel(
                        SafetyHazardStrings.submittedBySiteEngineer,
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.badge_outlined,
                              size: 18,
                              color: AppPalette.info,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${currentUser.name} • ${currentUser.role}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      _buildFieldLabel(
                        SafetyHazardStrings.supportingDocumentsPtwCertsReports,
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            if (_uploadedSupportingDocs.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: Text(
                                  'No supporting documents attached yet.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                            else
                              ..._uploadedSupportingDocs.asMap().entries.map((
                                entry,
                              ) {
                                final idx = entry.key;
                                final doc = entry.value;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 3,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.image_outlined,
                                        size: 16,
                                        color: AppPalette.info,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          doc.fileName.isNotEmpty
                                              ? doc.fileName
                                              : doc.documentId,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.check,
                                        size: 14,
                                        color: AppPalette.success,
                                      ),
                                      const SizedBox(width: 4),
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            _uploadedSupportingDocs.removeAt(
                                              idx,
                                            );
                                          });
                                        },
                                        child: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            const Divider(height: 12),
                            TextButton.icon(
                              onPressed: _isUploadingSupportingDoc
                                  ? null
                                  : () => _pickAndUploadMedia(
                                      hazard,
                                      isAfterPhoto: false,
                                    ),
                              icon: _isUploadingSupportingDoc
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.attach_file_rounded,
                                      size: 16,
                                    ),
                              label: Text(
                                _isUploadingSupportingDoc
                                    ? 'Uploading...'
                                    : SafetyHazardStrings
                                          .attachAdditionalPdfDocument,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      if (hazard.workStoppageRequired) ...[
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _returnToWorkRequested,
                          activeColor: AppPalette.success,
                          title: const Text(
                            SafetyHazardStrings
                                .requestReturnToWorkAuthorization,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: const Text(
                            SafetyHazardStrings
                                .certifiesThePhysicalZoneIsSafeForPersonn,
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _returnToWorkRequested = val);
                            }
                          },
                        ),
                      ],

                      const SizedBox(height: 24),

                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed:
                                (_awaitingSubmitResult || state.isSubmitting)
                                ? null
                                : () => _showRequestInfoDialog(
                                    hazard,
                                    currentUser,
                                  ),
                            icon: const Icon(
                              Icons.help_outline_rounded,
                              size: 16,
                            ),
                            label: const Text(
                              SafetyHazardStrings.requestInfo,
                              style: TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppButton(
                              text: SafetyHazardStrings.submitResolution,
                              icon: Icons.check_circle_rounded,
                              backgroundColor: AppPalette.info,
                              isLoading:
                                  _awaitingSubmitResult || state.isSubmitting,
                              onPressed: () =>
                                  _submitResolution(hazard, currentUser),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppPalette.info),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppPalette.info,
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
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }
}
