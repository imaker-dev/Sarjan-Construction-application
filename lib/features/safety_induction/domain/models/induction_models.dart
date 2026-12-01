enum InductionStatus {
  scheduled,
  inProgress,
  completed,
  failed,
  expired,
}

enum AssessmentResult {
  passed,
  failed,
  retakeAllowed,
}

class InductionRecord {
  final String id;
  final String labourId;
  final String labourName;
  final String trade;
  final String contractor;
  final String inductionType;
  final DateTime scheduledDate;
  final DateTime? completionDate;
  final String trainer;
  final InductionStatus status;
  final DateTime? validUntil;
  final int? score;

  const InductionRecord({
    required this.id,
    required this.labourId,
    required this.labourName,
    required this.trade,
    required this.contractor,
    required this.inductionType,
    required this.scheduledDate,
    this.completionDate,
    required this.trainer,
    required this.status,
    this.validUntil,
    this.score,
  });

  InductionRecord copyWith({
    String? id,
    String? labourId,
    String? labourName,
    String? trade,
    String? contractor,
    String? inductionType,
    DateTime? scheduledDate,
    DateTime? completionDate,
    String? trainer,
    InductionStatus? status,
    DateTime? validUntil,
    int? score,
  }) {
    return InductionRecord(
      id: id ?? this.id,
      labourId: labourId ?? this.labourId,
      labourName: labourName ?? this.labourName,
      trade: trade ?? this.trade,
      contractor: contractor ?? this.contractor,
      inductionType: inductionType ?? this.inductionType,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      completionDate: completionDate ?? this.completionDate,
      trainer: trainer ?? this.trainer,
      status: status ?? this.status,
      validUntil: validUntil ?? this.validUntil,
      score: score ?? this.score,
    );
  }
}

class InductionSession {
  final String id;
  final String sessionTitle;
  final String site;
  final String category;
  final String trainer;
  final DateTime dateTime;
  final String language;
  final String trainingMaterial;
  final int requiredAttendees;
  final List<String> attendeeIds;
  final String duration;
  final bool isCompleted;

  const InductionSession({
    required this.id,
    required this.sessionTitle,
    required this.site,
    required this.category,
    required this.trainer,
    required this.dateTime,
    required this.language,
    required this.trainingMaterial,
    required this.requiredAttendees,
    required this.attendeeIds,
    required this.duration,
    required this.isCompleted,
  });
}

class AssessmentQuestion {
  final String id;
  final String questionText;
  final List<String> options;
  final int correctOptionIndex;

  const AssessmentQuestion({
    required this.id,
    required this.questionText,
    required this.options,
    required this.correctOptionIndex,
  });
}

class InductionAssessment {
  final String id;
  final String labourId;
  final String labourName;
  final String sessionId;
  final List<AssessmentQuestion> questions;
  final Map<int, int> selectedAnswers;
  final int score;
  final int passMark;
  final AssessmentResult result;
  final int attemptNumber;
  final DateTime assessedAt;

  const InductionAssessment({
    required this.id,
    required this.labourId,
    required this.labourName,
    required this.sessionId,
    required this.questions,
    required this.selectedAnswers,
    required this.score,
    required this.passMark,
    required this.result,
    required this.attemptNumber,
    required this.assessedAt,
  });
}

class ToolboxTalk {
  final String id;
  final String topic;
  final String site;
  final String workArea;
  final DateTime dateTime;
  final String presenter;
  final String relatedHazard;
  final int attendanceCount;
  final String discussionNotes;
  final String safetyInstructions;
  final bool isCompleted;

  const ToolboxTalk({
    required this.id,
    required this.topic,
    required this.site,
    required this.workArea,
    required this.dateTime,
    required this.presenter,
    required this.relatedHazard,
    required this.attendanceCount,
    required this.discussionNotes,
    required this.safetyInstructions,
    required this.isCompleted,
  });
}
