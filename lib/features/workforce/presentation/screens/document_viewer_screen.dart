import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/labour_photo_widget.dart';

class DocumentViewerScreen extends StatefulWidget {
  final String title;
  final String fileName;
  final bool isPdf;
  final bool isImage;
  final String? downloadUrl;
  final Future<Uint8List> Function() fetchBytes;

  const DocumentViewerScreen({
    super.key,
    required this.title,
    required this.fileName,
    required this.isPdf,
    required this.isImage,
    this.downloadUrl,
    required this.fetchBytes,
  });

  @override
  State<DocumentViewerScreen> createState() => _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends State<DocumentViewerScreen> {
  Uint8List? _bytes;
  bool _isPdfDocument = false;
  bool _loading = true;
  bool _downloading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDocument();
  }

  Future<void> _loadDocument() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      Uint8List data;
      try {
        data = await widget.fetchBytes();
      } catch (e) {
        final resolved = resolveLabourPhotoUrl(widget.downloadUrl);
        if (resolved == null) rethrow;
        final res = await http.get(Uri.parse(resolved));
        if (res.statusCode < 200 || res.statusCode >= 300) {
          throw Exception('HTTP ${res.statusCode}');
        }
        data = res.bodyBytes;
      }

      if (data.isEmpty) {
        throw Exception('Document is empty');
      }

      final looksLikePdf = widget.isPdf ||
          (data.length >= 4 &&
              data[0] == 0x25 &&
              data[1] == 0x50 &&
              data[2] == 0x44 &&
              data[3] == 0x46);

      if (mounted) {
        setState(() {
          _bytes = data;
          _isPdfDocument = looksLikePdf;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Unable to load document: $e';
        });
      }
    }
  }

  Future<void> _downloadDocument() async {
    final data = _bytes;
    if (data == null || _downloading) return;
    setState(() => _downloading = true);
    try {
      final safeName = widget.fileName.trim().isNotEmpty
          ? widget.fileName.trim()
          : (_isPdfDocument ? 'document.pdf' : 'document.jpg');

      File? savedFile;
      if (Platform.isAndroid) {
        try {
          final downloadDir = Directory('/storage/emulated/0/Download');
          if (await downloadDir.exists()) {
            final candidate = File('${downloadDir.path}/$safeName');
            await candidate.writeAsBytes(data, flush: true);
            savedFile = candidate;
          }
        } catch (_) {
          // Fall back to app documents directory if shared Download is restricted.
        }
      }

      if (savedFile == null) {
        final dir = await getApplicationDocumentsDirectory();
        final candidate = File('${dir.path}/$safeName');
        await candidate.writeAsBytes(data, flush: true);
        savedFile = candidate;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded to ${savedFile.path}'),
            backgroundColor: AppPalette.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: AppPalette.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _downloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        actions: [
          if (_bytes != null)
            IconButton(
              tooltip: 'Download',
              onPressed: _downloading ? null : _downloadDocument,
              icon: _downloading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_rounded),
            ),
        ],
      ),
      bottomNavigationBar: _bytes == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _downloading ? null : _downloadDocument,
                    icon: _downloading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.download_rounded),
                    label: Text(
                      _downloading ? 'Downloading...' : 'Download Document',
                    ),
                  ),
                ),
              ),
            ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 42,
                color: AppPalette.danger,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _loadDocument,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_isPdfDocument && _bytes != null) {
      return PdfViewer.data(
        _bytes!,
        sourceName: widget.fileName.trim().isNotEmpty
            ? widget.fileName.trim()
            : 'document.pdf',
      );
    }

    if (_bytes != null) {
      return Center(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          child: Image.memory(
            _bytes!,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Preview not available for this file type. Use Download below.'),
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
