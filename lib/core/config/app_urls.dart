import 'package:sarjan_construction/core/config/app_flavor.dart';

class AppUrls {
  AppUrls._();

  static const String devBaseUrl = 'https://pete-sufficiently-routing-teenage.trycloudflare.com/api/v1';

  static const String stagingBaseUrl = ' https://pete-sufficiently-routing-teenage.trycloudflare.com/api/v1';

  static const String prodBaseUrl = 'https://pete-sufficiently-routing-teenage.trycloudflare.com/api/v1';

  static String get baseUrl {
    switch (AppConfig.instance.flavor) {
      case Flavor.dev:
        return devBaseUrl;
      case Flavor.staging:
        return stagingBaseUrl;
      case Flavor.prod:
        return prodBaseUrl;
    }
  }

  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String userProfile = '/auth/me';

  static const String privacyPolicy = 'https://sarjanconstruction.com/privacy';
  static const String termsOfService = 'https://sarjanconstruction.com/terms';
  static const String supportHelpdesk = 'https://sarjanconstruction.com/support';
}
