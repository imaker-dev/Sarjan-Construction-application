import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/services/app_image_cache_service.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';

/// Drop-in cached network image with memory + disk caching and shimmer loading.
///
/// Works seamlessly with signed media URLs whose signatures refresh between
/// sessions because [AppImageCacheService] keys entries by stable path + `doc`.
class AppCachedImage extends StatefulWidget {
  final String imageUrl;
  final Map<String, String>? headers;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget Function(BuildContext, Widget, ImageChunkEvent?)? loadingBuilder;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;
  final Widget? placeholder;
  final Alignment alignment;
  final bool gaplessPlayback;

  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.headers,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.loadingBuilder,
    this.errorBuilder,
    this.placeholder,
    this.alignment = Alignment.center,
    this.gaplessPlayback = true,
  });

  @override
  State<AppCachedImage> createState() => _AppCachedImageState();
}

class _AppCachedImageState extends State<AppCachedImage> {
  Uint8List? _bytes;
  bool _failed = false;
  bool _loading = false;
  String? _loadedKey;

  @override
  void initState() {
    super.initState();
    _syncLoad();
  }

  @override
  void didUpdateWidget(covariant AppCachedImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newKey =
        AppImageCacheService.instance.cacheKeyForUrl(widget.imageUrl);
    if (newKey != _loadedKey) {
      _syncLoad();
    }
  }

  void _syncLoad() {
    final url = widget.imageUrl.trim();
    if (url.isEmpty) {
      _bytes = null;
      _failed = true;
      _loading = false;
      _loadedKey = null;
      return;
    }

    final key = AppImageCacheService.instance.cacheKeyForUrl(url);
    _loadedKey = key;

    // Immediate synchronous memory-cache hit — zero shimmer flash!
    final mem = AppImageCacheService.instance.getFromMemory(url);
    if (mem != null) {
      _bytes = mem;
      _failed = false;
      _loading = false;
      return;
    }

    _bytes = null;
    _failed = false;
    _loading = true;

    AppImageCacheService.instance
        .getImageBytes(url, headers: widget.headers)
        .then((bytes) {
      if (!mounted || _loadedKey != key) return;
      setState(() {
        _bytes = bytes;
        _failed = bytes == null || bytes.isEmpty;
        _loading = false;
      });
    });
  }

  Widget _defaultPlaceholder() {
    if (widget.placeholder != null) return widget.placeholder!;
    return AppShimmer(
      child: AppShimmerBox(
        width: widget.width ?? double.infinity,
        height: widget.height ?? double.infinity,
        borderRadius: BorderRadius.zero,
      ),
    );
  }

  Widget _defaultError(BuildContext context, Object error) {
    if (widget.errorBuilder != null) {
      return widget.errorBuilder!(context, error, null);
    }
    final theme = Theme.of(context);
    return Container(
      width: widget.width,
      height: widget.height,
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        size: 22,
        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(
        bytes,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        alignment: widget.alignment,
        gaplessPlayback: widget.gaplessPlayback,
        errorBuilder: (ctx, err, stack) => _defaultError(ctx, err),
      );
    }
    if (_failed) {
      return _defaultError(context, StateError('Failed to load image'));
    }
    if (_loading) {
      if (widget.loadingBuilder != null) {
        return widget.loadingBuilder!(context, const SizedBox.shrink(), null);
      }
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: _defaultPlaceholder(),
      );
    }
    return SizedBox(width: widget.width, height: widget.height);
  }
}
