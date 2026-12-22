import 'dart:io';
import 'package:sarjan_construction/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';
import 'package:sarjan_construction/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource _remoteDataSource;

  NotificationsRepositoryImpl({
    required NotificationsRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<({List<AppNotification> items, String? nextCursor})> getInbox({
    int limit = 20,
    String? cursor,
    bool unreadOnly = false,
  }) =>
      _remoteDataSource.getInbox(
        limit: limit,
        cursor: cursor,
        unreadOnly: unreadOnly,
      );

  @override
  Future<int> getUnreadCount() => _remoteDataSource.getUnreadCount();

  @override
  Future<DateTime?> markAsRead(String notificationId) =>
      _remoteDataSource.markAsRead(notificationId);

  @override
  Future<WebSocket?> connectStream() => _remoteDataSource.connectStream();
}
