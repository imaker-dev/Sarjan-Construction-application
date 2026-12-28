import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/features/auth/domain/models/auth_models.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';

enum AuthStatus {
  initial,
  loading,
  mfaRequired,
  authenticated,
  unauthenticated,
  failure,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final AuthUser? user;
  final MfaChallenge? mfaChallenge;
  final String? errorMessage;
  final String? infoMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.mfaChallenge,
    this.errorMessage,
    this.infoMessage,
  });

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;
  bool get isLoading => status == AuthStatus.loading;
  bool get isMfaRequired =>
      status == AuthStatus.mfaRequired && mfaChallenge != null;
  bool get isFailure => status == AuthStatus.failure;
  bool get isUnauthenticated => status == AuthStatus.unauthenticated;

  AccessController get access => AccessController(user?.toAccessContext());

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    MfaChallenge? mfaChallenge,
    String? errorMessage,
    String? infoMessage,
    bool clearUser = false,
    bool clearMfa = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      mfaChallenge: clearMfa ? null : (mfaChallenge ?? this.mfaChallenge),
      errorMessage: errorMessage,
      infoMessage: infoMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    user,
    mfaChallenge,
    errorMessage,
    infoMessage,
  ];
}
