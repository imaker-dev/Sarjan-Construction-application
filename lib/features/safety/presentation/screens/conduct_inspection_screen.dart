import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_inspection.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_bloc.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';

class ConductInspectionScreen extends StatefulWidget {
  final SafetyInspection inspection;

  const ConductInspectionScreen({
    super.key,
    required this.inspection,
  });

  @override
  State<ConductInspectionScreen> createState() => _ConductInspectionScreenState();
}

class _ConductInspectionScreenState extends State<ConductInspectionScreen> {
  late List<InspectionChecklistItem> _items;
  final _overallRemarksController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.inspection.items);
    _overallRemarksController.text = widget.inspection.overallRemarks ?? '';
  }

  @override
  void dispose() {
    _overallRemarksController.dispose();
    super.dispose();
  }

  void _submitInspection() {
    final hasFailed = _items.any((i) => i.result == ChecklistItemResult.fail);
    final status = hasFailed ? InspectionStatus.failed : InspectionStatus.passed;
    final now = DateTime.now();
    final completedDate = '${now.day.toString().padLeft(2, '0')} Nov ${now.year}, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final updated = widget.inspection.copyWith(
      items: _items,
      status: status,
      completedDate: completedDate,
      overallRemarks: _overallRemarksController.text.trim(),
      findings: hasFailed
          ? _items
              .where((i) => i.result == ChecklistItemResult.fail)
              .map((i) => '${i.category}: ${i.remarks ?? i.question}')
              .toList()
          : [],
    );

    context.read<SafetyOperationsBloc>().add(SubmitInspectionEvent(updated));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          hasFailed
              ? '${SafetyStrings.inspectionPrefix}${widget.inspection.id} ${SafetyStrings.markedFailedMsg}'
              : '${SafetyStrings.inspectionPrefix}${widget.inspection.id} ${SafetyStrings.markedPassedMsg}',
        ),
        backgroundColor: hasFailed ? AppPalette.danger : AppPalette.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final passCount = _items.where((i) => i.result == ChecklistItemResult.pass).length;
    final failCount = _items.where((i) => i.result == ChecklistItemResult.fail).length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.inspection.id,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              '${AppStrings.screenIdSafety034} • ${AppStrings.conductInspectionTitle}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(SizeUtil.getDynamicSpacing(context, 16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(theme, isDark),
              SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
              _buildScoreSummary(theme, passCount, failCount),
              SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
              Text(
                '${SafetyStrings.interactiveChecklistItemsPrefix} (${_items.length})',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ..._items.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                return _buildChecklistItemCard(idx, item, theme, isDark);
              }),
              SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
              Text(
                SafetyStrings.overallInspectorFindingsRemarks,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _overallRemarksController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: SafetyStrings.enterGeneralSiteObservationsWeatherTagsPla,
                  filled: true,
                  fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              SizedBox(height: SizeUtil.getDynamicSpacing(context, 30)),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _submitInspection,
                  icon: const Icon(Icons.playlist_add_check_rounded),
                  label: const Text(
                    SafetyStrings.submitInspectionEvaluation,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.checklist_rtl_rounded, color: Colors.blue, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.inspection.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${SafetyStrings.templatePrefix}${widget.inspection.checklistTemplate}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            '${SafetyStrings.locationPrefix}${widget.inspection.site} • ${widget.inspection.workArea}',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${SafetyStrings.inspectorPrefix}${widget.inspection.inspectorName} (${widget.inspection.inspectorRole})',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildScoreSummary(ThemeData theme, int passCount, int failCount) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppPalette.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppPalette.success.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Text(
                  '$passCount ${SafetyStrings.passedSuffix}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppPalette.success,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(SafetyStrings.compliantLabel, style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: failCount > 0
                  ? AppPalette.danger.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: failCount > 0
                    ? AppPalette.danger.withValues(alpha: 0.3)
                    : Colors.grey.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                Text(
                  '$failCount ${SafetyStrings.deficienciesSuffix}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: failCount > 0 ? AppPalette.danger : Colors.grey,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  failCount > 0 ? SafetyStrings.createsFindingsSafety035 : SafetyStrings.zeroDefects,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChecklistItemCard(int idx, InspectionChecklistItem item, ThemeData theme, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: item.result == ChecklistItemResult.fail
              ? AppPalette.danger.withValues(alpha: 0.4)
              : theme.dividerColor.withValues(alpha: 0.2),
        ),
      ),
      color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.category,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${SafetyStrings.itemPrefix}${idx + 1}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.question,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, height: 1.3),
            ),
            const SizedBox(height: 12),
            Row(
              children: ChecklistItemResult.values.map((res) {
                final isSelected = item.result == res;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(res.icon, size: 14, color: isSelected ? Colors.white : res.color),
                          const SizedBox(width: 4),
                          Text(
                            res.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.white : res.color,
                            ),
                          ),
                        ],
                      ),
                      selected: isSelected,
                      selectedColor: res.color,
                      backgroundColor: res.color.withValues(alpha: 0.1),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _items[idx] = item.copyWith(result: res);
                          });
                        }
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            if (item.result == ChecklistItemResult.fail) ...[
              const SizedBox(height: 10),
              TextField(
                onChanged: (val) {
                  _items[idx] = item.copyWith(remarks: val);
                },
                decoration: InputDecoration(
                  hintText: SafetyStrings.specifyDefectObservationReason,
                  hintStyle: const TextStyle(fontSize: 12),
                  isDense: true,
                  filled: true,
                  fillColor: AppPalette.danger.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppPalette.danger.withValues(alpha: 0.3)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
