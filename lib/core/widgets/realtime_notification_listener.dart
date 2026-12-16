import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';
import 'package:sarjan_construction/features/notifications/presentation/bloc/notifications_bloc.dart';

/// Listens to [NotificationsBloc] socket events when available in the widget
/// tree. Safely no-ops in isolated widget tests without [NotificationsBloc].
class RealtimeNotificationListener extends StatelessWidget {
  final ValueChanged<AppNotification>? onNotification;
  final VoidCallback? onReconnect;
  final Widget child;

  const RealtimeNotificationListener({
    super.key,
    this.onNotification,
    this.onReconnect,
    required this.child,
  });

  NotificationsBloc? _maybeNotificationsBloc(BuildContext context) {
    try {
      return BlocProvider.of<NotificationsBloc>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _maybeNotificationsBloc(context);
    if (bloc == null) return child;

    Widget current = child;

    if (onReconnect != null) {
      current = BlocListener<NotificationsBloc, NotificationsState>(
        bloc: bloc,
        listenWhen: (previous, current) =>
            !previous.isSocketConnected && current.isSocketConnected,
        listener: (_, __) => onReconnect!(),
        child: current,
      );
    }

    if (onNotification != null) {
      current = BlocListener<NotificationsBloc, NotificationsState>(
        bloc: bloc,
        listenWhen: (previous, current) =>
            current.latestIncoming != null &&
            previous.latestIncoming != current.latestIncoming,
        listener: (_, state) => onNotification!(state.latestIncoming!),
        child: current,
      );
    }

    return current;
  }
}
