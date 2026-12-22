import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';

enum SafetyDocumentsStatus { initial, loading, success, failure }

class SafetyDocumentsState extends Equatable {
  final SafetyDocumentsStatus status;
  final List<SafetyDocument> documents;
  final List<Map<String, String>> sites;
  final RegisterScopeType activeScopeType;
  final String? activeScopeId;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;
  final SafetyRecordCalendarResponse? calendarData;
  final bool isLoadingCalendar;
  final String? calendarError;

  const SafetyDocumentsState({
    this.status = SafetyDocumentsStatus.initial,
    this.documents = const [],
    this.sites = const [],
    this.activeScopeType = RegisterScopeType.site,
    this.activeScopeId,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
    this.calendarData,
    this.isLoadingCalendar = false,
    this.calendarError,
  });

  SafetyDocumentsState copyWith({
    SafetyDocumentsStatus? status,
    List<SafetyDocument>? documents,
    List<Map<String, String>>? sites,
    RegisterScopeType? activeScopeType,
    String? activeScopeId,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    bool clearMessages = false,
    SafetyRecordCalendarResponse? calendarData,
    bool? isLoadingCalendar,
    String? calendarError,
    bool clearCalendarError = false,
  }) {
    return SafetyDocumentsState(
      status: status ?? this.status,
      documents: documents ?? this.documents,
      sites: sites ?? this.sites,
      activeScopeType: activeScopeType ?? this.activeScopeType,
      activeScopeId: activeScopeId ?? this.activeScopeId,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearMessages ? null : (successMessage ?? this.successMessage),
      calendarData: calendarData ?? this.calendarData,
      isLoadingCalendar: isLoadingCalendar ?? this.isLoadingCalendar,
      calendarError:
          clearCalendarError ? null : (calendarError ?? this.calendarError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        documents,
        sites,
        activeScopeType,
        activeScopeId,
        isSubmitting,
        errorMessage,
        successMessage,
        calendarData,
        isLoadingCalendar,
        calendarError,
      ];
}
