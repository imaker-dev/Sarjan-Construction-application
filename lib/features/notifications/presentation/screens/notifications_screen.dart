import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';
import 'package:sarjan_construction/features/leave/presentation/screens/leave_screen.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';
import 'package:sarjan_construction/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:sarjan_construction/features/notifications/presentation/constants/notifications_strings.dart';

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
    final bloc = _maybeBloc(context);

    if (bloc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(NotificationsStrings.title)),
        body: _buildEmptyState(theme, unreadOnly: false),
      );
    }

    return BlocBuilder<NotificationsBloc, NotificationsState>(
      bloc: bloc,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: theme.colorScheme.surface,
          appBar: AppBar(
            elevation: 0,
            scrolledUnderElevation: 0.5,
            titleSpacing: 0,
            title: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/app_logo.png',
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.notifications_rounded,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  NotificationsStrings.title,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
                if (state.unreadCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.danger.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${state.unreadCount} ${NotificationsStrings.unreadCountLabel}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.danger,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: NotificationsStrings.retry,
                onPressed: () {
                  bloc.add(
                    LoadNotificationsRequested(unreadOnly: state.unreadOnly),
                  );
                },
              ),
            ],
          ),
          body: Column(
            children: [
              _buildFilterBar(theme, bloc, state),
              Expanded(
                child: _buildBody(context, theme, bloc, state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterBar(
    ThemeData theme,
    NotificationsBloc bloc,
    NotificationsState state,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _FilterPill(
            label: NotificationsStrings.allTab,
            selected: !state.unreadOnly,
            onTap: () {
              if (state.unreadOnly) {
                bloc.add(const LoadNotificationsRequested(unreadOnly: false));
              }
            },
          ),
          const SizedBox(width: 6),
          _FilterPill(
            label: NotificationsStrings.unreadTab,
            selected: state.unreadOnly,
            onTap: () {
              if (!state.unreadOnly) {
                bloc.add(const LoadNotificationsRequested(unreadOnly: true));
              }
            },
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: (state.isSocketConnected
                      ? AppPalette.success
                      : theme.colorScheme.outline)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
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
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: state.isSocketConnected
                        ? AppPalette.success
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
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
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null && state.items.isEmpty) {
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
                    LoadNotificationsRequested(unreadOnly: state.unreadOnly),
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

    if (state.items.isEmpty) {
      return _buildEmptyState(theme, unreadOnly: state.unreadOnly);
    }

    final itemCount = state.items.length + (state.hasMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(LoadNotificationsRequested(unreadOnly: state.unreadOnly));
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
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

          final item = state.items[index];
          return _NotificationCard(
            item: item,
            onTap: () => _handleItemTap(context, bloc, item),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, {required bool unreadOnly}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(22),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/app_logo.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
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
              unreadOnly
                  ? NotificationsStrings.noUnreadNotifications
                  : NotificationsStrings.noNotifications,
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

    LeaveRepository? leaveRepo;
    try {
      leaveRepo = context.read<LeaveRepository>();
    } catch (_) {
      leaveRepo = null;
    }

    if (item.resourceType == 'LEAVE_REQUEST' && leaveRepo != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const LeaveScreen(),
        ),
      );
    }
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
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

    return Material(
      color: item.isUnread
          ? theme.colorScheme.primary.withValues(alpha: 0.05)
          : theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: item.isUnread
                  ? theme.colorScheme.primary.withValues(alpha: 0.28)
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(icon, color: accentColor, size: 22),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      padding: const EdgeInsets.all(3.5),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.14),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(icon, color: accentColor, size: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            categoryLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: accentColor,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          timeLabel,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                        if (item.isUnread) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: item.isUnread
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (item.body != null && item.body!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.body!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.72),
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
