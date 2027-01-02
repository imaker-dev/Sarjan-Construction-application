import 'dart:convert';
import 'dart:typed_data';
import 'package:sarjan_construction/core/config/app_urls.dart';
import 'package:sarjan_construction/core/network/api_client.dart';
import 'package:sarjan_construction/features/auth/domain/models/auth_models.dart';
import 'package:sarjan_construction/features/auth/domain/models/my_document.dart';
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

  Future<MfaChallenge> resendMfaOtp({required String mfaToken});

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

  Future<void> acceptClaim({required String token, required String password});

  Future<Map<String, dynamic>> uploadEmployeeDocument({
    required String employeeId,
    required String filePath,
    required String documentType,
    required String title,
    String? documentNumber,
    String? issuingAuthority,
    String? issueDate,
    String? expiryDate,
  });

  Future<MyDocument> uploadMyDocument({
    required String filePath,
    required String documentType,
    String? title,
    String? documentNumber,
    String? issuingAuthority,
    String? issueDate,
    String? expiryDate,
  });

  Future<List<MyDocument>> listMyDocuments({
    String? documentType,
    String? verificationStatus,
  });

  Future<Uint8List> downloadMyDocument(String docId);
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
      body: {'loginId': loginId, 'password': password},
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['mfaRequired'] == true) {
      return LoginMfaRequired(MfaChallenge.fromJson(data));
    }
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
      body: {'mfaToken': mfaToken, 'code': code},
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
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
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
      body: {'token': token, 'password': password},
    );
  }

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
  }) async {
    final fields = <String, String>{
      'documentType': documentType,
      'title': title.trim(),
    };
    if (documentNumber != null && documentNumber.trim().isNotEmpty) {
      fields['documentNumber'] = documentNumber.trim();
    }
    if (issuingAuthority != null && issuingAuthority.trim().isNotEmpty) {
      fields['issuingAuthority'] = issuingAuthority.trim();
    }
    if (issueDate != null && issueDate.trim().isNotEmpty) {
      fields['issueDate'] = issueDate.trim();
    }
    if (expiryDate != null && expiryDate.trim().isNotEmpty) {
      fields['expiryDate'] = expiryDate.trim();
    }
    final response = await _apiClient.postMultipart(
      '${AppUrls.employees}/$employeeId/documents/upload',
      fields: fields,
      fileField: 'file',
      filePath: filePath,
    );
    if (response.body.trim().isEmpty) return const {};
    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic> ? decoded : const {};
  }

  @override
  Future<MyDocument> uploadMyDocument({
    required String filePath,
    required String documentType,
    String? title,
    String? documentNumber,
    String? issuingAuthority,
    String? issueDate,
    String? expiryDate,
  }) async {
    final fields = <String, String>{
      'documentType': documentType,
    };
    if (title != null && title.trim().isNotEmpty) {
      fields['title'] = title.trim();
    }
    if (documentNumber != null && documentNumber.trim().isNotEmpty) {
      fields['documentNumber'] = documentNumber.trim();
    }
    if (issuingAuthority != null && issuingAuthority.trim().isNotEmpty) {
      fields['issuingAuthority'] = issuingAuthority.trim();
    }
    if (issueDate != null && issueDate.trim().isNotEmpty) {
      fields['issueDate'] = issueDate.trim();
    }
    if (expiryDate != null && expiryDate.trim().isNotEmpty) {
      fields['expiryDate'] = expiryDate.trim();
    }
    final response = await _apiClient.postMultipart(
      '${AppUrls.myDocuments}/upload',
      fields: fields,
      fileField: 'file',
      filePath: filePath,
    );
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return MyDocument.fromJson(decoded);
    }
    return MyDocument(
      id: '',
      documentType: documentType,
      title: title?.trim() ?? documentType,
    );
  }

  @override
  Future<List<MyDocument>> listMyDocuments({
    String? documentType,
    String? verificationStatus,
  }) async {
    final response = await _apiClient.get(
      AppUrls.myDocuments,
      queryParameters: {
        if (documentType != null && documentType.trim().isNotEmpty)
          'documentType': documentType.trim(),
        if (verificationStatus != null && verificationStatus.trim().isNotEmpty)
          'verificationStatus': verificationStatus.trim(),
      },
    );
    final decoded = jsonDecode(response.body);
    final List<dynamic> list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map<String, dynamic> && decoded['items'] is List) {
      list = decoded['items'] as List;
    } else {
      list = const [];
    }
    return list
        .whereType<Map<String, dynamic>>()
        .map(MyDocument.fromJson)
        .toList();
  }

  @override
  Future<Uint8List> downloadMyDocument(String docId) async {
    final response = await _apiClient.get(
      '${AppUrls.myDocuments}/$docId/download',
    );
    return response.bodyBytes;
  }
}
