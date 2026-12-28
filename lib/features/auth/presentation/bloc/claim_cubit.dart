import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/auth/domain/models/auth_models.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';

enum ClaimStep {
  enterToken,
  verifying,
  readyToSetPassword,
  submitting,
  claimedAndAuthenticated,
  claimedMfaRequired,
  invalidOrExpired,
}

class ClaimState extends Equatable {
  final ClaimStep step;
  final String token;
  final ClaimVerification? verification;
  final AuthUser? authenticatedUser;
  final MfaChallenge? mfaChallenge;
  final String? errorMessage;

  const ClaimState({
    this.step = ClaimStep.enterToken,
    this.token = '',
    this.verification,
    this.authenticatedUser,
    this.mfaChallenge,
    this.errorMessage,
  });

  ClaimState copyWith({
    ClaimStep? step,
    String? token,
    ClaimVerification? verification,
    AuthUser? authenticatedUser,
    MfaChallenge? mfaChallenge,
    String? errorMessage,
    bool clearToken = false,
  }) {
    return ClaimState(
      step: step ?? this.step,
      token: clearToken ? '' : (token ?? this.token),
      verification: verification ?? this.verification,
      authenticatedUser: authenticatedUser ?? this.authenticatedUser,
      mfaChallenge: mfaChallenge ?? this.mfaChallenge,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    step,
    token,
    verification,
    authenticatedUser,
    mfaChallenge,
    errorMessage,
  ];
}

class ClaimCubit extends Cubit<ClaimState> {
  final AuthRepository _authRepository;

  ClaimCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const ClaimState());

  Future<void> verifyToken(String rawToken) async {
    final trimmed = rawToken.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(errorMessage: 'Please enter your invitation code.'));
      return;
    }

    emit(state.copyWith(step: ClaimStep.verifying, token: trimmed));

    try {
      final verification = await _authRepository.verifyClaimToken(
        token: trimmed,
      );
      if (!verification.valid) {
        emit(
          state.copyWith(
            step: ClaimStep.invalidOrExpired,
            errorMessage:
                'This invitation link is invalid or expired. Please contact your manager to resend the invite.',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          step: ClaimStep.readyToSetPassword,
          verification: verification,
        ),
      );
    } on UnauthorizedException {
      emit(
        state.copyWith(
          step: ClaimStep.invalidOrExpired,
          errorMessage:
              'This invitation link is invalid or expired. Please contact your manager to resend the invite.',
        ),
      );
    } on RateLimitException catch (e) {
      emit(
        state.copyWith(
          step: ClaimStep.invalidOrExpired,
          errorMessage: e.message,
        ),
      );
    } on NetworkException catch (e) {
      emit(state.copyWith(step: ClaimStep.enterToken, errorMessage: e.message));
    } on ServerException catch (e) {
      emit(
        state.copyWith(
          step: ClaimStep.invalidOrExpired,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          step: ClaimStep.invalidOrExpired,
          errorMessage:
              'Could not verify invitation. Please check the code and try again.',
        ),
      );
    }
  }

  Future<void> acceptAndSignIn({required String password}) async {
    final verification = state.verification;
    if (verification == null || state.token.isEmpty) return;

    emit(state.copyWith(step: ClaimStep.submitting));

    try {
      await _authRepository.acceptClaim(token: state.token, password: password);

      final loginResult = await _authRepository.login(
        email: verification.adminLoginId,
        password: password,
        companyIdOverride: verification.companyId,
      );

      switch (loginResult) {
        case AuthAttemptAuthenticated(:final user):
          emit(
            state.copyWith(
              step: ClaimStep.claimedAndAuthenticated,
              authenticatedUser: user,
              clearToken: true,
            ),
          );
        case AuthAttemptMfaRequired(:final challenge):
          emit(
            state.copyWith(
              step: ClaimStep.claimedMfaRequired,
              mfaChallenge: challenge,
              clearToken: true,
            ),
          );
      }
    } on UnauthorizedException {
      emit(
        state.copyWith(
          step: ClaimStep.invalidOrExpired,
          errorMessage:
              'This invitation link is invalid or expired. Please contact your manager to resend the invite.',
        ),
      );
    } on RateLimitException catch (e) {
      emit(
        state.copyWith(
          step: ClaimStep.readyToSetPassword,
          errorMessage: e.message,
        ),
      );
    } on NetworkException catch (e) {
      emit(
        state.copyWith(
          step: ClaimStep.readyToSetPassword,
          errorMessage: e.message,
        ),
      );
    } on ServerException catch (e) {
      emit(
        state.copyWith(
          step: ClaimStep.readyToSetPassword,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          step: ClaimStep.readyToSetPassword,
          errorMessage: 'Failed to activate account. Please try again.',
        ),
      );
    }
  }

  void resetToManualEntry() {
    emit(const ClaimState(step: ClaimStep.enterToken));
  }
}
