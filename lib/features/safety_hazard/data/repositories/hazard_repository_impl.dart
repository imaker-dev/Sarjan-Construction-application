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
      : _remoteDataSource = remoteDataSource {
    if (_remoteDataSource == null) {
      _initializeSeedData();
    }
  }

  void _initializeSeedData() {
    final now = DateTime.now();

    _hazards.addAll([

      Hazard(
        id: 'HZD-2026-0041',
        title: 'Missing edge protection on cantilever slab Level 14',
        category: HazardCategory.workingAtHeight,
        site: 'Sarjan Sky Tower',
        workArea: 'Tower A - High Rise Zone',
        exactLocation: 'Level 14 North-East perimeter, Grid Column C-12',
        description:
            'Guardrails removed during formwork stripping have not been reinstated. Workers exposed to 45m unprotected fall hazard.',
        severity: HazardSeverity.critical,
        priority: HazardPriority.p1Immediate,
        immediateRisks: const [
          'Fall from Height',
          'Falling Objects / Debris',
        ],
        workActivity: 'Concrete Pouring & Stripping',
        reportedBy: 'Rajesh Patel',
        reportedByRole: 'Safety Officer',
        reportedAt: now.subtract(const Duration(days: 2, hours: 4)),
        attachments: const [
          'assets/images/hazards/edge_missing_1.jpg',
          'assets/images/hazards/edge_missing_2.jpg',
        ],
        immediateControls:
            'Red hazard tape cordoned off zone. Workers ordered to stay back 3 meters. Work suspended in Bay C.',
        workStoppageRequired: true,
        assignedSiteEngineer: 'Kunal Dave',
        assignedEngineerId: 'eng_001',
        assignmentDate: now.subtract(const Duration(days: 2, hours: 2)),
        targetResolutionDate: now.add(const Duration(hours: 12)),
        additionalRemarks: 'High wind advisory in effect. Urgent resolution required.',
        workflowStatus: HazardWorkflowStatus.resolutionSubmitted,
        resolutionStatus: ResolutionStatus.submitted,
        verificationStatus: VerificationStatus.underVerification,
        resolution: HazardResolution(
          hazardId: 'HZD-2026-0041',
          requiredCorrectiveAction:
              'Install standard 1.1m top rail, mid rail, and 150mm toe-board with rigid clamping.',
          workCompleted:
              'Fabricated and bolted heavy-duty GI steel guardrail system along all 18 meters of perimeter. Installed 150mm kick-boards and tested rigidity against 100kg point load.',
          rootCause:
              'Subcontractor dismantling crew removed rails without informing safety marshals.',
          resolutionNotes:
              'Edge protection re-established. Netting attached to prevent small tool drop.',
          beforePhotos: const [
            'assets/images/hazards/edge_missing_1.jpg',
          ],
          afterPhotos: const [
            'assets/images/hazards/edge_resolved_1.jpg',
            'assets/images/hazards/edge_resolved_2.jpg',
          ],
          completionDate: now.subtract(const Duration(hours: 3)),
          submittedBy: 'Kunal Dave',
          submittedByRole: 'Site Engineer',
          supportingDocuments: const [
            'Edge_Protection_Handover_Cert.pdf',
            'PTW_Height_Inspection_Signed.pdf',
          ],
          returnToWorkRequested: true,
        ),
        timeline: [
          HazardTimelineEvent(
            id: 'evt_001',
            eventType: 'reported',
            title: 'Hazard Reported',
            description:
                'Critical edge hazard identified during morning safety round.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 2, hours: 4)),
            notes: 'Work stopped in Grid C.',
          ),
          HazardTimelineEvent(
            id: 'evt_002',
            eventType: 'assignmentCreated',
            title: 'Assignment Created',
            description: 'Assigned to Site Engineer Kunal Dave.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 2, hours: 2)),
          ),
          HazardTimelineEvent(
            id: 'evt_003',
            eventType: 'engineerAccepted',
            title: 'Engineer Accepted Assignment',
            description: 'Kunal Dave confirmed site inspection and material requisition.',
            actorName: 'Kunal Dave',
            actorRole: 'Site Engineer',
            timestamp: now.subtract(const Duration(days: 1, hours: 18)),
          ),
          HazardTimelineEvent(
            id: 'evt_004',
            eventType: 'resolutionSubmitted',
            title: 'Resolution Submitted',
            description:
                'Guardrail re-installed with toe-boards. Resolution evidence submitted for safety review.',
            actorName: 'Kunal Dave',
            actorRole: 'Site Engineer',
            timestamp: now.subtract(const Duration(hours: 3)),
            notes: 'Submitting resolution for Safety Officer final verification. Hazard remains open.',
          ),
        ],
      ),

      Hazard(
        id: 'HZD-2026-0042',
        title: 'Exposed live 415V distribution DB near water sump',
        category: HazardCategory.electricalSafety,
        site: 'Metro Line Phase 4',
        workArea: 'Underground Station Pier 4',
        exactLocation: 'Pier 4 Pump Station room, adjacent to drainage sumps',
        description:
            'Temporary distribution board door missing. Gland box unsealed and water seepage dripping 40cm away from live busbars.',
        severity: HazardSeverity.critical,
        priority: HazardPriority.p1Immediate,
        immediateRisks: const [
          'Electrocution',
          'Fire / Explosion Risk',
        ],
        workActivity: 'Underground Dewatering',
        reportedBy: 'Rajesh Patel',
        reportedByRole: 'Safety Officer',
        reportedAt: now.subtract(const Duration(days: 1, hours: 6)),
        attachments: const [
          'assets/images/hazards/electrical_db_1.jpg',
        ],
        immediateControls:
            'Main isolator upstream switched off and locked out (LOTO applied). Danger sign posted.',
        workStoppageRequired: true,
        assignedSiteEngineer: 'Kunal Dave',
        assignedEngineerId: 'eng_001',
        assignmentDate: now.subtract(const Duration(days: 1, hours: 5)),
        targetResolutionDate: now.add(const Duration(days: 1)),
        additionalRemarks: 'Requires certified electrical engineer sign-off.',
        workflowStatus: HazardWorkflowStatus.assigned,
        resolutionStatus: ResolutionStatus.workInProgress,
        verificationStatus: VerificationStatus.notStarted,
        timeline: [
          HazardTimelineEvent(
            id: 'evt_101',
            eventType: 'reported',
            title: 'Hazard Reported',
            description: 'Severe electrical safety hazard logged with LOTO.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 1, hours: 6)),
          ),
          HazardTimelineEvent(
            id: 'evt_102',
            eventType: 'assignmentCreated',
            title: 'Assigned to Site Engineer',
            description: 'Assigned to Kunal Dave for prompt isolation and waterproofing box enclosure.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 1, hours: 5)),
          ),
          HazardTimelineEvent(
            id: 'evt_103',
            eventType: 'engineerAccepted',
            title: 'Engineer Accepted Assignment',
            description: 'Electrician dispatched with IP66 weather-proof enclosure box.',
            actorName: 'Kunal Dave',
            actorRole: 'Site Engineer',
            timestamp: now.subtract(const Duration(hours: 14)),
          ),
        ],
      ),

      Hazard(
        id: 'HZD-2026-0043',
        title: 'Loose couplers & unbraced scaffold standards on Bay 3',
        category: HazardCategory.scaffoldingDefect,
        site: 'Sarjan Sky Tower',
        workArea: 'Tower B - Foundation Zone',
        exactLocation: 'Scaffold Tower Bay 3, external facade',
        description:
            'Diagonal bracing removed on two levels to allow material movement. Scaffold shows noticeable sway.',
        severity: HazardSeverity.high,
        priority: HazardPriority.p2High,
        immediateRisks: const [
          'Structural Collapse',
          'Fall from Height',
        ],
        workActivity: 'Scaffolding & Cladding',
        reportedBy: 'Manoj Sharma',
        reportedByRole: 'Safety Supervisor',
        reportedAt: now.subtract(const Duration(hours: 8)),
        attachments: const [
          'assets/images/hazards/scaffold_defect_1.jpg',
        ],
        immediateControls:
            'Red "DO NOT USE" Scafftag fitted. Ladder access blocked.',
        workStoppageRequired: false,
        assignedSiteEngineer: null,
        assignedEngineerId: null,
        targetResolutionDate: now.add(const Duration(days: 2)),
        additionalRemarks: 'Third party scaffolding inspector visit scheduled tomorrow.',
        workflowStatus: HazardWorkflowStatus.reported,
        resolutionStatus: ResolutionStatus.pendingAssignment,
        verificationStatus: VerificationStatus.notStarted,
        timeline: [
          HazardTimelineEvent(
            id: 'evt_201',
            eventType: 'reported',
            title: 'Hazard Reported',
            description: 'Scaffold structural defect tagged with red tag.',
            actorName: 'Manoj Sharma',
            actorRole: 'Safety Supervisor',
            timestamp: now.subtract(const Duration(hours: 8)),
          ),
        ],
      ),

      Hazard(
        id: 'HZD-2026-0044',
        title: 'Deep excavation trench without shoring or edge berm',
        category: HazardCategory.excavationTrenching,
        site: 'Riverfront Complex',
        workArea: 'Commercial Plaza Block 1',
        exactLocation: 'South retention trench, Grid D-8 to D-12',
        description:
            'Trench depth exceeds 2.2 meters in loose saturated soil without trench box or proper 1:1 benching.',
        severity: HazardSeverity.critical,
        priority: HazardPriority.p1Immediate,
        immediateRisks: const [
          'Trench / Cave-in',
          'Structural Collapse',
        ],
        workActivity: 'Excavation & Pipe Laying',
        reportedBy: 'Rajesh Patel',
        reportedByRole: 'Safety Officer',
        reportedAt: now.subtract(const Duration(days: 3)),
        attachments: const [
          'assets/images/hazards/trench_1.jpg',
        ],
        immediateControls:
            'Immediate evacuation of pipe laying crew. Excavator powered down.',
        workStoppageRequired: true,
        assignedSiteEngineer: 'Rahul Verma',
        assignedEngineerId: 'eng_002',
        assignmentDate: now.subtract(const Duration(days: 3)),
        targetResolutionDate: now.subtract(const Duration(hours: 6)),
        additionalRemarks:
            'Soil testing indicates high water table and loose sand layers.',
        workflowStatus: HazardWorkflowStatus.correctionRequired,
        resolutionStatus: ResolutionStatus.returnedForCorrection,
        verificationStatus: VerificationStatus.rejected,
        resolution: HazardResolution(
          hazardId: 'HZD-2026-0044',
          requiredCorrectiveAction:
              'Install hydraulic aluminum trench shoring or slope back banks at 45 degrees before entering.',
          workCompleted:
              'Installed timber planks along 4 meters of trench and placed warning cones.',
          rootCause: 'Subcontractor did not allocate budget for trench boxes.',
          resolutionNotes:
              'Temporary timber boards installed. Requested permission to enter.',
          beforePhotos: const ['assets/images/hazards/trench_1.jpg'],
          afterPhotos: const ['assets/images/hazards/trench_timber_patch.jpg'],
          completionDate: now.subtract(const Duration(days: 1)),
          submittedBy: 'Rahul Verma',
          submittedByRole: 'Site Engineer',
          supportingDocuments: const ['Timber_Delivery_Challan.pdf'],
        ),
        verification: HazardVerification(
          hazardId: 'HZD-2026-0044',
          checklistItems: const {
            'Physical inspection conducted on site': true,
            'Corrective works adhere to site safety standard': false,
            'Structural / soil stability test passed': false,
            'Housekeeping & perimeter secure': true,
            'Safe for workers to resume activity': false,
          },
          evidenceReviewed: true,
          isApproved: false,
          verificationNotes:
              'REJECTED: Timber boards are uncertified and unsupported by horizontal struts. Soil is slipping behind planks. Hydraulic trench boxes or 45-degree benching is non-negotiable. Return for proper engineered shoring.',
          verifiedBy: 'Rajesh Patel',
          verifiedByRole: 'Safety Officer',
          verificationTimestamp: now.subtract(const Duration(hours: 10)),
        ),
        timeline: [
          HazardTimelineEvent(
            id: 'evt_301',
            eventType: 'reported',
            title: 'Hazard Reported',
            description: 'Trench cave-in risk reported with work stoppage.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 3)),
          ),
          HazardTimelineEvent(
            id: 'evt_302',
            eventType: 'assignmentCreated',
            title: 'Assignment Created',
            description: 'Assigned to Site Engineer Rahul Verma.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 3)),
          ),
          HazardTimelineEvent(
            id: 'evt_303',
            eventType: 'resolutionSubmitted',
            title: 'Resolution Submitted',
            description: 'Rahul Verma submitted timber boarding as resolution.',
            actorName: 'Rahul Verma',
            actorRole: 'Site Engineer',
            timestamp: now.subtract(const Duration(days: 1)),
          ),
          HazardTimelineEvent(
            id: 'evt_304',
            eventType: 'verificationStarted',
            title: 'Safety Verification Started',
            description: 'Safety Officer inspected trench on site.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(hours: 12)),
          ),
          HazardTimelineEvent(
            id: 'evt_305',
            eventType: 'verificationRejected',
            title: 'Safety Verification Rejected',
            description:
                'Returned for correction: Timber boards inadequate. Must install hydraulic trench boxes.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(hours: 10)),
            notes: 'Original report and all previous records retained in audit history.',
          ),
        ],
      ),

      Hazard(
        id: 'HZD-2026-0045',
        title: 'Defective hoist upper limit switch on Passenger Lift 2',
        category: HazardCategory.heavyMachinery,
        site: 'Metro Line Phase 4',
        workArea: 'North Terminal Pier 12',
        exactLocation: 'Pier 12 Material & Passenger Hoist Mast',
        description:
            'Upper travel limit switch jammed with concrete slurry, preventing automatic cutoff.',
        severity: HazardSeverity.high,
        priority: HazardPriority.p2High,
        immediateRisks: const [
          'Machinery Entrapment',
          'Structural Collapse',
        ],
        workActivity: 'Vertical Material Transport',
        reportedBy: 'Rajesh Patel',
        reportedByRole: 'Safety Officer',
        reportedAt: now.subtract(const Duration(days: 5)),
        attachments: const [
          'assets/images/hazards/hoist_switch_1.jpg',
        ],
        immediateControls:
            'Lift isolated and power key kept in site safety locker.',
        workStoppageRequired: true,
        assignedSiteEngineer: 'Amit Sharma',
        assignedEngineerId: 'eng_003',
        assignmentDate: now.subtract(const Duration(days: 5)),
        targetResolutionDate: now.subtract(const Duration(days: 3)),
        additionalRemarks: 'OEM technician called for replacement switch.',
        workflowStatus: HazardWorkflowStatus.closed,
        resolutionStatus: ResolutionStatus.completed,
        verificationStatus: VerificationStatus.approved,
        resolution: HazardResolution(
          hazardId: 'HZD-2026-0045',
          requiredCorrectiveAction:
              'Replace switch with IP67 sealed limit switch and perform drop test.',
          workCompleted:
              'Replaced switch with genuine OEM limit switch. Cleaned mast track. Performed 10 full-travel cycles and emergency stop tests.',
          rootCause: 'Wear and concrete splatter ingress due to missing cover.',
          resolutionNotes: 'Protective metal hood also installed over switch.',
          beforePhotos: const ['assets/images/hazards/hoist_switch_1.jpg'],
          afterPhotos: const ['assets/images/hazards/hoist_switch_new.jpg'],
          completionDate: now.subtract(const Duration(days: 4)),
          submittedBy: 'Amit Sharma',
          submittedByRole: 'Site Engineer',
          supportingDocuments: const [
            'OEM_Warranty_Switch.pdf',
            'Limit_Switch_Load_Test_Report.pdf',
          ],
        ),
        verification: HazardVerification(
          hazardId: 'HZD-2026-0045',
          checklistItems: const {
            'Physical inspection conducted on site': true,
            'Corrective works adhere to site safety standard': true,
            'Structural / electrical safety test passed': true,
            'Housekeeping & debris cleared': true,
            'Safe for workers to resume activity': true,
          },
          evidenceReviewed: true,
          isApproved: true,
          verificationNotes:
              'Physical inspection and dynamic cutoff test witnessed on site. Limit switch functioning within 50mm tolerance. Approved and authorized for closure.',
          verifiedBy: 'Rajesh Patel',
          verifiedByRole: 'Safety Officer',
          verificationTimestamp: now.subtract(const Duration(days: 3, hours: 2)),
        ),
        timeline: [
          HazardTimelineEvent(
            id: 'evt_401',
            eventType: 'reported',
            title: 'Hazard Reported',
            description: 'Hoist upper limit cutoff failure identified.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 5)),
          ),
          HazardTimelineEvent(
            id: 'evt_402',
            eventType: 'assignmentCreated',
            title: 'Assigned to Site Engineer',
            description: 'Assigned to Amit Sharma for plant rectification.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 5)),
          ),
          HazardTimelineEvent(
            id: 'evt_403',
            eventType: 'resolutionSubmitted',
            title: 'Resolution Submitted',
            description: 'New switch installed and tested by OEM.',
            actorName: 'Amit Sharma',
            actorRole: 'Site Engineer',
            timestamp: now.subtract(const Duration(days: 4)),
          ),
          HazardTimelineEvent(
            id: 'evt_404',
            eventType: 'verificationApproved',
            title: 'Safety Verification Approved',
            description: 'Safety Officer witnessed cutoff test and approved.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 3, hours: 2)),
          ),
          HazardTimelineEvent(
            id: 'evt_405',
            eventType: 'hazardClosed',
            title: 'Hazard Closed',
            description: 'Ticket closed in system. Lift cleared for active operation.',
            actorName: 'Rajesh Patel',
            actorRole: 'Safety Officer',
            timestamp: now.subtract(const Duration(days: 3, hours: 2)),
          ),
        ],
      ),

      Hazard(
        id: 'HZD-2026-0046',
        title: 'Workers entering basement without chin-strap helmets',
        category: HazardCategory.ppeViolation,
        site: 'Sarjan Sky Tower',
        workArea: 'Basement Excavation Bay',
        exactLocation: 'Basement Ramp Entry 2',
        description:
            'Three subcontracted labourers observed wearing loose unclipped helmets and sport shoes in active drilling zone.',
        severity: HazardSeverity.low,
        priority: HazardPriority.p4Low,
        immediateRisks: const [
          'Falling Objects / Debris',
        ],
        workActivity: 'Basement Waterproofing',
        reportedBy: 'Manoj Sharma',
        reportedByRole: 'Safety Supervisor',
        reportedAt: now.subtract(const Duration(days: 1, hours: 10)),
        attachments: const [],
        immediateControls:
            'Workers halted at entry checkpoint. Correct EN-certified PPE issued from store.',
        workStoppageRequired: false,
        assignedSiteEngineer: 'Kunal Dave',
        assignedEngineerId: 'eng_001',
        assignmentDate: now.subtract(const Duration(days: 1, hours: 8)),
        targetResolutionDate: now.add(const Duration(days: 3)),
        additionalRemarks: 'Labour contractor warned regarding PPE compliance repeat violations.',
        workflowStatus: HazardWorkflowStatus.assigned,
        resolutionStatus: ResolutionStatus.assigned,
        verificationStatus: VerificationStatus.notStarted,
        timeline: [
          HazardTimelineEvent(
            id: 'evt_501',
            eventType: 'reported',
            title: 'Hazard Reported',
            description: 'PPE non-compliance logged at entry bay.',
            actorName: 'Manoj Sharma',
            actorRole: 'Safety Supervisor',
            timestamp: now.subtract(const Duration(days: 1, hours: 10)),
          ),
          HazardTimelineEvent(
            id: 'evt_502',
            eventType: 'assignmentCreated',
            title: 'Assignment Created',
            description: 'Assigned to Kunal Dave for subcontractor tool-box-talk.',
            actorName: 'Manoj Sharma',
            actorRole: 'Safety Supervisor',
            timestamp: now.subtract(const Duration(days: 1, hours: 8)),
          ),
        ],
      ),
    ]);
  }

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

    final hasEngineer = hazard.assignedSiteEngineer != null &&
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
    if (index == -1) throw Exception('Hazard not found: ${resolution.hazardId}');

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
    if (index == -1) throw Exception('Hazard not found: ${verification.hazardId}');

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
        description: 'Escalated to Project In-Charge / Senior Safety Management by $escalatedBy.',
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
        .where((e) =>
            eventType == null ||
            eventType.isEmpty ||
            e.eventType.toUpperCase() == eventType.toUpperCase())
        .toList();
    return (items: items, nextCursor: null);
  }
}
