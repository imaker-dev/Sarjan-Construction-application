import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

enum FuelUploadStatus { uploading, uploaded, failed }

class FuelUploadedItem {
  final String localPath;
  final String fileName;
  final bool isPdf;
  final FuelUploadStatus status;
  final String? documentId;
  final String? remoteUrl;
  final String? error;
  final Uint8List? remoteBytes;
  final bool isLoadingRemote;

  const FuelUploadedItem({
    required this.localPath,
    required this.fileName,
    required this.isPdf,
    required this.status,
    this.documentId,
    this.remoteUrl,
    this.error,
    this.remoteBytes,
    this.isLoadingRemote = false,
  });

  FuelUploadedItem copyWith({
    String? fileName,
    bool? isPdf,
    FuelUploadStatus? status,
    String? documentId,
    String? remoteUrl,
    String? error,
    Uint8List? remoteBytes,
    bool? isLoadingRemote,
  }) {
    return FuelUploadedItem(
      localPath: localPath,
      fileName: fileName ?? this.fileName,
      isPdf: isPdf ?? this.isPdf,
      status: status ?? this.status,
      documentId: documentId ?? this.documentId,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      error: error,
      remoteBytes: remoteBytes ?? this.remoteBytes,
      isLoadingRemote: isLoadingRemote ?? this.isLoadingRemote,
    );
  }
}

/// Reusable document / photo upload widget using `POST /api/v1/media/upload`
/// with full per-item upload state tracking, signed media URL previews,
/// local thumbnail preview, and full-screen `AppBottomSheet` preview.
class FuelEvidenceUploadField extends StatefulWidget {
  final String label;
  final String? siteId;
  final bool allowMultiple;
  final bool allowPdf;
  final List<String> initialDocumentIds;
  final List<FuelDocumentRef> initialDocuments;
  final ValueChanged<List<FuelUploadedItem>> onChanged;

  const FuelEvidenceUploadField({
    super.key,
    required this.label,
    required this.siteId,
    required this.onChanged,
    this.allowMultiple = true,
    this.allowPdf = false,
    this.initialDocumentIds = const [],
    this.initialDocuments = const [],
  });

  @override
  State<FuelEvidenceUploadField> createState() =>
      _FuelEvidenceUploadFieldState();
}

class _FuelEvidenceUploadFieldState extends State<FuelEvidenceUploadField> {
  final _onboardingRepo =
      ServiceLocator.instance.get<MachineryOnboardingRepository>();
  final List<FuelUploadedItem> _items = [];

  @override
  void initState() {
    super.initState();
    final refById = <String, FuelDocumentRef>{};
    for (final doc in widget.initialDocuments) {
      final id = doc.documentId.trim();
      if (id.isNotEmpty) refById[id] = doc;
    }

    final orderedIds = <String>{
      ...widget.initialDocuments.map((d) => d.documentId.trim()),
      ...widget.initialDocumentIds.map((id) => id.trim()),
    }.where((id) => id.isNotEmpty).toList();

    final idsNeedingFallbackFetch = <String>[];
    if (orderedIds.isNotEmpty) {
      for (final id in orderedIds) {
        final ref = refById[id];
        final hasDirectUrl = ref?.url != null && ref!.url!.trim().isNotEmpty;
        if (!hasDirectUrl) idsNeedingFallbackFetch.add(id);
        _items.add(
          FuelUploadedItem(
            localPath: '',
            fileName: (ref?.originalFileName?.trim().isNotEmpty ?? false)
                ? ref!.originalFileName!.trim()
                : 'Document',
            isPdf: ref?.isPdf ?? false,
            status: FuelUploadStatus.uploaded,
            documentId: id,
            remoteUrl: hasDirectUrl ? ref.url!.trim() : null,
            isLoadingRemote: !hasDirectUrl,
          ),
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onChanged(List.unmodifiable(_items));
        if (idsNeedingFallbackFetch.isNotEmpty) {
          _loadRemotePreviews(idsNeedingFallbackFetch);
        }
      });
    }
  }

