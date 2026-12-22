import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_event.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';

class SafetyDocumentsBloc
    extends Bloc<SafetyDocumentsEvent, SafetyDocumentsState> {
  final SafetyDocumentsRepository _repository;

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  bool _isValidUuid(String value) => _uuidRegex.hasMatch(value.trim());

  SafetyDocumentsBloc({SafetyDocumentsRepository? repository})
      : _repository = repository ??
            ServiceLocator.instance.get<SafetyDocumentsRepository>(),
        super(const SafetyDocumentsState()) {
    on<LoadRegisterDocumentsEvent>(_onLoad);
    on<UploadRegisterDocumentEvent>(_onUpload);
    on<LinkRegisterDocumentEvent>(_onLink);
    on<UpdateRegisterDocumentEvent>(_onUpdate);
    on<ClearSafetyDocumentMessagesEvent>(_onClearMessages);
    on<LoadSafetyRecordsCalendarEvent>(_onLoadCalendar);
  }

  String _formatError(Object e) {
    if (e is ForbiddenException) return e.message;
    if (e is UnauthorizedException) return e.message;
    if (e is ServerException) return e.message;
    if (e is NetworkException) return e.message;
    return e.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _onLoad(
    LoadRegisterDocumentsEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    emit(state.copyWith(
      status: SafetyDocumentsStatus.loading,
      activeScopeType: event.scopeType,
      clearMessages: true,
    ));
    try {
      var sites = state.sites;
      if (sites.isEmpty) {
        try {
          sites = await _repository.listSites();
        } catch (_) {}
      }

      var scopeId = (event.scopeId ?? state.activeScopeId ?? '').trim();
      if (!_isValidUuid(scopeId)) scopeId = '';

      if (scopeId.isEmpty && sites.isNotEmpty) {
        for (final s in sites) {
          final candidate = event.scopeType == RegisterScopeType.project
              ? (s['projectId'] ?? '')
              : (s['id'] ?? '');
          if (_isValidUuid(candidate)) {
            scopeId = candidate;
            break;
          }
        }
      }

      if (scopeId.isEmpty) {
        emit(state.copyWith(
          status: SafetyDocumentsStatus.success,
          sites: sites,
          documents: const [],
        ));
        return;
      }

      final docs = await _repository.listRegisterDocuments(
        scopeType: event.scopeType,
        scopeId: scopeId,
      );
      emit(state.copyWith(
        status: SafetyDocumentsStatus.success,
        sites: sites,
        activeScopeType: event.scopeType,
        activeScopeId: scopeId,
        documents: docs,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SafetyDocumentsStatus.failure,
        errorMessage: 'Failed to load documents: ${_formatError(e)}',
      ));
    }
  }

  Future<void> _onUpload(
    UploadRegisterDocumentEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    if (!_isValidUuid(event.scopeId)) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Invalid site or project ID.',
      ));
      return;
    }
    emit(state.copyWith(isSubmitting: true, clearMessages: true));
    try {
      final created = await _repository.uploadRegisterDocument(
        scopeType: event.scopeType,
        scopeId: event.scopeId,
        filePath: event.filePath,
        title: event.title,
        documentType: event.documentType,
        documentNumber: event.documentNumber,
        discipline: event.discipline,
        revision: event.revision,
        issueDate: event.issueDate,
        linkStatus: event.linkStatus,
      );
      emit(state.copyWith(
        isSubmitting: false,
        status: SafetyDocumentsStatus.success,
        documents: [created, ...state.documents],
        successMessage: 'Document uploaded and registered.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Upload failed: ${_formatError(e)}',
      ));
    }
  }

  Future<void> _onLink(
    LinkRegisterDocumentEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    if (!_isValidUuid(event.scopeId) || !_isValidUuid(event.documentId)) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Please provide valid UUIDs for scope and document.',
      ));
      return;
    }
    emit(state.copyWith(isSubmitting: true, clearMessages: true));
    try {
      final linked = await _repository.linkRegisterDocument(
        scopeType: event.scopeType,
        scopeId: event.scopeId,
        documentId: event.documentId,
        documentType: event.documentType,
        title: event.title,
        documentNumber: event.documentNumber,
        discipline: event.discipline,
        revision: event.revision,
        issueDate: event.issueDate,
        linkStatus: event.linkStatus,
      );
      emit(state.copyWith(
        isSubmitting: false,
        status: SafetyDocumentsStatus.success,
        documents: [linked, ...state.documents],
        successMessage: 'Document linked to register.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Link failed: ${_formatError(e)}',
      ));
    }
  }

  Future<void> _onUpdate(
    UpdateRegisterDocumentEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearMessages: true));
    try {
      final updated = await _repository.updateRegisterDocument(
        scopeType: event.scopeType,
        scopeId: event.scopeId,
        linkId: event.linkId,
        payload: event.payload,
      );
      final updatedList = state.documents
          .map((d) => d.id == updated.id ? updated : d)
          .toList();
      emit(state.copyWith(
        isSubmitting: false,
        status: SafetyDocumentsStatus.success,
        documents: updatedList,
        successMessage: 'Register metadata updated.',
      ));
    } catch (e) {
      if (e is ServerException && e.statusCode == 409) {
        add(LoadRegisterDocumentsEvent(
          scopeType: event.scopeType,
          scopeId: event.scopeId,
        ));
        emit(state.copyWith(
          isSubmitting: false,
          errorMessage:
              'Document was updated by someone else. Reloaded latest version — please try again.',
        ));
        return;
      }
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Update failed: ${_formatError(e)}',
      ));
    }
  }

  void _onClearMessages(
    ClearSafetyDocumentMessagesEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) {
    emit(state.copyWith(clearMessages: true));
  }

  Future<void> _onLoadCalendar(
    LoadSafetyRecordsCalendarEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    if (!_isValidUuid(event.siteId)) {
      emit(state.copyWith(
        isLoadingCalendar: false,
        calendarError: 'Invalid site ID.',
      ));
      return;
    }
    emit(state.copyWith(
      isLoadingCalendar: true,
      clearCalendarError: true,
    ));
    try {
      final result = await _repository.getSafetyRecordsCalendar(
        siteId: event.siteId,
        month: event.month,
        recordTypeId: event.recordTypeId,
        employeeId: event.employeeId,
        search: event.search,
        cursor: event.cursor,
        limit: event.limit,
      );
      emit(state.copyWith(
        isLoadingCalendar: false,
        calendarData: result,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingCalendar: false,
        calendarError: 'Failed to load upload calendar: ${_formatError(e)}',
      ));
    }
  }
}
