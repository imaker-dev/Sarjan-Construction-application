import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/auth/domain/models/auth_models.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResult> login({
    required String loginId,
    required String password,
  });

  Future<LoginSuccess> verifyMfaOtp({
    required String mfaToken,
    required String code,
  });

  Future<MfaChallenge> resendMfaOtp({
    required String mfaToken,
  });

  Future<AuthUser> fetchMe({String? companyId});

  Future<void> logout();

  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<MfaStatus> getMfaStatus();

  Future<MfaChallenge> setupMfa();

  Future<MfaStatus> enableMfa({String? mfaToken, String? code});

  Future<MfaStatus> disableMfa();

  Future<ClaimVerification> verifyClaimToken({required String token});

  Future<void> acceptClaim({
    required String token,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<LoginResult> login({
    required String loginId,
    required String password,
  }) async {
    final response = await _apiClient.post(
      AppUrls.login,
      skipAuth: true,
      body: {
        'loginId': loginId,
        'password': password,
      },
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['mfaRequired'] == true) {
      return LoginMfaRequired(MfaChallenge.fromJson(data));
    }
    debugPrint("Login Response: ${data.toString()}",wrapWidth: 1024);
    return LoginSuccess.fromJson(data);
  }

  @override
  Future<LoginSuccess> verifyMfaOtp({
    required String mfaToken,
    required String code,
  }) async {
    final response = await _apiClient.post(
      AppUrls.mfaVerify,
      skipAuth: true,
      body: {
        'mfaToken': mfaToken,
        'code': code,
      },
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return LoginSuccess.fromJson(data);
  }

  @override
  Future<MfaChallenge> resendMfaOtp({required String mfaToken}) async {
    final response = await _apiClient.post(
      AppUrls.mfaSendOtp,
      skipAuth: true,
      body: {'mfaToken': mfaToken},
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return MfaChallenge.fromJson(data);
  }

  @override
  Future<AuthUser> fetchMe({String? companyId}) async {
    final response = await _apiClient.get(
      AppUrls.userProfile,
      companyIdOverride: companyId,
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    debugPrint("User Response: $data", wrapWidth: 1024);
    return AuthUser.fromJson(data);
  }

  @override
  Future<void> logout() async {
    await _apiClient.post(AppUrls.logout, body: const {});
  }

  @override
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _apiClient.post(
      AppUrls.changePassword,
      body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['message']?.toString() ?? 'Password changed successfully';
  }

  @override
  Future<MfaStatus> getMfaStatus() async {
    final response = await _apiClient.get(AppUrls.mfaStatus);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return MfaStatus.fromJson(data);
  }

  @override
  Future<MfaChallenge> setupMfa() async {
    final response = await _apiClient.post(AppUrls.mfaSetup, body: const {});
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return MfaChallenge.fromJson(data);
  }

  @override
  Future<MfaStatus> enableMfa({String? mfaToken, String? code}) async {
    final body = (mfaToken != null && code != null)
        ? {'mfaToken': mfaToken, 'code': code}
        : const <String, dynamic>{};
    final response = await _apiClient.post(AppUrls.mfaEnable, body: body);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return MfaStatus.fromJson(data);
  }

  @override
  Future<MfaStatus> disableMfa() async {
    final response = await _apiClient.post(AppUrls.mfaDisable, body: const {});
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return MfaStatus.fromJson(data);
  }

  @override
  Future<ClaimVerification> verifyClaimToken({required String token}) async {
    final response = await _apiClient.get(
      AppUrls.claimVerify,
      skipAuth: true,
      queryParameters: {'token': token},
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return ClaimVerification.fromJson(data);
  }

  @override
  Future<void> acceptClaim({
    required String token,
    required String password,
  }) async {
    await _apiClient.post(
      AppUrls.claimAccept,
      skipAuth: true,
      body: {
        'token': token,
        'password': password,
      },
    );
  }
}
