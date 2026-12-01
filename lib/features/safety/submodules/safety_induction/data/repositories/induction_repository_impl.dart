import 'package:sarjan_construction/features/safety/submodules/safety_induction/domain/models/induction_models.dart';

abstract class InductionRepository {
  Future<List<InductionRecord>> getInductionRecords();
  Future<List<InductionSession>> getInductionSessions();
  Future<List<ToolboxTalk>> getToolboxTalks();
  Future<void> scheduleInduction(InductionRecord record);
  Future<void> completeSession(String sessionId);
  Future<InductionAssessment> submitAssessment(InductionAssessment assessment);
  Future<void> recordToolboxTalk(ToolboxTalk tbt);
}

class InductionRepositoryImpl implements InductionRepository {
  final List<InductionRecord> _records = [
    InductionRecord(
      id: 'IND-2026-001',
      labourId: 'LAB-0982',
      labourName: 'Ramesh Patel',
      trade: 'Mason',
      contractor: 'Apex Buildtech Ltd',
      inductionType: 'General Site Induction & Working at Heights',
      scheduledDate: DateTime.now().subtract(const Duration(days: 3)),
      completionDate: DateTime.now().subtract(const Duration(days: 3)),
      trainer: 'Vikas Sharma (Safety Officer)',
      status: InductionStatus.completed,
      validUntil: DateTime.now().add(const Duration(days: 362)),
      score: 90,
    ),
    InductionRecord(
      id: 'IND-2026-002',
      labourId: 'LAB-1044',
      labourName: 'Sanjay Kumar',
      trade: 'Electrician',
      contractor: 'PowerGrid Solutions',
      inductionType: 'Electrical Safety & Lockout-Tagout (LOTO)',
      scheduledDate: DateTime.now().add(const Duration(days: 1)),
      trainer: 'Anil Desai (Senior Safety Officer)',
      status: InductionStatus.scheduled,
    ),
    InductionRecord(
      id: 'IND-2026-003',
      labourId: 'LAB-1102',
      labourName: 'Mohd. Salim',
      trade: 'Scaffolder',
      contractor: 'SteelCore Contractors',
      inductionType: 'Scaffold Erection & Fall Protection',
      scheduledDate: DateTime.now().subtract(const Duration(days: 1)),
      trainer: 'Pooja Mehta (Safety Inspector)',
      status: InductionStatus.inProgress,
    ),
  ];

  final List<InductionSession> _sessions = [
    InductionSession(
      id: 'SES-01',
      sessionTitle: 'Tower B - High Rise Safety Induction',
      site: 'Sarjan Heights Phase 2',
      category: 'Work at Height & Fall Arrest',
      trainer: 'Vikas Sharma',
      dateTime: DateTime.now().add(const Duration(hours: 3)),
      language: 'Hindi & English',
      trainingMaterial: 'Video Modules, Harness Demonstration, Quiz',
      requiredAttendees: 25,
      attendeeIds: ['LAB-0982', 'LAB-1044', 'LAB-1102'],
      duration: '45 mins',
      isCompleted: false,
    ),
    InductionSession(
      id: 'SES-02',
      sessionTitle: 'Excavation & Trench Safety Protocol',
      site: 'Commercial Block A',
      category: 'Excavation & Shoring',
      trainer: 'Anil Desai',
      dateTime: DateTime.now().subtract(const Duration(days: 2)),
      language: 'Hindi',
      trainingMaterial: 'SOP Handout & Visual Checklist',
      requiredAttendees: 18,
      attendeeIds: ['LAB-0871', 'LAB-0752'],
      duration: '30 mins',
      isCompleted: true,
    ),
  ];

  final List<ToolboxTalk> _talks = [
    ToolboxTalk(
      id: 'TBT-101',
      topic: 'Daily Morning Heat Stress & Hydration Talk',
      site: 'Sarjan Heights Phase 2',
      workArea: 'Roof Slab Zone 3',
      dateTime: DateTime.now().subtract(const Duration(hours: 2)),
      presenter: 'Pooja Mehta',
      relatedHazard: 'High Ambient Temperature & Direct Sunlight',
      attendanceCount: 42,
      discussionNotes: 'Insisted on mandatory 15-min hydration breaks every 2 hours and electrolytes usage.',
      safetyInstructions: 'Report dizziness immediately to site first aider. Wear UV neck shades.',
      isCompleted: true,
    ),
    ToolboxTalk(
      id: 'TBT-102',
      topic: 'Lifting Operations & Crane Exclusion Zones',
      site: 'Commercial Block A',
      workArea: 'Tower Crane 2 Radius',
      dateTime: DateTime.now().add(const Duration(hours: 4)),
      presenter: 'Vikas Sharma',
      relatedHazard: 'Suspended Load Movement',
      attendanceCount: 20,
      discussionNotes: 'Review rigger hand signals and barricading of slewing radius.',
      safetyInstructions: 'Never walk under suspended precast panels.',
      isCompleted: false,
    ),
  ];

  @override
  Future<List<InductionRecord>> getInductionRecords() async => List.unmodifiable(_records);

  @override
  Future<List<InductionSession>> getInductionSessions() async => List.unmodifiable(_sessions);

  @override
  Future<List<ToolboxTalk>> getToolboxTalks() async => List.unmodifiable(_talks);

  @override
  Future<void> scheduleInduction(InductionRecord record) async {
    _records.insert(0, record);
  }

  @override
  Future<void> completeSession(String sessionId) async {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx != -1) {
      final s = _sessions[idx];
      _sessions[idx] = InductionSession(
        id: s.id,
        sessionTitle: s.sessionTitle,
        site: s.site,
        category: s.category,
        trainer: s.trainer,
        dateTime: s.dateTime,
        language: s.language,
        trainingMaterial: s.trainingMaterial,
        requiredAttendees: s.requiredAttendees,
        attendeeIds: s.attendeeIds,
        duration: s.duration,
        isCompleted: true,
      );
    }
  }

  @override
  Future<InductionAssessment> submitAssessment(InductionAssessment assessment) async {
    final idx = _records.indexWhere((r) => r.labourId == assessment.labourId);
    if (idx != -1) {
      _records[idx] = _records[idx].copyWith(
        status: assessment.result == AssessmentResult.passed
            ? InductionStatus.completed
            : InductionStatus.failed,
        score: assessment.score,
        completionDate: DateTime.now(),
        validUntil: assessment.result == AssessmentResult.passed
            ? DateTime.now().add(const Duration(days: 365))
            : null,
      );
    }
    return assessment;
  }

  @override
  Future<void> recordToolboxTalk(ToolboxTalk tbt) async {
    _talks.insert(0, tbt);
  }
}