  Future<void> _loadRemotePreviews(List<String> docIds) async {
    final siteId = widget.siteId;
    if (siteId == null || siteId.isEmpty) {
      if (!mounted) return;
      setState(() {
        for (var i = 0; i < _items.length; i++) {
          if (_items[i].isLoadingRemote) {
            _items[i] = _items[i].copyWith(isLoadingRemote: false);
          }
        }
      });
      return;
    }

    final listRes = await _onboardingRepo.listSiteDocuments(siteId);
    final docs = listRes.fold(
      (_) => const <Map<String, dynamic>>[],
      (list) => list,
    );

    final byDocId = <String, Map<String, dynamic>>{};
    for (final d in docs) {
      final docId = (d['documentId'] ?? d['id'] ?? '').toString();
      if (docId.isNotEmpty) byDocId[docId] = d;
    }

    await Future.wait(
      docIds.map((docId) async {
        final meta = byDocId[docId];
        final linkId = (meta?['id'] ?? meta?['linkId'])?.toString();
        final fileName =
            (meta?['fileName'] ?? meta?['title'] ?? 'Document').toString();
        final contentType = (meta?['contentType'] ?? '').toString().toLowerCase();
        final isPdf = contentType.contains('pdf') ||
            fileName.toLowerCase().endsWith('.pdf');

        Uint8List? bytes;
        if (!isPdf && linkId != null && linkId.isNotEmpty) {
          final dlRes = await _onboardingRepo.downloadSiteDocumentBytes(
            siteId: siteId,
            linkId: linkId,
            disposition: 'inline',
          );
          dlRes.fold((_) {}, (b) => bytes = b);
        }

        if (!mounted) return;
        setState(() {
          final idx = _items.indexWhere((e) => e.documentId == docId);
          if (idx == -1) return;
          _items[idx] = _items[idx].copyWith(
            fileName: fileName,
            isPdf: isPdf,
            remoteBytes: bytes,
            isLoadingRemote: false,
          );
        });
      }),
    );

    if (mounted) widget.onChanged(List.unmodifiable(_items));
  }

  Future<void> _pickAndUpload() async {
    final choice = await AppBottomSheet.showOptions<String>(
      context,
      title: widget.label,
      subtitle: 'Choose source to upload',
      icon: Icons.cloud_upload_outlined,
      options: [
        const AppBottomSheetOption(
          value: 'camera',
          label: 'Take Photo',
          icon: Icons.camera_alt_outlined,
        ),
        const AppBottomSheetOption(
          value: 'gallery',
          label: 'Choose from Gallery',
          icon: Icons.photo_library_outlined,
        ),
        if (widget.allowPdf)
          const AppBottomSheetOption(
            value: 'file',
            label: 'Browse PDF / Image',
            icon: Icons.picture_as_pdf_outlined,
          ),
      ],
    );
    if (choice == null || !mounted) return;

    String? path;
    String name = 'evidence.jpg';
    bool isPdf = false;

    if (choice == 'file') {
      final res = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      final file = res?.files.singleOrNull;
      path = file?.path;
      name = file?.name ?? 'document';
      isPdf = name.toLowerCase().endsWith('.pdf');
    } else {
      final picked = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      path = picked?.path;
      name = picked?.name ?? 'photo.jpg';
    }

    if (path == null || path.isEmpty || !mounted) return;

    final pendingItem = FuelUploadedItem(
      localPath: path,
      fileName: name,
      isPdf: isPdf,
      status: FuelUploadStatus.uploading,
    );

    setState(() {
      if (!widget.allowMultiple) _items.clear();
      _items.add(pendingItem);
    });
    widget.onChanged(List.unmodifiable(_items));

    await _uploadItem(pendingItem);
  }

  Future<void> _uploadItem(FuelUploadedItem target) async {
    final res = await _onboardingRepo.uploadEvidenceFile(
      filePath: target.localPath,
      siteId: widget.siteId,
    );
    if (!mounted) return;

    setState(() {
      final idx = _items.indexWhere((e) => e.localPath == target.localPath);
      if (idx == -1) return;
      res.fold(
        (f) {
          _items[idx] = _items[idx].copyWith(
            status: FuelUploadStatus.failed,
            error: f.message,
          );
        },
        (uploaded) {
          _items[idx] = _items[idx].copyWith(
            status: FuelUploadStatus.uploaded,
            documentId: uploaded.documentId,
            error: null,
          );
        },
      );
    });
    widget.onChanged(List.unmodifiable(_items));
  }

