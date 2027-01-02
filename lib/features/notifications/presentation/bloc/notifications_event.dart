part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

class StartNotificationsRealtime extends NotificationsEvent {
  const StartNotificationsRealtime();
}

class StopNotificationsRealtime extends NotificationsEvent {
  const StopNotificationsRealtime();
}

class LoadNotificationsRequested extends NotificationsEvent {
  const LoadNotificationsRequested({
    this.unreadOnly,
    this.silent = false,
  });

  final bool? unreadOnly;
  final bool silent;

  @override
  List<Object?> get props => [unreadOnly, silent];
}

class LoadMoreNotificationsRequested extends NotificationsEvent {
  const LoadMoreNotificationsRequested();
}

class MarkNotificationReadRequested extends NotificationsEvent {
  const MarkNotificationReadRequested(this.notificationId);

  final String notificationId;

  @override
  List<Object?> get props => [notificationId];
}

class MarkAllNotificationsReadRequested extends NotificationsEvent {
  const MarkAllNotificationsReadRequested();
}

class ClearLatestNotificationBanner extends NotificationsEvent {
  const ClearLatestNotificationBanner();
}

class _NotificationSocketFrameReceived extends NotificationsEvent {
  const _NotificationSocketFrameReceived(this.payload);

  final Map<String, dynamic> payload;

  @override
  List<Object?> get props => [payload];
}

class _NotificationSocketClosed extends NotificationsEvent {
  const _NotificationSocketClosed({this.closeCode});

  final int? closeCode;

  @override
  List<Object?> get props => [closeCode];
}
