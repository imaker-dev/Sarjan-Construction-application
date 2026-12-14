import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';

class HazardCardItem extends StatelessWidget {
  final Hazard hazard;
  final AuthUser? currentUser;
  final VoidCallback onTap;
  final VoidCallback? onAssignTap;
  final VoidCallback? onTrackResolutionTap;
  final VoidCallback? onVerifyTap;
  final VoidCallback? onResolveTap;

  const HazardCardItem({
    super.key,
    required this.hazard,
    this.currentUser,
    required this.onTap,
    this.onAssignTap,
    this.onTrackResolutionTap,
    this.onVerifyTap,
    this.onResolveTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final targetDateFormat = DateFormat('dd MMM yyyy');

    final severityColor = _severityColor(hazard.severity);
    final statusColor = _statusColor(hazard.workflowStatus);

    final canAssign = currentUser == null ||
        currentUser!.roleType == UserRole.safetyOfficer ||
        currentUser!.roleType == UserRole.safetySupervisor ||
        currentUser!.roleType == UserRole.safetyManager ||
        currentUser!.roleType == UserRole.admin;

    final canVerify = (currentUser == null ||
            currentUser!.roleType == UserRole.safetyOfficer ||
            currentUser!.roleType == UserRole.safetyManager ||
            currentUser!.roleType == UserRole.admin) &&
        (hazard.workflowStatus == HazardWorkflowStatus.resolutionSubmitted ||
            hazard.workflowStatus == HazardWorkflowStatus.underVerification);

    final canResolve = (currentUser == null ||
            currentUser!.roleType == UserRole.siteEngineer ||
            currentUser!.roleType == UserRole.admin) &&
        (hazard.workflowStatus == HazardWorkflowStatus.assigned ||
            hazard.workflowStatus == HazardWorkflowStatus.correctionRequired);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hazard.isOverdue
              ? AppPalette.danger.withValues(alpha: 0.5)
              : (isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2)),
          width: hazard.isOverdue ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.03)
                      : Colors.grey.withValues(alpha: 0.04),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        Flexible(
                          child: Text(
                            hazard.displayCode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3.5),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: statusColor.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              hazard.workflowStatus.label,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [

                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: severityColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: severityColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                size: 12,
                                color: severityColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                hazard.severity.label.toUpperCase(),
                                style: TextStyle(
                                  color: severityColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white10 : Colors.black12,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            hazard.priority.label.split(' - ').first,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      hazard.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.category_outlined,
                                size: 12,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                hazard.category.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (hazard.workStoppageRequired)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: AppPalette.danger.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.front_hand_rounded,
                                    size: 11, color: AppPalette.danger),
                                SizedBox(width: 3),
                                Text(
                                  SafetyHazardStrings.workStopped,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppPalette.danger,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${hazard.site} • ${hazard.workArea}',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.75),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : Colors.grey.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [

                              Expanded(
                                child: Row(
                                  children: [
                                    const Icon(Icons.person_outline_rounded,
                                        size: 14, color: Colors.grey),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            SafetyHazardStrings.reportedBy,
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey),
                                          ),
                                          Text(
                                            hazard.reportedBy,
                                            style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.engineering_outlined,
                                      size: 14,
                                      color:
                                          hazard.assignedSiteEngineer != null
                                              ? const Color(0xFF3B82F6)
                                              : Colors.grey,
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            SafetyHazardStrings.siteEngineer,
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey),
                                          ),
                                          Text(
                                            hazard.assignedSiteEngineer ??
                                                'Unassigned',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  hazard.assignedSiteEngineer ==
                                                          null
                                                      ? AppPalette.warning
                                                      : null,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [

                              Expanded(
                                child: Row(
                                  children: [
                                    const Icon(Icons.schedule_rounded,
                                        size: 13, color: Colors.grey),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            SafetyHazardStrings.reportedDate,
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey),
                                          ),
                                          Text(
                                            dateFormat
                                                .format(hazard.reportedAt),
                                            style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.event_outlined,
                                      size: 13,
                                      color: hazard.isOverdue
                                          ? AppPalette.danger
                                          : Colors.grey,
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Text(
                                                SafetyHazardStrings.targetDate,
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.grey),
                                              ),
                                              if (hazard.isOverdue) ...[
                                                const SizedBox(width: 4),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                          horizontal: 4,
                                                          vertical: 1),
                                                  decoration: BoxDecoration(
                                                    color: AppPalette.danger,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4),
                                                  ),
                                                  child: const Text(
                                                    SafetyHazardStrings.overdue,
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 8.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          Text(
                                            targetDateFormat.format(
                                                hazard.targetResolutionDate),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: hazard.isOverdue
                                                  ? AppPalette.danger
                                                  : null,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [

                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.grey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.build_circle_outlined,
                                    size: 12,
                                    color: _resolutionStatusColor(
                                        hazard.resolutionStatus)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Res: ${hazard.resolutionStatus.label}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: _resolutionStatusColor(
                                          hazard.resolutionStatus),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.grey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.verified_outlined,
                                    size: 12,
                                    color: _verificationStatusColor(
                                        hazard.verificationStatus)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Ver: ${hazard.verificationStatus.label}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: _verificationStatusColor(
                                          hazard.verificationStatus),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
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

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? Colors.white10
                          : Colors.grey.withValues(alpha: 0.15),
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
                        icon: const Icon(Icons.visibility_outlined, size: 15),
                        label: const Text(SafetyStrings.viewDetails,
                            style: TextStyle(fontSize: 12)),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),

                      if (canAssign) ...[
                        TextButton.icon(
                          onPressed: onAssignTap,
                          icon: const Icon(Icons.person_add_alt_1_outlined,
                              size: 15),
                          label: Text(
                            hazard.assignedSiteEngineer == null
                                ? SafetyHazardStrings.assign
                                : SafetyHazardStrings.reassign,
                            style: const TextStyle(fontSize: 12),
                          ),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),
                      ],

                      if (canResolve && onResolveTap != null) ...[
                        ElevatedButton.icon(
                          onPressed: onResolveTap,
                          icon: const Icon(Icons.engineering_rounded, size: 14),
                          label: const Text(SafetyStrings.resolve,
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                        ),
                      ],

                      if (canVerify && onVerifyTap != null) ...[
                        ElevatedButton.icon(
                          onPressed: onVerifyTap,
                          icon: const Icon(Icons.fact_check_rounded, size: 14),
                          label: const Text(SafetyStrings.verify,
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppPalette.success,
                            foregroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                        ),
                      ],

                      if (!canVerify && !canResolve && onTrackResolutionTap != null) ...[
                        TextButton.icon(
                          onPressed: onTrackResolutionTap,
                          icon: const Icon(Icons.timeline_rounded, size: 15),
                          label: const Text(SafetyStrings.track,
                              style: TextStyle(fontSize: 12)),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),
                      ],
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

  Color _resolutionStatusColor(ResolutionStatus status) {
    switch (status) {
      case ResolutionStatus.pendingAssignment:
        return Colors.grey;
      case ResolutionStatus.assigned:
      case ResolutionStatus.workInProgress:
        return const Color(0xFF3B82F6);
      case ResolutionStatus.submitted:
        return const Color(0xFF8B5CF6);
      case ResolutionStatus.returnedForCorrection:
        return AppPalette.danger;
      case ResolutionStatus.completed:
        return AppPalette.success;
    }
  }

  Color _verificationStatusColor(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.notStarted:
        return Colors.grey;
      case VerificationStatus.underVerification:
        return const Color(0xFF8B5CF6);
      case VerificationStatus.approved:
        return AppPalette.success;
      case VerificationStatus.rejected:
        return AppPalette.danger;
    }
  }
}
