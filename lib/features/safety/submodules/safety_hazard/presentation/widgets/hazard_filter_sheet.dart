import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard_filter.dart';

class HazardFilterSheet extends StatefulWidget {
  final HazardFilter currentFilter;
  final ValueChanged<HazardFilter> onApply;

  const HazardFilterSheet({
    super.key,
    required this.currentFilter,
    required this.onApply,
  });

  @override
  State<HazardFilterSheet> createState() => _HazardFilterSheetState();
}

class _HazardFilterSheetState extends State<HazardFilterSheet> {
  late HazardSeverity? _selectedSeverity;
  late HazardCategory? _selectedCategory;
  late HazardWorkflowStatus? _selectedStatus;
  late String? _selectedSite;
  late String? _selectedWorkArea;
  late String? _selectedEngineer;
  late bool? _isOverdueOnly;

  final List<String> _siteOptions = [
    'All',
    'Sarjan Sky Tower',
    'Metro Line Phase 4',
    'Riverfront Complex',
  ];

  final List<String> _workAreaOptions = [
    'All',
    'Tower A - High Rise Zone',
    'Tower B - Foundation Zone',
    'Basement Excavation Bay',
    'Underground Station Pier 4',
    'North Terminal Pier 12',
    'Commercial Plaza Block 1',
  ];

  final List<String> _engineerOptions = [
    'All',
    'Kunal Dave',
    'Amit Sharma',
    'Rahul Verma',
  ];

  @override
  void initState() {
    super.initState();
    _selectedSeverity = widget.currentFilter.severity;
    _selectedCategory = widget.currentFilter.category;
    _selectedStatus = widget.currentFilter.status;
    _selectedSite = widget.currentFilter.site ?? 'All';
    _selectedWorkArea = widget.currentFilter.workArea ?? 'All';
    _selectedEngineer = widget.currentFilter.assignedEngineer ?? 'All';
    _isOverdueOnly = widget.currentFilter.isOverdueOnly;
  }

  void _reset() {
    setState(() {
      _selectedSeverity = null;
      _selectedCategory = null;
      _selectedStatus = null;
      _selectedSite = 'All';
      _selectedWorkArea = 'All';
      _selectedEngineer = 'All';
      _isOverdueOnly = null;
    });
  }

  void _apply() {
    final updated = HazardFilter(
      severity: _selectedSeverity,
      category: _selectedCategory,
      status: _selectedStatus,
      site: _selectedSite == 'All' ? null : _selectedSite,
      workArea: _selectedWorkArea == 'All' ? null : _selectedWorkArea,
      assignedEngineer: _selectedEngineer == 'All' ? null : _selectedEngineer,
      isOverdueOnly: _isOverdueOnly,
      searchQuery: widget.currentFilter.searchQuery,
    );
    widget.onApply(updated);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [

          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      color: theme.colorScheme.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      SafetyHazardStrings.filterHazards,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: _reset,
                  child: const Text(AppStrings.resetAll),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppPalette.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppPalette.danger.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.alarm_rounded,
                        color: AppPalette.danger,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              SafetyHazardStrings.overdueHazardsOnly,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              SafetyHazardStrings.showTicketsPastTargetResolutionSla,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isOverdueOnly == true,
                        activeThumbColor: AppPalette.danger,
                        onChanged: (val) {
                          setState(() {
                            _isOverdueOnly = val ? true : null;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                _buildSectionTitle(SafetyHazardStrings.hazardSeverity),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip(
                      label: SafetyHazardStrings.allSeverities,
                      isSelected: _selectedSeverity == null,
                      onTap: () => setState(() => _selectedSeverity = null),
                    ),
                    ...HazardSeverity.values.map(
                      (sev) => _buildFilterChip(
                        label: sev.label,
                        isSelected: _selectedSeverity == sev,
                        color: _severityColor(sev),
                        onTap: () => setState(() => _selectedSeverity = sev),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                _buildSectionTitle(SafetyHazardStrings.workflowVerificationStatus),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip(
                      label: SafetyHazardStrings.allStatuses,
                      isSelected: _selectedStatus == null,
                      onTap: () => setState(() => _selectedStatus = null),
                    ),
                    ...HazardWorkflowStatus.values.map(
                      (status) => _buildFilterChip(
                        label: status.label,
                        isSelected: _selectedStatus == status,
                        onTap: () => setState(() => _selectedStatus = status),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                _buildSectionTitle(SafetyHazardStrings.hazardCategory1),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip(
                      label: SafetyHazardStrings.allCategories,
                      isSelected: _selectedCategory == null,
                      onTap: () => setState(() => _selectedCategory = null),
                    ),
                    ...HazardCategory.values.map(
                      (cat) => _buildFilterChip(
                        label: cat.label,
                        isSelected: _selectedCategory == cat,
                        onTap: () => setState(() => _selectedCategory = cat),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                _buildSectionTitle(SafetyHazardStrings.authorizedSite1),
                _buildDropdown(
                  value: _selectedSite ?? 'All',
                  items: _siteOptions,
                  onChanged: (val) => setState(() => _selectedSite = val),
                ),

                const SizedBox(height: 18),

                _buildSectionTitle(SafetyHazardStrings.workAreaLocation1),
                _buildDropdown(
                  value: _selectedWorkArea ?? 'All',
                  items: _workAreaOptions,
                  onChanged: (val) => setState(() => _selectedWorkArea = val),
                ),

                const SizedBox(height: 18),

                _buildSectionTitle(SafetyHazardStrings.assignedSiteEngineer1),
                _buildDropdown(
                  value: _selectedEngineer ?? 'All',
                  items: _engineerOptions,
                  onChanged: (val) => setState(() => _selectedEngineer = val),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: AppButton(
              text: AppStrings.applyFilters,
              onPressed: _apply,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    Color? color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final activeColor = color ?? theme.colorScheme.primary;

    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.white : null,
        ),
      ),
      selected: isSelected,
      selectedColor: activeColor,
      backgroundColor: Colors.transparent,
      side: BorderSide(
        color: isSelected
            ? activeColor
            : Colors.grey.withValues(alpha: 0.3),
      ),
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((opt) {
            return DropdownMenuItem<String>(
              value: opt,
              child: Text(opt, style: const TextStyle(fontSize: 13.5)),
            );
          }).toList(),
          onChanged: onChanged,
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
}
