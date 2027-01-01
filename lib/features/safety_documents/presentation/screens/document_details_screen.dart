import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/constants/safety_documents_strings.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_upload_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/document_viewer_screen.dart';

class DocumentDetailsScreen extends StatelessWidget {
  final SafetyDocument document;
  final RegisterScopeType scopeType;
  final String scopeId;
  final bool canEditMetadata;

  const DocumentDetailsScreen({
    super.key,
    required this.document,
    required this.scopeType,
    required this.scopeId,
    required this.canEditMetadata,
  });

  String _formatBytes(int? bytes) {
    if (bytes == null || bytes <= 0) return '—';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Color _linkStatusColor(OrgDocumentLinkStatus status) {
    switch (status) {
      case OrgDocumentLinkStatus.forConstruction:
      case OrgDocumentLinkStatus.issued:
        return AppPalette.success;
      case OrgDocumentLinkStatus.draft:
        return AppPalette.warning;
      case OrgDocumentLinkStatus.superseded:
      case OrgDocumentLinkStatus.voidStatus:
        return Colors.grey;
    }
  }

  void _openViewer(
    BuildContext context,
    SafetyDocument doc, {
    required String disposition,
  }) {
    if (!doc.isDownloadable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Document is ${doc.status?.label ?? 'unavailable'}. Only AVAILABLE files can be downloaded.',
          ),
          backgroundColor: AppPalette.warning,
        ),
      );
      return;
    }

    final repo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
    final safeName = (doc.fileName != null && doc.fileName!.trim().isNotEmpty)
        ? doc.fileName!.trim()
        : '${doc.documentType.apiValue}_${doc.id.substring(0, doc.id.length.clamp(0, 8))}.${doc.isPdf ? 'pdf' : 'jpg'}';

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: doc.title,
          fileName: safeName,
          isPdf: doc.isPdf,
          isImage: doc.isImage,
          fetchBytes: () => (doc.safetyRecordId != null &&
                  doc.safetyRecordId!.isNotEmpty)
              ? repo.downloadSafetyRecordDocumentBytes(
                  recordId: doc.safetyRecordId!,
                  documentId: doc.documentId,
                )
              : repo.downloadRegisterDocumentBytes(
                  scopeType: scopeType,
                  scopeId: scopeId,
                  linkId: doc.id,
                  disposition: disposition,
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bloc = context.read<SafetyDocumentsBloc>();

    return BlocBuilder<SafetyDocumentsBloc, SafetyDocumentsState>(
      builder: (context, state) {
        final doc = state.documents.firstWhere(
          (d) => d.id == document.id,
          orElse: () => document,
        );
        final statusColor = _linkStatusColor(doc.linkStatus);
        final iconColor = doc.isPdf
            ? AppPalette.danger
            : (doc.isImage
                ? const Color(0xFF2563EB)
                : theme.colorScheme.primary);

        final issueStr = doc.issueDate != null
            ? DateFormat('dd/MM/yyyy').format(doc.issueDate!.toLocal())
            : 'Not Set';
        final createdStr = doc.createdAt != null
            ? DateFormat('dd MMM yyyy, hh:mm a').format(doc.createdAt!.toLocal())
            : '—';
        final updatedStr = doc.updatedAt != null
            ? DateFormat('dd MMM yyyy, hh:mm a').format(doc.updatedAt!.toLocal())
            : '—';

        return Scaffold(
          appBar: AppCommonAppBar(
            title: SafetyDocumentsStrings.documentDetails,
            actions: [
              IconButton(
                tooltip: SafetyDocumentsStrings.downloadFile,
                icon: const Icon(Icons.download_rounded),
                onPressed: () =>
                    _openViewer(context, doc, disposition: 'attachment'),
              ),
              if (canEditMetadata &&
                  (doc.safetyRecordId == null || doc.safetyRecordId!.isEmpty))
                IconButton(
                  tooltip: SafetyDocumentsStrings.editMetadata,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<bool>(
                        builder: (_) => BlocProvider<SafetyDocumentsBloc>.value(
                          value: bloc,
                          child: DocumentUploadScreen(
                            scopeType: scopeType,
                            scopeId: scopeId,
                            editingDocument: doc,
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: SafetyDocumentsStrings.previewInline,
                      icon: Icons.visibility_outlined,
                      onPressed: () =>
                          _openViewer(context, doc, disposition: 'inline'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      text: SafetyDocumentsStrings.downloadFile,
                      icon: Icons.download_rounded,
                      isOutlined: true,
                      onPressed: () => _openViewer(context, doc,
                          disposition: 'attachment'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: ListView(
            padding: context.pAll(4),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            doc.isPdf
                                ? Icons.picture_as_pdf_rounded
                                : (doc.isImage
                                    ? Icons.image_rounded
                                    : Icons.description_rounded),
                            color: iconColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doc.title,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if ((doc.fileName ?? '').isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  '${doc.fileName} • ${_formatBytes(doc.sizeBytes)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _badge(
                          doc.documentType.label,
                          theme.colorScheme.primary,
                        ),
                        _badge(
                          doc.linkStatus.label,
                          statusColor,
                        ),
                        if (doc.discipline != null)
                          _badge(
                            doc.discipline!.label,
                            const Color(0xFF0284C7),
                          ),
                        if ((doc.revision ?? '').isNotEmpty)
                          _badge(
                            'Rev ${doc.revision}',
                            const Color(0xFF7C3AED),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _sectionCard(
                context,
                isDark: isDark,
                title: 'Register Information',
                icon: Icons.info_outline_rounded,
                children: [
                  _row('Document Type', doc.documentType.label),
                  _row(
                    'Document Number',
                    (doc.documentNumber ?? '').isNotEmpty
                        ? doc.documentNumber!
                        : '—',
                  ),
                  _row('Discipline', doc.discipline?.label ?? '—'),
                  _row(
                    'Revision',
                    (doc.revision ?? '').isNotEmpty ? doc.revision! : '—',
                  ),
                  _row('Issue Date', issueStr),
                  _row('Link Status', doc.linkStatus.label),
                  _row('Register Scope', scopeType.label),
                  _row('Version', 'v${doc.version}'),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                context,
                isDark: isDark,
                title: 'File Metadata',
                icon: Icons.insert_drive_file_outlined,
                children: [
                  _row(
                    'File Name',
                    (doc.fileName ?? '').isNotEmpty ? doc.fileName! : '—',
                  ),
                  _row(
                    'Content Type',
                    (doc.contentType ?? '').isNotEmpty ? doc.contentType! : '—',
                  ),
                  _row('File Size', _formatBytes(doc.sizeBytes)),
                  if (doc.status != null)
                    _row('File Status', doc.status!.label),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                context,
                isDark: isDark,
                title: 'Audit & Identifiers',
                icon: Icons.fingerprint_rounded,
                children: [
                  _row('Created At', createdStr),
                  _row('Updated At', updatedStr),
                  if ((doc.attachedByPrincipalId ?? '').isNotEmpty)
                    _row('Attached By ID', doc.attachedByPrincipalId!,
                        isMono: true),
                  if ((doc.siteId ?? '').isNotEmpty)
                    _row('Site ID', doc.siteId!, isMono: true),
                  _row('Link ID', doc.id, isMono: true),
                  _row('Document ID', doc.documentId, isMono: true),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionCard(
    BuildContext context, {
    required bool isDark,
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: AppPalette.info),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          ...children,
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool isMono = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                fontFamily: isMono ? 'monospace' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
