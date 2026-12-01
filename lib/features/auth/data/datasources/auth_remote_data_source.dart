import 'dart:convert';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';

abstract class AuthRemoteDataSource {
  Future<({AuthUser user, String token, String refreshToken})> login({
    required String email,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  ApiClient get apiClient => _apiClient;

  @override
  Future<({AuthUser user, String token, String refreshToken})> login({
    required String email,
    required String password,
  }) async {

    final response = await _apiClient.post(
      AppUrls.login,
      body: {
        'loginId': email.trim(),
        'password': password,
      },
      isAuthEndpoint: true,
    );

    final dynamic decoded = jsonDecode(response.body);
    final Map<String, dynamic> data = decoded is Map<String, dynamic> ? decoded : {};
    final Map<String, dynamic> innerData = (data['data'] is Map<String, dynamic>)
        ? data['data'] as Map<String, dynamic>
        : {};

    final token = (data['accessToken'] ??
            data['token'] ??
            data['access_token'] ??
            innerData['accessToken'] ??
            innerData['token'] ??
            innerData['access_token'] ??
            '')
        .toString();

    final refreshToken = (data['refreshToken'] ??
            data['refresh_token'] ??
            innerData['refreshToken'] ??
            innerData['refresh_token'] ??
            '')
        .toString();

    final jwtClaims = _decodeJwt(token);

    Map<String, dynamic> profileData = {};
    if (token.isNotEmpty) {
      try {
        final profileUri = _apiClient.resolveUri(AppUrls.userProfile);
        final profileRes = await _apiClient.client.get(
          profileUri,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
            if (jwtClaims['companyId'] != null)
              'x-company-id': jwtClaims['companyId'].toString(),
          },
        );
        if (profileRes.statusCode == 200) {
          final body = jsonDecode(profileRes.body);
          if (body is Map<String, dynamic>) {
            profileData = body['data'] is Map<String, dynamic>
                ? body['data'] as Map<String, dynamic>
                : body;
          }
        }
      } catch (_) {

      }
    }

    final merged = <String, dynamic>{
      'loginId': email.trim(),
      ...jwtClaims,
      ...innerData,
      ...profileData,
      if (data['user'] is Map<String, dynamic>)
        ...(data['user'] as Map<String, dynamic>),
      if (innerData['user'] is Map<String, dynamic>)
        ...(innerData['user'] as Map<String, dynamic>),
      if (data['userInfo'] is Map<String, dynamic>)
        ...(data['userInfo'] as Map<String, dynamic>),
      if (innerData['userInfo'] is Map<String, dynamic>)
        ...(innerData['userInfo'] as Map<String, dynamic>),
      if (data['companyId'] != null) 'companyId': data['companyId'],
      ...data,
    };

    final user = AuthUser.fromJson(merged);

    return (
      user: user,
      token: token,
      refreshToken: refreshToken,
    );
  }

  Map<String, dynamic> _decodeJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return const {};
      final normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return const {};
  }
}
