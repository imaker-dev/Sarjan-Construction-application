import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';

class WorkforceStatsHeader extends StatelessWidget {
  final int totalLabour;
  final int activeCount;
  final int endedCount;
  final int presentCount;
  final int absentCount;
  final String selectedFilter;
  final ValueChanged<String>? onSelectFilter;

  const WorkforceStatsHeader({
    super.key,
    required this.totalLabour,
    required this.activeCount,
    required this.endedCount,
    required this.presentCount,
    required this.absentCount,
    this.selectedFilter = 'ACTIVE',
    this.onSelectFilter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: _StatMetric(
            label: 'Total',
            value: '$totalLabour',
            color: theme.colorScheme.primary,
            icon: Icons.people_alt_rounded,
            isSelected: selectedFilter == 'TOTAL',
            onTap: onSelectFilter == null
                ? null
                : () => onSelectFilter!('TOTAL'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatMetric(
            label: 'Active',
            value: '$activeCount',
            color: AppPalette.info,
            icon: Icons.verified_user_outlined,
            isSelected: selectedFilter == 'ACTIVE',
            onTap: onSelectFilter == null
                ? null
                : () => onSelectFilter!('ACTIVE'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatMetric(
            label: 'Ended',
            value: '$endedCount',
            color: theme.colorScheme.onSurfaceVariant,
            icon: Icons.person_off_outlined,
            isSelected: selectedFilter == 'ENDED',
            onTap: onSelectFilter == null
                ? null
                : () => onSelectFilter!('ENDED'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatMetric(
            label: 'Present',
            value: '$presentCount',
            color: AppPalette.success,
            icon: Icons.check_circle_outline_rounded,
            isSelected: selectedFilter == 'PRESENT',
            onTap: onSelectFilter == null
                ? null
                : () => onSelectFilter!('PRESENT'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _StatMetric(
            label: 'Absent',
            value: '$absentCount',
            color: AppPalette.danger,
            icon: Icons.cancel_outlined,
            isSelected: selectedFilter == 'ABSENT',
            onTap: onSelectFilter == null
                ? null
                : () => onSelectFilter!('ABSENT'),
          ),
        ),
      ],
    );
  }
}

class _StatMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool isSelected;
  final VoidCallback? onTap;

  const _StatMetric({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: isSelected
          ? Color.alphaBlend(
              color.withValues(alpha: isDark ? 0.18 : 0.08),
              theme.cardColor,
            )
          : theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? color
                  : theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.45 : 0.45),
              width: isSelected ? 1.6 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? color : theme.colorScheme.onSurface,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 1.5),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      isSelected ? color : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
