import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_inspection.dart';
import 'package:sarjan_construction/features/safety/presentation/screens/conduct_inspection_screen.dart';

class InspectionScheduleItem {
  final String id;
  final String type;
  final String site;
  final String workArea;
  final String frequency;
  final DateTime dueDate;
  final String assignedInspector;
  final String checklistTemplate;
  final String status;

  const InspectionScheduleItem({
    required this.id,
    required this.type,
    required this.site,
    required this.workArea,
    required this.frequency,
    required this.dueDate,
    required this.assignedInspector,
    required this.checklistTemplate,
    required this.status,
  });
}

class InspectionScheduleScreen extends StatefulWidget {
  const InspectionScheduleScreen({super.key});

  @override
  State<InspectionScheduleScreen> createState() => _InspectionScheduleScreenState();
}

class _InspectionScheduleScreenState extends State<InspectionScheduleScreen> {
  final List<InspectionScheduleItem> _schedules = [
    InspectionScheduleItem(
      id: 'SCH-001',
      type: 'Scaffolding & Edge Protection',
      site: 'Sarjan Heights Phase 2',
      workArea: 'Tower B (Floors 12 to 18)',
      frequency: 'Weekly',
      dueDate: DateTime.now().add(const Duration(hours: 4)),
      assignedInspector: 'Pooja Mehta (Safety Inspector)',
      checklistTemplate: 'Standard Heavy Scaffolding Audit v3.2',
      status: 'Upcoming',
    ),
    InspectionScheduleItem(
      id: 'SCH-002',
      type: 'Tower Crane & Rigging Gear',
      site: 'Commercial Block A',
      workArea: 'Tower Crane 1 Base & Boom',
      frequency: 'Bi-Weekly',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      assignedInspector: 'Anil Desai (Senior Safety Officer)',
      checklistTemplate: 'Lifting Appliances & Slings Verification',
      status: 'Overdue',
    ),
    InspectionScheduleItem(
      id: 'SCH-003',
      type: 'Site Electrical & Distribution Boards',
      site: 'Sarjan Heights Phase 2',
      workArea: 'Basement Sub-station & DBs',
      frequency: 'Monthly',
      dueDate: DateTime.now().add(const Duration(days: 3)),
      assignedInspector: 'Vikas Sharma (Safety Officer)',
      checklistTemplate: 'Temporary Power & ELCB Trip Checklist',
      status: 'Upcoming',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.inspectionDashboardTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddScheduleDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(SafetyStrings.btnNewSchedule),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_month_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    SafetyStrings.safety033ScheduledSafetySiteInspections,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          ..._schedules.map((sch) => _buildScheduleCard(sch, theme)),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(InspectionScheduleItem item, ThemeData theme) {
    final isOverdue = item.status == 'Overdue';
    final statusColor = isOverdue ? AppPalette.danger : AppPalette.success;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.type,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    item.status,
                    style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${item.site} • ${item.workArea}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Frequency: ${item.frequency}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.event_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  'Due: ${item.dueDate.toString().split(" ")[0]}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isOverdue ? AppPalette.danger : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.person_pin_circle_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Inspector: ${item.assignedInspector}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Template: ${item.checklistTemplate}',
              style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Rescheduling requested for ${item.id}')),
                      );
                    },
                    child: const Text(SafetyStrings.btnReschedule, style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ConductInspectionScreen(
                            inspection: SafetyInspection(
                              id: item.id,
                              title: item.type,
                              checklistTemplate: item.checklistTemplate,
                              site: item.site,
                              workArea: item.workArea,
                              inspectorName: item.assignedInspector,
                              inspectorRole: 'Safety Inspector',
                              frequency: InspectionFrequency.weekly,
                              scheduledDate: item.dueDate.toString().split(' ')[0],
                              status: InspectionStatus.inProgress,
                              items: const [
                                InspectionChecklistItem(
                                  id: 'CHK-01',
                                  question: 'Physical structure and anchorage stability check',
                                  category: 'Structural',
                                  result: ChecklistItemResult.pass,
                                ),
                                InspectionChecklistItem(
                                  id: 'CHK-02',
                                  question: 'Safety barriers, guard rails and toe boards intact',
                                  category: 'Fall Protection',
                                  result: ChecklistItemResult.pass,
                                ),
                                InspectionChecklistItem(
                                id: 'CHK-03',
                                question: 'Clear access route and warning signage in place',
                                category: 'Signage',
                                result: ChecklistItemResult.pass,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 16),
                  label: const Text(SafetyStrings.actionStartInspection),
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }

  void _showAddScheduleDialog(BuildContext context) {
    final typeCtrl = TextEditingController();
    final areaCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(SafetyStrings.scheduleNewInspectionTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: typeCtrl,
              decoration: const InputDecoration(labelText: SafetyStrings.inspectionTitleCategory, hintText: SafetyStrings.eGFireExtinguishers),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: areaCtrl,
              decoration: const InputDecoration(labelText: SafetyStrings.siteWorkArea, hintText: SafetyStrings.eGBasement12),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(SafetyStrings.btnCancelPermit)),
          ElevatedButton(
            onPressed: () {
              if (typeCtrl.text.trim().isEmpty) return;
              setState(() {
                _schedules.insert(
                  0,
                  InspectionScheduleItem(
                    id: 'SCH-00${_schedules.length + 1}',
                    type: typeCtrl.text.trim(),
                    site: 'Sarjan Heights Phase 2',
                    workArea: areaCtrl.text.trim().isEmpty ? 'General Work Area' : areaCtrl.text.trim(),
                    frequency: 'Weekly',
                    dueDate: DateTime.now().add(const Duration(days: 7)),
                    assignedInspector: 'Vikas Sharma (Safety Officer)',
                    checklistTemplate: 'Standard Safety Protocol Checklist',
                    status: 'Upcoming',
                  ),
                );
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(SafetyStrings.inspectionScheduleCreatedSuccessfully)),
              );
            },
            child: const Text(SafetyStrings.btnCreate),
          ),
        ],
      ),
    );
  }
}
