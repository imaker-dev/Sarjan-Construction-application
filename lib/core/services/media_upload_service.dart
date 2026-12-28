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
    final fields = <String, String>{
      if (siteId != null && siteId.trim().isNotEmpty) 'siteId': siteId.trim(),
      if (projectId != null && projectId.trim().isNotEmpty)
        'projectId': projectId.trim(),
    };
    final res = await client.postMultipart(
      AppUrls.mediaUpload,
      fields: fields,
      fileField: 'file',
      filePath: filePath,
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return UploadedMediaFile.fromJson(decoded, localPath: filePath);
  }
}
