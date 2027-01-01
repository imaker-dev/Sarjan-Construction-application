import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/safety_hazard/data/datasources/hazard_remote_data_source.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

class HazardDocumentImage extends StatefulWidget {
  final String hazardId;
  final String documentIdOrUrl;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final BoxFit fit;

  const HazardDocumentImage({
    super.key,
    required this.hazardId,
    required this.documentIdOrUrl,
    this.width = 96,
    this.height = 84,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.fit = BoxFit.cover,
  });

  @override
  State<HazardDocumentImage> createState() => _HazardDocumentImageState();
}

class _HazardDocumentImageState extends State<HazardDocumentImage> {
  static final Map<String, Uint8List> _bytesCache = {};

  Uint8List? _bytes;
  bool _loading = false;
  bool _failed = false;

  bool get _isNetworkUrl {
    final val = widget.documentIdOrUrl.trim().toLowerCase();
    return (val.startsWith('http://') || val.startsWith('https://')) &&
        !val.contains('localhost') &&
        !val.contains('127.0.0.1');
  }

  String get _cacheKey => '${widget.hazardId}:${widget.documentIdOrUrl}';

  @override
  void initState() {
    super.initState();
    if (!_isNetworkUrl) {
      _loadBytes();
    }
  }

  @override
  void didUpdateWidget(covariant HazardDocumentImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hazardId != widget.hazardId ||
        oldWidget.documentIdOrUrl != widget.documentIdOrUrl) {
      _bytes = null;
      _failed = false;
      if (!_isNetworkUrl) {
        _loadBytes();
      }
    }
  }

  Future<void> _loadBytes() async {
    final cached = _bytesCache[_cacheKey];
    if (cached != null) {
      _bytes = cached;
      return;
    }

    final ds = ServiceLocator.instance.maybeGet<HazardRemoteDataSource>();
    if (ds == null ||
        widget.hazardId.isEmpty ||
        widget.documentIdOrUrl.isEmpty) {
      setState(() => _failed = true);
      return;
    }

    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      final data = await ds.getHazardDocumentBytes(
        widget.hazardId,
        widget.documentIdOrUrl,
      );
      if (!mounted) return;
      if (data.isEmpty) {
        setState(() {
          _loading = false;
          _failed = true;
        });
        return;
      }
      if (_bytesCache.length > 60) {
        _bytesCache.remove(_bytesCache.keys.first);
      }
      _bytesCache[_cacheKey] = data;
      setState(() {
        _bytes = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _openPreview(BuildContext context) {
    if (_failed && !_isNetworkUrl) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: Center(
                child: _isNetworkUrl
                    ? AppCachedImage(imageUrl: 
                        UploadedMediaFile.normalizeUrl(widget.documentIdOrUrl),
                        fit: BoxFit.contain,
                      )
                    : (_bytes != null
                          ? Image.memory(_bytes!, fit: BoxFit.contain)
                          : const SizedBox.shrink()),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (_isNetworkUrl) {
      content = AppCachedImage(imageUrl: 
        UploadedMediaFile.normalizeUrl(widget.documentIdOrUrl),
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _placeholder(loading: true);
        },
        errorBuilder: (_, __, ___) => _placeholder(failed: true),
      );
    } else if (_loading) {
      content = _placeholder(loading: true);
    } else if (_bytes != null) {
      content = Image.memory(
        _bytes!,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: (_, __, ___) => _placeholder(failed: true),
      );
    } else {
      content = _placeholder(failed: _failed);
    }

    return GestureDetector(
      onTap: () => _openPreview(context),
      child: ClipRRect(borderRadius: widget.borderRadius, child: content),
    );
  }

  Widget _placeholder({bool loading = false, bool failed = false}) {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey.withValues(alpha: 0.14),
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              failed ? Icons.broken_image_outlined : Icons.image_outlined,
              size: 22,
              color: Colors.grey,
            ),
    );
  }
}
