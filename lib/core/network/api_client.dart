import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:sarjan_construction/core/config/app_constants.dart';
import 'package:sarjan_construction/core/config/app_flavor.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/core/services/device_info_service.dart';
import 'package:sarjan_construction/core/services/package_info_service.dart';
import 'package:sarjan_construction/core/storage/secure_storage_service.dart';

typedef ForbiddenCallback = void Function(String? errorCode, String message);

class ApiClient {
  final http.Client _client;
  final SecureStorageService _secureStorage;
  final DeviceInfoService _deviceInfoService;
  final PackageInfoService _packageInfoService;
  AsyncCallback? _onUnauthorized;
  ForbiddenCallback? _onForbidden;

  Future<bool>? _refreshFuture;

  ApiClient({
    http.Client? client,
    required SecureStorageService secureStorage,
    required DeviceInfoService deviceInfoService,
    required PackageInfoService packageInfoService,
    AsyncCallback? onUnauthorized,
    ForbiddenCallback? onForbidden,
  })  : _client = client ?? http.Client(),
        _secureStorage = secureStorage,
        _deviceInfoService = deviceInfoService,
        _packageInfoService = packageInfoService,
        _onUnauthorized = onUnauthorized,
        _onForbidden = onForbidden;

  void setOnUnauthorized(AsyncCallback callback) {
    _onUnauthorized = callback;
  }

  void setOnForbidden(ForbiddenCallback callback) {
    _onForbidden = callback;
  }

  String get _baseUrl => AppConfig.instance.apiBaseUrl;
  Duration get _timeout => AppConfig.instance.receiveTimeout;

  Future<Map<String, String>> _buildHeaders({
    bool skipAuth = false,
    String? companyIdOverride,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (!skipAuth) {
      final token = await _secureStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers[AppConstants.headerAuthorization] = 'Bearer $token';
      }

      final companyId =
          companyIdOverride ?? await _secureStorage.getCompanyId();
      if (companyId != null && companyId.isNotEmpty) {
        headers[AppConstants.headerCompanyId] = companyId;
      }
    }

    if (!kIsWeb) {
      headers[AppConstants.headerDeviceId] =
          await _deviceInfoService.getDeviceId();
      headers[AppConstants.headerAppVersion] = _packageInfoService.appVersion;
      headers[AppConstants.headerPlatform] =
          _deviceInfoService.getPlatformName();
    }

    return headers;
  }

  Uri _resolveUri(String path, [Map<String, dynamic>? queryParameters]) {
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    final fullUrl = '$_baseUrl/$cleanPath';
    final uri = Uri.parse(fullUrl);
    if (queryParameters != null && queryParameters.isNotEmpty) {
      return uri.replace(
        queryParameters: queryParameters.map(
          (k, v) => MapEntry(
            k,
            v is Iterable
                ? v.map((e) => e.toString()).toList()
                : (v?.toString() ?? ''),
          ),
        ),
      );
    }
    return uri;
  }

