import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard_filter.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/bloc/hazard_state.dart';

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

    final statItems = [
      _StatCardData(
        title: SafetyHazardStrings.totalHazards,
        count: state.totalCount,
        icon: Icons.shield_outlined,
        color: theme.colorScheme.primary,
        onTap: () {
          onFilterSelected?.call(const HazardFilter());
        },
      ),
      _StatCardData(
        title: SafetyHazardStrings.openActive,
        count: state.openCount,
        icon: Icons.warning_amber_rounded,
        color: AppPalette.warning,
        onTap: () {
          onFilterSelected?.call(
            state.filter.copyWith(status: HazardWorkflowStatus.reported),
          );
        },
      ),
      _StatCardData(
        title: SafetyHazardStrings.txtInResolution,
        count: state.pendingResolutionCount,
        icon: Icons.engineering_rounded,
        color: const Color(0xFF3B82F6),
        onTap: () {
          onFilterSelected?.call(
            state.filter.copyWith(status: HazardWorkflowStatus.assigned),
          );
        },
      ),
      _StatCardData(
        title: SafetyHazardStrings.verification,
        count: state.verificationPendingCount,
        icon: Icons.fact_check_outlined,
        color: const Color(0xFF8B5CF6),
        onTap: () {
          onFilterSelected?.call(
            state.filter.copyWith(
              status: HazardWorkflowStatus.resolutionSubmitted,
            ),
          );
        },
      ),
      _StatCardData(
        title: SafetyHazardStrings.overdue1,
        count: state.overdueCount,
        icon: Icons.alarm_rounded,
        color: AppPalette.danger,
        isAlert: state.overdueCount > 0,
        onTap: () {
          onFilterSelected?.call(
            state.filter.copyWith(isOverdueOnly: true),
          );
        },
      ),
      _StatCardData(
        title: SafetyHazardStrings.closedSafe,
        count: state.closedCount,
        icon: Icons.check_circle_outline_rounded,
        color: AppPalette.success,
        onTap: () {
          onFilterSelected?.call(
            state.filter.copyWith(status: HazardWorkflowStatus.closed),
          );
        },
      ),
    ];

    return SizedBox(
      height: 94,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: statItems.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = statItems[index];
          final isSelected = _isFilterActive(item.title);

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 130,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E293B)
                      : (isSelected
                          ? item.color.withValues(alpha: 0.12)
                          : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? item.color
                        : (item.isAlert
                            ? AppPalette.danger.withValues(alpha: 0.6)
                            : (isDark
                                ? Colors.white10
                                : Colors.grey.withValues(alpha: 0.2))),
                    width: isSelected || item.isAlert ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: item.color.withValues(alpha: isDark ? 0.05 : 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(item.icon, size: 16, color: item.color),
                        ),
                        Text(
                          '${item.count}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: item.color,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  bool _isFilterActive(String title) {
    if (title == 'Overdue' && state.filter.isOverdueOnly == true) return true;
    if (title == 'Closed & Safe' &&
        state.filter.status == HazardWorkflowStatus.closed) {
      return true;
    }
    if (title == 'Verification' &&
        state.filter.status == HazardWorkflowStatus.resolutionSubmitted) {
      return true;
    }
    if (title == 'In Resolution' &&
        state.filter.status == HazardWorkflowStatus.assigned) {
      return true;
    }
    if (title == 'Open / Active' &&
        state.filter.status == HazardWorkflowStatus.reported) {
      return true;
    }
    return false;
  }
}

class _StatCardData {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final bool isAlert;
  final VoidCallback onTap;

  const _StatCardData({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    this.isAlert = false,
    required this.onTap,
  });
}
