import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';

enum TaskSourceType {
  hazard('Hazard Identification', Icons.warning_amber_rounded, Colors.deepOrange),
  incident('Incident / Accident', Icons.report_problem_outlined, AppPalette.danger),
  inspection('Safety Inspection', Icons.checklist_rounded, Colors.blue),
  audit('Safety Audit', Icons.assignment_turned_in_outlined, Colors.purple),
  ppe('PPE Inspection', Icons.security_rounded, Colors.teal),
  meeting('Toolbox Talk / Meeting', Icons.groups_rounded, Colors.indigo);

  final String label;
  final IconData icon;
  final Color color;
  const TaskSourceType(this.label, this.icon, this.color);
}

enum TaskPriority {
  critical('Critical', AppPalette.danger),
  high('High', Colors.deepOrange),
  medium('Medium', AppPalette.warning),
  low('Low', Colors.blue);

  final String label;
  final Color color;
  const TaskPriority(this.label, this.color);
}

enum TaskClassification {
  correctiveAction('Corrective Action (CAPA)'),
  preventiveAction('Preventive Action');

  final String label;
  const TaskClassification(this.label);
}

enum TaskStatus {
  open('Open', Colors.blue),
  inProgress('In Progress', Colors.amber),
  submitted('Submitted for Verification', Colors.teal),
  verified('Verified & Closed', AppPalette.success),
  closed('Closed', Colors.grey),
  overdue('Overdue', AppPalette.danger);

  final String label;
  final Color color;
  const TaskStatus(this.label, this.color);
}

enum TaskVerificationStatus {
  pending('Pending Verification', Colors.amber),
  verified('Verified & Approved', AppPalette.success),
  rejected('Rejected / Correction Required', AppPalette.danger);

  final String label;
  final Color color;
  const TaskVerificationStatus(this.label, this.color);
}

class SafetyTask extends Equatable {
  final String id;
  final String title;
  final String description;
  final TaskSourceType sourceType;
  final String sourceReference;
  final String assignedPerson;
  final String assignedPersonRole;
  final String assignedDepartment;
  final TaskPriority priority;
  final TaskClassification classification;
  final String targetDate;
  final String? submittedCompletionDate;
  final String? resolutionNotes;
  final List<String> evidenceAttachments;
  final TaskStatus status;
  final TaskVerificationStatus verificationStatus;
  final String? verifiedBy;
  final String? verifiedByRole;
  final String? reviewerRemarks;
  final String? decisionTimestamp;
  final List<String> auditTimeline;

  const SafetyTask({
    required this.id,
    required this.title,
    required this.description,
    required this.sourceType,
    required this.sourceReference,
    required this.assignedPerson,
    required this.assignedPersonRole,
    required this.assignedDepartment,
    required this.priority,
    required this.classification,
    required this.targetDate,
    this.submittedCompletionDate,
    this.resolutionNotes,
    this.evidenceAttachments = const [],
    required this.status,
    this.verificationStatus = TaskVerificationStatus.pending,
    this.verifiedBy,
    this.verifiedByRole,
    this.reviewerRemarks,
    this.decisionTimestamp,
    this.auditTimeline = const [],
  });

  bool get isOverdue => status == TaskStatus.overdue;

  SafetyTask copyWith({
    String? id,
    String? title,
    String? description,
    TaskSourceType? sourceType,
    String? sourceReference,
    String? assignedPerson,
    String? assignedPersonRole,
    String? assignedDepartment,
    TaskPriority? priority,
    TaskClassification? classification,
    String? targetDate,
    String? submittedCompletionDate,
    String? resolutionNotes,
    List<String>? evidenceAttachments,
    TaskStatus? status,
    TaskVerificationStatus? verificationStatus,
    String? verifiedBy,
    String? verifiedByRole,
    String? reviewerRemarks,
    String? decisionTimestamp,
    List<String>? auditTimeline,
  }) {
    return SafetyTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      sourceType: sourceType ?? this.sourceType,
      sourceReference: sourceReference ?? this.sourceReference,
      assignedPerson: assignedPerson ?? this.assignedPerson,
      assignedPersonRole: assignedPersonRole ?? this.assignedPersonRole,
      assignedDepartment: assignedDepartment ?? this.assignedDepartment,
      priority: priority ?? this.priority,
      classification: classification ?? this.classification,
      targetDate: targetDate ?? this.targetDate,
      submittedCompletionDate:
          submittedCompletionDate ?? this.submittedCompletionDate,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      evidenceAttachments: evidenceAttachments ?? this.evidenceAttachments,
      status: status ?? this.status,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedByRole: verifiedByRole ?? this.verifiedByRole,
      reviewerRemarks: reviewerRemarks ?? this.reviewerRemarks,
      decisionTimestamp: decisionTimestamp ?? this.decisionTimestamp,
      auditTimeline: auditTimeline ?? this.auditTimeline,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        sourceType,
        sourceReference,
        assignedPerson,
        assignedPersonRole,
        assignedDepartment,
        priority,
        classification,
        targetDate,
        submittedCompletionDate,
        resolutionNotes,
        evidenceAttachments,
        status,
        verificationStatus,
        verifiedBy,
        verifiedByRole,
        reviewerRemarks,
        decisionTimestamp,
        auditTimeline,
      ];
}
