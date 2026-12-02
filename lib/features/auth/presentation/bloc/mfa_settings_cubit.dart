import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/auth/domain/models/auth_models.dart';
import 'package:sarjan_construction/features/auth/domain/repositories/auth_repository.dart';

class MfaSettingsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final bool mfaEnabled;
  final String? mfaType;
  final MfaChallenge? pendingSetupChallenge;
  final String? errorMessage;
  final String? successMessage;

  const MfaSettingsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.mfaEnabled = false,
    this.mfaType,
    this.pendingSetupChallenge,
    this.errorMessage,
    this.successMessage,
  });

  MfaSettingsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    bool? mfaEnabled,
    String? mfaType,
    MfaChallenge? pendingSetupChallenge,
    String? errorMessage,
    String? successMessage,
    bool clearPendingChallenge = false,
    bool clearMfaType = false,
  }) {
    return MfaSettingsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      mfaEnabled: mfaEnabled ?? this.mfaEnabled,
      mfaType: clearMfaType ? null : (mfaType ?? this.mfaType),
      pendingSetupChallenge: clearPendingChallenge
          ? null
          : (pendingSetupChallenge ?? this.pendingSetupChallenge),
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        mfaEnabled,
        mfaType,
        pendingSetupChallenge,
        errorMessage,
        successMessage,
      ];
}

class MfaSettingsCubit extends Cubit<MfaSettingsState> {
  final AuthRepository _authRepository;

  MfaSettingsCubit({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const MfaSettingsState());

  String _formatError(Object e) {
    if (e is UnauthorizedException) return e.message;
    if (e is RateLimitException) return e.message;
    if (e is NetworkException) return e.message;
    if (e is ServerException) return e.message;
    return 'Request failed. Please try again.';
  }

  Future<void> loadStatus() async {
    emit(state.copyWith(isLoading: true));
    try {
      final status = await _authRepository.getMfaStatus();
      emit(state.copyWith(
        isLoading: false,
        mfaEnabled: status.mfaEnabled,
        mfaType: status.mfaType,
        clearMfaType: status.mfaType == null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<MfaChallenge?> initiateSetup() async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final challenge = await _authRepository.setupMfa();
      emit(state.copyWith(
        isSubmitting: false,
        pendingSetupChallenge: challenge,
      ));
      return challenge;
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
      return null;
    }
  }

  Future<bool> confirmEnable({required String code}) async {
    final challenge = state.pendingSetupChallenge;
    if (challenge == null) return false;

    emit(state.copyWith(isSubmitting: true));
    try {
      final status = await _authRepository.enableMfa(
        mfaToken: challenge.mfaToken,
        code: code,
      );
      emit(state.copyWith(
        isSubmitting: false,
        mfaEnabled: status.mfaEnabled,
        mfaType: status.mfaType,
        clearPendingChallenge: true,
        successMessage: 'Two-factor authentication enabled successfully.',
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
      return false;
    }
  }

  Future<void> disableMfa() async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final status = await _authRepository.disableMfa();
      emit(state.copyWith(
        isSubmitting: false,
        mfaEnabled: status.mfaEnabled,
        clearMfaType: true,
        clearPendingChallenge: true,
        successMessage: 'Two-factor authentication disabled.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final message = await _authRepository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: message,
      ));
      return null;
    } catch (e) {
      final err = _formatError(e);
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: err,
      ));
      return err;
    }
  }
}
