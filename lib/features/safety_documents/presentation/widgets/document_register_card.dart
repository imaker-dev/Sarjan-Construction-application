import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';

class DocumentRegisterCard extends StatelessWidget {
  final SafetyDocument document;
  final VoidCallback onTap;

  const DocumentRegisterCard({
    super.key,
    required this.document,
    required this.onTap,
  });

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

  String _formatSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _linkStatusColor(document.linkStatus);
    final iconColor = document.isPdf
        ? AppPalette.danger
        : (document.isImage ? const Color(0xFF2563EB) : theme.colorScheme.primary);
    final issueStr = document.issueDate != null
        ? DateFormat('dd/MM/yyyy').format(document.issueDate!.toLocal())
        : (document.createdAt != null
            ? DateFormat('dd/MM/yyyy').format(document.createdAt!.toLocal())
            : null);
    final sizeStr = _formatSize(document.sizeBytes);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.38 : 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.045),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: isDark ? 0.22 : 0.11),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    document.isPdf
                        ? Icons.picture_as_pdf_rounded
                        : (document.isImage
                            ? Icons.image_outlined
                            : Icons.description_outlined),
                    size: 22,
                    color: iconColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              document.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(
                                alpha: isDark ? 0.24 : 0.13,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              document.linkStatus.label,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        [
                          if (sizeStr.isNotEmpty) sizeStr,
                          if (issueStr != null) issueStr,
                          if (sizeStr.isEmpty &&
                              issueStr == null &&
                              (document.fileName ?? '').isNotEmpty)
                            document.fileName!,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          _miniTag(
                            document.documentType.label,
                            theme.colorScheme.primary,
                          ),
                          if (document.discipline != null)
                            _miniTag(
                              document.discipline!.label,
                              const Color(0xFF0284C7),
                            ),
                          if ((document.revision ?? '').isNotEmpty)
                            _miniTag(
                              'Rev ${document.revision}',
                              const Color(0xFF7C3AED),
                            ),
                          if ((document.documentNumber ?? '').isNotEmpty)
                            _miniTag(
                              '#${document.documentNumber}',
                              Colors.teal,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
