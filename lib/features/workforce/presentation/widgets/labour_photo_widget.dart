import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_constants.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/services/app_image_cache_service.dart';
import 'package:sarjan_construction/core/storage/secure_storage_service.dart';
import 'package:sarjan_construction/core/widgets/app_cached_image.dart';

String? resolveLabourPhotoUrl(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  final baseUri = Uri.parse(AppUrls.baseUrl);
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  if (trimmed.startsWith('//')) {
    return '${baseUri.scheme}:$trimmed';
  }
  // Handle host/path returned without scheme (prevents origin/host/path).
  if (baseUri.host.isNotEmpty && trimmed.startsWith(baseUri.host)) {
    return '${baseUri.scheme}://$trimmed';
  }
  // Handle accidental "origin/origin/..." or leading slashes cleanly.
  if (trimmed.startsWith('/${baseUri.host}/')) {
    return '${baseUri.scheme}:/$trimmed';
  }
  final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return '${baseUri.origin}$path';
}

Future<Map<String, String>?> _loadImageAuthHeaders(String url) async {
  final targetHost = Uri.tryParse(url)?.host;
  final apiHost = Uri.parse(AppUrls.baseUrl).host;
  if (targetHost == null || targetHost != apiHost) return null;
  try {
    final storage = ServiceLocator.instance.get<SecureStorageService>();
    final token = await storage.getToken();
    final companyId = await storage.getCompanyId();
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) {
      headers[AppConstants.headerAuthorization] = 'Bearer $token';
    }
    if (companyId != null && companyId.isNotEmpty) {
      headers[AppConstants.headerCompanyId] = companyId;
    }
    return headers.isEmpty ? null : headers;
  } catch (_) {
    return null;
  }
}

class LabourPhotoAvatar extends StatefulWidget {
  final String name;
  final String? photoUrl;
  final String? localFilePath;
  final double? size;
  final double? width;
  final double? height;
  final bool isCircular;
  final double borderRadius;
  final Color backgroundColor;
  final Color textColor;
  final double? fontSize;
  final BoxBorder? border;

  const LabourPhotoAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.localFilePath,
    this.size,
    this.width,
    this.height,
    this.isCircular = true,
    this.borderRadius = 10,
    required this.backgroundColor,
    required this.textColor,
    this.fontSize,
    this.border,
  });

  @override
  State<LabourPhotoAvatar> createState() => _LabourPhotoAvatarState();
}

class _LabourPhotoAvatarState extends State<LabourPhotoAvatar> {
  Future<Map<String, String>?>? _headersFuture;
  String? _lastCacheKey;

  @override
  void initState() {
    super.initState();
    _syncHeadersFuture();
  }

  @override
  void didUpdateWidget(covariant LabourPhotoAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoUrl != widget.photoUrl) {
      _syncHeadersFuture();
    }
  }

  void _syncHeadersFuture() {
    final resolved = resolveLabourPhotoUrl(widget.photoUrl);
    if (resolved == null) {
      _lastCacheKey = null;
      _headersFuture = null;
      return;
    }
    final cacheKey = AppImageCacheService.instance.cacheKeyForUrl(resolved);
    if (cacheKey != _lastCacheKey) {
      _lastCacheKey = cacheKey;
      // Only fetch auth headers if image isn't already in memory cache.
      if (AppImageCacheService.instance.getFromMemory(resolved) != null) {
        _headersFuture = null;
      } else {
        _headersFuture = _loadImageAuthHeaders(resolved);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width ?? widget.size ?? 50;
    final h = widget.height ?? widget.size ?? 50;
    final letter =
        widget.name.trim().isNotEmpty ? widget.name.trim()[0].toUpperCase() : 'W';
    final effectiveFontSize = widget.fontSize ?? (w * 0.4).clamp(14.0, 32.0);
    final resolvedUrl = resolveLabourPhotoUrl(widget.photoUrl);

    final fallback = Center(
      child: Text(
        letter,
        style: TextStyle(
          fontSize: effectiveFontSize,
          fontWeight: FontWeight.bold,
          color: widget.textColor,
        ),
      ),
    );

    Widget content;
    if (widget.localFilePath != null &&
        widget.localFilePath!.trim().isNotEmpty) {
      content = Image.file(
        File(widget.localFilePath!),
        width: w,
        height: h,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else if (resolvedUrl != null) {
      final memoryHit = AppImageCacheService.instance.getFromMemory(resolvedUrl);
      if (memoryHit != null && memoryHit.isNotEmpty) {
        content = Image.memory(
          memoryHit,
          width: w,
          height: h,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => fallback,
        );
      } else {
        final cacheKey = AppImageCacheService.instance.cacheKeyForUrl(resolvedUrl);
        content = FutureBuilder<Map<String, String>?>(
          future: _headersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return fallback;
            }
            return AppCachedImage(
              imageUrl: resolvedUrl,
              key: ValueKey(cacheKey),
              headers: snapshot.data,
              width: w,
              height: h,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return fallback;
              },
              errorBuilder: (_, error, __) {
                debugPrint(
                  'LabourPhotoAvatar failed to load $resolvedUrl: $error',
                );
                return fallback;
              },
            );
          },
        );
      }
    } else {
      content = fallback;
    }

    final clippedChild = widget.isCircular
        ? ClipOval(child: SizedBox.expand(child: content))
        : ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: SizedBox.expand(child: content),
          );

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        shape: widget.isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius:
            widget.isCircular ? null : BorderRadius.circular(widget.borderRadius),
        border: widget.border,
      ),
      child: clippedChild,
    );
  }
}
