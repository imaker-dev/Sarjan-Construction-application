import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:sarjan_construction/core/config/app_constants.dart';
import 'package:sarjan_construction/core/config/app_flavor.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/core/storage/secure_storage_service.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';

abstract class NotificationsRemoteDataSource {
  Future<({List<AppNotification> items, String? nextCursor})> getInbox({
    int limit = 20,
    String? cursor,
    bool unreadOnly = false,
  });

  Future<int> getUnreadCount();

  Future<DateTime?> markAsRead(String notificationId);

  Future<WebSocket?> connectStream();
}

class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  final ApiClient _apiClient;
  final SecureStorageService _secureStorage;

  NotificationsRemoteDataSourceImpl({
    required ApiClient apiClient,
    required SecureStorageService secureStorage,
  })  : _apiClient = apiClient,
        _secureStorage = secureStorage;

  @override
  Future<({List<AppNotification> items, String? nextCursor})> getInbox({
    int limit = 20,
    String? cursor,
    bool unreadOnly = false,
  }) async {
    final res = await _apiClient.get(
      AppUrls.notifications,
      queryParameters: {
        'limit': limit.clamp(1, 100),
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        if (unreadOnly) 'unreadOnly': 'true',
      },
    );
    final decoded = jsonDecode(res.body);
    if (decoded is List) {
      return (
        items: decoded
            .whereType<Map<String, dynamic>>()
            .map(AppNotification.fromInboxJson)
            .toList(),
        nextCursor: null,
      );
    }
    final map = decoded as Map<String, dynamic>;
    final rawList = (map['notifications'] ?? map['items'] ?? map['data'])
            as List<dynamic>? ??
        const <dynamic>[];
    return (
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(AppNotification.fromInboxJson)
          .toList(),
      nextCursor: map['nextCursor']?.toString(),
    );
  }

  @override
  Future<int> getUnreadCount() async {
    final res = await _apiClient.get(AppUrls.notificationsUnreadCount);
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return (decoded['unreadCount'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<DateTime?> markAsRead(String notificationId) async {
    final res = await _apiClient.post(
      '${AppUrls.notifications}/$notificationId/read',
      body: const <String, dynamic>{},
    );
    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final rawReadAt = decoded['readAt']?.toString();
    return rawReadAt != null ? DateTime.tryParse(rawReadAt) : DateTime.now();
  }

  @override
  Future<WebSocket?> connectStream() async {
    if (kIsWeb) return null;
    final token = await _secureStorage.getToken();
    final companyId = await _secureStorage.getCompanyId();
    if (token == null ||
        token.isEmpty ||
        companyId == null ||
        companyId.isEmpty) {
      debugPrint('WS skipped: missing token or companyId');
      return null;
    }

    final base = AppConfig.instance.apiBaseUrl;
    final wsBase = base.startsWith('https://')
        ? base.replaceFirst('https://', 'wss://')
        : base.replaceFirst('http://', 'ws://');
    final streamUrl = '$wsBase${AppUrls.notificationsStream}';

    debugPrint('WS Connecting: $streamUrl');
    final socket = await WebSocket.connect(
      streamUrl,
      headers: {
        AppConstants.headerAuthorization: 'Bearer $token',
        AppConstants.headerCompanyId: companyId,
      },
    );
    socket.pingInterval = const Duration(seconds: 30);
    debugPrint('WS Connected: $streamUrl');
    return socket;
  }
}
