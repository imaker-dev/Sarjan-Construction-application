import 'dart:convert';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sarjan_construction/core/config/app_constants.dart';
import 'package:sarjan_construction/core/storage/secure_storage_service.dart';
import 'package:sarjan_construction/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:sarjan_construction/features/auth/domain/models/auth_models.dart';
import 'package:sarjan_construction/features/auth/domain/models/my_document.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorage;
  final SharedPreferences _prefs;

  static const String _keyCachedUser = AppConstants.keyCachedUser;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorageService secureStorage,
    required SharedPreferences prefs,
  }) : _remoteDataSource = remoteDataSource,
       _secureStorage = secureStorage,
       _prefs = prefs;

  Future<AuthUser> _persistSessionAndFetchMe(
    LoginSuccess result, {
    String? companyIdOverride,
  }) async {
    await _secureStorage.saveTokens(
      accessToken: result.accessToken,
      refreshToken: result.refreshToken,
    );

    final effectiveCompanyId =
        (companyIdOverride != null && companyIdOverride.isNotEmpty)
        ? companyIdOverride
        : (result.user.companyId.isNotEmpty ? result.user.companyId : null);
    if (effectiveCompanyId != null && effectiveCompanyId.isNotEmpty) {
      await _secureStorage.saveCompanyId(effectiveCompanyId);
    }

    try {
      final fullUser = await _remoteDataSource.fetchMe(
        companyId: effectiveCompanyId,
      );
      await _prefs.setString(_keyCachedUser, jsonEncode(fullUser.toJson()));
      return fullUser;
    } catch (_) {
      await _prefs.setString(_keyCachedUser, jsonEncode(result.user.toJson()));
      return result.user;
    }
  }

  @override
  Future<AuthAttemptResult> login({
    required String email,
    required String password,
    String? companyIdOverride,
  }) async {
    final result = await _remoteDataSource.login(
      loginId: email,
      password: password,
    );

    switch (result) {
      case LoginMfaRequired(:final challenge):
        return AuthAttemptMfaRequired(challenge);
      case LoginSuccess():
        final user = await _persistSessionAndFetchMe(
          result,
          companyIdOverride: companyIdOverride,
        );
        return AuthAttemptAuthenticated(user);
    }
  }

  @override
  Future<AuthUser> verifyMfaOtp({
    required String mfaToken,
    required String code,
  }) async {
    final result = await _remoteDataSource.verifyMfaOtp(
      mfaToken: mfaToken,
      code: code,
    );
    return _persistSessionAndFetchMe(result);
  }

  @override
  Future<MfaChallenge> resendMfaOtp({required String mfaToken}) {
    return _remoteDataSource.resendMfaOtp(mfaToken: mfaToken);
  }

  @override
  Future<AuthUser> refreshCurrentUser({String? companyId}) async {
    final user = await _remoteDataSource.fetchMe(companyId: companyId);
    await _prefs.setString(_keyCachedUser, jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } catch (_) {
    } finally {
      await clearLocalSession();
    }
  }

  @override
  Future<void> clearLocalSession() async {
    await _secureStorage.clear();
    await _prefs.remove(AppConstants.keyCachedUser);
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    final raw = _prefs.getString(AppConstants.keyCachedUser);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return AuthUser.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _secureStorage.getToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _remoteDataSource.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  @override
  Future<MfaStatus> getMfaStatus() => _remoteDataSource.getMfaStatus();

  @override
  Future<MfaChallenge> setupMfa() => _remoteDataSource.setupMfa();

  @override
  Future<MfaStatus> enableMfa({String? mfaToken, String? code}) =>
      _remoteDataSource.enableMfa(mfaToken: mfaToken, code: code);

  @override
  Future<MfaStatus> disableMfa() => _remoteDataSource.disableMfa();

  @override
  Future<ClaimVerification> verifyClaimToken({required String token}) =>
      _remoteDataSource.verifyClaimToken(token: token);

  @override
  Future<void> acceptClaim({required String token, required String password}) =>
      _remoteDataSource.acceptClaim(token: token, password: password);

  @override
  Future<Map<String, dynamic>> uploadEmployeeDocument({
    required String employeeId,
    required String filePath,
    required String documentType,
    required String title,
    String? documentNumber,
    String? issuingAuthority,
    String? issueDate,
    String? expiryDate,
  }) => _remoteDataSource.uploadEmployeeDocument(
    employeeId: employeeId,
    filePath: filePath,
    documentType: documentType,
    title: title,
    documentNumber: documentNumber,
    issuingAuthority: issuingAuthority,
    issueDate: issueDate,
    expiryDate: expiryDate,
  );

  @override
  Future<MyDocument> uploadMyDocument({
    required String filePath,
    required String documentType,
    String? title,
    String? documentNumber,
    String? issuingAuthority,
    String? issueDate,
    String? expiryDate,
  }) => _remoteDataSource.uploadMyDocument(
    filePath: filePath,
    documentType: documentType,
    title: title,
    documentNumber: documentNumber,
    issuingAuthority: issuingAuthority,
    issueDate: issueDate,
    expiryDate: expiryDate,
  );

  @override
  Future<List<MyDocument>> listMyDocuments({
    String? documentType,
    String? verificationStatus,
  }) => _remoteDataSource.listMyDocuments(
    documentType: documentType,
    verificationStatus: verificationStatus,
  );

  @override
  Future<Uint8List> downloadMyDocument(String docId) =>
      _remoteDataSource.downloadMyDocument(docId);
}
