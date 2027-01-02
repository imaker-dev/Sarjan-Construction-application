import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/errors/exceptions.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_event.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';

class SafetyDocumentsBloc
    extends Bloc<SafetyDocumentsEvent, SafetyDocumentsState> {
  final SafetyDocumentsRepository _repository;
  int _recordsRequestSeq = 0;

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
    on<LoadSafetyRecordsEvent>(_onLoadRecords);
    on<LoadSubmittableRecordTypesEvent>(_onLoadRecordTypes);
    on<CreateSafetyRecordEvent>(_onCreateRecord);
    on<UpdateSafetyRecordEvent>(_onUpdateRecord);
    on<SubmitSafetyRecordEvent>(_onSubmitRecord);
    on<AttachSafetyRecordDocumentsEvent>(_onAttachRecordDocuments);
    on<ClearSafetyRecordActionEvent>(_onClearRecordAction);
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

  SafetyRecord _enrichRecordType(
    SafetyRecord record,
    List<SafetyRecordType> types,
  ) {
    if ((record.recordTypeName ?? '').isNotEmpty) return record;
    for (final t in types) {
      if (t.id == record.recordTypeId ||
          (record.recordTypeKey != null && t.key == record.recordTypeKey)) {
        return record.copyWith(
          recordTypeName: t.name,
          recordTypeKey: t.key,
        );
      }
    }
    return record;
  }

  Future<void> _onLoadRecords(
    LoadSafetyRecordsEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    emit(state.copyWith(
      isLoadingRecords: !event.silent,
      clearRecordsError: true,
    ));
    try {
      var sites = state.sites;
      if (sites.isEmpty) {
        try {
          sites = await _repository.listSites();
        } catch (_) {}
      }

      var siteId = (event.siteId ?? state.activeScopeId ?? '').trim();
      if (!_isValidUuid(siteId)) siteId = '';

      if (siteId.isEmpty && sites.isNotEmpty) {
        for (final s in sites) {
          final candidate = s['id'] ?? '';
          if (_isValidUuid(candidate)) {
            siteId = candidate;
            break;
          }
        }
      }

      if (siteId.isEmpty) {
        emit(state.copyWith(
          isLoadingRecords: false,
          sites: sites,
          records: const [],
        ));
        return;
      }

      var recordTypes = state.recordTypes;
      final siteChanged = state.activeScopeId != siteId;
      if (recordTypes.isEmpty || siteChanged) {
        try {
          recordTypes = await _repository.listSubmittableRecordTypes(
            siteId: siteId,
          );
        } catch (_) {}
      }

      final result = await _repository.listSafetyRecords(
        siteId: siteId,
        status: event.status,
        workDateFrom: event.workDateFrom,
        workDateTo: event.workDateTo,
        limit: 100,
      );

      final enriched = result.items
          .map((r) => _enrichRecordType(r, recordTypes))
          .toList();

      final seq = ++_recordsRequestSeq;
      emit(state.copyWith(
        isLoadingRecords: false,
        sites: sites,
        activeScopeType: RegisterScopeType.site,
        activeScopeId: siteId,
        recordTypes: recordTypes,
        records: enriched,
      ));

      // The list endpoint omits documentIds/documents on each item; hydrate
      // them in the background from GET /safety/records/:id so file counts are accurate.
      final toHydrate = enriched.where((r) => r.evidenceCount == 0).toList();
      if (toHydrate.isNotEmpty) {
        final hydratedMap = <String, SafetyRecord>{};
        await Future.wait(
          toHydrate.map((r) async {
            try {
              final detail = await _repository.getSafetyRecordDetail(r.id);
              if (detail.documentIds.isNotEmpty ||
                  detail.documents.isNotEmpty) {
                hydratedMap[r.id] = detail;
              }
            } catch (_) {}
          }),
        );
        if (hydratedMap.isNotEmpty &&
            seq == _recordsRequestSeq &&
            !emit.isDone) {
          final updated = state.records.map((r) {
            final detail = hydratedMap[r.id];
            if (detail == null) return r;
            return r.copyWith(
              documentIds: detail.documentIds,
              documents: detail.documents,
            );
          }).toList();
          emit(state.copyWith(records: updated));
        }
      }
    } catch (e) {
      emit(state.copyWith(
        isLoadingRecords: false,
        recordsError: 'Failed to load safety records: ${_formatError(e)}',
      ));
    }
  }

  Future<void> _onLoadRecordTypes(
    LoadSubmittableRecordTypesEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    if (!_isValidUuid(event.siteId)) return;
    emit(state.copyWith(isLoadingRecordTypes: true));
    try {
      final types = await _repository.listSubmittableRecordTypes(
        siteId: event.siteId,
      );
      emit(state.copyWith(
        isLoadingRecordTypes: false,
        recordTypes: types,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingRecordTypes: false,
        recordActionError: 'Failed to load record types: ${_formatError(e)}',
      ));
    }
  }

  Future<void> _onCreateRecord(
    CreateSafetyRecordEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    emit(state.copyWith(isSubmittingRecord: true, clearRecordAction: true));
    SafetyRecord? createdDraft;
    try {
      var saved = await _repository.createSafetyRecord(event.request);
      createdDraft = _enrichRecordType(saved, state.recordTypes);
      if (event.submitImmediately) {
        saved = await _repository.submitSafetyRecord(
          recordId: saved.id,
          expectedVersion: saved.version,
        );
      }
      saved = _enrichRecordType(saved, state.recordTypes);
      final updatedList = [
        saved,
        ...state.records.where((r) => r.id != saved.id),
      ];
      emit(state.copyWith(
        isSubmittingRecord: false,
        records: updatedList,
        lastSavedRecord: saved,
        recordActionSuccess: event.submitImmediately
            ? 'Safety record submitted successfully.'
            : 'Safety record saved as draft.',
      ));
    } catch (e) {
      final updatedList = createdDraft == null
          ? state.records
          : [
              createdDraft,
              ...state.records.where((r) => r.id != createdDraft!.id),
            ];
      emit(state.copyWith(
        isSubmittingRecord: false,
        records: updatedList,
        lastSavedRecord: createdDraft,
        recordActionError: createdDraft != null
            ? 'Draft saved, but submit failed: ${_formatError(e)}'
            : _formatError(e),
      ));
    }
  }

  Future<void> _onUpdateRecord(
    UpdateSafetyRecordEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    emit(state.copyWith(isSubmittingRecord: true, clearRecordAction: true));
    SafetyRecord? updatedDraft;
    try {
      var saved = await _repository.updateSafetyRecord(
        recordId: event.recordId,
        request: event.request,
      );
      updatedDraft = _enrichRecordType(saved, state.recordTypes);
      if (event.submitAfterUpdate) {
        saved = event.isResubmit
            ? await _repository.resubmitSafetyRecord(
                recordId: saved.id,
                expectedVersion: saved.version,
              )
            : await _repository.submitSafetyRecord(
                recordId: saved.id,
                expectedVersion: saved.version,
              );
      }
      saved = _enrichRecordType(saved, state.recordTypes);
      final updatedList = [
        for (final r in state.records)
          if (r.id == saved.id) saved else r,
      ];
      if (!updatedList.any((r) => r.id == saved.id)) {
        updatedList.insert(0, saved);
      }
      emit(state.copyWith(
        isSubmittingRecord: false,
        records: updatedList,
        lastSavedRecord: saved,
        recordActionSuccess: event.submitAfterUpdate
            ? (event.isResubmit
                ? 'Safety record resubmitted successfully.'
                : 'Safety record submitted successfully.')
            : 'Safety record draft updated.',
      ));
    } catch (e) {
      final updatedList = updatedDraft == null
          ? state.records
          : [
              for (final r in state.records)
                if (r.id == updatedDraft.id) updatedDraft else r,
            ];
      emit(state.copyWith(
        isSubmittingRecord: false,
        records: updatedList,
        lastSavedRecord: updatedDraft,
        recordActionError: updatedDraft != null
            ? 'Changes saved, but submit failed: ${_formatError(e)}'
            : _formatError(e),
      ));
    }
  }

  Future<void> _onSubmitRecord(
    SubmitSafetyRecordEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    emit(state.copyWith(isSubmittingRecord: true, clearRecordAction: true));
    try {
      var saved = event.isResubmit
          ? await _repository.resubmitSafetyRecord(
              recordId: event.recordId,
              expectedVersion: event.expectedVersion,
            )
          : await _repository.submitSafetyRecord(
              recordId: event.recordId,
              expectedVersion: event.expectedVersion,
            );
      saved = _enrichRecordType(saved, state.recordTypes);
      final updatedList = [
        for (final r in state.records)
          if (r.id == saved.id) saved else r,
      ];
      emit(state.copyWith(
        isSubmittingRecord: false,
        records: updatedList,
        lastSavedRecord: saved,
        recordActionSuccess: event.isResubmit
            ? 'Safety record resubmitted successfully.'
            : 'Safety record submitted successfully.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmittingRecord: false,
        recordActionError: _formatError(e),
      ));
    }
  }

  Future<void> _onAttachRecordDocuments(
    AttachSafetyRecordDocumentsEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) async {
    emit(state.copyWith(isSubmittingRecord: true, clearRecordAction: true));
    try {
      var saved = await _repository.attachSafetyRecordDocuments(
        recordId: event.recordId,
        documentIds: event.documentIds,
        expectedVersion: event.expectedVersion,
      );
      saved = _enrichRecordType(saved, state.recordTypes);
      final updatedList = [
        for (final r in state.records)
          if (r.id == saved.id) saved else r,
      ];
      emit(state.copyWith(
        isSubmittingRecord: false,
        records: updatedList,
        lastSavedRecord: saved,
        recordActionSuccess: 'Evidence document attached.',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmittingRecord: false,
        recordActionError: _formatError(e),
      ));
    }
  }

  void _onClearRecordAction(
    ClearSafetyRecordActionEvent event,
    Emitter<SafetyDocumentsState> emit,
  ) {
    emit(state.copyWith(clearRecordAction: true));
  }
}
