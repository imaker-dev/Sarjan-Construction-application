import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';

class LocalNotificationService {
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'sarjan_realtime_alerts_v3';
  static const String channelName = 'Sarjan Alerts';
  static const String channelDescription =
      'Realtime leave, safety, and site notifications';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> init({
    void Function(Map<String, dynamic> payload)? onNotificationTap,
    bool requestPermissions = true,
  }) async {
    if (_initialized || kIsWeb) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        _dispatchPayload(response.payload, onNotificationTap);
      },
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
      if (requestPermissions) {
        await androidPlugin.requestNotificationsPermission();
      }
    }

    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null && requestPermissions) {
      await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails != null &&
        launchDetails.didNotificationLaunchApp &&
        launchDetails.notificationResponse != null) {
      _dispatchPayload(
        launchDetails.notificationResponse!.payload,
        onNotificationTap,
      );
    }

    _initialized = true;
    debugPrint('LocalNotificationService initialized');
  }

  Future<void> requestPermission() async {
    if (kIsWeb) return;
    if (!_initialized) {
      await init();
    }
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      debugPrint('Android notification permission granted: $granted');
    }
    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  void _dispatchPayload(
    String? rawPayload,
    void Function(Map<String, dynamic> payload)? onNotificationTap,
  ) {
    if (rawPayload == null || rawPayload.isEmpty || onNotificationTap == null) {
      return;
    }
    try {
      final decoded = jsonDecode(rawPayload);
      if (decoded is Map<String, dynamic>) {
        onNotificationTap(decoded);
      }
    } catch (_) {}
  }

  Future<void> showNotification(AppNotification notification) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await init();
    }

    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      playSound: true,
      enableVibration: true,
      ticker: 'Sarjan Construction',
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    final bodyText =
        (notification.body != null && notification.body!.trim().isNotEmpty)
            ? notification.body!
            : _fallbackBody(notification.eventType);

    final payload = jsonEncode({
      'id': notification.id,
      'eventType': notification.eventType,
      'resourceType': notification.resourceType,
      'resourceId': notification.resourceId,
    });

    final notificationId = notification.id.hashCode & 0x7fffffff;
    debugPrint(
      'Showing local notification [$notificationId]: ${notification.title}',
    );

    try {
      await _plugin.show(
        id: notificationId,
        title: notification.title,
        body: bodyText,
        notificationDetails: details,
        payload: payload,
      );
    } catch (error) {
      debugPrint('LocalNotificationService.show primary failed: $error');
      try {
        const fallbackDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
          ),
          iOS: darwinDetails,
        );
        await _plugin.show(
          id: notificationId,
          title: notification.title,
          body: bodyText,
          notificationDetails: fallbackDetails,
          payload: payload,
        );
      } catch (fallbackError) {
        debugPrint(
          'LocalNotificationService.show fallback failed: $fallbackError',
        );
      }
    }
  }

  String _fallbackBody(String eventType) {
    final normalized = eventType.toUpperCase();
    if (normalized.contains('LEAVE')) {
      return 'Tap to view leave details';
    }
    if (normalized.contains('SAFETY') || normalized.contains('HAZARD')) {
      return 'Tap to view safety update';
    }
    return 'Tap to open notifications';
  }
}
