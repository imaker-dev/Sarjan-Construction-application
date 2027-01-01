import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

class MachinePhotoThumb extends StatefulWidget {
  final String? imageUrl;
  final String? photoDocumentId;
  final String? siteId;
  final double size;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool enablePreview;
  final String? previewTitle;

  const MachinePhotoThumb({
    super.key,
    this.imageUrl,
    this.photoDocumentId,
    this.siteId,
    this.size = 56,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.enablePreview = false,
    this.previewTitle,
  });

  @override
  State<MachinePhotoThumb> createState() => _MachinePhotoThumbState();
}

class _MachinePhotoThumbState extends State<MachinePhotoThumb> {
  static final Map<String, Future<Uint8List?>> _docCache = {};
  static final Map<String, Future<List<SafetyDocument>>> _siteDocsCache = {};
  Future<Uint8List?>? _bytesFuture;

  Future<Uint8List?> _loadDocBytes(String siteId, String docId) async {
    try {
      final docsRepo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
      final docs = await _siteDocsCache.putIfAbsent(
        siteId,
        () => docsRepo.listRegisterDocuments(
          scopeType: RegisterScopeType.site,
          scopeId: siteId,
        ),
      );
      for (final d in docs) {
        if (d.documentId == docId || d.id == docId) {
          return await docsRepo.downloadRegisterDocumentBytes(
            scopeType: RegisterScopeType.site,
            scopeId: siteId,
            linkId: d.id,
          );
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _initDocFuture();
  }

  @override
  void didUpdateWidget(covariant MachinePhotoThumb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoDocumentId != widget.photoDocumentId ||
        oldWidget.siteId != widget.siteId) {
      _initDocFuture();
    }
  }

  void _initDocFuture() {
    final url = widget.imageUrl?.trim();
    if (url != null && url.isNotEmpty) {
      _bytesFuture = null;
      return;
    }
    final docId = widget.photoDocumentId?.trim();
    final siteId = widget.siteId?.trim();
    if (docId != null &&
        docId.isNotEmpty &&
        siteId != null &&
        siteId.isNotEmpty) {
      final cacheKey = '$siteId::$docId';
      _bytesFuture = _docCache.putIfAbsent(
        cacheKey,
        () => _loadDocBytes(siteId, docId),
      );
    } else {
      _bytesFuture = null;
    }
  }

  void _openPreview(BuildContext context, {Uint8List? bytes}) {
    final url = widget.imageUrl?.trim();
    if ((url == null || url.isEmpty) && (bytes == null || bytes.isEmpty)) {
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(widget.previewTitle ?? 'Machine Photo'),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            InteractiveViewer(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: bytes != null && bytes.isNotEmpty
                    ? Image.memory(bytes, fit: BoxFit.contain)
                    : AppCachedImage(imageUrl: 
                        url!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Padding(
                          padding: EdgeInsets.all(32),
                          child: Icon(Icons.broken_image_outlined, size: 48),
                        ),
                      ),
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
    final cs = theme.colorScheme;
    final cardBg = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
    final url = widget.imageUrl?.trim();
    final hasUrl = url != null && url.isNotEmpty;
    final boxWidth = widget.width ?? widget.size;
    final boxHeight = widget.height ?? widget.size;
    final innerRadius = (widget.borderRadius - 2).clamp(
      4.0,
      widget.borderRadius,
    );

    Widget fallbackIcon() => Icon(
      Icons.precision_manufacturing_rounded,
      size: boxHeight * 0.45,
      color: cs.primary,
    );

    Widget buildFrame(Widget content, {VoidCallback? onTap}) {
      final box = Container(
        width: boxWidth,
        height: boxHeight,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: content,
      );
      if (onTap == null) return box;
      return GestureDetector(onTap: onTap, child: box);
    }

    if (hasUrl) {
      return buildFrame(
        ClipRRect(
          borderRadius: BorderRadius.circular(innerRadius),
          child: AppCachedImage(imageUrl: 
            url,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: cs.primary,
                  ),
                ),
              );
            },
            errorBuilder: (_, __, ___) => fallbackIcon(),
          ),
        ),
        onTap: widget.enablePreview ? () => _openPreview(context) : null,
      );
    }

    if (_bytesFuture != null) {
      return FutureBuilder<Uint8List?>(
        future: _bytesFuture,
        builder: (_, snap) {
          final bytes = snap.data;
          if (bytes != null && bytes.isNotEmpty) {
            return buildFrame(
              ClipRRect(
                borderRadius: BorderRadius.circular(innerRadius),
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
              onTap: widget.enablePreview
                  ? () => _openPreview(context, bytes: bytes)
                  : null,
            );
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return buildFrame(
              Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: cs.primary,
                  ),
                ),
              ),
            );
          }
          return buildFrame(fallbackIcon());
        },
      );
    }

    return buildFrame(fallbackIcon());
  }
}
