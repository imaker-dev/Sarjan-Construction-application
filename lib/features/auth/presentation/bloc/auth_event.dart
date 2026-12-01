import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class CheckAuthStatus extends AuthEvent {
  const CheckAuthStatus();
}

class LoginSubmitted extends AuthEvent {
  final String email;
  final String password;

  const LoginSubmitted({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class MfaOtpSubmitted extends AuthEvent {
  final String code;

  const MfaOtpSubmitted({required this.code});

  @override
  List<Object?> get props => [code];
}

class MfaOtpResent extends AuthEvent {
  const MfaOtpResent();
}

class MfaCancelled extends AuthEvent {
  const MfaCancelled();
}

class AuthSessionCompleted extends AuthEvent {
  final AuthUser user;

  const AuthSessionCompleted(this.user);

  @override
  List<Object?> get props => [user];
}

class SessionExpired extends AuthEvent {
  const SessionExpired();
}

class AccessContextRefreshRequested extends AuthEvent {
  final bool force;

  const AccessContextRefreshRequested({this.force = false});

  @override
  List<Object?> get props => [force];
}

class ForbiddenAccessDetected extends AuthEvent {
  final String? errorCode;
  final String message;

  const ForbiddenAccessDetected({
    this.errorCode,
    required this.message,
  });

  @override
  List<Object?> get props => [errorCode, message];
}

class LogoutSubmitted extends AuthEvent {
  const LogoutSubmitted();
}
