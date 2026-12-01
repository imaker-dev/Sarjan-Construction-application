import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';

class MfaChallenge extends Equatable {
  final String mfaToken;
  final String mfaType;
  final String maskedEmail;
  final int expiresInSeconds;

  const MfaChallenge({
    required this.mfaToken,
    required this.mfaType,
    required this.maskedEmail,
    required this.expiresInSeconds,
  });

  factory MfaChallenge.fromJson(Map<String, dynamic> json) {
    return MfaChallenge(
      mfaToken: json['mfaToken']?.toString() ?? '',
      mfaType: json['mfaType']?.toString() ?? 'EMAIL_OTP',
      maskedEmail: json['maskedEmail']?.toString() ?? '',
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 300,
    );
  }

  @override
  List<Object?> get props => [mfaToken, mfaType, maskedEmail, expiresInSeconds];
}

sealed class LoginResult {
  const LoginResult();
}

final class LoginSuccess extends LoginResult {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final AuthUser user;

  const LoginSuccess({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  factory LoginSuccess.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>? ?? const {};
    return LoginSuccess(
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 900,
      user: AuthUser.fromJson(userJson),
    );
  }
}

final class LoginMfaRequired extends LoginResult {
  final MfaChallenge challenge;

  const LoginMfaRequired(this.challenge);
}

class MfaStatus extends Equatable {
  final bool mfaEnabled;
  final String? mfaType;

  const MfaStatus({
    required this.mfaEnabled,
    this.mfaType,
  });

  factory MfaStatus.fromJson(Map<String, dynamic> json) {
    return MfaStatus(
      mfaEnabled: json['mfaEnabled'] as bool? ?? false,
      mfaType: json['mfaType']?.toString(),
    );
  }

  @override
  List<Object?> get props => [mfaEnabled, mfaType];
}

class ClaimVerification extends Equatable {
  final bool valid;
  final String companyId;
  final String companyCode;
  final String companyName;
  final String adminLoginId;
  final String adminDisplayName;
  final DateTime? expiresAt;

  const ClaimVerification({
    required this.valid,
    required this.companyId,
    required this.companyCode,
    required this.companyName,
    required this.adminLoginId,
    required this.adminDisplayName,
    this.expiresAt,
  });

  factory ClaimVerification.fromJson(Map<String, dynamic> json) {
    return ClaimVerification(
      valid: json['valid'] as bool? ?? false,
      companyId: json['companyId']?.toString() ?? '',
      companyCode: json['companyCode']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? '',
      adminLoginId: json['adminLoginId']?.toString() ?? '',
      adminDisplayName: json['adminDisplayName']?.toString() ?? '',
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [
        valid,
        companyId,
        companyCode,
        companyName,
        adminLoginId,
        adminDisplayName,
        expiresAt,
      ];
}
