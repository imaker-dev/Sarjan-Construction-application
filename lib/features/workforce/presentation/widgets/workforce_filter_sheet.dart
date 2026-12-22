import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';

class WorkforceFilterSheet extends StatefulWidget {
  final List<LabourContractor> contractors;
  final List<String> selectedContractorIds;
  final LabourListFiltersMeta? filtersMeta;
  final String? currentSkill;
  final String? currentStatusFilter;
  final String? currentSource;
  final bool onlyIncomplete;
  final void Function({
    required List<String> contractorIds,
    String? skill,
    String? statusFilter,
    String? source,
    required bool onlyIncomplete,
  }) onApply;

  const WorkforceFilterSheet({
    super.key,
    required this.contractors,
    this.selectedContractorIds = const [],
    this.filtersMeta,
    this.currentSkill,
    this.currentStatusFilter,
    this.currentSource,
    this.onlyIncomplete = false,
    required this.onApply,
  });

  @override
  State<WorkforceFilterSheet> createState() => _WorkforceFilterSheetState();
}

class _WorkforceFilterSheetState extends State<WorkforceFilterSheet> {
  final TextEditingController _contractorSearchCtrl = TextEditingController();
  late List<String> _selectedContractorIds;
  late String? _selectedSkill;
  late String? _selectedStatus;
  late String? _selectedSource;
  late bool _onlyIncomplete;
  bool _contractorDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _selectedContractorIds = List<String>.from(widget.selectedContractorIds);
    _selectedSkill = widget.currentSkill ?? 'All';
    _selectedStatus = widget.currentStatusFilter ?? 'All';
    _selectedSource = widget.currentSource ?? 'All';
    _onlyIncomplete = widget.onlyIncomplete;
  }

  @override
  void dispose() {
    _contractorSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final query = _contractorSearchCtrl.text.trim().toLowerCase();
    final filteredContractors = widget.contractors.where((c) {
      if (query.isEmpty) return true;
      return c.name.toLowerCase().contains(query) ||
          c.code.toLowerCase().contains(query);
    }).toList();

    final skillOptions = [
      'All',
      ...(widget.filtersMeta?.skillCategories ?? const []),
    ];
    final statusOptions = [
      'All',
      ...(widget.filtersMeta?.statuses ?? const []),
    ];
    final sourceOptions = [
      'All',
      ...(widget.filtersMeta?.sources ?? const []),
    ];

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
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
            const SizedBox(height: 14),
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
                      _selectedContractorIds.clear();
                      _selectedSkill = 'All';
                      _selectedStatus = 'All';
                      _selectedSource = 'All';
                      _onlyIncomplete = false;
                    });
                  },
                  child: const Text(WorkforceStrings.btnResetAll),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              WorkforceStrings.contractorAgency,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () {
                setState(
                  () => _contractorDropdownOpen = !_contractorDropdownOpen,
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.business_outlined, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _selectedContractorIds.isEmpty
                            ? 'Select Contractors (Multi-select)'
                            : '${_selectedContractorIds.length} contractor(s) selected',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    Icon(
                      _contractorDropdownOpen
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                    ),
                  ],
                ),
              ),
            ),
            if (_selectedContractorIds.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _selectedContractorIds.map((id) {
                  final match = widget.contractors
                      .where((c) => c.id == id)
                      .firstOrNull;
                  return Chip(
                    label: Text(
                      match?.name ?? id,
                      style: const TextStyle(fontSize: 11),
                    ),
                    onDeleted: () {
                      setState(() => _selectedContractorIds.remove(id));
                    },
                  );
                }).toList(),
              ),
            ],
            if (_contractorDropdownOpen) ...[
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: TextField(
                        controller: _contractorSearchCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search contractor...',
                          prefixIcon: const Icon(Icons.search_rounded, size: 18),
                          suffixIcon: _contractorSearchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded,
                                      size: 16),
                                  onPressed: () {
                                    _contractorSearchCtrl.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: filteredContractors.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'No contractors found',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: filteredContractors.length,
                              itemBuilder: (_, idx) {
                                final c = filteredContractors[idx];
                                final checked =
                                    _selectedContractorIds.contains(c.id);
                                return CheckboxListTile(
                                  dense: true,
                                  value: checked,
                                  title: Text(
                                    c.name,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  subtitle: Text(
                                    '${c.code} • ${c.type}',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      if (val == true) {
                                        if (!_selectedContractorIds
                                            .contains(c.id)) {
                                          _selectedContractorIds.add(c.id);
                                        }
                                      } else {
                                        _selectedContractorIds.remove(c.id);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
            if (sourceOptions.length > 1) ...[
              const SizedBox(height: 16),
              Text(
                'Source',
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
                children: sourceOptions.map((src) {
                  final isSel = _selectedSource == src;
                  return ChoiceChip(
                    label: Text(src, style: const TextStyle(fontSize: 11.5)),
                    selected: isSel,
                    onSelected: (val) {
                      if (val) setState(() => _selectedSource = src);
                    },
                  );
                }).toList(),
              ),
            ],
            if (skillOptions.length > 1) ...[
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
                children: skillOptions.map((s) {
                  final isSel = _selectedSkill == s;
                  return ChoiceChip(
                    label: Text(s, style: const TextStyle(fontSize: 11.5)),
                    selected: isSel,
                    onSelected: (val) {
                      if (val) setState(() => _selectedSkill = s);
                    },
                    selectedColor:
                        theme.colorScheme.secondary.withValues(alpha: 0.2),
                  );
                }).toList(),
              ),
            ],
            if (statusOptions.length > 1) ...[
              const SizedBox(height: 16),
              Text(
                'Status',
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
                children: statusOptions.map((status) {
                  final isSel = _selectedStatus == status;
                  return ChoiceChip(
                    label: Text(status, style: const TextStyle(fontSize: 11.5)),
                    selected: isSel,
                    selectedColor: status == 'ACTIVE'
                        ? AppPalette.success.withValues(alpha: 0.2)
                        : status == 'ENDED'
                            ? AppPalette.danger.withValues(alpha: 0.2)
                            : null,
                    onSelected: (val) {
                      if (val) setState(() => _selectedStatus = status);
                    },
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Only Incomplete Onboarding',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              value: _onlyIncomplete,
              onChanged: (val) => setState(() => _onlyIncomplete = val),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  widget.onApply(
                    contractorIds: _selectedContractorIds,
                    skill: _selectedSkill,
                    statusFilter: _selectedStatus,
                    source: _selectedSource,
                    onlyIncomplete: _onlyIncomplete,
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
      ),
    );
  }
}
