import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Persistent disk + in-memory LRU cache for network images.
///
/// Keying strategy: strips volatile signed-URL query parameters (`exp`, `sig`)
/// while retaining the stable path and `doc` identifier so refreshed signed URLs
/// for the same document reuse the already-cached image bytes immediately.
class AppImageCacheService {
  AppImageCacheService._();

  static final AppImageCacheService instance = AppImageCacheService._();

  static const int _maxMemoryEntries = 120;
  static const int _maxMemoryBytes = 40 * 1024 * 1024; // 40 MB
  static const Duration _maxDiskAge = Duration(days: 14);

  final Map<String, Uint8List> _memoryCache = <String, Uint8List>{};
  int _memoryBytes = 0;

  final Map<String, Future<Uint8List?>> _inFlight =
      <String, Future<Uint8List?>>{};
  Directory? _cacheDir;

  Future<Directory> _ensureDir() async {
    final existing = _cacheDir;
    if (existing != null && await existing.exists()) return existing;
    final temp = await getTemporaryDirectory();
    final dir = Directory('${temp.path}/imaker_image_cache');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _cacheDir = dir;
    return dir;
  }

  /// Derives a stable cache key for both standard URLs and signed media URLs.
  String cacheKeyForUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return _sha1(url.trim());
    final doc = uri.queryParameters['doc'];
    final stable = (doc != null && doc.isNotEmpty)
        ? '${uri.host}${uri.path}?doc=$doc'
        : '${uri.host}${uri.path}';
    return _sha1(stable);
  }

  String _sha1(String input) {
    // Deterministic 64-bit FNV-1a double-hash (zero external dependencies).
    final bytes = utf8.encode(input);
    var h1 = 0x811c9dc5;
    var h2 = 0x01000193;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 = ((h2 << 5) + h2 + b) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}_${bytes.length}';
  }

  Uint8List? getFromMemory(String url) {
    final key = cacheKeyForUrl(url);
    final bytes = _memoryCache.remove(key);
    if (bytes != null) {
      // Refresh LRU position.
      _memoryCache[key] = bytes;
    }
    return bytes;
  }

  void _putInMemory(String key, Uint8List bytes) {
    final prev = _memoryCache.remove(key);
    if (prev != null) {
      _memoryBytes -= prev.lengthInBytes;
    }
    if (bytes.lengthInBytes > _maxMemoryBytes) return;
    _memoryCache[key] = bytes;
    _memoryBytes += bytes.lengthInBytes;
    while (_memoryCache.length > _maxMemoryEntries ||
        _memoryBytes > _maxMemoryBytes) {
      final oldestKey = _memoryCache.keys.first;
      final removed = _memoryCache.remove(oldestKey);
      if (removed != null) {
        _memoryBytes -= removed.lengthInBytes;
      }
    }
  }

  /// Returns cached image bytes from memory or disk, or fetches and caches them.
  Future<Uint8List?> getImageBytes(
    String url, {
    Map<String, String>? headers,
    bool forceRefresh = false,
  }) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;

    final key = cacheKeyForUrl(trimmed);
    if (!forceRefresh) {
      final mem = _memoryCache.remove(key);
      if (mem != null) {
        _memoryCache[key] = mem;
        return mem;
      }
    }

    final existing = _inFlight[key];
    if (existing != null && !forceRefresh) return existing;

    final future = _loadAndCache(key, trimmed, headers, forceRefresh);
    _inFlight[key] = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlight[key], future)) {
        unawaited(Future.microtask(() => _inFlight.remove(key)));
      }
    }
  }

  Future<Uint8List?> _loadAndCache(
    String key,
    String url,
    Map<String, String>? headers,
    bool forceRefresh,
  ) async {
    try {
      final dir = await _ensureDir();
      final file = File('${dir.path}/$key.img');

      if (!forceRefresh && await file.exists()) {
        final stat = await file.stat();
        if (DateTime.now().difference(stat.modified) <= _maxDiskAge &&
            stat.size > 0) {
          final bytes = await file.readAsBytes();
          if (bytes.isNotEmpty) {
            _putInMemory(key, bytes);
            return bytes;
          }
        }
      }

      final uri = Uri.tryParse(url);
      if (uri == null || (!uri.isScheme('http') && !uri.isScheme('https'))) {
        return null;
      }

      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 25));

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          response.bodyBytes.isNotEmpty) {
        final bytes = response.bodyBytes;
        _putInMemory(key, bytes);
        unawaited(file.writeAsBytes(bytes, flush: false));
        return bytes;
      }
    } catch (_) {
      // Fallback to stale disk cache if available during transient offline state.
      try {
        final dir = await _ensureDir();
        final file = File('${dir.path}/$key.img');
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          if (bytes.isNotEmpty) {
            _putInMemory(key, bytes);
            return bytes;
          }
        }
      } catch (_) {}
    }
    return null;
  }

  Future<void> clearAll() async {
    _memoryCache.clear();
    _memoryBytes = 0;
    try {
      final dir = await _ensureDir();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
      _cacheDir = null;
    } catch (_) {}
  }
}
