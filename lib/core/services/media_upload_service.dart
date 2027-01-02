import 'dart:convert';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/network/api_client.dart';

class UploadedMediaFile {
  final String documentId;
  final String? linkId;
  final String? documentTypeId;
  final String url;
  final String fileName;
  final String contentType;
  final int sizeBytes;
  final String status;
  final String? localPath;

  const UploadedMediaFile({
    required this.documentId,
    this.linkId,
    this.documentTypeId,
    required this.url,
    required this.fileName,
    required this.contentType,
    required this.sizeBytes,
    required this.status,
    this.localPath,
  });

  static String normalizeUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('/')) {
      final baseUri = Uri.tryParse(AppUrls.baseUrl);
      if (baseUri != null) {
        return '${baseUri.scheme}://${baseUri.authority}$trimmed';
      }
    }
    return trimmed;
  }

  factory UploadedMediaFile.fromJson(
    Map<String, dynamic> json, {
    String? localPath,
  }) {
    final rawUrl = (json['url'] ?? '').toString();
    return UploadedMediaFile(
      documentId: (json['documentId'] ?? json['id'] ?? '').toString(),
      linkId: json['documentId'] != null ? json['id']?.toString() : null,
      documentTypeId: json['documentTypeId']?.toString(),
      url: normalizeUrl(rawUrl),
      fileName: (json['fileName'] ?? '').toString(),
      contentType: (json['contentType'] ?? '').toString(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? 'AVAILABLE').toString(),
      localPath: localPath,
    );
  }
}

class MediaUploadService {
  MediaUploadService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ServiceLocator.instance.maybeGet<ApiClient>();

  final ApiClient? _apiClient;

  Future<UploadedMediaFile> uploadImage({
    required String filePath,
    String? siteId,
    String? projectId,
  }) async {
    final client = _apiClient;
    if (client == null) {
      throw StateError('API client is not initialized.');
    }
    final trimmedSiteId = siteId?.trim();
    final trimmedProjectId = projectId?.trim();
    final queryParameters = <String, dynamic>{
      if (trimmedSiteId != null && trimmedSiteId.isNotEmpty)
        'siteId': trimmedSiteId,
    };
    final fields = <String, String>{
      if (trimmedSiteId != null && trimmedSiteId.isNotEmpty)
        'siteId': trimmedSiteId,
      if (trimmedProjectId != null && trimmedProjectId.isNotEmpty)
        'projectId': trimmedProjectId,
    };
    final res = await client.postMultipart(
      AppUrls.mediaUpload,
      queryParameters: queryParameters.isNotEmpty ? queryParameters : null,
      fields: fields,
      fileField: 'file',
      filePath: filePath,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return UploadedMediaFile.fromJson(decoded, localPath: filePath);
  }

  /// Uploads a safety evidence file (JPEG/PNG/WEBP/GIF/PDF, max 10 MB) using
  /// `POST /api/v1/media/upload?siteId={siteId}` and returns the uploaded file metadata.
  Future<UploadedMediaFile> uploadSafetyEvidence({
    required String filePath,
    required String siteId,
  }) async {
    final client = _apiClient;
    if (client == null) {
      throw StateError('API client is not initialized.');
    }
    final res = await client.postMultipart(
      AppUrls.mediaUpload,
      queryParameters: {'siteId': siteId.trim()},
      fields: const {},
      fileField: 'file',
      filePath: filePath,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final data = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return UploadedMediaFile.fromJson(data, localPath: filePath);
  }
}
