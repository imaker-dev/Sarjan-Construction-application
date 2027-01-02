import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/features/notifications/data/services/background_notification_sync.dart';
import 'package:sarjan_construction/features/notifications/data/services/local_notification_service.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';
import 'package:sarjan_construction/features/notifications/domain/repositories/notifications_repository.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc({
    required NotificationsRepository repository,
    LocalNotificationService? localNotificationService,
  }) : _repository = repository,
       _localNotificationService = localNotificationService,
       super(const NotificationsState()) {
    on<StartNotificationsRealtime>(_onStartRealtime);
    on<StopNotificationsRealtime>(_onStopRealtime);
    on<LoadNotificationsRequested>(_onLoadRequested);
    on<LoadMoreNotificationsRequested>(_onLoadMoreRequested);
    on<MarkNotificationReadRequested>(_onMarkReadRequested);
    on<MarkAllNotificationsReadRequested>(_onMarkAllReadRequested);
    on<ClearLatestNotificationBanner>(_onClearLatestBanner);
    on<_NotificationSocketFrameReceived>(_onSocketFrameReceived);
    on<_NotificationSocketClosed>(_onSocketClosed);
  }

  final NotificationsRepository _repository;
  final LocalNotificationService? _localNotificationService;

  WebSocket? _socket;
  StreamSubscription<dynamic>? _socketSubscription;
  Timer? _reconnectTimer;
  bool _isRealtimeEnabled = false;
  bool _isConnectingSocket = false;
  int _reconnectAttempt = 0;
  final Set<String> _knownIds = <String>{};
  bool _hasSeededKnownIds = false;

  Future<void> _onStartRealtime(
    StartNotificationsRealtime event,
    Emitter<NotificationsState> emit,
  ) async {
    _isRealtimeEnabled = true;
    _reconnectTimer?.cancel();
    _reconnectAttempt = 0;
    unawaited(_localNotificationService?.requestPermission());

    await _fetchInboxAndCount(
      emit,
      unreadOnly: state.unreadOnly,
      silent: state.items.isNotEmpty,
    );
    await _ensureSocketConnected(emit);
  }

  Future<void> _onStopRealtime(
    StopNotificationsRealtime event,
    Emitter<NotificationsState> emit,
  ) async {
    _isRealtimeEnabled = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;
    _knownIds.clear();
    _hasSeededKnownIds = false;
    await _closeSocket();
    emit(const NotificationsState());
  }

  Future<void> _onLoadRequested(
    LoadNotificationsRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    await _fetchInboxAndCount(
      emit,
      unreadOnly: true,
      silent: event.silent,
    );
  }

  Future<void> _onLoadMoreRequested(
    LoadMoreNotificationsRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.isLoading ||
        state.isLoadingMore ||
        !state.hasMore ||
        state.nextCursor == null ||
        state.nextCursor!.isEmpty) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, clearError: true));
    try {
      final page = await _repository.getInbox(
        limit: 20,
        cursor: state.nextCursor,
        unreadOnly: state.unreadOnly,
      );

      final existingIds = state.items.map((item) => item.id).toSet();
      final merged = List<AppNotification>.from(state.items);
      for (final item in page.items) {
        if (existingIds.add(item.id)) {
          merged.add(item);
        }
      }

      emit(
        state.copyWith(
          items: merged,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          hasMore: page.nextCursor != null && page.nextCursor!.isNotEmpty,
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(isLoadingMore: false, errorMessage: error.toString()),
      );
    }
  }

  Future<void> _onMarkReadRequested(
    MarkNotificationReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final targetIndex = state.items.indexWhere(
      (item) => item.id == event.notificationId,
    );
    final wasUnread = targetIndex != -1 && state.items[targetIndex].isUnread;

    final now = DateTime.now().toUtc();
    final updatedItems = state.items
        .map((item) {
          if (item.id != event.notificationId) return item;
          return item.copyWith(readAt: now);
        })
        .where((item) => !state.unreadOnly || item.isUnread)
        .toList(growable: false);

    emit(
      state.copyWith(
        items: updatedItems,
        unreadCount: wasUnread
            ? max(0, state.unreadCount - 1)
            : state.unreadCount,
      ),
    );

    try {
      final serverReadAt = await _repository.markAsRead(event.notificationId);
      if (serverReadAt != null) {
        final syncedItems = state.items
            .map((item) {
              if (item.id != event.notificationId) return item;
              return item.copyWith(readAt: serverReadAt);
            })
            .where((item) => !state.unreadOnly || item.isUnread)
            .toList(growable: false);
        emit(state.copyWith(items: syncedItems));
      }
      final count = await _repository.getUnreadCount();
      emit(state.copyWith(unreadCount: count));
    } catch (error) {
      debugPrint('Failed to mark notification read: $error');
    }
  }

  Future<void> _onMarkAllReadRequested(
    MarkAllNotificationsReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final unreadIds = state.items
        .where((item) => item.isUnread)
        .map((item) => item.id)
        .toList(growable: false);
    if (unreadIds.isEmpty && state.unreadCount == 0) return;

    emit(
      state.copyWith(
        items: const [],
        unreadCount: 0,
        clearNextCursor: true,
        hasMore: false,
      ),
    );

    try {
      await Future.wait(
        unreadIds.map((id) async {
          try {
            await _repository.markAsRead(id);
          } catch (_) {}
        }),
      );
      await _fetchInboxAndCount(emit, unreadOnly: true, silent: true);
    } catch (error) {
      debugPrint('Failed to mark all notifications read: $error');
    }
  }

  void _onClearLatestBanner(
    ClearLatestNotificationBanner event,
    Emitter<NotificationsState> emit,
  ) {
    emit(state.copyWith(clearLatestIncoming: true));
  }

  void _onSocketFrameReceived(
    _NotificationSocketFrameReceived event,
    Emitter<NotificationsState> emit,
  ) {
    final incoming = AppNotification.fromSocketJson(event.payload);
    debugPrint(
      '[Notifications][WS] id=${incoming.id}, eventType=${incoming.eventType}, '
      'resourceType=${incoming.resourceType}, resourceId=${incoming.resourceId}, '
      'title=${incoming.title}',
    );
    if (incoming.id.isEmpty) {
      if (incoming.eventType.isNotEmpty) {
        emit(state.copyWith(latestIncoming: incoming, isSocketConnected: true));
      }
      return;
    }

    _knownIds.add(incoming.id);
    unawaited(BackgroundNotificationSync.saveNotifiedIds(_knownIds));
    final alreadyExists = state.items.any((item) => item.id == incoming.id);
    if (alreadyExists) return;

    final updatedItems = [incoming, ...state.items];
    unawaited(_localNotificationService?.showNotification(incoming));
    emit(
      state.copyWith(
        items: updatedItems,
        unreadCount: state.unreadCount + (incoming.isUnread ? 1 : 0),
        latestIncoming: incoming,
        isSocketConnected: true,
      ),
    );
  }

  Future<void> _onSocketClosed(
    _NotificationSocketClosed event,
    Emitter<NotificationsState> emit,
  ) async {
    await _closeSocket();
    emit(state.copyWith(isSocketConnected: false));

    if (!_isRealtimeEnabled) return;
    if (event.closeCode == 4401 || event.closeCode == 4403) {
      return;
    }

    _scheduleReconnect();
  }

  Future<void> _fetchInboxAndCount(
    Emitter<NotificationsState> emit, {
    required bool unreadOnly,
    required bool silent,
  }) async {
    if (!silent) {
      emit(
        state.copyWith(
          isLoading: true,
          unreadOnly: unreadOnly,
          clearError: true,
        ),
      );
    }

    try {
      final results = await Future.wait([
        _repository.getInbox(limit: 20, unreadOnly: unreadOnly),
        _repository.getUnreadCount(),
      ]);

      final page =
          results[0] as ({List<AppNotification> items, String? nextCursor});
      final unreadCount = results[1] as int;
      debugPrint(
        '[Notifications][Inbox] count=${page.items.length}, unread=$unreadCount: '
        '${page.items.map((n) => '{id:${n.id}, eventType:${n.eventType}, resourceType:${n.resourceType}, resourceId:${n.resourceId}, title:${n.title}, readAt:${n.readAt}}').toList()}',
      );

      AppNotification? newlyDiscoveredUnread;
      if (!_hasSeededKnownIds) {
        final persistedIds = await BackgroundNotificationSync.loadNotifiedIds();
        _knownIds.addAll(persistedIds);
        for (final item in page.items) {
          if (_knownIds.add(item.id) &&
              persistedIds.isNotEmpty &&
              item.isUnread &&
              newlyDiscoveredUnread == null) {
            newlyDiscoveredUnread = item;
          }
        }
        _hasSeededKnownIds = true;
      } else {
        for (final item in page.items) {
          if (_knownIds.add(item.id) &&
              item.isUnread &&
              newlyDiscoveredUnread == null) {
            newlyDiscoveredUnread = item;
          }
        }
      }
      unawaited(BackgroundNotificationSync.saveNotifiedIds(_knownIds));

      if (newlyDiscoveredUnread != null) {
        unawaited(
          _localNotificationService?.showNotification(newlyDiscoveredUnread),
        );
      }

      emit(
        state.copyWith(
          items: page.items,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          hasMore: page.nextCursor != null && page.nextCursor!.isNotEmpty,
          unreadCount: unreadCount,
          unreadOnly: unreadOnly,
          isLoading: false,
          latestIncoming: newlyDiscoveredUnread,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          unreadOnly: unreadOnly,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _ensureSocketConnected(Emitter<NotificationsState> emit) async {
    if (!_isRealtimeEnabled || _socket != null || _isConnectingSocket) {
      return;
    }
    _isConnectingSocket = true;
    try {
      final socket = await _repository.connectStream();
      if (socket == null || !_isRealtimeEnabled) {
        await socket?.close();
        return;
      }

      _socket = socket;
      _reconnectAttempt = 0;
      emit(state.copyWith(isSocketConnected: true));

      _socketSubscription = socket.listen(
        (raw) {
          final text = raw is String
              ? raw
              : (raw is List<int> ? utf8.decode(raw) : null);
          if (text == null) {
            debugPrint('WS Non-text frame (${raw.runtimeType}): $raw');
            return;
          }
          debugPrint('WS Frame received: $text');
          try {
            final decoded = jsonDecode(text);
            if (decoded is Map<String, dynamic>) {
              add(_NotificationSocketFrameReceived(decoded));
            }
          } catch (e) {
            debugPrint('WS Frame parse error: $e');
          }
        },
        onError: (Object err) {
          debugPrint('WS Socket error: $err');
          add(_NotificationSocketClosed(closeCode: _socket?.closeCode));
        },
        onDone: () {
          debugPrint('WS Socket closed (code=${_socket?.closeCode})');
          add(_NotificationSocketClosed(closeCode: _socket?.closeCode));
        },
        cancelOnError: true,
      );
    } catch (error) {
      debugPrint('Notifications WebSocket connect error: $error');
      if (_isRealtimeEnabled) {
        _scheduleReconnect();
      }
    } finally {
      _isConnectingSocket = false;
    }
  }

  void _scheduleReconnect() {
    if (!_isRealtimeEnabled) return;
    _reconnectTimer?.cancel();

    final seconds = min(30, pow(2, _reconnectAttempt + 1).toInt());
    _reconnectAttempt = min(_reconnectAttempt + 1, 5);

    _reconnectTimer = Timer(Duration(seconds: seconds), () {
      if (!_isRealtimeEnabled || isClosed) return;
      add(const StartNotificationsRealtime());
    });
  }

  Future<void> _closeSocket() async {
    await _socketSubscription?.cancel();
    _socketSubscription = null;
    final currentSocket = _socket;
    _socket = null;
    if (currentSocket != null) {
      try {
        await currentSocket.close();
      } catch (_) {}
    }
  }

  @override
  Future<void> close() async {
    _isRealtimeEnabled = false;
    _reconnectTimer?.cancel();
    await _closeSocket();
    return super.close();
  }
}
