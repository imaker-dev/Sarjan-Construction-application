import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard_filter.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_state.dart';

class HazardStatsHeader extends StatelessWidget {
  final HazardState state;
  final ValueChanged<HazardFilter>? onFilterSelected;

  const HazardStatsHeader({
    super.key,
    required this.state,
    this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Exact 1-to-1 counts from allHazards so card count ALWAYS matches tapped filter list
    final nonDrafts = state.allHazards.where((h) => !h.isDraft);
    final totalCount = nonDrafts.length;
    final openCount = nonDrafts
        .where((h) => h.workflowStatus == HazardWorkflowStatus.reported)
        .length;
    final inProgressCount = nonDrafts
        .where((h) => h.workflowStatus == HazardWorkflowStatus.assigned)
        .length;
    final closedCount = nonDrafts
        .where((h) => h.workflowStatus == HazardWorkflowStatus.closed)
        .length;

    final statItems = [
      _StatCardData(
        title: 'Total',
        count: totalCount,
        icon: Icons.shield_outlined,
        color: theme.colorScheme.primary,
        isSelected: state.filter.status == null,
        onTap: () {
          onFilterSelected?.call(
            state.filter.copyWith(clearStatus: true),
          );
        },
      ),
      _StatCardData(
        title: 'Open',
        count: openCount,
        icon: Icons.warning_amber_rounded,
        color: AppPalette.warning,
        isSelected: state.filter.status == HazardWorkflowStatus.reported,
        onTap: () {
          onFilterSelected?.call(
            state.filter.copyWith(status: HazardWorkflowStatus.reported),
          );
        },
      ),
      _StatCardData(
        title: 'In Progress',
        count: inProgressCount,
        icon: Icons.autorenew_rounded,
        color: AppPalette.info,
        isSelected: state.filter.status == HazardWorkflowStatus.assigned,
        onTap: () {
          onFilterSelected?.call(
            state.filter.copyWith(status: HazardWorkflowStatus.assigned),
          );
        },
      ),
      _StatCardData(
        title: 'Closed',
        count: closedCount,
        icon: Icons.check_circle_outline_rounded,
        color: AppPalette.success,
        isSelected: state.filter.status == HazardWorkflowStatus.closed,
        onTap: () {
          onFilterSelected?.call(
            state.filter.copyWith(status: HazardWorkflowStatus.closed),
          );
        },
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          for (var i = 0; i < statItems.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Builder(
                builder: (context) {
                  final item = statItems[i];
                  return Material(
                    color: item.isSelected
                        ? Color.alphaBlend(
                            item.color.withValues(alpha: isDark ? 0.18 : 0.08),
                            theme.cardColor,
                          )
                        : theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: item.onTap,
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: item.isSelected
                                ? item.color
                                : theme.colorScheme.outlineVariant
                                    .withValues(alpha: isDark ? 0.45 : 0.5),
                            width: item.isSelected ? 1.6 : 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: isDark ? 0.22 : 0.06),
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
                                color: item.color.withValues(
                                  alpha: isDark ? 0.24 : 0.12,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                item.icon,
                                size: 15,
                                color: item.color,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${item.count}',
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: item.isSelected
                                    ? item.color
                                    : theme.colorScheme.onSurface,
                                height: 1.05,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: item.isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: item.isSelected
                                    ? item.color
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCardData {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatCardData({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });
}