  ({String message, String? code}) _parseErrorBody(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final errorObj = decoded['error'];
        if (errorObj is Map<String, dynamic>) {
          return (
            message: errorObj['message']?.toString() ??
                'Request failed (${response.statusCode})',
            code: errorObj['code']?.toString(),
          );
        }
        if (decoded['message'] != null) {
          return (
            message: decoded['message'].toString(),
            code: decoded['code']?.toString(),
          );
        }
      }
    } catch (_) {
    }
    return (
      message: 'Server error: ${response.statusCode}',
      code: null,
    );
  }

  Future<bool> _refreshAccessToken() {
    if (_refreshFuture != null) {
      return _refreshFuture!;
    }
    _refreshFuture = _performTokenRefresh().whenComplete(() {
      _refreshFuture = null;
    });
    return _refreshFuture!;
  }

  Future<bool> _performTokenRefresh() async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    try {
      final headers = await _buildHeaders(skipAuth: true);
      final uri = _resolveUri(AppUrls.refreshToken);
      final response = await _client
          .post(
            uri,
            headers: headers,
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final newAccess = data['accessToken'] as String?;
        final newRefresh = data['refreshToken'] as String?;
        if (newAccess != null &&
            newAccess.isNotEmpty &&
            newRefresh != null &&
            newRefresh.isNotEmpty) {
          await _secureStorage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );
          return true;
        }
      }
    } catch (_) {
    }
    return false;
  }

  Future<http.Response> _sendWithRetry(
    Future<http.Response> Function(Map<String, String> headers) requestFn, {
    required String method,
    required Uri uri,
    Object? requestBody,
    required bool skipAuth,
    String? companyIdOverride,
  }) async {
    debugPrint(
      'API Request [$method] $uri'
      '${requestBody != null ? '\nRequest Body: $requestBody' : ''}',
    );
    http.Response response;
    try {
      final headers = await _buildHeaders(
        skipAuth: skipAuth,
        companyIdOverride: companyIdOverride,
      );
      response = await requestFn(headers).timeout(_timeout);
      debugPrint(
        'API Response [$method] $uri (${response.statusCode})\n'
        'Response Body: ${_formatResponseBodyForLog(response)}',
        wrapWidth: 1024,
      );
      final responseBody = _formatResponseBodyForLog(response);

      const chunkSize = 800;

      for (var i = 0; i < responseBody.length; i += chunkSize) {
        final end = (i + chunkSize < responseBody.length)
            ? i + chunkSize
            : responseBody.length;

        debugPrint(
          responseBody.substring(i, end),
          wrapWidth: 2048,
        );
      }
      print("---------------------");
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException(
        message: 'Request timed out. Please try again.',
      );
    }

    if (response.statusCode == 401 && !skipAuth) {
      final refreshed = await _refreshAccessToken();
      if (refreshed) {
        try {
          final retryHeaders = await _buildHeaders(
            skipAuth: false,
            companyIdOverride: companyIdOverride,
          );
          response = await requestFn(retryHeaders).timeout(_timeout);
          debugPrint(
            'API Retry Response [$method] $uri (${response.statusCode})\n'
            'Response Body: ${_formatResponseBodyForLog(response)}',
            wrapWidth: 1024,
          );
        } on SocketException {
          throw const NetworkException();
        } on TimeoutException {
          throw const NetworkException(
            message: 'Request timed out. Please try again.',
          );
        }
      } else {
        await _onUnauthorized?.call();
        final parsed = _parseErrorBody(response);
        throw UnauthorizedException(
          message: parsed.message,
          errorCode: parsed.code,
        );
      }
    }

    return _handleResponse(response, skipAuth: skipAuth);
  }

  Future<http.Response> _handleResponse(
    http.Response response, {
    required bool skipAuth,
  }) async {
    if (response.statusCode == 403) {
      final parsed = _parseErrorBody(response);
      _onForbidden?.call(parsed.code, parsed.message);
      throw ForbiddenException(
        message: parsed.message,
        errorCode: parsed.code,
      );
    }
    if (response.statusCode == 429) {
      final parsed = _parseErrorBody(response);
      throw RateLimitException(message: parsed.message);
    }
    if (response.statusCode == 401) {
      if (!skipAuth) {
        await _onUnauthorized?.call();
      }
      final parsed = _parseErrorBody(response);
      throw UnauthorizedException(
        message: parsed.message,
        errorCode: parsed.code,
      );
    }
    if (response.statusCode >= 400) {
      final parsed = _parseErrorBody(response);
      throw ServerException(
        message: parsed.message,
        statusCode: response.statusCode,
        errorCode: parsed.code,
      );
    }
    return response;
  }

  Future<http.Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
    String? companyIdOverride,
  }) {
    final uri = _resolveUri(path, queryParameters);
    return _sendWithRetry(
      (headers) => _client.get(uri, headers: headers),
      method: 'GET',
      uri: uri,
      skipAuth: skipAuth,
      companyIdOverride: companyIdOverride,
    );
  }

  Future<http.Response> post(
    String path, {
    Object? body,
    bool skipAuth = false,
    String? companyIdOverride,
  }) {
    final uri = _resolveUri(path);
    final encodedBody = body is Map || body is List ? jsonEncode(body) : body;
    return _sendWithRetry(
      (headers) => _client.post(uri, headers: headers, body: encodedBody),
      method: 'POST',
      uri: uri,
      requestBody: encodedBody,
      skipAuth: skipAuth,
      companyIdOverride: companyIdOverride,
    );
  }

  Future<http.Response> put(
    String path, {
    Object? body,
    bool skipAuth = false,
    String? companyIdOverride,
  }) {
    final uri = _resolveUri(path);
    final encodedBody = body is Map || body is List ? jsonEncode(body) : body;
    return _sendWithRetry(
      (headers) => _client.put(uri, headers: headers, body: encodedBody),
      method: 'PUT',
      uri: uri,
      requestBody: encodedBody,
      skipAuth: skipAuth,
      companyIdOverride: companyIdOverride,
    );
  }

  Future<http.Response> patch(
    String path, {
    Object? body,
    bool skipAuth = false,
    String? companyIdOverride,
  }) {
    final uri = _resolveUri(path);
    final encodedBody = body is Map || body is List ? jsonEncode(body) : body;
    return _sendWithRetry(
      (headers) => _client.patch(uri, headers: headers, body: encodedBody),
      method: 'PATCH',
      uri: uri,
      requestBody: encodedBody,
      skipAuth: skipAuth,
      companyIdOverride: companyIdOverride,
    );
  }

  Future<http.Response> delete(
    String path, {
    bool skipAuth = false,
    String? companyIdOverride,
  }) {
    final uri = _resolveUri(path);
    return _sendWithRetry(
      (headers) => _client.delete(uri, headers: headers),
      method: 'DELETE',
      uri: uri,
      skipAuth: skipAuth,
      companyIdOverride: companyIdOverride,
    );
  }

  /// Sends a `multipart/form-data` POST request with [fields] and one [filePath].
  Future<http.Response> postMultipart(
    String path, {
    Map<String, String> fields = const {},
    required String fileField,
    required String filePath,
    bool skipAuth = false,
    String? companyIdOverride,
  }) {
    final uri = _resolveUri(path);
    return _sendWithRetry(
      (headers) async {
        final request = http.MultipartRequest('POST', uri);
        final multipartHeaders = Map<String, String>.from(headers)
          ..remove('Content-Type')
          ..remove('content-type');
        request.headers.addAll(multipartHeaders);
        request.fields.addAll(fields);
        final lower = filePath.toLowerCase();
        final mediaType = lower.endsWith('.pdf')
            ? MediaType('application', 'pdf')
            : lower.endsWith('.png')
                ? MediaType('image', 'png')
                : lower.endsWith('.gif')
                    ? MediaType('image', 'gif')
                    : (lower.endsWith('.webp')
                        ? MediaType('image', 'webp')
                        : MediaType('image', 'jpeg'));
        request.files.add(
          await http.MultipartFile.fromPath(
            fileField,
            filePath,
            contentType: mediaType,
          ),
        );
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      },
      method: 'POST',
      uri: uri,
      requestBody: fields,
      skipAuth: skipAuth,
      companyIdOverride: companyIdOverride,
    );
  }

  String _formatResponseBodyForLog(http.Response response) {
    final contentType = (response.headers['content-type'] ?? '').toLowerCase();
    final isBinaryType = contentType.startsWith('image/') ||
        contentType.startsWith('video/') ||
        contentType.startsWith('audio/') ||
        contentType.contains('application/pdf') ||
        contentType.contains('application/octet-stream');
    final hasNullBytes = !contentType.contains('json') &&
        !contentType.startsWith('text/') &&
        response.bodyBytes.take(256).any((b) => b == 0);
    if (isBinaryType || hasNullBytes) {
      final typeLabel = contentType.isNotEmpty ? contentType : 'binary';
      return '<$typeLabel, ${response.bodyBytes.length} bytes>';
    }
    return response.body;
  }

  void close() {
    _client.close();
  }
}