  Widget _buildImageContent(FuelUploadedItem item, {required BoxFit fit, double? height, double? width}) {
    if (item.localPath.isNotEmpty) {
      return Image.file(
        File(item.localPath),
        fit: fit,
        height: height,
        width: width,
      );
    }
    if (item.remoteUrl != null && item.remoteUrl!.isNotEmpty) {
      return AppCachedImage(imageUrl: 
        item.remoteUrl!,
        fit: fit,
        height: height,
        width: width,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return SizedBox(
            height: height,
            width: width,
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
        errorBuilder: (_, __, ___) => SizedBox(
          height: height,
          width: width,
          child: const Center(
            child: Icon(Icons.broken_image_outlined, size: 24, color: Colors.grey),
          ),
        ),
      );
    }
    if (item.remoteBytes != null) {
      return Image.memory(
        item.remoteBytes!,
        fit: fit,
        height: height,
        width: width,
      );
    }
    if (item.isLoadingRemote) {
      return SizedBox(
        height: height,
        width: width,
        child: const Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return SizedBox(
      height: height,
      width: width,
      child: const Center(
        child: Icon(Icons.image_outlined, size: 28, color: Colors.grey),
      ),
    );
  }

  void _previewItem(FuelUploadedItem item) {
    AppBottomSheet.showContent<void>(
      context,
      title: item.fileName,
      subtitle: item.documentId != null
          ? 'Uploaded • ID ready'
          : (item.status == FuelUploadStatus.uploading
              ? 'Uploading...'
              : 'Preview'),
      icon: item.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.isPdf)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.picture_as_pdf_rounded,
                    size: 56,
                    color: AppPalette.danger,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.fileName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _buildImageContent(
                item,
                fit: BoxFit.contain,
                height: 320,
                width: double.infinity,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _pickAndUpload,
              icon: const Icon(Icons.add_a_photo_outlined, size: 16),
              label: Text(_items.isEmpty || widget.allowMultiple
                  ? 'Upload'
                  : 'Replace'),
            ),
          ],
        ),
        if (_items.isNotEmpty)
          SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final item = _items[index];
                final statusColor = switch (item.status) {
                  FuelUploadStatus.uploading => Colors.blue,
                  FuelUploadStatus.uploaded => AppPalette.success,
                  FuelUploadStatus.failed => AppPalette.danger,
                };
                return GestureDetector(
                  onTap: () => _previewItem(item),
                  child: Stack(
                    children: [
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.6),
                            width: 1.4,
                          ),
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.3),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: item.isPdf
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.picture_as_pdf_rounded,
                                      color: AppPalette.danger,
                                      size: 26,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: Text(
                                        item.fileName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 9),
                                      ),
                                    ),
                                  ],
                                )
                              : _buildImageContent(item, fit: BoxFit.cover),
                        ),
                      ),
                      Positioned(
                        left: 4,
                        bottom: 4,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                          child: item.status == FuelUploadStatus.uploading
                              ? const SizedBox(
                                  width: 10,
                                  height: 10,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  item.status == FuelUploadStatus.uploaded
                                      ? Icons.check_rounded
                                      : Icons.refresh_rounded,
                                  color: Colors.white,
                                  size: 11,
                                ),
                        ),
                      ),
                      if (item.status == FuelUploadStatus.failed)
                        Positioned.fill(
                          child: Material(
                            color: Colors.black38,
                            borderRadius: BorderRadius.circular(10),
                            child: IconButton(
                              tooltip: 'Retry Upload',
                              icon: const Icon(
                                Icons.refresh_rounded,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                setState(() {
                                  _items[index] = _items[index].copyWith(
                                    status: FuelUploadStatus.uploading,
                                    error: null,
                                  );
                                });
                                _uploadItem(_items[index]);
                              },
                            ),
                          ),
                        ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _items.removeAt(index));
                            widget.onChanged(List.unmodifiable(_items));
                          },
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
