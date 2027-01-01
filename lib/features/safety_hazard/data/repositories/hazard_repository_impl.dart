import 'package:sarjan_construction/features/safety_hazard/data/datasources/hazard_remote_data_source.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard_filter.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/repositories/hazard_repository.dart';
import 'package:uuid/uuid.dart';

class HazardRepositoryImpl implements HazardRepository {
  final HazardRemoteDataSource? _remoteDataSource;
  final List<Hazard> _hazards = [];
  final Uuid _uuid = const Uuid();

  HazardRepositoryImpl({HazardRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  List<Hazard> _applyLocalFilter(List<Hazard> source, HazardFilter? filter) {
    var result = List<Hazard>.from(source);
    if (filter == null) return result;

    if (filter.searchQuery.trim().isNotEmpty) {
      final q = filter.searchQuery.trim().toLowerCase();
      result = result.where((h) {
        return h.id.toLowerCase().contains(q) ||
            h.title.toLowerCase().contains(q) ||
            h.site.toLowerCase().contains(q) ||
            h.workArea.toLowerCase().contains(q) ||
            h.exactLocation.toLowerCase().contains(q) ||
            (h.assignedSiteEngineer?.toLowerCase().contains(q) ?? false) ||
            h.reportedBy.toLowerCase().contains(q) ||
            h.category.label.toLowerCase().contains(q);
      }).toList();
    }

    if (filter.severity != null) {
      result = result.where((h) => h.severity == filter.severity).toList();
    }

    if (filter.category != null) {
      result = result.where((h) => h.category == filter.category).toList();
    }

    if (filter.status != null) {
      result = result.where((h) => h.workflowStatus == filter.status).toList();
    }

    if (filter.site != null && filter.site != 'All') {
      result = result.where((h) => h.site == filter.site).toList();
    }

    if (filter.workArea != null && filter.workArea != 'All') {
      result = result.where((h) => h.workArea == filter.workArea).toList();
    }

    if (filter.assignedEngineer != null && filter.assignedEngineer != 'All') {
      result = result
          .where((h) => h.assignedSiteEngineer == filter.assignedEngineer)
          .toList();
    }

    if (filter.isOverdueOnly == true) {
      result = result.where((h) => h.isOverdue).toList();
    }

    result.sort((a, b) {
      if (a.isOverdue && !b.isOverdue) return -1;
      if (!a.isOverdue && b.isOverdue) return 1;
      final severityCmp = b.severity.level.compareTo(a.severity.level);
      if (severityCmp != 0) return severityCmp;
      return b.reportedAt.compareTo(a.reportedAt);
    });

    return result;
  }

  void _upsertLocal(Hazard hazard) {
    final idx = _hazards.indexWhere((h) => h.id == hazard.id);
    if (idx != -1) {
      _hazards[idx] = hazard;
    } else {
      _hazards.insert(0, hazard);
    }
  }

  @override
  Future<({List<Hazard> items, String? nextCursor})> fetchHazards({
    HazardFilter? filter,
    String? siteId,
    String? projectId,
    String? cursor,
    int limit = 50,
  }) async {
    if (_remoteDataSource != null) {
      final res = await _remoteDataSource.listHazards(
        siteId: siteId,
        projectId: projectId,
        status: filter?.status?.apiValue,
        severity: filter?.severity?.apiValue,
        cursor: cursor,
        limit: limit,
      );
      if (cursor == null || cursor.isEmpty) {
        final drafts = _hazards.where((h) => h.isDraft).toList();
        _hazards
          ..clear()
          ..addAll(drafts)
          ..addAll(res.items);
      } else {
        for (final item in res.items) {
          _upsertLocal(item);
        }
      }
      return (
        items: _applyLocalFilter(res.items, filter),
        nextCursor: res.nextCursor,
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 150));
    return (items: _applyLocalFilter(_hazards, filter), nextCursor: null);
  }

  @override
  Future<List<Hazard>> getHazards({
    HazardFilter? filter,
    String? siteId,
    String? projectId,
  }) async {
    final res = await fetchHazards(
      filter: filter,
      siteId: siteId,
      projectId: projectId,
    );
    return res.items;
  }

  @override
  Future<Hazard?> getHazardById(String id) async {
    if (_remoteDataSource != null && !id.startsWith('DFT-')) {
      final detail = await _remoteDataSource.getHazardDetail(id);
      List<HazardTimelineEvent> events = detail.timeline;
      try {
        final lifecycle = await _remoteDataSource.getHazardLifecycle(id);
        if (lifecycle.items.isNotEmpty) {
          events = lifecycle.items;
        } else {
          final fetchedEvents = await _remoteDataSource.getHazardEvents(id);
          if (fetchedEvents.isNotEmpty) {
            events = fetchedEvents;
          }
        }
      } catch (_) {
        try {
          final fetchedEvents = await _remoteDataSource.getHazardEvents(id);
          if (fetchedEvents.isNotEmpty) {
            events = fetchedEvents;
          }
        } catch (_) {}
      }
      final merged = detail.copyWith(timeline: events);
      _upsertLocal(merged);
      return merged;
    }

    await Future<void>.delayed(const Duration(milliseconds: 100));
    try {
      return _hazards.firstWhere((h) => h.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Hazard> reportHazard(Hazard hazard, {String? idempotencyKey}) async {
    if (_remoteDataSource != null) {
      final effectiveSiteId = hazard.siteId ?? hazard.site;
      final audience = <String, dynamic>{'mode': hazard.audienceMode};
      if (hazard.audienceMode == 'DEPARTMENT' &&
          hazard.audienceDepartmentId != null &&
          hazard.audienceDepartmentId!.isNotEmpty) {
        audience['departmentId'] = hazard.audienceDepartmentId;
      } else if (hazard.audienceMode == 'EMPLOYEES' &&
          hazard.audienceEmployeeIds.isNotEmpty) {
        audience['employeeIds'] = hazard.audienceEmployeeIds;
      }
      final created = await _remoteDataSource.reportHazard(
        siteId: effectiveSiteId,
        title: hazard.title,
        description: hazard.description,
        location: hazard.exactLocation.isNotEmpty
            ? hazard.exactLocation
            : hazard.workArea,
        category: hazard.category.apiCode,
        severity: hazard.severity.apiValue,
        floor: hazard.floor,
        zone: hazard.zone,
        gpsLat: hazard.gpsLat,
        gpsLng: hazard.gpsLng,
        observedAt: hazard.observedAt?.toUtc().toIso8601String(),
        observedTimezone: hazard.observedTimezone,
        immediateAction: hazard.immediateControls,
        reportingDepartmentId: hazard.reportingDepartmentId,
        linkedEquipment: hazard.linkedEquipment,
        workActivity: hazard.workActivity,
        audience: audience,
        documentIds: hazard.documentIds,
        idempotencyKey: idempotencyKey ?? _uuid.v4(),
      );
      _upsertLocal(created);
      return created;
    }

    await Future<void>.delayed(const Duration(milliseconds: 300));
    final id = hazard.id.isNotEmpty
        ? hazard.id
        : 'HZD-${DateTime.now().year}-${(_hazards.length + 47).toString().padLeft(4, '0')}';

    final hasEngineer =
        hazard.assignedSiteEngineer != null &&
        hazard.assignedSiteEngineer!.isNotEmpty &&
        hazard.assignedSiteEngineer != 'Unassigned';

    final initialStatus = hasEngineer
        ? HazardWorkflowStatus.assigned
        : HazardWorkflowStatus.reported;

    final initialResolutionStatus = hasEngineer
        ? ResolutionStatus.assigned
        : ResolutionStatus.pendingAssignment;

    final timeline = List<HazardTimelineEvent>.from(hazard.timeline);
    timeline.add(
      HazardTimelineEvent(
        id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
        eventType: 'reported',
        title: 'Hazard Reported',
        description: 'New safety hazard reported on site.',
        actorName: hazard.reportedBy,
        actorRole: hazard.reportedByRole,
        timestamp: DateTime.now(),
        notes: hazard.immediateControls.isNotEmpty
            ? 'Immediate controls: ${hazard.immediateControls}'
            : null,
      ),
    );

    if (hasEngineer) {
      timeline.add(
        HazardTimelineEvent(
          id: 'evt_${DateTime.now().millisecondsSinceEpoch}_assign',
          eventType: 'assignmentCreated',
          title: 'Assignment Created',
          description:
              'Assigned to Site Engineer ${hazard.assignedSiteEngineer}.',
          actorName: hazard.reportedBy,
          actorRole: hazard.reportedByRole,
          timestamp: DateTime.now(),
        ),
      );
    }

    final newHazard = hazard.copyWith(
      id: id,
      workflowStatus: initialStatus,
      resolutionStatus: initialResolutionStatus,
      timeline: timeline,
      assignmentDate: hasEngineer ? DateTime.now() : null,
      isDraft: false,
    );

    _hazards.insert(0, newHazard);
    return newHazard;
  }

  @override
  Future<Hazard> saveDraft(Hazard hazard) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final id = hazard.id.isNotEmpty
        ? hazard.id
        : 'DFT-${DateTime.now().year}-${(_hazards.length + 1).toString().padLeft(3, '0')}';

    final draftHazard = hazard.copyWith(
      id: id,
      workflowStatus: HazardWorkflowStatus.draft,
      isDraft: true,
    );

    final idx = _hazards.indexWhere((h) => h.id == id);
    if (idx != -1) {
      _hazards[idx] = draftHazard;
    } else {
      _hazards.insert(0, draftHazard);
    }
    return draftHazard;
  }

  @override
  Future<Hazard> assignEngineer({
    required String hazardId,
    required String engineerName,
    required String engineerId,
    required String assignedBy,
    required String assignedByRole,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _hazards.indexWhere((h) => h.id == hazardId);
    if (index == -1) throw Exception('Hazard not found: $hazardId');

    final current = _hazards[index];
    final timeline = List<HazardTimelineEvent>.from(current.timeline);
    timeline.add(
      HazardTimelineEvent(
        id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
        eventType: 'assignmentCreated',
        title: 'Assignment Created',
        description: 'Assigned to Site Engineer $engineerName by $assignedBy.',
        actorName: assignedBy,
        actorRole: assignedByRole,
        timestamp: DateTime.now(),
      ),
    );

    final updated = current.copyWith(
      assignedSiteEngineer: engineerName,
      assignedEngineerId: engineerId,
      assignmentDate: DateTime.now(),
      workflowStatus: HazardWorkflowStatus.assigned,
      resolutionStatus: ResolutionStatus.assigned,
      timeline: timeline,
    );

    _hazards[index] = updated;
    return updated;
  }

  @override
  Future<Hazard> submitResolution({
    required HazardResolution resolution,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _hazards.indexWhere((h) => h.id == resolution.hazardId);
    if (index == -1)
      throw Exception('Hazard not found: ${resolution.hazardId}');

    final current = _hazards[index];
    final timeline = List<HazardTimelineEvent>.from(current.timeline);
    timeline.add(
      HazardTimelineEvent(
        id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
        eventType: 'resolutionSubmitted',
        title: 'Resolution Submitted',
        description:
            'Site Engineer ${resolution.submittedBy} completed corrective action and submitted resolution with evidence.',
        actorName: resolution.submittedBy,
        actorRole: resolution.submittedByRole,
        timestamp: DateTime.now(),
        notes: resolution.workCompleted,
      ),
    );

    final updated = current.copyWith(
      resolution: resolution,
      workflowStatus: HazardWorkflowStatus.resolutionSubmitted,
      resolutionStatus: ResolutionStatus.submitted,
      verificationStatus: VerificationStatus.underVerification,
      timeline: timeline,
    );

    _hazards[index] = updated;
    return updated;
  }

  @override
  Future<Hazard> reviewHazard({
    required String hazardId,
    required String status,
    required String notes,
    required int expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.reviewHazard(
        id: hazardId,
        status: status,
        notes: notes,
        expectedVersion: expectedVersion,
      );
      _upsertLocal(updated);
      return updated;
    }

    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _hazards.indexWhere((h) => h.id == hazardId);
    if (index == -1) throw Exception('Hazard not found: $hazardId');
    final current = _hazards[index];
    final workflow = HazardWorkflowStatus.fromApiStatus(status);
    final updated = current.copyWith(
      apiStatus: status,
      workflowStatus: workflow,
      reviewNotes: notes,
      version: current.version + 1,
    );
    _hazards[index] = updated;
    return updated;
  }

  @override
  Future<Hazard> closeHazard({
    required String hazardId,
    required String closureNotes,
    required int expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.closeHazard(
        id: hazardId,
        closureNotes: closureNotes,
        expectedVersion: expectedVersion,
      );
      _upsertLocal(updated);
      return updated;
    }

    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _hazards.indexWhere((h) => h.id == hazardId);
    if (index == -1) throw Exception('Hazard not found: $hazardId');
    final current = _hazards[index];
    final updated = current.copyWith(
      apiStatus: 'CLOSED',
      workflowStatus: HazardWorkflowStatus.closed,
      resolutionStatus: ResolutionStatus.completed,
      verificationStatus: VerificationStatus.approved,
      closureNotes: closureNotes,
      version: current.version + 1,
    );
    _hazards[index] = updated;
    return updated;
  }

  @override
  Future<Hazard> verifyResolution({
    required HazardVerification verification,
  }) async {
    if (_remoteDataSource != null) {
      final current = await getHazardById(verification.hazardId);
      final expectedVersion = current?.version ?? 0;
      if (verification.isApproved) {
        return closeHazard(
          hazardId: verification.hazardId,
          closureNotes: verification.verificationNotes.isNotEmpty
              ? verification.verificationNotes
              : 'Verified and closed on site',
          expectedVersion: expectedVersion,
        );
      }
      return reviewHazard(
        hazardId: verification.hazardId,
        status: 'UNDER_REVIEW',
        notes: verification.verificationNotes,
        expectedVersion: expectedVersion,
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _hazards.indexWhere((h) => h.id == verification.hazardId);
    if (index == -1)
      throw Exception('Hazard not found: ${verification.hazardId}');

    final current = _hazards[index];
    final timeline = List<HazardTimelineEvent>.from(current.timeline);

    if (verification.isApproved) {
      timeline.add(
        HazardTimelineEvent(
          id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
          eventType: 'verificationApproved',
          title: 'Safety Verification Approved',
          description:
              'Safety Officer ${verification.verifiedBy} verified the physical site and approved the resolution.',
          actorName: verification.verifiedBy,
          actorRole: verification.verifiedByRole,
          timestamp: verification.verificationTimestamp,
          notes: verification.verificationNotes.isNotEmpty
              ? verification.verificationNotes
              : 'All safety checklist criteria met.',
        ),
      );
      timeline.add(
        HazardTimelineEvent(
          id: 'evt_${DateTime.now().millisecondsSinceEpoch}_closed',
          eventType: 'hazardClosed',
          title: 'Hazard Closed',
          description:
              'Hazard verified, signed off, and closed in the audit register.',
          actorName: verification.verifiedBy,
          actorRole: verification.verifiedByRole,
          timestamp: DateTime.now(),
        ),
      );

      final updated = current.copyWith(
        verification: verification,
        workflowStatus: HazardWorkflowStatus.closed,
        resolutionStatus: ResolutionStatus.completed,
        verificationStatus: VerificationStatus.approved,
        workStoppageRequired: false,
        timeline: timeline,
      );
      _hazards[index] = updated;
      return updated;
    } else {
      timeline.add(
        HazardTimelineEvent(
          id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
          eventType: 'verificationRejected',
          title: 'Safety Verification Rejected',
          description:
              'Resolution rejected by ${verification.verifiedBy}. Returned to Site Engineer for correction.',
          actorName: verification.verifiedBy,
          actorRole: verification.verifiedByRole,
          timestamp: verification.verificationTimestamp,
          notes: 'Rejection Reason: ${verification.verificationNotes}',
        ),
      );

      final updated = current.copyWith(
        verification: verification,
        workflowStatus: HazardWorkflowStatus.correctionRequired,
        resolutionStatus: ResolutionStatus.returnedForCorrection,
        verificationStatus: VerificationStatus.rejected,
        timeline: timeline,
      );
      _hazards[index] = updated;
      return updated;
    }
  }

  @override
  Future<Hazard> escalateHazard({
    required String hazardId,
    required String reason,
    required String escalatedBy,
    required String escalatedByRole,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _hazards.indexWhere((h) => h.id == hazardId);
    if (index == -1) throw Exception('Hazard not found: $hazardId');

    final current = _hazards[index];
    final timeline = List<HazardTimelineEvent>.from(current.timeline);
    timeline.add(
      HazardTimelineEvent(
        id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
        eventType: 'escalated',
        title: 'Hazard Escalated',
        description:
            'Escalated to Project In-Charge / Senior Safety Management by $escalatedBy.',
        actorName: escalatedBy,
        actorRole: escalatedByRole,
        timestamp: DateTime.now(),
        notes: reason,
      ),
    );

    final updated = current.copyWith(
      workflowStatus: HazardWorkflowStatus.escalated,
      timeline: timeline,
    );
    _hazards[index] = updated;
    return updated;
  }

  @override
  Future<Hazard> requestMoreInfo({
    required String hazardId,
    required String query,
    required String requestedBy,
    required String requestedByRole,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _hazards.indexWhere((h) => h.id == hazardId);
    if (index == -1) throw Exception('Hazard not found: $hazardId');

    final current = _hazards[index];
    final timeline = List<HazardTimelineEvent>.from(current.timeline);
    timeline.add(
      HazardTimelineEvent(
        id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
        eventType: 'infoRequested',
        title: 'More Information Requested',
        description: '$requestedBy requested clarification from reporter.',
        actorName: requestedBy,
        actorRole: requestedByRole,
        timestamp: DateTime.now(),
        notes: query,
      ),
    );

    final updated = current.copyWith(timeline: timeline);
    _hazards[index] = updated;
    return updated;
  }

  @override
  Future<Hazard> returnToWork({
    required String hazardId,
    required String authorizedBy,
    required String authorizedByRole,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _hazards.indexWhere((h) => h.id == hazardId);
    if (index == -1) throw Exception('Hazard not found: $hazardId');

    final current = _hazards[index];
    final timeline = List<HazardTimelineEvent>.from(current.timeline);
    timeline.add(
      HazardTimelineEvent(
        id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
        eventType: 'returnToWork',
        title: 'Return to Work Authorized',
        description:
            'Work stoppage lifted and resume work permit signed by $authorizedBy.',
        actorName: authorizedBy,
        actorRole: authorizedByRole,
        timestamp: DateTime.now(),
      ),
    );

    final updated = current.copyWith(
      workStoppageRequired: false,
      timeline: timeline,
    );
    _hazards[index] = updated;
    return updated;
  }

  @override
  Future<Hazard> acceptHazard({
    required String hazardId,
    required int expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.acceptHazard(
        id: hazardId,
        expectedVersion: expectedVersion,
      );
      _upsertLocal(updated);
      return updated;
    }
    throw UnimplementedError('API repository unavailable');
  }

  @override
  Future<Hazard> startProgress({
    required String hazardId,
    required String note,
    required int expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.startProgress(
        id: hazardId,
        note: note,
        expectedVersion: expectedVersion,
      );
      _upsertLocal(updated);
      return updated;
    }
    throw UnimplementedError('API repository unavailable');
  }

  @override
  Future<Hazard> submitResolutionApi({
    required String hazardId,
    required String notes,
    required List<String> documentIds,
    required int expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.submitResolution(
        id: hazardId,
        notes: notes,
        documentIds: documentIds,
        expectedVersion: expectedVersion,
      );
      _upsertLocal(updated);
      return updated;
    }
    throw UnimplementedError('API repository unavailable');
  }

  @override
  Future<Hazard> verifyHazard({
    required String hazardId,
    required String decision,
    String? reason,
    String? notes,
    required int expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.verifyHazard(
        id: hazardId,
        decision: decision,
        reason: reason,
        notes: notes,
        expectedVersion: expectedVersion,
      );
      _upsertLocal(updated);
      return updated;
    }
    throw UnimplementedError('API repository unavailable');
  }

  @override
  Future<Hazard> reopenHazard({
    required String hazardId,
    required String reason,
    required int expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.reopenHazard(
        id: hazardId,
        reason: reason,
        expectedVersion: expectedVersion,
      );
      _upsertLocal(updated);
      return updated;
    }
    throw UnimplementedError('API repository unavailable');
  }

  @override
  Future<Hazard> updateHazard({
    required String hazardId,
    required Map<String, dynamic> payload,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.updateHazard(hazardId, payload);
      _upsertLocal(updated);
      return updated;
    }
    throw UnimplementedError('API repository unavailable');
  }

  @override
  Future<({List<HazardTimelineEvent> items, String? nextCursor})>
  fetchHazardsLifecycle({
    String? siteId,
    String? projectId,
    String? hazardId,
    String? eventType,
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  }) async {
    if (_remoteDataSource != null) {
      return _remoteDataSource.getHazardsLifecycle(
        siteId: siteId,
        projectId: projectId,
        hazardId: hazardId,
        eventType: eventType,
        from: from,
        to: to,
        cursor: cursor,
        limit: limit,
      );
    }
    final allEvents = <HazardTimelineEvent>[];
    for (final h in _hazards) {
      if (hazardId != null && hazardId.isNotEmpty && h.id != hazardId) continue;
      for (final e in h.timeline) {
        if (eventType != null &&
            eventType.isNotEmpty &&
            e.eventType.toUpperCase() != eventType.toUpperCase()) {
          continue;
        }
        allEvents.add(e);
      }
    }
    allEvents.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return (items: allEvents, nextCursor: null);
  }

  @override
  Future<({List<HazardTimelineEvent> items, String? nextCursor})>
  fetchHazardLifecycleById(
    String hazardId, {
    String? siteId,
    String? projectId,
    String? eventType,
    String? from,
    String? to,
    String? cursor,
    int limit = 50,
  }) async {
    if (_remoteDataSource != null && !hazardId.startsWith('DFT-')) {
      return _remoteDataSource.getHazardLifecycle(
        hazardId,
        siteId: siteId,
        projectId: projectId,
        hazardId: hazardId,
        eventType: eventType,
        from: from,
        to: to,
        cursor: cursor,
        limit: limit,
      );
    }
    final match = _hazards.where((h) => h.id == hazardId).firstOrNull;
    final items = (match?.timeline ?? const <HazardTimelineEvent>[])
        .where(
          (e) =>
              eventType == null ||
              eventType.isEmpty ||
              e.eventType.toUpperCase() == eventType.toUpperCase(),
        )
        .toList();
    return (items: items, nextCursor: null);
  }
}
