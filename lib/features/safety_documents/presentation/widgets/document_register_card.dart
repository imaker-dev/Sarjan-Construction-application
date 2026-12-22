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
        ? DateFormat('dd MMM yyyy').format(document.issueDate!.toLocal())
        : (document.createdAt != null
            ? DateFormat('dd MMM yyyy').format(document.createdAt!.toLocal())
            : null);
    final sizeStr = _formatSize(document.sizeBytes);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      document.isPdf
                          ? Icons.picture_as_pdf_rounded
                          : (document.isImage
                              ? Icons.image_rounded
                              : Icons.description_rounded),
                      size: 20,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                document.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  height: 1.25,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: statusColor.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                document.linkStatus.label,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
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
              const Divider(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        if ((document.fileName ?? '').isNotEmpty)
                          document.fileName!,
                        if (sizeStr.isNotEmpty) sizeStr,
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                  if (issueStr != null) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      issueStr,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ],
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
