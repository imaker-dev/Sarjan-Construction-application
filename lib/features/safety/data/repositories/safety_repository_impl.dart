import 'package:sarjan_construction/features/safety/data/datasources/safety_remote_data_source.dart';
import 'package:sarjan_construction/features/safety/domain/models/ppe_and_permit_models.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_incident.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_inspection.dart';
import 'package:sarjan_construction/features/safety/domain/repositories/safety_repository.dart';
import 'package:uuid/uuid.dart';

class SafetyRepositoryImpl implements SafetyRepository {
  final SafetyRemoteDataSource? _remoteDataSource;
  final Uuid _uuid = const Uuid();

  SafetyRepositoryImpl({SafetyRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final List<SafetyIncident> _incidents = [
    const SafetyIncident(
      id: 'INC-2026-001',
      type: IncidentType.injury,
      title: 'Minor Hand Laceration During Reinforcement Bar Tying',
      description:
          'Iron bar worker sustained a superficial 3cm laceration on right thumb while cutting binding wire without cut-resistant safety gloves.',
      severity: IncidentSeverity.medium,
      site: 'Sarjan Sky Tower',
      workArea: 'Tower B - Floor 12 Slab',
      exactLocation: 'Grid B4 Column Junction',
      dateTime: '02 Nov 2026, 11:30 AM',
      reportedBy: 'Kailash Joshi',
      reportedByRole: 'Safety Officer',
      isInjuryInvolved: true,
      personsInvolved: ['Prakash Rao (Bar Bender - LAB-0004)'],
      witnesses: ['Ramesh Yadav (Foreman)'],
      immediateActionsTaken:
          'Administered First Aid immediately on-site; worker sent to local clinic for tetanus booster. Work stopped for 20 mins to inspect tools.',
      emergencyServicesContacted: false,
      evidenceAttachments: ['injury_photo_01.jpg', 'first_aid_log.pdf'],
      investigationStatus: InvestigationStatus.inProgress,
      investigationOwner: 'Indrajitsinh Chhasatia (Safety Manager)',
      rootCause:
          'Inadequate cut-resistant Level 5 gloves provided by sub-contractor for wire tying.',
      contributingFactors:
          'Subcontractor supervisor failed to conduct pre-shift PPE verification during TVT.',
      correctiveActionReference: 'ACT-2026-0105',
      closureStatus: IncidentClosureStatus.underReview,
      auditTrail: [
        'Reported on 02 Nov 2026 11:45 AM by Kailash Joshi',
        'Investigation commenced on 02 Nov 2026 02:00 PM by Indrajitsinh Chhasatia',
      ],
    ),
    const SafetyIncident(
      id: 'INC-2026-002',
      type: IncidentType.nearMiss,
      title: 'Scaffold Clamp Dropped from 8th Floor Perimeter',
      description:
          'Loose scaffolding swivel clamp dropped from 8th floor during dismantling. Landed 2 meters away from walkway in barricaded exclusion zone. No injury.',
      severity: IncidentSeverity.high,
      site: 'Sarjan Sky Tower',
      workArea: 'Tower A - High Rise Zone',
      exactLocation: 'External Facade Elevation East',
      dateTime: '01 Nov 2026, 03:15 PM',
      reportedBy: 'Vikram Patel',
      reportedByRole: 'Site Engineer',
      isInjuryInvolved: false,
      personsInvolved: ['Scaffolding Crew 3'],
      witnesses: ['Deepak Verma', 'Sanjay Rawat'],
      immediateActionsTaken:
          'Full work stoppage on Elevation East. Scaffolding team tool tethering enforced and exclusion zone extended.',
      emergencyServicesContacted: false,
      evidenceAttachments: ['dropped_clamp.jpg'],
      investigationStatus: InvestigationStatus.completed,
      investigationOwner: 'Indrajitsinh Chhasatia',
      rootCause: 'Workers did not use certified tool lanyards during scaffold alterations at height.',
      contributingFactors: 'Wind speed exceeded 25 km/h during dismantling.',
      correctiveActionReference: 'ACT-2026-0101',
      closureStatus: IncidentClosureStatus.closed,
      closedBy: 'Indrajitsinh Chhasatia',
      closedAt: '03 Nov 2026, 05:00 PM',
      closureRemarks: 'All scaffolders re-trained on 100% tool tethering policy.',
      auditTrail: [
        'Reported on 01 Nov 2026 03:30 PM by Vikram Patel',
        'Investigation completed on 02 Nov 2026 by Safety Manager',
        'Verified and closed on 03 Nov 2026 by Corporate Safety Authority',
      ],
    ),
    const SafetyIncident(
      id: 'INC-2026-003',
      type: IncidentType.propertyDamage,
      title: 'Concrete Transit Mixer Reversing Contact with Guardrail',
      description:
          'Transit mixer reversing near batching access made contact with temporary heavy-duty steel safety barricade. Barricade deformed; mixer intact.',
      severity: IncidentSeverity.low,
      site: 'Metro Line Phase 4',
      workArea: 'Underground Station Pier 4',
      exactLocation: 'Access Ramp Gate 2',
      dateTime: '31 Oct 2026, 09:45 AM',
      reportedBy: 'Mahesh Solanki',
      reportedByRole: 'Safety Officer',
      isInjuryInvolved: false,
      personsInvolved: ['Driver - GJ-01-XX-9821'],
      witnesses: ['Banksman Anil Kumar'],
      immediateActionsTaken: 'Banksman positioned in blind spot; barricade replaced within 2 hours.',
      emergencyServicesContacted: false,
      investigationStatus: InvestigationStatus.completed,
      investigationOwner: 'Mahesh Solanki',
      closureStatus: IncidentClosureStatus.closed,
      closedBy: 'Rajesh Sharma',
      closedAt: '01 Nov 2026',
      closureRemarks: 'Reversing banksman retraining completed.',
      auditTrail: [
        'Logged on 31 Oct 2026',
        'Closed on 01 Nov 2026',
      ],
    ),
  ];

  final List<SafetyInspection> _inspections = [
    const SafetyInspection(
      id: 'INS-2026-001',
      title: 'Weekly Scaffolding & Working at Height Inspection',
      checklistTemplate: 'Standard Scaffolding Safety Checklist v3.2',
      site: 'Sarjan Sky Tower',
      workArea: 'Tower B - High Rise Zone',
      inspectorName: 'Kailash Joshi',
      inspectorRole: 'Safety Officer',
      frequency: InspectionFrequency.weekly,
      scheduledDate: 'Today, 10:00 AM',
      completedDate: 'Today, 11:15 AM',
      status: InspectionStatus.failed,
      items: [
        InspectionChecklistItem(
          id: 'ITM-01',
          question: 'Are base plates and sole boards properly installed and level on firm ground?',
          category: 'Base & Foundations',
          result: ChecklistItemResult.pass,
        ),
        InspectionChecklistItem(
          id: 'ITM-02',
          question: 'Are standard guardrails (top 1.1m, mid 0.6m) and toe-boards in place?',
          category: 'Fall Protection',
          result: ChecklistItemResult.fail,
          remarks: 'Missing mid-rail and toe-board on 14th floor bay 3 opening.',
          evidencePhotos: ['scaffold_gap_bay3.jpg'],
        ),
        InspectionChecklistItem(
          id: 'ITM-03',
          question: 'Are scaffold couplers and ties secure and verified with green inspection tag?',
          category: 'Structural Integrity',
          result: ChecklistItemResult.pass,
        ),
        InspectionChecklistItem(
          id: 'ITM-04',
          question: 'Are safe ladder access bays provided with self-closing swing gates?',
          category: 'Access & Egress',
          result: ChecklistItemResult.pass,
        ),
      ],
      findings: [
        'Missing toe-board and mid-rail created fall hazard at 14th floor opening.',
      ],
      overallRemarks: 'Immediate red tag placed on Bay 3 pending corrective action ACT-2026-0101.',
    ),
    const SafetyInspection(
      id: 'INS-2026-002',
      title: 'Daily Electrical Distribution & Cable Safety Check',
      checklistTemplate: 'Daily Electrical Safety Standard v2.0',
      site: 'Metro Line Phase 4',
      workArea: 'North Terminal Pier 12',
      inspectorName: 'Mahesh Solanki',
      inspectorRole: 'Safety Officer',
      frequency: InspectionFrequency.daily,
      scheduledDate: 'Today, 08:30 AM',
      completedDate: 'Today, 09:15 AM',
      status: InspectionStatus.passed,
      items: [
        InspectionChecklistItem(
          id: 'ITM-E1',
          question: 'Are all 415V distribution boxes equipped with functioning 30mA ELCB/RCCBs?',
          category: 'Circuit Protection',
          result: ChecklistItemResult.pass,
        ),
        InspectionChecklistItem(
          id: 'ITM-E2',
          question: 'Are cables elevated on non-conductive hooks and protected against traffic?',
          category: 'Cable Management',
          result: ChecklistItemResult.pass,
        ),
        InspectionChecklistItem(
          id: 'ITM-E3',
          question: 'Are weather-proof industrial plugs and sockets used for all portable tools?',
          category: 'Plugs & Connectors',
          result: ChecklistItemResult.pass,
        ),
      ],
      findings: [],
      overallRemarks: 'All 6 distribution boards inspected and compliant.',
    ),
    const SafetyInspection(
      id: 'INS-2026-003',
      title: 'Excavation & Trench Shoring Weekly Verification',
      checklistTemplate: 'Excavation & Groundworks Safety Checklist',
      site: 'Sarjan Sky Tower',
      workArea: 'Basement Excavation Bay',
      inspectorName: 'Kailash Joshi',
      inspectorRole: 'Safety Officer',
      frequency: InspectionFrequency.weekly,
      scheduledDate: 'Tomorrow, 09:00 AM',
      status: InspectionStatus.scheduled,
      items: [
        InspectionChecklistItem(
          id: 'ITM-X1',
          question: 'Is soil benching or trench shoring installed according to geotechnical plan?',
          category: 'Ground Stability',
          result: ChecklistItemResult.pass,
        ),
      ],
    ),
  ];

  final List<PpeItem> _ppeItems = [
    const PpeItem(
      id: 'PPE-001',
      itemName: 'Safety Helmet with Chin Strap (EN 397)',
      category: PpeCategory.headProtection,
      sizeOrSpec: 'Standard Adjustable / Yellow',
      inStockQuantity: 145,
      totalIssued: 380,
      standardCode: 'IS 2925 / EN 397',
      lastInspectedDate: '01 Nov 2026',
    ),
    const PpeItem(
      id: 'PPE-002',
      itemName: 'Steel Toe Safety Boots (S3 SRC)',
      category: PpeCategory.footProtection,
      sizeOrSpec: 'Sizes 6 to 11 / Black Leather',
      inStockQuantity: 88,
      totalIssued: 350,
      standardCode: 'IS 15298 / EN ISO 20345',
      lastInspectedDate: '28 Oct 2026',
    ),
    const PpeItem(
      id: 'PPE-003',
      itemName: 'Full Body Harness with Double Lanyard & Shock Absorber',
      category: PpeCategory.fallProtection,
      sizeOrSpec: 'Universal Fit / Dual Scaffolding Hooks',
      inStockQuantity: 42,
      totalIssued: 120,
      standardCode: 'IS 3521 / EN 361',
      lastInspectedDate: '03 Nov 2026',
    ),
    const PpeItem(
      id: 'PPE-004',
      itemName: 'UV & Impact Resistant Safety Goggles',
      category: PpeCategory.eyeProtection,
      sizeOrSpec: 'Anti-scratch / Clear Polycarbonate',
      inStockQuantity: 190,
      totalIssued: 410,
      standardCode: 'ANSI Z87.1 / EN 166',
      lastInspectedDate: '02 Nov 2026',
    ),
  ];

  final List<PpeIssuanceRecord> _ppeIssuances = [
    const PpeIssuanceRecord(
      id: 'ISS-2026-081',
      labourId: 'LAB-0001',
      labourName: 'Rameshwar Singh Yadav',
      trade: 'Mason',
      ppeItemId: 'PPE-002',
      ppeItemName: 'Steel Toe Safety Boots (S3 SRC)',
      size: 'Size 9',
      quantity: 1,
      issuedDate: '15 Oct 2026',
      expectedReplacementDate: '15 Apr 2027',
      issuedBy: 'Kailash Joshi (Safety Officer)',
      condition: PpeCondition.acceptable,
      isAcknowledged: true,
    ),
    const PpeIssuanceRecord(
      id: 'ISS-2026-082',
      labourId: 'LAB-0002',
      labourName: 'Suresh Kumar Sharma',
      trade: 'Electrician',
      ppeItemId: 'PPE-003',
      ppeItemName: 'Full Body Harness with Double Lanyard',
      size: 'Universal',
      quantity: 1,
      issuedDate: '20 Oct 2026',
      expectedReplacementDate: '20 Oct 2027',
      issuedBy: 'Kailash Joshi',
      condition: PpeCondition.newlyIssued,
      isAcknowledged: true,
    ),
  ];

  final List<PermitToWork> _permits = [
    const PermitToWork(
      id: 'PTW-2026-0042',
      type: PermitType.workAtHeight,
      title: 'Tower A External Glass Facade Glazing Installation',
      site: 'Sarjan Sky Tower',
      workArea: 'Tower A - High Rise Zone',
      contractor: 'Apex Facade Systems Pvt Ltd',
      responsibleSupervisor: 'Rajeshwar Sharma',
      plannedStart: '04 Nov 2026, 08:00 AM',
      plannedEnd: '04 Nov 2026, 06:00 PM',
      status: PermitStatus.approved,
      requiredControls: [
        '100% full body harness with twin lanyards anchored to certified lifelines',
        'Drop perimeter barricaded with 5m danger tape exclusion zone',
        'Daily cradle hoist brake and wire rope test certification verified',
      ],
      requestedBy: 'Amitabh Sen (Facade Engineer)',
      approvedBy: 'Indrajitsinh Chhasatia (Safety Manager)',
      approvalTimestamp: '04 Nov 2026, 07:45 AM',
    ),
    const PermitToWork(
      id: 'PTW-2026-0043',
      type: PermitType.hotWork,
      title: 'Basement Fire Sprinkler Pipe Gas Cutting & Arc Welding',
      site: 'Sarjan Sky Tower',
      workArea: 'Basement Excavation Bay',
      contractor: 'Shree MEP Contractors',
      responsibleSupervisor: 'Harish Mehta',
      plannedStart: '04 Nov 2026, 01:00 PM',
      plannedEnd: '04 Nov 2026, 05:00 PM',
      status: PermitStatus.requested,
      requiredControls: [
        'Fire blanket insulation within 10m perimeter',
        'Certified 9kg DCP and CO2 fire extinguishers on site',
        'Continuous gas monitoring and 30-minute post-work fire watch',
      ],
      requestedBy: 'Harish Mehta',
    ),
    const PermitToWork(
      id: 'PTW-2026-0040',
      type: PermitType.confinedSpace,
      title: 'Underground Water Reservoir Internal Tank Waterproofing',
      site: 'Metro Line Phase 4',
      workArea: 'Underground Station Pier 4',
      contractor: 'Metro Waterproofing Corp',
      responsibleSupervisor: 'Vijay Kadam',
      plannedStart: '03 Nov 2026, 09:00 AM',
      plannedEnd: '03 Nov 2026, 04:00 PM',
      status: PermitStatus.closed,
      requiredControls: [
        'Forced air ventilation blowers active',
        'Multi-gas detector oxygen level > 19.5%',
        'Dedicated standby man at entrance with rescue tripod',
      ],
      requestedBy: 'Vijay Kadam',
      approvedBy: 'Rajesh Sharma',
      approvalTimestamp: '03 Nov 2026, 08:30 AM',
    ),
  ];

  @override
  Future<({List<SafetyIncident> items, String? nextCursor})> listIncidents({
    String? siteId,
    String? projectId,
    String? type,
    String? status,
    String? severity,
    String? cursor,
    int limit = 50,
  }) async {
    if (_remoteDataSource != null) {
      final result = await _remoteDataSource.listIncidents(
        siteId: siteId,
        projectId: projectId,
        type: type,
        status: status,
        severity: severity,
        cursor: cursor,
        limit: limit,
      );
      if (cursor == null || cursor.isEmpty) {
        _incidents
          ..clear()
          ..addAll(result.items);
      } else {
        for (final item in result.items) {
          final existingIdx = _incidents.indexWhere((i) => i.id == item.id);
          if (existingIdx == -1) {
            _incidents.add(item);
          } else {
            _incidents[existingIdx] = item;
          }
        }
      }
      return result;
    }
    return (items: List<SafetyIncident>.from(_incidents), nextCursor: null);
  }

  @override
  Future<List<SafetyIncident>> getIncidents() async {
    final result = await listIncidents();
    return result.items;
  }

  @override
  Future<SafetyIncident> getIncidentDetail(String id) async {
    if (_remoteDataSource != null) {
      final detail = await _remoteDataSource.getIncidentDetail(id);
      final idx = _incidents.indexWhere((i) => i.id == id);
      if (idx != -1) {
        _incidents[idx] = detail;
      } else {
        _incidents.insert(0, detail);
      }
      return detail;
    }
    return _incidents.firstWhere((i) => i.id == id);
  }

  @override
  Future<SafetyIncident> reportIncident(
    SafetyIncident incident, {
    String? idempotencyKey,
  }) async {
    if (_remoteDataSource != null) {
      final created = await _remoteDataSource.reportIncident(
        siteId: incident.siteId ?? '',
        type: incident.type.apiType,
        title: incident.title,
        description: incident.description,
        location: incident.exactLocation,
        occurredAt:
            (incident.occurredAt ?? DateTime.now()).toUtc().toIso8601String(),
        severity: incident.severity.apiSeverity,
        injuredCount: incident.injuredCount,
        immediateAction: incident.immediateActionsTaken,
        documentIds: incident.documentIds,
        idempotencyKey: idempotencyKey ?? _uuid.v4(),
      );
      _incidents.insert(0, created);
      return created;
    }
    _incidents.insert(0, incident);
    return incident;
  }

  @override
  Future<SafetyIncident> investigateIncident({
    required String incidentId,
    required String rootCause,
    required String immediateAction,
    required int expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.investigateIncident(
        id: incidentId,
        rootCause: rootCause,
        immediateAction: immediateAction,
        expectedVersion: expectedVersion,
      );
      final idx = _incidents.indexWhere((i) => i.id == incidentId);
      if (idx != -1) {
        _incidents[idx] = updated;
      } else {
        _incidents.insert(0, updated);
      }
      return updated;
    }

    final idx = _incidents.indexWhere((i) => i.id == incidentId);
    if (idx == -1) throw Exception('Incident not found: $incidentId');
    final current = _incidents[idx];
    final updated = current.copyWith(
      rootCause: rootCause,
      immediateActionsTaken: immediateAction,
      investigationStatus: InvestigationStatus.inProgress,
      apiStatus: 'INVESTIGATING',
      version: current.version + 1,
      auditTrail: [
        ...current.auditTrail,
        'Investigated: $rootCause',
      ],
    );
    _incidents[idx] = updated;
    return updated;
  }

  @override
  Future<void> updateInvestigation({
    required String incidentId,
    required String owner,
    required String rootCause,
    required String contributingFactors,
    required String correctiveActions,
  }) async {
    if (_remoteDataSource != null) {
      final idx = _incidents.indexWhere((i) => i.id == incidentId);
      final currentVersion = idx != -1 ? _incidents[idx].version : 0;
      final immediateAction =
          idx != -1 ? (_incidents[idx].immediateActionsTaken ?? '') : '';
      await investigateIncident(
        incidentId: incidentId,
        rootCause: rootCause,
        immediateAction:
            immediateAction.isNotEmpty ? immediateAction : rootCause,
        expectedVersion: currentVersion,
      );
      return;
    }

    final idx = _incidents.indexWhere((i) => i.id == incidentId);
    if (idx != -1) {
      final current = _incidents[idx];
      _incidents[idx] = current.copyWith(
        investigationOwner: owner,
        rootCause: rootCause,
        contributingFactors: contributingFactors,
        correctiveActionReference: correctiveActions,
        investigationStatus: InvestigationStatus.completed,
        closureStatus: IncidentClosureStatus.underReview,
        auditTrail: [
          ...current.auditTrail,
          'Investigation completed by $owner: Root cause identified.',
        ],
      );
    }
  }

  @override
  Future<SafetyIncident> reviewIncident({
    required String incidentId,
    required String reviewNotes,
    required int expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final updated = await _remoteDataSource.reviewIncident(
        id: incidentId,
        reviewNotes: reviewNotes,
        expectedVersion: expectedVersion,
      );
      final idx = _incidents.indexWhere((i) => i.id == incidentId);
      if (idx != -1) {
        _incidents[idx] = updated;
      } else {
        _incidents.insert(0, updated);
      }
      return updated;
    }

    final idx = _incidents.indexWhere((i) => i.id == incidentId);
    if (idx == -1) throw Exception('Incident not found: $incidentId');
    final current = _incidents[idx];
    final updated = current.copyWith(
      reviewNotes: reviewNotes,
      investigationStatus: InvestigationStatus.completed,
      closureStatus: IncidentClosureStatus.underReview,
      apiStatus: 'UNDER_REVIEW',
      version: current.version + 1,
      auditTrail: [
        ...current.auditTrail,
        'Reviewed: $reviewNotes',
      ],
    );
    _incidents[idx] = updated;
    return updated;
  }

  @override
  Future<SafetyIncident> closeIncident({
    required String incidentId,
    required String closedBy,
    required String remarks,
    int? expectedVersion,
  }) async {
    if (_remoteDataSource != null) {
      final idx = _incidents.indexWhere((i) => i.id == incidentId);
      final versionToUse =
          expectedVersion ?? (idx != -1 ? _incidents[idx].version : 0);
      final updated = await _remoteDataSource.closeIncident(
        id: incidentId,
        closureNotes: remarks,
        expectedVersion: versionToUse,
      );
      if (idx != -1) {
        _incidents[idx] = updated;
      } else {
        _incidents.insert(0, updated);
      }
      return updated;
    }

    final idx = _incidents.indexWhere((i) => i.id == incidentId);
    if (idx == -1) throw Exception('Incident not found: $incidentId');
    final current = _incidents[idx];
    final updated = current.copyWith(
      closureStatus: IncidentClosureStatus.closed,
      closedBy: closedBy,
      closedAt: DateTime.now().toString().split('.')[0],
      closureRemarks: remarks,
      apiStatus: 'CLOSED',
      version: current.version + 1,
      auditTrail: [
        ...current.auditTrail,
        'Incident closed & approved by $closedBy ($remarks)',
      ],
    );
    _incidents[idx] = updated;
    return updated;
  }

  @override
  Future<List<SafetyInspection>> getInspections() async {
    return List.from(_inspections);
  }

  @override
  Future<void> submitInspection(SafetyInspection inspection) async {
    final idx = _inspections.indexWhere((i) => i.id == inspection.id);
    if (idx != -1) {
      _inspections[idx] = inspection;
    } else {
      _inspections.insert(0, inspection);
    }
  }

  @override
  Future<List<PpeItem>> getPpeInventory() async {
    return List.from(_ppeItems);
  }

  @override
  Future<List<PpeIssuanceRecord>> getPpeIssuances() async {
    return List.from(_ppeIssuances);
  }

  @override
  Future<void> issuePpe(PpeIssuanceRecord record) async {
    _ppeIssuances.insert(0, record);
    final idx = _ppeItems.indexWhere((p) => p.id == record.ppeItemId);
    if (idx != -1) {
      final ppe = _ppeItems[idx];
      _ppeItems[idx] = PpeItem(
        id: ppe.id,
        itemName: ppe.itemName,
        category: ppe.category,
        sizeOrSpec: ppe.sizeOrSpec,
        inStockQuantity: ppe.inStockQuantity > 0 ? ppe.inStockQuantity - record.quantity : 0,
        totalIssued: ppe.totalIssued + record.quantity,
        standardCode: ppe.standardCode,
        lastInspectedDate: ppe.lastInspectedDate,
      );
    }
  }

  @override
  Future<List<PermitToWork>> getPermits() async {
    return List.from(_permits);
  }

  @override
  Future<void> createPermit(PermitToWork permit) async {
    _permits.insert(0, permit);
  }

  @override
  Future<void> reviewPermit({
    required String permitId,
    required bool isApproved,
    required String reviewerName,
    required String remarks,
  }) async {
    final idx = _permits.indexWhere((p) => p.id == permitId);
    if (idx != -1) {
      final current = _permits[idx];
      _permits[idx] = current.copyWith(
        status: isApproved ? PermitStatus.approved : PermitStatus.closed,
        approvedBy: reviewerName,
        approvalTimestamp: DateTime.now().toString().split('.')[0],
      );
    }
  }
}
