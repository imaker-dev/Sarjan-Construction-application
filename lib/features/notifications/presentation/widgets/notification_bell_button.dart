import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:sarjan_construction/features/notifications/presentation/constants/notifications_strings.dart';
import 'package:sarjan_construction/features/notifications/presentation/screens/notifications_screen.dart';

class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({
    super.key,
    this.iconColor,
    this.iconSize = 22,
  });

  final Color? iconColor;
  final double iconSize;

  NotificationsBloc? _maybeBloc(BuildContext context) {
    try {
      return BlocProvider.of<NotificationsBloc>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  void _openNotifications(BuildContext context, NotificationsBloc? bloc) {
    if (bloc != null && !bloc.isClosed) {
      bloc.add(const LoadNotificationsRequested(silent: false));
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) {
          const page = NotificationsScreen();
          if (bloc == null) return page;
          return BlocProvider<NotificationsBloc>.value(
            value: bloc,
            child: page,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _maybeBloc(context);
    final resolvedColor =
        iconColor ?? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8);

    if (bloc == null) {
      return IconButton(
        icon: Icon(
          Icons.notifications_none_rounded,
          color: resolvedColor,
          size: iconSize,
        ),
        tooltip: NotificationsStrings.notifications,
        onPressed: () => _openNotifications(context, null),
      );
    }

    return BlocBuilder<NotificationsBloc, NotificationsState>(
      bloc: bloc,
      buildWhen: (previous, current) =>
          previous.unreadCount != current.unreadCount,
      builder: (context, state) {
        final unreadCount = state.unreadCount;
        final badgeText = unreadCount > 99 ? '99+' : '$unreadCount';

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: Icon(
                unreadCount > 0
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_none_rounded,
                color: resolvedColor,
                size: iconSize,
              ),
              tooltip: NotificationsStrings.notifications,
              onPressed: () => _openNotifications(context, bloc),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.danger,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.surface,
                        width: 1.2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        badgeText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
