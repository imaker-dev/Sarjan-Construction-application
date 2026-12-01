import 'package:sarjan_construction/features/tasks/presentation/constants/tasks_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/tasks/domain/models/safety_task.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_bloc.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_event.dart';
import 'package:sarjan_construction/features/tasks/presentation/bloc/tasks_state.dart';

class ActionDetailsScreen extends StatefulWidget {
  final String taskId;

  const ActionDetailsScreen({
    super.key,
    required this.taskId,
  });

  @override
  State<ActionDetailsScreen> createState() => _ActionDetailsScreenState();
}

class _ActionDetailsScreenState extends State<ActionDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<TasksBloc, TasksState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppPalette.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<TasksBloc>().add(const ClearTasksMessagesEvent());
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppPalette.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<TasksBloc>().add(const ClearTasksMessagesEvent());
        }
      },
      builder: (context, state) {
        final taskList = state.allTasks.where((t) => t.id == widget.taskId).toList();
        if (taskList.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text(AppStrings.actionDetailsTitle)),
            body: const Center(child: Text(TasksStrings.actionTaskNotFound)),
          );
        }

        final task = taskList.first;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.id,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  AppStrings.screenIdSafety037,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: TasksStrings.shareActionDetails,
                icon: const Icon(Icons.share_outlined),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Action link for ${task.id} copied')),
                  );
                },
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(SizeUtil.getDynamicSpacing(context, 16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(context, task, theme, isDark),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                  _buildDetailsSection(context, task, theme, isDark),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                  _buildResponsibilityCard(context, task, theme, isDark),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                  if (task.resolutionNotes != null || task.status == TaskStatus.submitted || task.status == TaskStatus.verified) ...[
                    _buildResolutionSection(context, task, theme, isDark),
                    SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                  ],
                  if (task.verifiedBy != null || task.verificationStatus != TaskVerificationStatus.pending) ...[
                    _buildVerificationSection(context, task, theme, isDark),
                    SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                  ],
                  _buildTimelineSection(context, task, theme, isDark),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 80)),
                ],
              ),
            ),
          ),
          bottomNavigationBar: _buildBottomActions(context, task, theme, isDark),
        );
      },
    );
  }

  Widget _buildHeaderCard(BuildContext context, SafetyTask task, ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: task.sourceType.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(task.sourceType.icon, size: 14, color: task.sourceType.color),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          task.sourceType.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: task.sourceType.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: task.priority.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${task.priority.label} Priority',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: task.priority.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            task.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: task.status.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 4, backgroundColor: task.status.color),
                    const SizedBox(width: 6),
                    Text(
                      task.status.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: task.status.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  task.classification.label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context, SafetyTask task, ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_outlined, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  TasksStrings.descriptionRootCause,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            task.description,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Icon(Icons.link_rounded, size: 20, color: Colors.blueGrey),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  TasksStrings.linkedSource,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    task.sourceReference,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResponsibilityCard(BuildContext context, SafetyTask task, ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.people_alt_outlined, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  TasksStrings.responsibilityTargetDate,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                child: Text(
                  task.assignedPerson.isNotEmpty ? task.assignedPerson[0] : 'U',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.assignedPerson,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      '${task.assignedPersonRole} • ${task.assignedDepartment}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: task.isOverdue
                  ? AppPalette.danger.withValues(alpha: 0.1)
                  : theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  size: 20,
                  color: task.isOverdue ? AppPalette.danger : theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Target Completion Date: ${task.targetDate}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: task.isOverdue ? AppPalette.danger : theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        task.isOverdue
                            ? TasksStrings.overdueImmediateCorrectiveClosureRequired
                            : TasksStrings.standardResolutionWindowActive,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: task.isOverdue ? AppPalette.danger : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResolutionSection(BuildContext context, SafetyTask task, ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.task_alt_rounded, color: Colors.teal, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  TasksStrings.assigneeResolutionCompletionEvidence,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (task.submittedCompletionDate != null) ...[
            Text(
              'Submitted on: ${task.submittedCompletionDate}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            task.resolutionNotes ?? 'No detailed resolution notes submitted.',
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
          ),
          if (task.evidenceAttachments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Attached Proof / Photographs (${task.evidenceAttachments.length})',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: task.evidenceAttachments.map((file) {
                return Chip(
                  avatar: const Icon(Icons.image_outlined, size: 16),
                  label: Text(file, style: const TextStyle(fontSize: 11)),
                  backgroundColor: isDark ? AppPalette.darkDialog : AppPalette.grey200,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVerificationSection(BuildContext context, SafetyTask task, ThemeData theme, bool isDark) {
    final isApproved = task.verificationStatus == TaskVerificationStatus.verified;
    final color = isApproved ? AppPalette.success : AppPalette.danger;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isApproved ? Icons.verified_user_rounded : Icons.gpp_bad_rounded,
                color: color,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  task.verificationStatus.label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (task.verifiedBy != null) ...[
            Text(
              'Verified By: ${task.verifiedBy} (${task.verifiedByRole ?? "Safety Manager"})',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            if (task.decisionTimestamp != null)
              Text(
                'Timestamp: ${task.decisionTimestamp}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            const SizedBox(height: 8),
          ],
          if (task.reviewerRemarks != null && task.reviewerRemarks!.isNotEmpty) ...[
            Text(
              TasksStrings.safetyReviewRemarks,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              task.reviewerRemarks!,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.3),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimelineSection(BuildContext context, SafetyTask task, ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history_rounded, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  TasksStrings.activityAuditTrail,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (task.auditTimeline.isEmpty)
            Text(
              TasksStrings.noLoggedEventsYet,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            ...task.auditTimeline.reversed.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 3),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        entry,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.3),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget? _buildBottomActions(BuildContext context, SafetyTask task, ThemeData theme, bool isDark) {
    if (task.status == TaskStatus.verified || task.status == TaskStatus.closed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        child: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppPalette.success, size: 24),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                TasksStrings.actionIsVerifiedAndClosedBySafetyAuthori,
                style: TextStyle(
                  color: AppPalette.success,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (task.status == TaskStatus.open) ...[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<TasksBloc>().add(
                          AcceptTaskEvent(
                            taskId: task.id,
                            assigneeName: task.assignedPerson,
                          ),
                        );
                  },
                  icon: const Icon(Icons.handshake_outlined),
                  label: const Text(TasksStrings.btnAcceptAssignment),
                ),
              ),
            ] else if (task.status == TaskStatus.inProgress || task.status == TaskStatus.overdue) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showRequestExtensionDialog(context, task),
                  child: const Text(TasksStrings.btnExtension, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _showSubmitCompletionDialog(context, task),
                  child: const Text(TasksStrings.btnSubmitFix, overflow: TextOverflow.ellipsis),
                ),
              ),
            ] else if (task.status == TaskStatus.submitted) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showRejectDialog(context, task),
                  icon: const Icon(Icons.close_rounded, color: AppPalette.danger, size: 18),
                  label: const Text(
                    TasksStrings.reject,
                    style: TextStyle(color: AppPalette.danger),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showApproveDialog(context, task),
                  icon: const Icon(Icons.verified_rounded, size: 18),
                  label: const Text(TasksStrings.btnVerifyClose),
                  style: ElevatedButton.styleFrom(backgroundColor: AppPalette.success),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: TasksStrings.escalateToSafetyHead,
                icon: const Icon(Icons.report_gmailerrorred_rounded, color: AppPalette.warning),
                onPressed: () => _showEscalateDialog(context, task),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showSubmitCompletionDialog(BuildContext context, SafetyTask task) {
    final notesController = TextEditingController();
    final List<String> mockEvidence = ['photo_fix_01.jpg', 'inspection_signoff.pdf'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              left: 20,
              right: 20,
              top: 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    TasksStrings.submitCorrectiveFixForVerification,
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    TasksStrings.describeTheRectificationsCompletedAndAtt,
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: notesController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: TasksStrings.resolutionNotesDetails,
                      hintText: TasksStrings.eGScaffoldingGuardrailsReinstalledEdgeToeB,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    TasksStrings.attachedEvidenceProof,
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: mockEvidence.map((e) => Chip(label: Text(e, style: const TextStyle(fontSize: 11)))).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (notesController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text(TasksStrings.pleaseEnterResolutionNotes)),
                          );
                          return;
                        }
                        Navigator.of(ctx).pop();
                        context.read<TasksBloc>().add(
                              SubmitTaskCompletionEvent(
                                taskId: task.id,
                                notes: notesController.text.trim(),
                                evidence: mockEvidence,
                              ),
                            );
                      },
                      child: const Text(TasksStrings.btnSubmitForSafetyVerification),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRequestExtensionDialog(BuildContext context, SafetyTask task) {
    final reasonController = TextEditingController();
    DateTime newDate = DateTime.now().add(const Duration(days: 5));

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
                ),
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                  left: 20,
                  right: 20,
                  top: 16,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        TasksStrings.requestTargetDateExtension,
                        style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Theme.of(ctx).dividerColor),
                        ),
                        leading: const Icon(Icons.calendar_month_rounded),
                        title: const Text(TasksStrings.newTargetDate),
                        subtitle: Text(
                          '${newDate.year}-${newDate.month.toString().padLeft(2, '0')}-${newDate.day.toString().padLeft(2, '0')}',
                        ),
                        trailing: const Icon(Icons.edit_calendar_rounded),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: newDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 60)),
                          );
                          if (picked != null) {
                            setModalState(() {
                              newDate = picked;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: reasonController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: TasksStrings.txtExtensionJustificationReason,
                          hintText: TasksStrings.eGAwaitingCertifiedReplacementMaterialDeli,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            if (reasonController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(content: Text(TasksStrings.pleaseProvideAnExtensionJustification)),
                              );
                              return;
                            }
                            final formattedDate =
                                '${newDate.year}-${newDate.month.toString().padLeft(2, '0')}-${newDate.day.toString().padLeft(2, '0')}';
                            Navigator.of(ctx).pop();
                            context.read<TasksBloc>().add(
                                  RequestTaskExtensionEvent(
                                    taskId: task.id,
                                    newTargetDate: formattedDate,
                                    reason: reasonController.text.trim(),
                                  ),
                                );
                          },
                          child: const Text(TasksStrings.btnSubmitExtensionRequest),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showApproveDialog(BuildContext context, SafetyTask task) {
    final remarksController = TextEditingController(text: TasksStrings.siteInspectionCompletedRectificationCompli);

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.verified_rounded, color: AppPalette.success),
              SizedBox(width: 8),
              Expanded(child: Text(TasksStrings.verifyCloseAction, overflow: TextOverflow.ellipsis)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                TasksStrings.confirmThatTheCorrectiveActionHasBeenIns,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: remarksController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: TasksStrings.safetySignOffRemarks,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(TasksStrings.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppPalette.success),
              onPressed: () {
                Navigator.of(ctx).pop();
                context.read<TasksBloc>().add(
                      VerifyTaskCompletionEvent(
                        taskId: task.id,
                        isApproved: true,
                        reviewerName: 'Indrajitsinh Chhasatia',
                        reviewerRole: 'Safety Manager',
                        remarks: remarksController.text.trim(),
                      ),
                    );
              },
              child: const Text(TasksStrings.btnApproveClose),
            ),
          ],
        );
      },
    );
  }

  void _showRejectDialog(BuildContext context, SafetyTask task) {
    final remarksController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.gpp_bad_rounded, color: AppPalette.danger),
              SizedBox(width: 8),
              Expanded(child: Text(TasksStrings.rejectReturnForRework, overflow: TextOverflow.ellipsis)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                TasksStrings.specifyTheDeficienciesFoundDuringVerific,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: remarksController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: TasksStrings.reworkInstructions,
                  hintText: TasksStrings.eGGuardrailHeightDoesNotMeetMinimum11mRequ,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(TasksStrings.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppPalette.danger),
              onPressed: () {
                if (remarksController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text(TasksStrings.pleaseEnterReworkInstructions)),
                  );
                  return;
                }
                Navigator.of(ctx).pop();
                context.read<TasksBloc>().add(
                      VerifyTaskCompletionEvent(
                        taskId: task.id,
                        isApproved: false,
                        reviewerName: 'Indrajitsinh Chhasatia',
                        reviewerRole: 'Safety Manager',
                        remarks: remarksController.text.trim(),
                      ),
                    );
              },
              child: const Text(TasksStrings.btnRejectFix),
            ),
          ],
        );
      },
    );
  }

  void _showEscalateDialog(BuildContext context, SafetyTask task) {
    final reasonController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppPalette.warning),
              SizedBox(width: 8),
              Expanded(child: Text(TasksStrings.escalateToSafetyHead, overflow: TextOverflow.ellipsis)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                TasksStrings.escalateThisOverdueOrHighRiskNonComplian,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: TasksStrings.escalationReason,
                  hintText: TasksStrings.eGCriticalFallHazardUnresolvedBeyond48Hour,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(TasksStrings.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppPalette.warning),
              onPressed: () {
                if (reasonController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text(TasksStrings.pleaseEnterAnEscalationReason)),
                  );
                  return;
                }
                Navigator.of(ctx).pop();
                context.read<TasksBloc>().add(
                      EscalateTaskEvent(
                        taskId: task.id,
                        reason: reasonController.text.trim(),
                      ),
                    );
              },
              child: const Text(TasksStrings.btnEscalateAction),
            ),
          ],
        );
      },
    );
  }
}
