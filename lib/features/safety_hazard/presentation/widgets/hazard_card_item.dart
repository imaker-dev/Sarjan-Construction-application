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
    final dateFormat = DateFormat('dd MMM, hh:mm a');

    final severityColor = _severityColor(hazard.severity);
    final statusColor = _statusColor(hazard.workflowStatus);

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

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hazard.isOverdue
              ? AppPalette.danger.withValues(alpha: 0.45)
              : (isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.18)),
          width: hazard.isOverdue ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Compact header row
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.03)
                      : Colors.grey.withValues(alpha: 0.04),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14),
                  ),
                ),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        hazard.displayCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: severityColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        hazard.severity.label.toUpperCase(),
                        style: TextStyle(
                          color: severityColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 9.5,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        hazard.displayStatusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              // Compact body: thumbnail + title/meta
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (photoRef != null) ...[
                      HazardDocumentImage(
                        hazardId: hazard.id,
                        documentIdOrUrl: photoRef,
                        width: 66,
                        height: 66,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hazard.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Icon(
                                Icons.category_outlined,
                                size: 12,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  hazard.category.label,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.primary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (hazard.exactLocation.isNotEmpty) ...[
                                const Text(
                                  ' • ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    hazard.exactLocation,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                dateFormat.format(hazard.reportedAt),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                              if (hazard.assignedSiteEngineer != null) ...[
                                const Text(
                                  ' • ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    hazard.assignedSiteEngineer!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF3B82F6),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Compact action footer
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? Colors.white10
                          : Colors.grey.withValues(alpha: 0.14),
                    ),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: onTap,
                        icon: const Icon(Icons.visibility_outlined, size: 14),
                        label: const Text(
                          SafetyStrings.viewDetails,
                          style: TextStyle(fontSize: 11.5),
                        ),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                      if (canResolve && onResolveTap != null)
                        ElevatedButton.icon(
                          onPressed: onResolveTap,
                          icon: const Icon(Icons.engineering_rounded, size: 13),
                          label: const Text(
                            SafetyStrings.resolve,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                        ),
                      if (canVerify && onVerifyTap != null)
                        ElevatedButton.icon(
                          onPressed: onVerifyTap,
                          icon: const Icon(Icons.fact_check_rounded, size: 13),
                          label: const Text(
                            SafetyStrings.verify,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppPalette.success,
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                        ),
                      if (!canVerify &&
                          !canResolve &&
                          onTrackResolutionTap != null)
                        TextButton.icon(
                          onPressed: onTrackResolutionTap,
                          icon: const Icon(Icons.timeline_rounded, size: 14),
                          label: const Text(
                            SafetyStrings.track,
                            style: TextStyle(fontSize: 11.5),
                          ),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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

  Color _statusColor(HazardWorkflowStatus status) {
    switch (status) {
      case HazardWorkflowStatus.draft:
        return Colors.grey;
      case HazardWorkflowStatus.reported:
        return const Color(0xFFF59E0B);
      case HazardWorkflowStatus.assigned:
        return const Color(0xFF3B82F6);
      case HazardWorkflowStatus.resolutionSubmitted:
        return const Color(0xFF8B5CF6);
      case HazardWorkflowStatus.underVerification:
        return const Color(0xFF8B5CF6);
      case HazardWorkflowStatus.correctionRequired:
        return AppPalette.danger;
      case HazardWorkflowStatus.escalated:
        return Colors.deepPurple;
      case HazardWorkflowStatus.closed:
        return AppPalette.success;
    }
  }
}
