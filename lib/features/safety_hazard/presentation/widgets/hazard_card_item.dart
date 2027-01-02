import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_document_image.dart';

class HazardCardItem extends StatelessWidget {
  final Hazard hazard;
  final AuthUser? currentUser;
  final VoidCallback onTap;
  final VoidCallback? onTrackResolutionTap;
  final VoidCallback? onVerifyTap;
  final VoidCallback? onResolveTap;

  const HazardCardItem({
    super.key,
    required this.hazard,
    this.currentUser,
    required this.onTap,
    this.onTrackResolutionTap,
    this.onVerifyTap,
    this.onResolveTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final severityColor = _severityColor(hazard.severity);

    final isCreator =
        currentUser == null ||
        hazard.isCreatedBy(
          employeeId: currentUser!.employeeId,
          principalId: currentUser!.id,
        );

    final canVerify =
        isCreator &&
        (hazard.workflowStatus == HazardWorkflowStatus.resolutionSubmitted ||
            hazard.workflowStatus == HazardWorkflowStatus.underVerification);

    final isAssignedToMe =
        currentUser == null ||
        hazard.assignedEngineerId == null ||
        hazard.assignedEngineerId!.trim().isEmpty ||
        hazard.assignedEngineerId!.trim() ==
            (currentUser!.employeeId ?? '').trim();

    final canResolve =
        isAssignedToMe &&
        (currentUser == null ||
            currentUser!.roleType == UserRole.siteEngineer ||
            currentUser!.roleType == UserRole.admin) &&
        (hazard.workflowStatus == HazardWorkflowStatus.assigned ||
            hazard.workflowStatus == HazardWorkflowStatus.correctionRequired);

    final photoRef = hazard.documentIds.isNotEmpty
        ? hazard.documentIds.first
        : (hazard.attachments.isNotEmpty ? hazard.attachments.first : null);

    final dateShort = DateFormat('dd MMM').format(hazard.reportedAt);
    final stageFilled = _stageCount(hazard.workflowStatus);
    final barColor = hazard.workflowStatus == HazardWorkflowStatus.closed
        ? AppPalette.success
        : severityColor;
    final subLine1 = '${hazard.displayCode} · ${hazard.displayStatusLabel}';
    final metaLine = [
      if (hazard.exactLocation.isNotEmpty) hazard.exactLocation,
      hazard.category.label,
    ].join(' · ');
    final reporter = hazard.reportedBy.trim();
    final assignee = (hazard.assignedSiteEngineer ?? '').trim();

    final VoidCallback primaryAction = (canResolve && onResolveTap != null)
        ? onResolveTap!
        : (canVerify && onVerifyTap != null)
            ? onVerifyTap!
            : (onTrackResolutionTap ?? onTap);
    final String primaryLabel = (canResolve && onResolveTap != null)
        ? SafetyStrings.resolve
        : (canVerify && onVerifyTap != null)
            ? SafetyStrings.verify
            : (onTrackResolutionTap != null
                ? SafetyStrings.track
                : SafetyStrings.viewDetails);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4.5),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.38 : 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 10, 11, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: photo thumbnail (or icon box) + title/code/meta + severity pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (photoRef != null)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: severityColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: HazardDocumentImage(
                          hazardId: hazard.id,
                          documentIdOrUrl: photoRef,
                          width: 44,
                          height: 44,
                          borderRadius: BorderRadius.circular(11),
                        ),
                      )
                    else
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: severityColor.withValues(
                            alpha: isDark ? 0.22 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _categoryIcon(hazard.category, hazard.severity),
                          size: 22,
                          color: severityColor,
                        ),
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  hazard.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: severityColor.withValues(
                                    alpha: isDark ? 0.24 : 0.13,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  hazard.severity.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: severityColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subLine1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 1.5),
                          Text(
                            metaLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Reporter & Assignee row
                Row(
                  children: [
                    if (reporter.isNotEmpty)
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'By: $reporter',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.8,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (reporter.isNotEmpty) const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.assignment_ind_outlined,
                            size: 13,
                            color: assignee.isNotEmpty
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              assignee.isNotEmpty
                                  ? 'Assigned: $assignee'
                                  : 'Unassigned',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.8,
                                fontWeight: assignee.isNotEmpty
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: assignee.isNotEmpty
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 7),

                // 5-segment workflow progress bar
                Row(
                  children: [
                    for (var i = 0; i < 5; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 3.5,
                          decoration: BoxDecoration(
                            color: i < stageFilled
                                ? barColor
                                : theme.colorScheme.outlineVariant
                                    .withValues(alpha: isDark ? 0.35 : 0.55),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 7),

                // Bottom row: overdue/date + soft tinted action pill
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hazard.isOverdue
                            ? 'Overdue · $dateShort'
                            : dateShort,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: hazard.isOverdue
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: hazard.isOverdue
                              ? AppPalette.danger
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: primaryAction,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5.5,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(
                            alpha: isDark ? 0.22 : 0.10,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              primaryLabel,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 13,
                              color: theme.colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _stageCount(HazardWorkflowStatus status) {
    switch (status) {
      case HazardWorkflowStatus.draft:
      case HazardWorkflowStatus.reported:
        return 1;
      case HazardWorkflowStatus.assigned:
        return 2;
      case HazardWorkflowStatus.correctionRequired:
        return 3;
      case HazardWorkflowStatus.resolutionSubmitted:
      case HazardWorkflowStatus.underVerification:
      case HazardWorkflowStatus.escalated:
        return 4;
      case HazardWorkflowStatus.closed:
        return 5;
    }
  }

  IconData _categoryIcon(HazardCategory category, HazardSeverity severity) {
    if (severity == HazardSeverity.critical) return Icons.warning_amber_rounded;
    final label = category.label.toUpperCase();
    if (label.contains('ELECTR')) return Icons.bolt_rounded;
    if (label.contains('SCAFF') || label.contains('FALL')) {
      return Icons.build_rounded;
    }
    if (label.contains('PPE')) return Icons.shield_outlined;
    if (label.contains('FIRE')) return Icons.local_fire_department_rounded;
    return Icons.health_and_safety_outlined;
  }

  Color _severityColor(HazardSeverity severity) {
    switch (severity) {
      case HazardSeverity.critical:
        return AppPalette.danger;
      case HazardSeverity.high:
        return const Color(0xFFF97316);
      case HazardSeverity.medium:
        return AppPalette.warning;
      case HazardSeverity.low:
        return AppPalette.info;
    }
  }
}
