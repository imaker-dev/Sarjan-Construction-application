part of 'notifications_bloc.dart';

class NotificationsState extends Equatable {
  const NotificationsState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.unreadCount = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.unreadOnly = false,
    this.isSocketConnected = false,
    this.latestIncoming,
    this.errorMessage,
  });

  final List<AppNotification> items;
  final String? nextCursor;
  final bool hasMore;
  final int unreadCount;
  final bool isLoading;
  final bool isLoadingMore;
  final bool unreadOnly;
  final bool isSocketConnected;
  final AppNotification? latestIncoming;
  final String? errorMessage;

  NotificationsState copyWith({
    List<AppNotification>? items,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? hasMore,
    int? unreadCount,
    bool? isLoading,
    bool? isLoadingMore,
    bool? unreadOnly,
    bool? isSocketConnected,
    AppNotification? latestIncoming,
    bool clearLatestIncoming = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      unreadOnly: unreadOnly ?? this.unreadOnly,
      isSocketConnected: isSocketConnected ?? this.isSocketConnected,
      latestIncoming: clearLatestIncoming
          ? null
          : (latestIncoming ?? this.latestIncoming),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        items,
        nextCursor,
        hasMore,
        unreadCount,
        isLoading,
        isLoadingMore,
        unreadOnly,
        isSocketConnected,
        latestIncoming,
        errorMessage,
      ];
}
