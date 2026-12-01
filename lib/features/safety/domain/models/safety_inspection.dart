import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';

enum InspectionFrequency {
  daily('Daily Routine'),
  weekly('Weekly Safety Audit'),
  monthly('Monthly Comprehensive'),
  adHoc('Ad-hoc / Surprise Inspection');

  final String label;
  const InspectionFrequency(this.label);
}

enum InspectionStatus {
  scheduled('Scheduled', Colors.blue, Icons.schedule_rounded),
  inProgress('In Progress', Colors.amber, Icons.pending_actions_rounded),
  passed('Passed / Compliant', AppPalette.success, Icons.check_circle_outline_rounded),
  failed('Failed / Actions Required', AppPalette.danger, Icons.warning_amber_rounded);

  final String label;
  final Color color;
  final IconData icon;
  const InspectionStatus(this.label, this.color, this.icon);
}

enum ChecklistItemResult {
  pass('Pass', AppPalette.success, Icons.check_circle_outline_rounded),
  fail('Fail', AppPalette.danger, Icons.cancel_outlined),
  notApplicable('N/A', Colors.grey, Icons.remove_circle_outline_rounded);

  final String label;
  final Color color;
  final IconData icon;
  const ChecklistItemResult(this.label, this.color, this.icon);
}

class InspectionChecklistItem extends Equatable {
  final String id;
  final String question;
  final String category;
  final ChecklistItemResult result;
  final String? remarks;
  final List<String> evidencePhotos;

  const InspectionChecklistItem({
    required this.id,
    required this.question,
    required this.category,
    this.result = ChecklistItemResult.pass,
    this.remarks,
    this.evidencePhotos = const [],
  });

  InspectionChecklistItem copyWith({
    String? id,
    String? question,
    String? category,
    ChecklistItemResult? result,
    String? remarks,
    List<String>? evidencePhotos,
  }) {
    return InspectionChecklistItem(
      id: id ?? this.id,
      question: question ?? this.question,
      category: category ?? this.category,
      result: result ?? this.result,
      remarks: remarks ?? this.remarks,
      evidencePhotos: evidencePhotos ?? this.evidencePhotos,
    );
  }

  @override
  List<Object?> get props => [id, question, category, result, remarks, evidencePhotos];
}

class SafetyInspection extends Equatable {
  final String id;
  final String title;
  final String checklistTemplate;
  final String site;
  final String workArea;
  final String inspectorName;
  final String inspectorRole;
  final InspectionFrequency frequency;
  final String scheduledDate;
  final String? completedDate;
  final InspectionStatus status;
  final List<InspectionChecklistItem> items;
  final List<String> findings;
  final String? overallRemarks;

  const SafetyInspection({
    required this.id,
    required this.title,
    required this.checklistTemplate,
    required this.site,
    required this.workArea,
    required this.inspectorName,
    required this.inspectorRole,
    required this.frequency,
    required this.scheduledDate,
    this.completedDate,
    required this.status,
    required this.items,
    this.findings = const [],
    this.overallRemarks,
  });

  String get assignedInspector => inspectorName;
  int get passCount => items.where((i) => i.result == ChecklistItemResult.pass).length;
  int get failCount => items.where((i) => i.result == ChecklistItemResult.fail).length;
  int get naCount => items.where((i) => i.result == ChecklistItemResult.notApplicable).length;

  SafetyInspection copyWith({
    String? id,
    String? title,
    String? checklistTemplate,
    String? site,
    String? workArea,
    String? inspectorName,
    String? inspectorRole,
    InspectionFrequency? frequency,
    String? scheduledDate,
    String? completedDate,
    InspectionStatus? status,
    List<InspectionChecklistItem>? items,
    List<String>? findings,
    String? overallRemarks,
  }) {
    return SafetyInspection(
      id: id ?? this.id,
      title: title ?? this.title,
      checklistTemplate: checklistTemplate ?? this.checklistTemplate,
      site: site ?? this.site,
      workArea: workArea ?? this.workArea,
      inspectorName: inspectorName ?? this.inspectorName,
      inspectorRole: inspectorRole ?? this.inspectorRole,
      frequency: frequency ?? this.frequency,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      completedDate: completedDate ?? this.completedDate,
      status: status ?? this.status,
      items: items ?? this.items,
      findings: findings ?? this.findings,
      overallRemarks: overallRemarks ?? this.overallRemarks,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        checklistTemplate,
        site,
        workArea,
        inspectorName,
        inspectorRole,
        frequency,
        scheduledDate,
        completedDate,
        status,
        items,
        findings,
        overallRemarks,
      ];
}
