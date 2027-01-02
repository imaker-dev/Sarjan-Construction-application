import 'package:sarjan_construction/features/safety_dashboard/presentation/constants/safety_dashboard_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/safety_dashboard/domain/models/today_activity.dart';

class TodayActivitiesSection extends StatefulWidget {
  final List<TodayActivity> activities;
  final ActivityCategory? selectedCategory;
  final ValueChanged<ActivityCategory?>? onCategoryChanged;
  final void Function(TodayActivity activity)? onToggleActivity;
  final void Function(TodayActivity activity)? onActivityTap;

  const TodayActivitiesSection({
    super.key,
    required this.activities,
    this.selectedCategory,
    this.onCategoryChanged,
    this.onToggleActivity,
    this.onActivityTap,
  });

  @override
  State<TodayActivitiesSection> createState() => _TodayActivitiesSectionState();
}

class _TodayActivitiesSectionState extends State<TodayActivitiesSection> {
  ActivityCategory? _localTab;

  ActivityCategory? get _activeTab =>
      widget.onCategoryChanged != null ? widget.selectedCategory : _localTab;

  void _selectTab(ActivityCategory? cat) {
    if (widget.onCategoryChanged != null) {
      widget.onCategoryChanged!(cat);
    } else {
      setState(() => _localTab = cat);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    final filtered = _activeTab == null
        ? widget.activities
        : widget.activities.where((a) => a.category == _activeTab).toList();

    final nonEmptyCategories = ActivityCategory.values
        .where((cat) => widget.activities.any((a) => a.category == cat))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Container(
                width: 3.5,
                height: 15,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  SafetyDashboardStrings.todaySSafetyActivitiesSchedule,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${filtered.length} Items',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 32,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            children: [
              _buildFilterTab(
                label: 'All (${widget.activities.length})',
                isSelected: _activeTab == null,
                onTap: () => _selectTab(null),
              ),
              ...nonEmptyCategories.map((cat) {
                final count =
                    widget.activities.where((a) => a.category == cat).length;
                return _buildFilterTab(
                  label: '${cat.label} ($count)',
                  isSelected: _activeTab == cat,
                  onTap: () => _selectTab(cat),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
            child: Center(
              child: Text(
                'No items in this category.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 9),
            itemBuilder: (context, index) {
              final act = filtered[index];
              return _ActivityCardItem(
                activity: act,
                isDark: isDark,
                onToggle: () => widget.onToggleActivity?.call(act),
                onTap: () => widget.onActivityTap?.call(act),
              );
            },
          ),
      ],
    );
  }

  Widget _buildFilterTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected ? primary : theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? primary
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? Colors.white : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityCardItem extends StatelessWidget {
  final TodayActivity activity;
  final bool isDark;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const _ActivityCardItem({
    required this.activity,
    required this.isDark,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPermit = activity.category == ActivityCategory.permitExpiry;
    final catColor = _activityColor(activity.category);
    final statusColor = _statusColor(activity.status);
    final subtitleText = activity.displaySubtitle;
    final dateText = activity.formattedDate;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPermit
              ? AppPalette.warning.withValues(alpha: 0.38)
              : theme.colorScheme.outlineVariant
                  .withValues(alpha: isDark ? 0.3 : 0.65),
          width: isPermit ? 1.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _activityIcon(activity.category),
                    size: 19,
                    color: catColor,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              activity.displayTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              activity.displayStatus,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (subtitleText.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          if (dateText.isNotEmpty) ...[
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 11.5,
                              color: isPermit
                                  ? AppPalette.warning
                                  : theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              dateText,
                              style: TextStyle(
                                fontSize: 10.8,
                                fontWeight: FontWeight.w600,
                                color: isPermit
                                    ? AppPalette.warning
                                    : theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          if (activity.location.isNotEmpty) ...[
                            Icon(
                              Icons.place_outlined,
                              size: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                activity.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.8,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ] else
                            const Spacer(),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 17,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _activityColor(ActivityCategory category) {
    switch (category) {
      case ActivityCategory.inspection:
        return AppPalette.info;
      case ActivityCategory.toolboxTalk:
        return AppPalette.success;
      case ActivityCategory.training:
        return const Color(0xFF8B5CF6);
      case ActivityCategory.permitExpiry:
        return AppPalette.warning;
      case ActivityCategory.safetyTask:
        return Colors.teal;
    }
  }

  IconData _activityIcon(ActivityCategory category) {
    switch (category) {
      case ActivityCategory.inspection:
        return Icons.fact_check_outlined;
      case ActivityCategory.toolboxTalk:
        return Icons.record_voice_over_rounded;
      case ActivityCategory.training:
        return Icons.school_rounded;
      case ActivityCategory.permitExpiry:
        return Icons.description_outlined;
      case ActivityCategory.safetyTask:
        return Icons.task_alt_rounded;
    }
  }

  Color _statusColor(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('completed') ||
        lower.contains('conducted') ||
        lower.contains('accepted')) {
      return AppPalette.success;
    }
    if (lower.contains('expir') ||
        lower.contains('due') ||
        lower.contains('pending') ||
        lower.contains('awaiting') ||
        lower.contains('action')) {
      return AppPalette.warning;
    }
    if (lower.contains('progress') || lower.contains('assigned')) {
      return AppPalette.info;
    }
    return Colors.grey;
  }
}
