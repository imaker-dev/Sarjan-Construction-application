import 'package:sarjan_construction/features/tasks/domain/models/safety_task.dart';
import 'package:sarjan_construction/features/tasks/domain/repositories/tasks_repository.dart';

class TasksRepositoryImpl implements TasksRepository {
  final List<SafetyTask> _tasks = [
    const SafetyTask(
      id: 'ACT-2026-0101',
      title: 'Install cantilever safety net & toe-boards on Level 4',
      description:
          'Erect heavy-duty containment netting under cantilevered working platform on external face of Block B Level 4. Secure all loose toe-boards to prevent falling object hazards.',
      sourceType: TaskSourceType.hazard,
      sourceReference: 'HZD-2026-0042',
      assignedPerson: 'Rajesh Kumar',
      assignedPersonRole: 'Site Engineer',
      assignedDepartment: 'Civil Engineering',
      priority: TaskPriority.critical,
      classification: TaskClassification.correctiveAction,
      targetDate: 'Today, 04:00 PM',
      status: TaskStatus.inProgress,
      verificationStatus: TaskVerificationStatus.pending,
      auditTimeline: [
        'Created automatically from Hazard HZD-2026-0042 by P. K. Verma (Safety Officer) on 28 Oct 2026 08:30 AM',
        'Assigned to Rajesh Kumar (Site Engineer)',
        'Accepted by Rajesh Kumar on 28 Oct 2026 09:00 AM',
      ],
    ),
    const SafetyTask(
      id: 'ACT-2026-0102',
      title: 'Tower Crane #1 Hoist Wire Rope Lubrication & NDT Check',
      description:
          'Perform non-destructive testing (NDT) on primary hoist wire rope and re-lubricate drum sheaves following weekly machinery safety inspection.',
      sourceType: TaskSourceType.inspection,
      sourceReference: 'INSP-2026-0034',
      assignedPerson: 'Kunal Dave',
      assignedPersonRole: 'Plant & Machinery Engineer',
      assignedDepartment: 'Plant & Machinery',
      priority: TaskPriority.high,
      classification: TaskClassification.preventiveAction,
      targetDate: 'Tomorrow, 12:00 PM',
      status: TaskStatus.open,
      verificationStatus: TaskVerificationStatus.pending,
      auditTimeline: [
        'Generated from Weekly Inspection INSP-2026-0034 on 28 Oct 2026 10:15 AM',
      ],
    ),
    const SafetyTask(
      id: 'ACT-2026-0103',
      title: 'Replenish Burn Dressing & Eye Wash Station Kits at Camp B',
      description:
          'Audit and restock missing hydrogel burn dressings, sterile saline eye-wash bottles, and antacid tablets in accordance with site medical protocol.',
      sourceType: TaskSourceType.incident,
      sourceReference: 'INC-2026-0012',
      assignedPerson: 'Mohan Lal',
      assignedPersonRole: 'Store Executive',
      assignedDepartment: 'Store / Medical',
      priority: TaskPriority.medium,
      classification: TaskClassification.correctiveAction,
      targetDate: '29 Oct 2026, 05:00 PM',
      submittedCompletionDate: '28 Oct 2026, 02:30 PM',
      resolutionNotes:
          'Fully restocked 10 burn dressing packs and 4 bottles of sterile eye-wash from Central Store batch #BS-9912.',
      evidenceAttachments: [
        'first_aid_restock_signed_challan.pdf',
        'kit_photo_verification.jpg',
      ],
      status: TaskStatus.submitted,
      verificationStatus: TaskVerificationStatus.pending,
      auditTimeline: [
        'Logged following chemical flash near-miss on 27 Oct 2026',
        'Submitted for Safety Officer verification by Mohan Lal on 28 Oct 2026 02:30 PM',
      ],
    ),
    const SafetyTask(
      id: 'ACT-2026-0104',
      title: 'Erect Rigid Guardrail Barriers around Basement 2 Excavation Pit',
      description:
          'Install double-tier steel tube guardrails with toe-boards and reflective danger blinkers around deep foundation pit edge.',
      sourceType: TaskSourceType.audit,
      sourceReference: 'AUD-2026-0005',
      assignedPerson: 'Rajesh Kumar',
      assignedPersonRole: 'Site Engineer',
      assignedDepartment: 'Civil Engineering',
      priority: TaskPriority.critical,
      classification: TaskClassification.correctiveAction,
      targetDate: '27 Oct 2026, 06:00 PM',
      status: TaskStatus.overdue,
      verificationStatus: TaskVerificationStatus.pending,
      auditTimeline: [
        'Created from External Safety Audit AUD-2026-0005 on 25 Oct 2026',
        'Target date elapsed without submission. Flagged as OVERDUE.',
      ],
    ),
    const SafetyTask(
      id: 'ACT-2026-0105',
      title: 'Inspect & Replace Scratched Arc Welding Face Shields',
      description:
          'Gather all 14 face shields in Fabrication Yard B; replace 6 cracked filter lenses to ensure complete UV radiation compliance.',
      sourceType: TaskSourceType.ppe,
      sourceReference: 'PPE-2026-0089',
      assignedPerson: 'Prakash Rao',
      assignedPersonRole: 'Safety Officer',
      assignedDepartment: 'Safety & Control',
      priority: TaskPriority.low,
      classification: TaskClassification.preventiveAction,
      targetDate: '30 Oct 2026, 03:00 PM',
      submittedCompletionDate: '28 Oct 2026, 11:00 AM',
      resolutionNotes:
          'All 6 damaged face shields replaced with EN 175 compliant welding shields. Verified in service.',
      evidenceAttachments: ['ppe_inspection_log_oct28.pdf'],
      status: TaskStatus.verified,
      verificationStatus: TaskVerificationStatus.verified,
      verifiedBy: 'Rajesh Sharma',
      verifiedByRole: 'Safety Manager',
      reviewerRemarks: 'Verified on-site. PPE compliance restored.',
      decisionTimestamp: '28 Oct 2026, 01:15 PM',
      auditTimeline: [
        'Logged by Prakash Rao on 26 Oct 2026',
        'Submitted on 28 Oct 2026',
        'Verified and Closed by Rajesh Sharma (Safety Manager) on 28 Oct 2026 01:15 PM',
      ],
    ),
    const SafetyTask(
      id: 'ACT-2026-0106',
      title: 'Erect Multilingual Electrical Safety Signboards at Distribution Board 4',
      description:
          'Mount Hindi, Gujarati, and English cautionary danger signage with 415V designation and emergency contact numbers at Main Distribution Board.',
      sourceType: TaskSourceType.meeting,
      sourceReference: 'MTG-2026-0021',
      assignedPerson: 'Suresh Kumar Sharma',
      assignedPersonRole: 'Electrician',
      assignedDepartment: 'MEP / Electrical',
      priority: TaskPriority.medium,
      classification: TaskClassification.preventiveAction,
      targetDate: '31 Oct 2026, 05:00 PM',
      status: TaskStatus.open,
      verificationStatus: TaskVerificationStatus.pending,
      auditTimeline: [
        'Action item recorded from Weekly Safety Meeting MTG-2026-0021 on 27 Oct 2026',
      ],
    ),
  ];

