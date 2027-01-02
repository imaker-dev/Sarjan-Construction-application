import 'dart:typed_data';
import 'package:sarjan_construction/features/auth/domain/models/auth_models.dart';
import 'package:sarjan_construction/features/auth/domain/models/my_document.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';

sealed class AuthAttemptResult {
  const AuthAttemptResult();
}

final class AuthAttemptAuthenticated extends AuthAttemptResult {
  final AuthUser user;
  const AuthAttemptAuthenticated(this.user);
}

final class AuthAttemptMfaRequired extends AuthAttemptResult {
  final MfaChallenge challenge;
  const AuthAttemptMfaRequired(this.challenge);
}

abstract class AuthRepository {
  Future<AuthAttemptResult> login({
    required String email,
    required String password,
    String? companyIdOverride,
  });

  Future<AuthUser> verifyMfaOtp({
    required String mfaToken,
    required String code,
  });

  Future<MfaChallenge> resendMfaOtp({required String mfaToken});

  Future<AuthUser> refreshCurrentUser({String? companyId});

  Future<void> logout();

  Future<void> clearLocalSession();

  Future<AuthUser?> getCurrentUser();

  Future<bool> isAuthenticated();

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
