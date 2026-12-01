import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';

class WorkforceFilterSheet extends StatefulWidget {
  final String? currentContractor;
  final String? currentSkill;
  final LabourCardStatus? currentStatus;
  final void Function({
    String? contractor,
    String? skill,
    LabourCardStatus? status,
  }) onApply;

  const WorkforceFilterSheet({
    super.key,
    this.currentContractor,
    this.currentSkill,
    this.currentStatus,
    required this.onApply,
  });

  @override
  State<WorkforceFilterSheet> createState() => _WorkforceFilterSheetState();
}

class _WorkforceFilterSheetState extends State<WorkforceFilterSheet> {
  late String? _selectedContractor;
  late String? _selectedSkill;
  late LabourCardStatus? _selectedStatus;

  final List<String> _contractors = [
    'All',
    'Apex Infra Buildcon',
    'Sarjan Steel Works',
    'Mehsana Scaffolding Services',
  ];

  final List<String> _skills = [
    'All',
    'Mason',
    'Electrician',
    'Steel Fixer',
    'Scaffolder',
    'Housekeeping',
    'Helper',
  ];

  @override
  void initState() {
    super.initState();
    _selectedContractor = widget.currentContractor ?? 'All';
    _selectedSkill = widget.currentSkill ?? 'All';
    _selectedStatus = widget.currentStatus;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Text(
                WorkforceStrings.filterWorkforce,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedContractor = 'All';
                    _selectedSkill = 'All';
                    _selectedStatus = null;
                  });
                },
                child: const Text(WorkforceStrings.btnResetAll),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            WorkforceStrings.contractorAgency,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _contractors.map((c) {
              final isSel = _selectedContractor == c;
              return ChoiceChip(
                label: Text(c, style: const TextStyle(fontSize: 11.5)),
                selected: isSel,
                onSelected: (val) {
                  if (val) setState(() => _selectedContractor = c);
                },
                selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          Text(
            WorkforceStrings.tradeSkillCategory,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _skills.map((s) {
              final isSel = _selectedSkill == s;
              return ChoiceChip(
                label: Text(s, style: const TextStyle(fontSize: 11.5)),
                selected: isSel,
                onSelected: (val) {
                  if (val) setState(() => _selectedSkill = s);
                },
                selectedColor: theme.colorScheme.secondary.withValues(alpha: 0.2),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          Text(
            WorkforceStrings.labourCardStatus,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text(WorkforceStrings.btnAllStatus, style: TextStyle(fontSize: 11.5)),
                selected: _selectedStatus == null,
                onSelected: (val) {
                  if (val) setState(() => _selectedStatus = null);
                },
              ),
              ...LabourCardStatus.values.map((status) {
                final isSel = _selectedStatus == status;
                return ChoiceChip(
                  label: Text(status.label,
                      style: const TextStyle(fontSize: 11.5)),
                  selected: isSel,
                  selectedColor: status == LabourCardStatus.active
                      ? AppPalette.success.withValues(alpha: 0.2)
                      : AppPalette.danger.withValues(alpha: 0.2),
                  onSelected: (val) {
                    if (val) setState(() => _selectedStatus = status);
                  },
                );
              }),
            ],
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(
                  contractor: _selectedContractor,
                  skill: _selectedSkill,
                  status: _selectedStatus,
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                WorkforceStrings.applyFilters,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