  @override
  Future<List<SafetyTask>> getTasks() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List.from(_tasks);
  }

  @override
  Future<void> createTask(SafetyTask task) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _tasks.insert(0, task);
  }

  @override
  Future<void> acceptTask(String taskId, String assigneeName) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final timeline = List<String>.from(task.auditTimeline)
        ..add('Assignment accepted by $assigneeName on Today');
      _tasks[index] = task.copyWith(
        status: TaskStatus.inProgress,
        auditTimeline: timeline,
      );
    }
  }

  @override
  Future<void> updateTaskProgress(String taskId, String progressNotes) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final timeline = List<String>.from(task.auditTimeline)
        ..add('Progress update: "$progressNotes" on Today');
      _tasks[index] = task.copyWith(
        resolutionNotes: progressNotes,
        status: TaskStatus.inProgress,
        auditTimeline: timeline,
      );
    }
  }

  @override
  Future<void> submitTaskCompletion(
      String taskId, String notes, List<String> evidence) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final timeline = List<String>.from(task.auditTimeline)
        ..add('Submitted completion with ${evidence.length} evidence attachments on Today');
      _tasks[index] = task.copyWith(
        status: TaskStatus.submitted,
        resolutionNotes: notes,
        evidenceAttachments: evidence,
        submittedCompletionDate: 'Today, ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
        auditTimeline: timeline,
      );
    }
  }

  @override
  Future<void> requestExtension(
      String taskId, String newTargetDate, String reason) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final timeline = List<String>.from(task.auditTimeline)
        ..add('Extension requested to $newTargetDate. Reason: "$reason"');
      _tasks[index] = task.copyWith(
        targetDate: newTargetDate,
        auditTimeline: timeline,
      );
    }
  }

  @override
  Future<void> verifyTaskCompletion({
    required String taskId,
    required bool isApproved,
    required String reviewerName,
    required String reviewerRole,
    required String remarks,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final timeline = List<String>.from(task.auditTimeline)
        ..add(isApproved
            ? 'Verified & Approved by $reviewerName ($reviewerRole): "$remarks"'
            : 'Rejected & Returned by $reviewerName ($reviewerRole): "$remarks"');
      _tasks[index] = task.copyWith(
        status: isApproved ? TaskStatus.verified : TaskStatus.inProgress,
        verificationStatus: isApproved
            ? TaskVerificationStatus.verified
            : TaskVerificationStatus.rejected,
        verifiedBy: reviewerName,
        verifiedByRole: reviewerRole,
        reviewerRemarks: remarks,
        decisionTimestamp: 'Today, ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
        auditTimeline: timeline,
      );
    }
  }

  @override
  Future<void> escalateTask(String taskId, String reason) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final timeline = List<String>.from(task.auditTimeline)
        ..add('Escalated to Project In-charge & Safety Manager. Reason: "$reason"');
      _tasks[index] = task.copyWith(
        priority: TaskPriority.critical,
        auditTimeline: timeline,
      );
    }
  }
}
