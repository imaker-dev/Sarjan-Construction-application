import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/widgets/labour_photo_widget.dart';

class LabourCardItem extends StatelessWidget {
  final Labour labour;
  final VoidCallback onTap;
  final VoidCallback onViewCard;

  const LabourCardItem({
    super.key,
    required this.labour,
    required this.onTap,
    required this.onViewCard,
  });

  String _humanize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    final attendanceColor = _attendanceColor(labour.attendanceStatus);
    final isBlocked = labour.cardStatus != LabourCardStatus.active;
    final subLine1 = [
      labour.idDocNumber.isNotEmpty ? labour.idDocNumber : labour.id,
      _humanize(labour.skillCategory),
      if (labour.contractor.isNotEmpty) _humanize(labour.contractor),
    ].join(' · ');

    return Container(
      decoration: BoxDecoration(
        color: isBlocked
            ? Color.alphaBlend(
                AppPalette.danger.withValues(alpha: isDark ? 0.10 : 0.03),
                theme.cardColor,
              )
            : theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isBlocked
              ? AppPalette.danger.withValues(alpha: 0.42)
              : theme.colorScheme.outlineVariant
                  .withValues(alpha: isDark ? 0.38 : 0.45),
          width: isBlocked ? 1.3 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.045),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: rounded square photo/initials + name/meta + pending pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LabourPhotoAvatar(
                      key: ValueKey(
                        '${labour.id}|${labour.photoDocumentId ?? ''}',
                      ),
                      name: labour.name,
                      photoUrl: labour.photoUrl,
                      size: 48,
                      isCircular: false,
                      backgroundColor: primary.withValues(
                        alpha: isDark ? 0.24 : 0.12,
                      ),
                      textColor: primary,
                      fontSize: 16,
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  labour.name,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isBlocked) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.danger.withValues(
                                      alpha: isDark ? 0.24 : 0.13,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    labour.cardStatus.label,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppPalette.danger,
                                    ),
                                  ),
                                ),
                              ] else if ((labour.onboardingPendingCount ?? 0) >
                                  0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.warning.withValues(
                                      alpha: isDark ? 0.24 : 0.16,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${labour.onboardingPendingCount} pending',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFB45309),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2.5),
                          Text(
                            subLine1,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1.5),
                          Text(
                            'Attendance ${labour.attendanceStatus.label.toLowerCase()}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: labour.attendanceStatus ==
                                      LabourAttendanceStatus.notRecorded
                                  ? theme.colorScheme.onSurfaceVariant
                                  : attendanceColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Bottom row: compliance pills + soft tinted Card → pill
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          _ComplianceIndicator(
                            label: WorkforceStrings.induction,
                            isValid: labour.inductionStatus ==
                                InductionStatus.completed,
                          ),
                          _ComplianceIndicator(
                            label: WorkforceStrings.medical,
                            isValid:
                                labour.medicalStatus == MedicalStatus.valid,
                          ),
                          _ComplianceIndicator(
                            label: WorkforceStrings.ppe,
                            isValid: labour.ppeCompliance,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: onViewCard,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: primary.withValues(
                            alpha: isDark ? 0.22 : 0.10,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Card',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: primary,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 13.5,
                              color: primary,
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

  Color _attendanceColor(LabourAttendanceStatus status) {
    switch (status) {
      case LabourAttendanceStatus.present:
        return AppPalette.success;
      case LabourAttendanceStatus.absent:
        return AppPalette.danger;
      case LabourAttendanceStatus.notRecorded:
        return Colors.grey;
    }
  }
}

class _ComplianceIndicator extends StatelessWidget {
  final String label;
  final bool isValid;

  const _ComplianceIndicator({
    required this.label,
    required this.isValid,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isValid ? AppPalette.success : AppPalette.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.11),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.35 : 0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isValid ? Icons.check_circle_rounded : Icons.warning_rounded,
            size: 10.5,
            color: color,
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
