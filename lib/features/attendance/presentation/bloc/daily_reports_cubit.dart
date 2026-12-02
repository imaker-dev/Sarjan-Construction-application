import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';

class DailyReportsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<DailySiteReport> reports;
  final String? errorMessage;
  final String? successMessage;

  const DailyReportsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.reports = const [],
    this.errorMessage,
    this.successMessage,
  });

  DailyReportsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<DailySiteReport>? reports,
    String? errorMessage,
    String? successMessage,
  }) {
    return DailyReportsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      reports: reports ?? this.reports,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        reports,
        errorMessage,
        successMessage,
      ];
}

class DailyReportsCubit extends Cubit<DailyReportsState> {
  final AttendanceRepository _repository;

  DailyReportsCubit({required AttendanceRepository repository})
      : _repository = repository,
        super(const DailyReportsState());

  String _formatError(Object e) {
    if (e is ForbiddenException) return e.message;
    if (e is UnauthorizedException) return e.message;
    if (e is NetworkException) return e.message;
    if (e is ServerException) return e.message;
    return 'Request failed. Please try again.';
  }

  Future<void> loadReports({String? siteId, String? status}) async {
    emit(state.copyWith(isLoading: true));
    try {
      final list = await _repository.getDailyReports(
        siteId: siteId,
        status: status,
      );
      emit(state.copyWith(isLoading: false, reports: list));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> calculateReport({
    required String siteId,
    required String businessDate,
  }) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final report = await _repository.calculateDailyReport(
        siteId: siteId,
        businessDate: businessDate,
      );
      final exists = state.reports.any((r) => r.id == report.id);
      final updated = exists
          ? state.reports.map((r) => r.id == report.id ? report : r).toList()
          : [report, ...state.reports];
      emit(state.copyWith(
        isSubmitting: false,
        reports: updated,
        successMessage: 'Daily report calculated.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> _replaceAfterAction(
    Future<DailySiteReport> Function() action,
    String successMsg,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      final updated = await action();
      final list = state.reports
          .map((r) => r.id == updated.id ? updated : r)
          .toList();
      emit(state.copyWith(
        isSubmitting: false,
        reports: list,
        successMessage: successMsg,
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: _formatError(e),
      ));
    }
  }

  Future<void> updateDraft({
    required String reportId,
    String? weather,
    String? workProgressNotes,
    String? siteObstaclesRemarks,
    required int version,
  }) =>
      _replaceAfterAction(
        () => _repository.updateDailyReportDraft(
          reportId: reportId,
          weather: weather,
          workProgressNotes: workProgressNotes,
          siteObstaclesRemarks: siteObstaclesRemarks,
          version: version,
        ),
        'Draft updated.',
      );

  Future<void> submitReport(String reportId) => _replaceAfterAction(
        () => _repository.submitDailyReport(reportId),
        'Daily report submitted.',
      );

  Future<void> approveReport(String reportId) => _replaceAfterAction(
        () => _repository.approveDailyReport(reportId),
        'Daily report approved.',
      );

  Future<void> rejectReport(String reportId, String reason) =>
      _replaceAfterAction(
        () => _repository.rejectDailyReport(reportId, reason),
        'Daily report rejected.',
      );

  Future<void> lockReport(String reportId, {String? reason}) =>
      _replaceAfterAction(
        () => _repository.lockDailyReport(reportId, reason: reason),
        'Daily report locked.',
      );
}
