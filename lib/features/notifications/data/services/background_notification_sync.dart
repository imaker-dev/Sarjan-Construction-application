import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sarjan_construction/core/config/app_constants.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/storage/secure_storage_service.dart';
import 'package:sarjan_construction/features/notifications/data/services/local_notification_service.dart';
import 'package:sarjan_construction/features/notifications/domain/models/app_notification.dart';
import 'package:workmanager/workmanager.dart';

const String _syncTaskUniqueName = 'sarjan_notifications_periodic_sync';
const String _syncTaskName = 'sarjanNotificationsSync';
const String _prefsBaseUrlKey = 'notifications_api_base_url';
const String _prefsNotifiedIdsKey = 'notifications_notified_ids';

@pragma('vm:entry-point')
void notificationsCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      DartPluginRegistrant.ensureInitialized();

      final prefs = await SharedPreferences.getInstance();
      final baseUrl = prefs.getString(_prefsBaseUrlKey);
      if (baseUrl == null || baseUrl.isEmpty) {
        return true;
      }

      final storage = SecureStorageService();
      final token = await storage.getToken();
      final companyId = await storage.getCompanyId();
      if (token == null ||
          token.isEmpty ||
          companyId == null ||
          companyId.isEmpty) {
        return true;
      }

      final uri = Uri.parse('$baseUrl${AppUrls.notifications}').replace(
        queryParameters: {'limit': '15', 'unreadOnly': 'true'},
      );

      final response = await http
          .get(
            uri,
            headers: {
              AppConstants.headerAuthorization: 'Bearer $token',
              AppConstants.headerCompanyId: companyId,
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return true;
      }

      final decoded = jsonDecode(response.body);
      final List<dynamic> rawList;
      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        rawList = (decoded['notifications'] ??
                decoded['items'] ??
                decoded['data']) as List<dynamic>? ??
            const <dynamic>[];
      } else {
        rawList = const <dynamic>[];
      }

      final items = rawList
          .whereType<Map<String, dynamic>>()
          .map(AppNotification.fromInboxJson)
          .where((item) => item.id.isNotEmpty && item.isUnread)
          .toList();

      if (items.isEmpty) return true;

      final knownIds =
          (prefs.getStringList(_prefsNotifiedIdsKey) ?? <String>[]).toSet();
      final localService = LocalNotificationService();
      await localService.init(requestPermissions: false);

      bool updated = false;
      for (final item in items) {
        if (knownIds.add(item.id)) {
          await localService.showNotification(item);
          updated = true;
        }
      }

      if (updated) {
        final trimmed = knownIds.toList();
        final capped = trimmed.length > 200
            ? trimmed.sublist(trimmed.length - 200)
            : trimmed;
        await prefs.setStringList(_prefsNotifiedIdsKey, capped);
      }
      return true;
    } catch (error) {
      debugPrint('Background notification sync error: $error');
      return true;
    }
  });
}

class BackgroundNotificationSync {
  BackgroundNotificationSync._();

  static Future<void> initialize({required String apiBaseUrl}) async {
    if (kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsBaseUrlKey, apiBaseUrl);

      await Workmanager().initialize(notificationsCallbackDispatcher);
      await Workmanager().registerPeriodicTask(
        _syncTaskUniqueName,
        _syncTaskName,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingWorkPolicy.keep,
      );
    } catch (error) {
      debugPrint('BackgroundNotificationSync init error: $error');
    }
  }

  static Future<Set<String>> loadNotifiedIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_prefsNotifiedIdsKey) ?? <String>[]).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  static Future<void> saveNotifiedIds(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = ids.toList();
      final capped = list.length > 200 ? list.sublist(list.length - 200) : list;
      await prefs.setStringList(_prefsNotifiedIdsKey, capped);
    } catch (_) {}
  }
}
