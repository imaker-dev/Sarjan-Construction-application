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
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_event.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/safety_record_form_screen.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/widgets/safety_record_card.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';

class SafetyRecordDetailScreen extends StatefulWidget {
  final SafetyRecord record;

  const SafetyRecordDetailScreen({super.key, required this.record});

  @override
  State<SafetyRecordDetailScreen> createState() =>
      _SafetyRecordDetailScreenState();
}

class _SafetyRecordDetailScreenState extends State<SafetyRecordDetailScreen>
    with SingleTickerProviderStateMixin {
  final _repo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
  final _mediaService = MediaUploadService();
  late final TabController _tabController;

  late SafetyRecord _record;
  List<SafetyRecordEvent> _events = const [];
  List<SafetyRecordSubmission> _submissions = const [];
  bool _loading = true;
  bool _uploadingEvidence = false;
  bool _awaitingAction = false;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (!_tabController.indexIsChanging && mounted) setState(() {});
      });
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait<dynamic>([
        _repo.getSafetyRecordDetail(_record.id),
        _repo
            .getSafetyRecordEvents(_record.id)
            .catchError((_) => <SafetyRecordEvent>[]),
        _repo
            .getSafetyRecordSubmissions(_record.id)
            .catchError((_) => <SafetyRecordSubmission>[]),
      ]);
      if (!mounted) return;
      var detail = results[0] as SafetyRecord;
      if ((detail.recordTypeName ?? '').isEmpty &&
          (_record.recordTypeName ?? '').isNotEmpty) {
        detail = detail.copyWith(
          recordTypeName: _record.recordTypeName,
          recordTypeKey: _record.recordTypeKey,
        );
      }
      setState(() {
        _record = detail;
        _events = results[1] as List<SafetyRecordEvent>;
        _submissions = results[2] as List<SafetyRecordSubmission>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not refresh record: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    }
  }

  Future<void> _openEdit() async {
    final bloc = context.read<SafetyDocumentsBloc>();
    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute<dynamic>(
        builder: (_) => BlocProvider<SafetyDocumentsBloc>.value(
          value: bloc,
          child: SafetyRecordFormScreen(
            siteId: _record.siteId,
            editingRecord: _record,
          ),
        ),
      ),
    );
    if (result != null && mounted) {
      if (result is SafetyRecord) {
        setState(() => _record = result);
      }
      await _loadAll();
    }
  }

  Future<void> _attachEvidence() async {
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
    try {
      if (choice == 'camera' || choice == 'gallery') {
        final picker = ImagePicker();
        final xFile = await picker.pickImage(
          source:
              choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
          imageQuality: 85,
        );
        filePath = xFile?.path;
      } else {
        final picked = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'gif'],
        );
        filePath = picked?.files.single.path;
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
    if (sizeBytes > 10 * 1024 * 1024) {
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
        siteId: _record.siteId,
      );
      if (!mounted) return;
      _awaitingAction = true;
      context.read<SafetyDocumentsBloc>().add(
            AttachSafetyRecordDocumentsEvent(
              recordId: _record.id,
              documentIds: [uploaded.documentId],
              expectedVersion: _record.version,
            ),
          );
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

  void _submitOrResubmit() {
    _awaitingAction = true;
    context.read<SafetyDocumentsBloc>().add(
          SubmitSafetyRecordEvent(
            recordId: _record.id,
            expectedVersion: _record.version,
            isResubmit: _record.status == SafetyRecordStatus.returned,
          ),
        );
  }

  void _openEvidence(SafetyDocument doc) {
    final safeName = (doc.fileName != null && doc.fileName!.trim().isNotEmpty)
        ? doc.fileName!.trim()
        : 'evidence_${doc.documentId.substring(0, doc.documentId.length.clamp(0, 8))}.${doc.isPdf ? 'pdf' : 'jpg'}';
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: doc.title,
          fileName: safeName,
          isPdf: doc.isPdf,
          isImage: doc.isImage,
          fetchBytes: () => _repo.downloadSafetyRecordDocumentBytes(
            recordId: _record.id,
            documentId: doc.documentId,
          ),
        ),
      ),
    );
  }

  String _humanize(String key) {
    return key
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  Widget _buildInfoCard({
    required ThemeData theme,
    required String title,
    required List<Widget> children,
    Widget? trailing,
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
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _buildKvRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final statusColor = safetyRecordStatusColor(_record.status);
    final topPad = MediaQuery.paddingOf(context).top;
    final canEdit = _record.status.canEdit;

    return BlocConsumer<SafetyDocumentsBloc, SafetyDocumentsState>(
      listener: (context, state) {
        if (!_awaitingAction) return;
        if (!state.isSubmittingRecord) {
          _awaitingAction = false;
          setState(() => _uploadingEvidence = false);
          if (state.recordActionSuccess != null) {
            final msg = state.recordActionSuccess!;
            if (state.lastSavedRecord != null &&
                state.lastSavedRecord!.id == _record.id) {
              _record = state.lastSavedRecord!;
            }
            context
                .read<SafetyDocumentsBloc>()
                .add(const ClearSafetyRecordActionEvent());
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(msg),
                backgroundColor: AppPalette.success,
              ),
            );
            _loadAll();
          } else if (state.recordActionError != null) {
            final msg = state.recordActionError!;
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
        final docs = _record.documents.isNotEmpty
            ? _record.documents
            : [
                for (var i = 0; i < _record.documentIds.length; i++)
                  SafetyDocument(
                    id: _record.documentIds[i],
                    documentId: _record.documentIds[i],
                    title: 'Evidence ${i + 1}',
                    safetyRecordId: _record.id,
                  ),
              ];

        return Scaffold(
          bottomNavigationBar: canEdit
              ? SafeArea(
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
                    child: SizedBox(
                      height: 46,
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: busy ? null : _submitOrResubmit,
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
                          _record.status == SafetyRecordStatus.returned
                              ? 'Resubmit Record'
                              : 'Submit Record',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                )
              : null,
          body: Column(
            children: [
              Container(
                color: primary,
                padding: EdgeInsets.fromLTRB(10, topPad + 6, 12, 12),
                child: Column(
                  children: [
                    Row(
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
                                _record.displayTypeName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Work Date: ${_record.formattedWorkDate}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (canEdit)
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: busy ? null : _openEdit,
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        IconButton(
                          tooltip: 'Refresh',
                          onPressed: _loading ? null : _loadAll,
                          icon: const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          for (var i = 0; i < 3; i++)
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(9),
                                onTap: () => _tabController.animateTo(i),
                                child: Container(
                                  height: 32,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _tabController.index == i
                                        ? Colors.white
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Text(
                                    const [
                                      'Details',
                                      'Timeline',
                                      'Submissions'
                                    ][i],
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: _tabController.index == i
                                          ? primary
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_loading || _uploadingEvidence)
                const LinearProgressIndicator(minHeight: 2.5),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadAll,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // Details tab
                      ListView(
                        padding: const EdgeInsets.all(14),
                        children: [
                          if ((_record.returnReason ?? '').trim().isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    AppPalette.warning.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppPalette.warning
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.warning_amber_rounded,
                                    size: 18,
                                    color: AppPalette.warning,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Return reason: ${_record.returnReason!}',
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
                          _buildInfoCard(
                            theme: theme,
                            title: 'Overview',
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _record.status.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
                                ),
                              ),
                            ),
                            children: [
                              _buildKvRow(
                                theme,
                                'Work Date',
                                _record.formattedWorkDate,
                              ),
                              if ((_record.shiftKey ?? '').isNotEmpty)
                                _buildKvRow(theme, 'Shift', _record.shiftKey!),
                              if ((_record.siteName ?? '').isNotEmpty)
                                _buildKvRow(theme, 'Site', _record.siteName!),
                              if ((_record.zone ?? '').isNotEmpty)
                                _buildKvRow(theme, 'Zone', _record.zone!),
                              if ((_record.floor ?? '').isNotEmpty)
                                _buildKvRow(theme, 'Floor', _record.floor!),
                              if ((_record.workActivity ?? '').isNotEmpty)
                                _buildKvRow(
                                  theme,
                                  'Activity',
                                  _record.workActivity!,
                                ),
                              _buildKvRow(
                                theme,
                                'Audience',
                                _record.audience.label,
                              ),
                              if ((_record.reportingDepartmentName ?? '')
                                  .isNotEmpty)
                                _buildKvRow(
                                  theme,
                                  'Department',
                                  _record.reportingDepartmentName!,
                                ),
                              if ((_record.contractorName ?? '').isNotEmpty)
                                _buildKvRow(
                                  theme,
                                  'Contractor',
                                  _record.contractorName!,
                                ),
                              _buildKvRow(
                                theme,
                                'Version',
                                'v${_record.version} (Sub rev ${_record.latestSubmissionRevision})',
                              ),
                              if ((_record.reviewNotes ?? '').isNotEmpty)
                                _buildKvRow(
                                  theme,
                                  'Review Notes',
                                  _record.reviewNotes!,
                                ),
                            ],
                          ),
                          if (_record.values.isNotEmpty)
                            _buildInfoCard(
                              theme: theme,
                              title: 'Submitted Values',
                              children: _record.values.entries
                                  .map(
                                    (e) => _buildKvRow(
                                      theme,
                                      _humanize(e.key),
                                      e.value is bool
                                          ? (e.value == true ? 'Yes' : 'No')
                                          : (e.value?.toString() ?? '—'),
                                    ),
                                  )
                                  .toList(),
                            ),
                          _buildInfoCard(
                            theme: theme,
                            title: 'Evidence Files (${docs.length})',
                            trailing: canEdit
                                ? TextButton.icon(
                                    onPressed: busy ? null : _attachEvidence,
                                    icon: const Icon(
                                      Icons.add_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Attach'),
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  )
                                : null,
                            children: docs.isEmpty
                                ? [
                                    Text(
                                      'No evidence files attached yet.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ]
                                : docs
                                    .map(
                                      (doc) => ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        dense: true,
                                        leading: Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: (doc.isPdf
                                                    ? AppPalette.danger
                                                    : primary)
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            doc.isPdf
                                                ? Icons.picture_as_pdf_outlined
                                                : Icons.image_outlined,
                                            color: doc.isPdf
                                                ? AppPalette.danger
                                                : primary,
                                            size: 19,
                                          ),
                                        ),
                                        title: Text(
                                          doc.fileName ?? doc.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Tap to preview',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                        trailing: const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 20,
                                        ),
                                        onTap: () => _openEvidence(doc),
                                      ),
                                    )
                                    .toList(),
                          ),
                        ],
                      ),

                      // Timeline tab
                      ListView(
                        padding: const EdgeInsets.all(14),
                        children: _events.isEmpty
                            ? [
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 40),
                                  child: Center(
                                    child: Text(
                                      _loading
                                          ? 'Loading timeline...'
                                          : 'No timeline events recorded yet.',
                                      style: TextStyle(
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              ]
                            : _events.map((ev) {
                                final timeStr = ev.createdAt != null
                                    ? DateFormat('dd/MM/yyyy, hh:mm a')
                                        .format(ev.createdAt!.toLocal())
                                    : '';
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: theme.cardColor,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: theme.colorScheme.outlineVariant
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        margin: const EdgeInsets.only(top: 5),
                                        decoration: BoxDecoration(
                                          color: primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              ev.displayTitle,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            if (ev.fromStatus != null ||
                                                ev.toStatus != null)
                                              Text(
                                                '${ev.fromStatus ?? '—'} → ${ev.toStatus ?? '—'}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: primary,
                                                ),
                                              ),
                                            if ((ev.note ?? '').isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 3,
                                                ),
                                                child: Text(
                                                  ev.note!,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: theme.colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                                ),
                                              ),
                                            const SizedBox(height: 3),
                                            Text(
                                              [
                                                if ((ev.actorName ?? '')
                                                    .isNotEmpty)
                                                  ev.actorName!,
                                                if (timeStr.isNotEmpty) timeStr,
                                              ].join(' • '),
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                      ),

                      // Submissions tab
                      ListView(
                        padding: const EdgeInsets.all(14),
                        children: _submissions.isEmpty
                            ? [
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 40),
                                  child: Center(
                                    child: Text(
                                      _loading
                                          ? 'Loading submissions...'
                                          : 'No submitted snapshots yet.',
                                      style: TextStyle(
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              ]
                            : _submissions.map((sub) {
                                final timeStr = sub.submittedAt != null
                                    ? DateFormat('dd/MM/yyyy, hh:mm a')
                                        .format(sub.submittedAt!.toLocal())
                                    : '';
                                return _buildInfoCard(
                                  theme: theme,
                                  title: 'Submission Rev ${sub.revision}',
                                  trailing: Text(
                                    '${sub.documentIds.length} files',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: primary,
                                    ),
                                  ),
                                  children: [
                                    if (timeStr.isNotEmpty)
                                      _buildKvRow(theme, 'Submitted', timeStr),
                                    if ((sub.submittedByName ?? '').isNotEmpty)
                                      _buildKvRow(
                                        theme,
                                        'By',
                                        sub.submittedByName!,
                                      ),
                                    if ((sub.notes ?? '').isNotEmpty)
                                      _buildKvRow(theme, 'Notes', sub.notes!),
                                    for (final entry in sub.values.entries)
                                      _buildKvRow(
                                        theme,
                                        _humanize(entry.key),
                                        entry.value?.toString() ?? '—',
                                      ),
                                  ],
                                );
                              }).toList(),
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
