import 'dart:io';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';

abstract class NotificationsRepository {
  Future<({List<AppNotification> items, String? nextCursor})> getInbox({
    int limit = 20,
    String? cursor,
    bool unreadOnly = false,
  });

  Future<int> getUnreadCount();

  Future<DateTime?> markAsRead(String notificationId);

  Future<WebSocket?> connectStream();
}
