import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_document_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';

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

  // Safety Records state
  final List<SafetyRecord> records;
  final List<SafetyRecordType> recordTypes;
  final bool isLoadingRecords;
  final bool isLoadingRecordTypes;
  final bool isSubmittingRecord;
  final String? recordsError;
  final String? recordActionSuccess;
  final String? recordActionError;
  final SafetyRecord? lastSavedRecord;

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
    this.records = const [],
    this.recordTypes = const [],
    this.isLoadingRecords = false,
    this.isLoadingRecordTypes = false,
    this.isSubmittingRecord = false,
    this.recordsError,
    this.recordActionSuccess,
    this.recordActionError,
    this.lastSavedRecord,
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
    List<SafetyRecord>? records,
    List<SafetyRecordType>? recordTypes,
    bool? isLoadingRecords,
    bool? isLoadingRecordTypes,
    bool? isSubmittingRecord,
    String? recordsError,
    bool clearRecordsError = false,
    String? recordActionSuccess,
    String? recordActionError,
    SafetyRecord? lastSavedRecord,
    bool clearRecordAction = false,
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
      records: records ?? this.records,
      recordTypes: recordTypes ?? this.recordTypes,
      isLoadingRecords: isLoadingRecords ?? this.isLoadingRecords,
      isLoadingRecordTypes: isLoadingRecordTypes ?? this.isLoadingRecordTypes,
      isSubmittingRecord: isSubmittingRecord ?? this.isSubmittingRecord,
      recordsError:
          clearRecordsError ? null : (recordsError ?? this.recordsError),
      recordActionSuccess: clearRecordAction
          ? null
          : (recordActionSuccess ?? this.recordActionSuccess),
      recordActionError: clearRecordAction
          ? null
          : (recordActionError ?? this.recordActionError),
      lastSavedRecord:
          clearRecordAction ? null : (lastSavedRecord ?? this.lastSavedRecord),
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
        records,
        recordTypes,
        isLoadingRecords,
        isLoadingRecordTypes,
        isSubmittingRecord,
        recordsError,
        recordActionSuccess,
        recordActionError,
        lastSavedRecord,
      ];
}
