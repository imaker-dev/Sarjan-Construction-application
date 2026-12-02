import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sarjan_construction/core/config/app_constants.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              mOptions: MacOsOptions(useDataProtectionKeyChain: false),
            );

  Future<void> saveToken(String token) =>
      _storage.write(key: AppConstants.keyAccessToken, value: token);

  Future<String?> getToken() =>
      _storage.read(key: AppConstants.keyAccessToken);

  Future<void> saveRefreshToken(String refreshToken) =>
      _storage.write(key: AppConstants.keyRefreshToken, value: refreshToken);

  Future<String?> getRefreshToken() =>
      _storage.read(key: AppConstants.keyRefreshToken);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      saveToken(accessToken),
      saveRefreshToken(refreshToken),
    ]);
  }

  Future<void> saveCompanyId(String companyId) =>
      _storage.write(key: AppConstants.keyCompanyId, value: companyId);

  Future<String?> getCompanyId() =>
      _storage.read(key: AppConstants.keyCompanyId);

  Future<void> clear() => _storage.deleteAll();
}
