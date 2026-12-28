import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_event.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final Duration _refreshThrottle;
  DateTime? _lastAccessRefreshAt;

  AuthBloc({
    required AuthRepository authRepository,
    Duration refreshThrottle = const Duration(seconds: 30),
  }) : _authRepository = authRepository,
       _refreshThrottle = refreshThrottle,
       super(const AuthState()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<MfaOtpSubmitted>(_onMfaOtpSubmitted);
    on<MfaOtpResent>(_onMfaOtpResent);
    on<MfaCancelled>(_onMfaCancelled);
    on<AuthSessionCompleted>(_onAuthSessionCompleted);
    on<AccessContextRefreshRequested>(_onAccessContextRefreshRequested);
    on<ForbiddenAccessDetected>(_onForbiddenAccessDetected);
    on<SessionExpired>(_onSessionExpired);
    on<LogoutSubmitted>(_onLogoutSubmitted);
  }

  String _formatError(Object e) {
    if (e is ForbiddenException) return e.message;
    if (e is UnauthorizedException) return e.message;
    if (e is RateLimitException) return e.message;
    if (e is NetworkException) return e.message;
    if (e is ServerException) return e.message;
    return 'Something went wrong. Please try again.';
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    final isAuth = await _authRepository.isAuthenticated();
    if (isAuth) {
      final cachedUser = await _authRepository.getCurrentUser();
      if (cachedUser != null) {
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            user: cachedUser,
            clearMfa: true,
          ),
        );
        try {
          final freshUser = await _authRepository.refreshCurrentUser();
          emit(
            state.copyWith(status: AuthStatus.authenticated, user: freshUser),
          );
        } catch (_) {}
        return;
      }
    }
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        clearMfa: true,
      ),
    );
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMfa: true));
    try {
      final result = await _authRepository.login(
        email: event.email,
        password: event.password,
      );
      switch (result) {
        case AuthAttemptAuthenticated(:final user):
          emit(
            state.copyWith(
              status: AuthStatus.authenticated,
              user: user,
              clearMfa: true,
            ),
          );
        case AuthAttemptMfaRequired(:final challenge):
          emit(
            state.copyWith(
              status: AuthStatus.mfaRequired,
              mfaChallenge: challenge,
            ),
          );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: _formatError(e),
        ),
      );
    }
  }

  Future<void> _onMfaOtpSubmitted(
    MfaOtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final challenge = state.mfaChallenge;
    if (challenge == null) {
      emit(state.copyWith(status: AuthStatus.unauthenticated, clearMfa: true));
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await _authRepository.verifyMfaOtp(
        mfaToken: challenge.mfaToken,
        code: event.code,
      );
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.mfaRequired,
          mfaChallenge: challenge,
          errorMessage: _formatError(e),
        ),
      );
    }
  }

  Future<void> _onMfaOtpResent(
    MfaOtpResent event,
    Emitter<AuthState> emit,
  ) async {
    final challenge = state.mfaChallenge;
    if (challenge == null) return;

    try {
      final updatedChallenge = await _authRepository.resendMfaOtp(
        mfaToken: challenge.mfaToken,
      );
      emit(
        state.copyWith(
          status: AuthStatus.mfaRequired,
          mfaChallenge: updatedChallenge,
          infoMessage:
              'A new verification code was sent to ${updatedChallenge.maskedEmail}.',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.mfaRequired,
          mfaChallenge: challenge,
          errorMessage: _formatError(e),
        ),
      );
    }
  }

  void _onMfaCancelled(MfaCancelled event, Emitter<AuthState> emit) {
    emit(state.copyWith(status: AuthStatus.unauthenticated, clearMfa: true));
  }

  void _onAuthSessionCompleted(
    AuthSessionCompleted event,
    Emitter<AuthState> emit,
  ) {
    _lastAccessRefreshAt = DateTime.now();
    emit(
      state.copyWith(
        status: AuthStatus.authenticated,
        user: event.user,
        clearMfa: true,
      ),
    );
  }

  Future<void> _onAccessContextRefreshRequested(
    AccessContextRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!state.isAuthenticated) return;

    final now = DateTime.now();
    if (!event.force &&
        _lastAccessRefreshAt != null &&
        now.difference(_lastAccessRefreshAt!) < _refreshThrottle) {
      return;
    }

    try {
      final freshUser = await _authRepository.refreshCurrentUser();
      _lastAccessRefreshAt = DateTime.now();
      emit(state.copyWith(status: AuthStatus.authenticated, user: freshUser));
    } catch (_) {}
  }

  Future<void> _onForbiddenAccessDetected(
    ForbiddenAccessDetected event,
    Emitter<AuthState> emit,
  ) async {
    if (!state.isAuthenticated) return;

    try {
      final freshUser = await _authRepository.refreshCurrentUser();
      _lastAccessRefreshAt = DateTime.now();
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: freshUser,
          errorMessage: event.message,
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: event.message));
    }
  }

  Future<void> _onSessionExpired(
    SessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.clearLocalSession();
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        clearMfa: true,
        errorMessage: 'Your session expired. Please sign in again.',
      ),
    );
  }

  Future<void> _onLogoutSubmitted(
    LogoutSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    await _authRepository.logout();
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        clearMfa: true,
      ),
    );
  }
}
