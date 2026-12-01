import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';

class WorkforceStatsHeader extends StatelessWidget {
  final int totalLabour;
  final int presentCount;
  final int absentCount;
  final int sevenDayWatchCount;
  final VoidCallback? onSevenDayWatchTap;

  const WorkforceStatsHeader({
    super.key,
    required this.totalLabour,
    required this.presentCount,
    required this.absentCount,
    required this.sevenDayWatchCount,
    this.onSevenDayWatchTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: context.pSymmetric(h: 3.5, v: 1.5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatMetric(
              label: AppStrings.totalLabour,
              value: '$totalLabour',
              color: theme.colorScheme.primary,
              icon: Icons.people_alt_rounded,
            ),
          ),
          _divider(theme),
          Expanded(
            child: _StatMetric(
              label: AppStrings.present,
              value: '$presentCount',
              color: AppPalette.success,
              icon: Icons.check_circle_outline_rounded,
            ),
          ),
          _divider(theme),
          Expanded(
            child: _StatMetric(
              label: AppStrings.absent,
              value: '$absentCount',
              color: AppPalette.danger,
              icon: Icons.cancel_outlined,
            ),
          ),
          _divider(theme),
          Expanded(
            child: InkWell(
              onTap: onSevenDayWatchTap,
              borderRadius: BorderRadius.circular(8),
              child: _StatMetric(
                label: AppStrings.sevenDayWatch,
                value: '$sevenDayWatchCount',
                color: AppPalette.warning,
                icon: Icons.schedule_rounded,
                isInteractive: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(ThemeData theme) {
    return Container(
      width: 1,
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: theme.colorScheme.outline.withValues(alpha: 0.2),
    );
  }
}

class _StatMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool isInteractive;

  const _StatMetric({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.isInteractive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}
