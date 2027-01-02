import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';
import 'package:sarjan_construction/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:sarjan_construction/features/notifications/presentation/constants/notifications_strings.dart';
import 'package:sarjan_construction/features/notifications/presentation/utils/notification_navigator.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  NotificationsBloc? _maybeBloc(BuildContext context) {
    try {
      return BlocProvider.of<NotificationsBloc>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    final bloc = _maybeBloc(context);

    if (bloc == null) {
      return Scaffold(
        body: Column(
          children: [
            Container(
              color: primary,
              padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 12),
              child: Row(
                children: [
                  _headerIconBtn(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    NotificationsStrings.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildEmptyState(theme)),
          ],
        ),
      );
    }

    return BlocBuilder<NotificationsBloc, NotificationsState>(
      bloc: bloc,
      builder: (context, state) {
        final unreadItems =
            state.items.where((item) => item.isUnread).toList(growable: false);
        final displayUnreadCount =
            state.unreadCount > unreadItems.length
                ? state.unreadCount
                : unreadItems.length;

        return Scaffold(
          body: Column(
            children: [
              // Compact themed header matching app screens
              Container(
                color: primary,
                padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 12),
                child: Row(
                  children: [
                    _headerIconBtn(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 34,
                      height: 34,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.asset(
                          'assets/images/playstore_icon_512.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.notifications_rounded,
                            color: primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            NotificationsStrings.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          Text(
                            displayUnreadCount > 0
                                ? '$displayUnreadCount unread notifications'
                                : 'All caught up',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _headerIconBtn(
                      icon: Icons.refresh_rounded,
                      onTap: () => bloc.add(
                        const LoadNotificationsRequested(unreadOnly: true),
                      ),
                    ),
                  ],
                ),
              ),
              // Curved primary backdrop with summary & Mark all read bar
              Stack(
                children: [
                  Container(
                    height: 26,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: isDark ? 0.3 : 0.6),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: isDark ? 0.18 : 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4.5,
                          ),
                          decoration: BoxDecoration(
                            color: (state.isSocketConnected
                                    ? AppPalette.success
                                    : theme.colorScheme.outline)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6.5,
                                height: 6.5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: state.isSocketConnected
                                      ? AppPalette.success
                                      : theme.colorScheme.outline,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                state.isSocketConnected ? 'Live' : 'Sync',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: state.isSocketConnected
                                      ? AppPalette.success
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            displayUnreadCount > 0
                                ? '$displayUnreadCount Unread'
                                : 'No unread alerts',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (displayUnreadCount > 0)
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              backgroundColor:
                                  primary.withValues(alpha: 0.1),
                              foregroundColor: primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => bloc.add(
                              const MarkAllNotificationsReadRequested(),
                            ),
                            icon: const Icon(
                              Icons.done_all_rounded,
                              size: 16,
                            ),
                            label: const Text(
                              'Mark all read',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                child: _buildBody(context, theme, bloc, state, unreadItems),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _headerIconBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 19),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ThemeData theme,
    NotificationsBloc bloc,
    NotificationsState state,
    List<AppNotification> unreadItems,
  ) {
    if (state.isLoading && unreadItems.isEmpty) {
      return const AppShimmerList(itemCount: 7, showAvatar: true, lines: 2);
    }

    if (state.errorMessage != null && unreadItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cloud_off_rounded,
                  size: 36,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                NotificationsStrings.loadFailed,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () {
                  bloc.add(
                    const LoadNotificationsRequested(unreadOnly: true),
                  );
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(NotificationsStrings.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (unreadItems.isEmpty) {
      return _buildEmptyState(theme);
    }

    final itemCount = unreadItems.length + (state.hasMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(const LoadNotificationsRequested(unreadOnly: true));
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: 9),
        itemBuilder: (context, index) {
          if (index >= unreadItems.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: state.isLoadingMore
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : OutlinedButton(
                        onPressed: () {
                          bloc.add(const LoadMoreNotificationsRequested());
                        },
                        child: const Text(NotificationsStrings.loadMore),
                      ),
              ),
            );
          }

          final item = unreadItems[index];
          return _NotificationCard(
            item: item,
            onTap: () => _handleItemTap(context, bloc, item),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/playstore_icon_512.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.notifications_none_rounded,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              NotificationsStrings.noUnreadNotifications,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              NotificationsStrings.noNotificationsHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleItemTap(
    BuildContext context,
    NotificationsBloc bloc,
    AppNotification item,
  ) {
    if (item.isUnread) {
      bloc.add(MarkNotificationReadRequested(item.id));
    }
    NotificationNavigator.openFromNotification(context, item);
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onTap,
  });

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, accentColor, categoryLabel) =
        _visualForEvent(item.eventType, theme);
    final timeLabel = _formatTimestamp(item.createdAt);

    final isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: item.isUnread
            ? Color.alphaBlend(
                theme.colorScheme.primary.withValues(alpha: isDark ? 0.12 : 0.04),
                theme.cardColor,
              )
            : theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isUnread
              ? theme.colorScheme.primary.withValues(alpha: 0.30)
              : theme.colorScheme.outlineVariant
                  .withValues(alpha: isDark ? 0.45 : 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.02),
            blurRadius: 6,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(
                          alpha: isDark ? 0.2 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: accentColor, size: 19),
                    ),
                    if (item.isUnread)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.cardColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(
                                alpha: isDark ? 0.2 : 0.12,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              categoryLabel,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: accentColor,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            timeLabel,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.25,
                          fontWeight: item.isUnread
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      if (item.body != null &&
                          item.body!.trim().isNotEmpty) ...[
                        const SizedBox(height: 2.5),
                        Text(
                          item.body!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (IconData, Color, String) _visualForEvent(String eventType, ThemeData theme) {
    final normalized = eventType.toUpperCase();
    if (normalized.contains('APPROVED')) {
      return (Icons.check_circle_outline_rounded, AppPalette.success, 'Approved');
    }
    if (normalized.contains('REJECTED') || normalized.contains('CANCELLED')) {
      return (Icons.cancel_outlined, AppPalette.danger, 'Update');
    }
    if (normalized.contains('LEAVE')) {
      return (Icons.event_note_rounded, theme.colorScheme.primary, 'Leave');
    }
    if (normalized.contains('SAFETY') || normalized.contains('HAZARD')) {
      return (Icons.warning_amber_rounded, AppPalette.warning, 'Safety');
    }
    return (Icons.notifications_outlined, theme.colorScheme.primary, 'Alert');
  }

  String _formatTimestamp(DateTime? dateTime) {
    if (dateTime == null) return NotificationsStrings.justNow;
    final local = dateTime.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inMinutes < 1) return NotificationsStrings.justNow;
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return DateFormat('dd MMM, hh:mm a').format(local);
  }
}
