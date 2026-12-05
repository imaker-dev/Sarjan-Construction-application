import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';
import 'package:sarjan_construction/features/leave/presentation/screens/leave_screen.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';
import 'package:sarjan_construction/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:sarjan_construction/features/notifications/presentation/constants/notifications_strings.dart';

class NotificationsBottomSheet extends StatelessWidget {
  const NotificationsBottomSheet({super.key});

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
    final bloc = _maybeBloc(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: bloc == null
          ? _buildStaticEmpty(context, theme)
          : BlocBuilder<NotificationsBloc, NotificationsState>(
              bloc: bloc,
              builder: (context, state) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(context, theme, bloc, state),
                    _buildFilterRow(theme, bloc, state),
                    const Divider(height: 1),
                    Flexible(
                      child: _buildBody(context, theme, bloc, state),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildStaticEmpty(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dragHandle(theme),
          const SizedBox(height: 12),
          Text(
            NotificationsStrings.notifications,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 24),
          Icon(
            Icons.notifications_none_rounded,
            size: 40,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 8),
          Text(
            NotificationsStrings.noNotifications,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dragHandle(ThemeData theme) {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: theme.colorScheme.outlineVariant,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    NotificationsBloc bloc,
    NotificationsState state,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: Column(
        children: [
          _dragHandle(theme),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                NotificationsStrings.notifications,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              if (state.unreadCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${state.unreadCount} ${NotificationsStrings.unreadCountLabel}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.danger,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20),
                tooltip: NotificationsStrings.retry,
                onPressed: () {
                  bloc.add(
                    LoadNotificationsRequested(unreadOnly: state.unreadOnly),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(
    ThemeData theme,
    NotificationsBloc bloc,
    NotificationsState state,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text(NotificationsStrings.allTab),
            selected: !state.unreadOnly,
            onSelected: (selected) {
              if (selected && state.unreadOnly) {
                bloc.add(const LoadNotificationsRequested(unreadOnly: false));
              }
            },
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text(NotificationsStrings.unreadTab),
            selected: state.unreadOnly,
            onSelected: (selected) {
              if (selected && !state.unreadOnly) {
                bloc.add(const LoadNotificationsRequested(unreadOnly: true));
              }
            },
          ),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: state.isSocketConnected
                      ? AppPalette.success
                      : theme.colorScheme.outline,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                state.isSocketConnected ? 'Live' : 'Sync',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ThemeData theme,
    NotificationsBloc bloc,
    NotificationsState state,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.errorMessage != null && state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 38,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 10),
            Text(
              NotificationsStrings.loadFailed,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                bloc.add(
                  LoadNotificationsRequested(unreadOnly: state.unreadOnly),
                );
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(NotificationsStrings.retry),
            ),
          ],
        ),
      );
    }

    if (state.items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 42,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 10),
            Text(
              state.unreadOnly
                  ? NotificationsStrings.noUnreadNotifications
                  : NotificationsStrings.noNotifications,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              NotificationsStrings.noNotificationsHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      );
    }

    final itemCount = state.items.length + (state.hasMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(LoadNotificationsRequested(unreadOnly: state.unreadOnly));
      },
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: state.isLoadingMore
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : TextButton(
                        onPressed: () {
                          bloc.add(const LoadMoreNotificationsRequested());
                        },
                        child: const Text(NotificationsStrings.loadMore),
                      ),
              ),
            );
          }

          final item = state.items[index];
          return _NotificationTile(
            item: item,
            onTap: () => _handleItemTap(context, bloc, item),
          );
        },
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

    final navigator = Navigator.of(context);
    LeaveRepository? leaveRepo;
    try {
      leaveRepo = context.read<LeaveRepository>();
    } catch (_) {
      leaveRepo = null;
    }

    navigator.pop();

    if (item.resourceType == 'LEAVE_REQUEST' && leaveRepo != null) {
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const LeaveScreen(),
        ),
      );
    }
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.onTap,
  });

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, accentColor) = _visualForEvent(item.eventType, theme);
    final timeLabel = _formatTimestamp(item.createdAt);

    return Material(
      color: item.isUnread
          ? theme.colorScheme.primary.withValues(alpha: 0.06)
          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: item.isUnread
                  ? theme.colorScheme.primary.withValues(alpha: 0.25)
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: item.isUnread
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (item.isUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (item.body != null && item.body!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.body!,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      timeLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (IconData, Color) _visualForEvent(String eventType, ThemeData theme) {
    final normalized = eventType.toUpperCase();
    if (normalized.contains('APPROVED')) {
      return (Icons.check_circle_outline_rounded, AppPalette.success);
    }
    if (normalized.contains('REJECTED') || normalized.contains('CANCELLED')) {
      return (Icons.cancel_outlined, AppPalette.danger);
    }
    if (normalized.contains('LEAVE')) {
      return (Icons.event_note_rounded, theme.colorScheme.primary);
    }
    if (normalized.contains('SAFETY') || normalized.contains('HAZARD')) {
      return (Icons.warning_amber_rounded, AppPalette.warning);
    }
    return (Icons.notifications_outlined, theme.colorScheme.primary);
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
