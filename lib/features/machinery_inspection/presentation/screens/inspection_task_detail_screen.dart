import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/constants/machinery_inspection_strings.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_checklist_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/inspection_report_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machine_health_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/widgets/machine_photo_thumb.dart';

class InspectionTaskDetailScreen extends StatefulWidget {
  final String taskId;

  const InspectionTaskDetailScreen({super.key, required this.taskId});

  @override
  State<InspectionTaskDetailScreen> createState() =>
      _InspectionTaskDetailScreenState();
}

class _InspectionTaskDetailScreenState
    extends State<InspectionTaskDetailScreen> {
  final _repo = ServiceLocator.instance.get<MachineryInspectionRepository>();
  bool _loading = true;
  bool _acting = false;
  String? _error;
  InspectionTaskItem? _task;
  List<Map<String, dynamic>> _history = const [];
  List<Map<String, dynamic>> _reminders = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final fTask = _repo.getTaskDetail(widget.taskId);
      final fHistory = _repo
          .getTaskHistory(widget.taskId)
          .catchError((_) => <Map<String, dynamic>>[]);
      final fReminders = _repo
          .getTaskReminders(widget.taskId)
          .catchError((_) => <Map<String, dynamic>>[]);

      final task = await fTask;
      final history = await fHistory;
      final reminders = await fReminders;

      if (!mounted) return;
      setState(() {
        _task = task;
        _history = history;
        _reminders = reminders;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _claim() async {
    final task = _task;
    if (task == null) return;
    setState(() => _acting = true);
    try {
      await _repo.claimTask(task.id, expectedVersion: task.version);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task claimed! You are now the Lead inspector.'),
            backgroundColor: AppPalette.success,
          ),
        );
        await _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Claim failed: $e'),
            backgroundColor: AppPalette.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<void> _start() async {
    final task = _task;
    if (task == null) return;
    setState(() => _acting = true);
    try {
      final res = await _repo.startTask(task.id, expectedVersion: task.version);
      if (!mounted) return;
      final submitted = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => InspectionChecklistScreen(
            task: res.task.withDetailsFallback(task),
            initialReport: res.report,
          ),
        ),
      );
      if (submitted == true && mounted) {
        await _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Start failed: $e'),
            backgroundColor: AppPalette.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardBg = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
    final df = DateFormat('dd MMM yyyy, hh:mm a');
    final task = _task;

    return Scaffold(
      appBar: AppCommonAppBar(
        title: task?.machine.name ?? 'Inspection Task',
        subtitle: task != null
            ? '${task.machine.code} • ${formatApiLabel(task.purpose)}'
            : null,
        badgeText: task != null ? formatApiLabel(task.status) : null,
        actions: [
          if (task != null && task.machine.id.isNotEmpty)
            IconButton(
              tooltip: 'Machine Health',
              icon: const Icon(Icons.precision_manufacturing_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MachineHealthDetailScreen(
                      machineId: task.machine.id,
                      initialTitle: task.machine.name,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      bottomNavigationBar: task == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: PulseToConfirm(
                  trigger: !_acting,
                  child: _buildActionButton(task) ?? const SizedBox.shrink(),
                ),
              ),
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : task == null
          ? const SizedBox.shrink()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (task.configurationGap != null)
                    Card(
                      elevation: 0,
                      color: cardBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: AppPalette.warning),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(
                          Icons.warning_amber_rounded,
                          color: AppPalette.warning,
                        ),
                        title: const Text('Checklist Configuration Gap'),
                        subtitle: Text(task.configurationGap!),
                      ),
                    ),
                  Card(
                    elevation: 0,
                    color: cardBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MachinePhotoThumb(
                                imageUrl: task.machine.primaryPhotoUrl,
                                size: 80,
                                borderRadius: 12,
                                enablePreview: true,
                                previewTitle: task.machine.name,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task.machine.name,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      [
                                        task.machine.code,
                                        if (task.machine.categoryName != null &&
                                            task
                                                .machine
                                                .categoryName!
                                                .isNotEmpty)
                                          task.machine.categoryName!,
                                      ].join(' • '),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      [
                                        if (task.machine.manufacturer != null &&
                                            task
                                                .machine
                                                .manufacturer!
                                                .isNotEmpty)
                                          task.machine.manufacturer!,
                                        if (task.machine.model != null &&
                                            task.machine.model!.isNotEmpty)
                                          task.machine.model!,
                                        if (task.machine.manufacturingYear !=
                                            null)
                                          '${task.machine.manufacturingYear}',
                                      ].join(' • '),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (task.machine.photoUrls.length > 1) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 54,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: task.machine.photoUrls.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (_, idx) => MachinePhotoThumb(
                                  imageUrl: task.machine.photoUrls[idx],
                                  size: 54,
                                  borderRadius: 8,
                                  enablePreview: true,
                                  previewTitle:
                                      '${task.machine.name} (${idx + 1}/${task.machine.photoUrls.length})',
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 10),
                          Text(
                            'Task Details',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (task.reportCode != null &&
                              task.reportCode!.isNotEmpty)
                            _row(
                              'Report',
                              '${task.reportCode}${task.reportStatus != null ? ' • ${formatApiLabel(task.reportStatus!)}' : ''}',
                            ),
                          if (task.machine.ownershipType != null)
                            _row(
                              'Ownership',
                              formatApiLabel(task.machine.ownershipType!),
                            ),
                          if (task.machine.energyType != null)
                            _row(
                              'Energy / Fuel',
                              formatApiLabel(task.machine.energyType!),
                            ),
                          if (task.machine.initialCondition != null)
                            _row(
                              'Condition',
                              formatApiLabel(task.machine.initialCondition!),
                            ),
                          if (task.machine.serialNumber != null &&
                              task.machine.serialNumber!.isNotEmpty)
                            _row('Serial No.', task.machine.serialNumber!),
                          if (task.machine.registrationNumber != null &&
                              task.machine.registrationNumber!.isNotEmpty)
                            _row(
                              'Registration No.',
                              task.machine.registrationNumber!,
                            ),
                          if (task.siteName != null)
                            _row('Site', task.siteName!),
                          if (task.storageLocation != null)
                            _row('Location', task.storageLocation!),
                          _row('Purpose', formatApiLabel(task.purpose)),
                          if (task.origin.isNotEmpty)
                            _row('Origin', formatApiLabel(task.origin)),
                          if (task.assignmentMode.isNotEmpty)
                            _row(
                              'Assignment',
                              formatApiLabel(task.assignmentMode),
                            ),
                          if (task.backingDepartmentName != null)
                            _row('Backing Dept', task.backingDepartmentName!),
                          if (task.assignedDepartmentName != null)
                            _row('Assigned Dept', task.assignedDepartmentName!),
                          if (task.leadName != null)
                            _row(
                              'Lead Inspector',
                              '${task.leadName}${task.callerRole != null ? ' (${formatApiLabel(task.callerRole!)})' : ''}',
                            ),
                          if (task.instructions != null &&
                              task.instructions!.trim().isNotEmpty)
                            _row('Instructions', task.instructions!),
                          if (task.dueAt != null)
                            _row('Due At', df.format(task.dueAt!.toLocal())),
                          if (task.deadlineAt != null)
                            _row(
                              'Deadline',
                              df.format(task.deadlineAt!.toLocal()),
                            ),
                          _row('Overdue', task.overdue ? 'Yes' : 'No'),
                          _row('Active Holds', '${task.activeHoldCount}'),
                          if (task.createdAt != null)
                            _row(
                              'Created At',
                              df.format(task.createdAt!.toLocal()),
                            ),
                          if (task.updatedAt != null)
                            _row(
                              'Updated At',
                              df.format(task.updatedAt!.toLocal()),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Reminders (${_reminders.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_reminders.isEmpty)
                    const Text(
                      'No scheduled reminders.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ..._reminders.map((r) {
                      final kind = (r['kind'] ?? '').toString();
                      final st = (r['status'] ?? '').toString();
                      final dt = r['scheduledForUtc'] != null
                          ? DateTime.tryParse(r['scheduledForUtc'].toString())
                          : null;
                      return ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.notifications_active_outlined,
                          size: 18,
                        ),
                        title: Text(
                          '${formatApiLabel(kind)} • ${formatApiLabel(st)}',
                        ),
                        subtitle: dt != null
                            ? Text(df.format(dt.toLocal()))
                            : null,
                      );
                    }),
                  const SizedBox(height: 16),
                  Text(
                    'Task History (${_history.length})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_history.isEmpty)
                    const Text(
                      'No history events yet.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ..._history.map((h) {
                      final ev =
                          (h['type'] ??
                                  h['eventType'] ??
                                  h['action'] ??
                                  'Event')
                              .toString();
                      final payload = h['payload'] is Map<String, dynamic>
                          ? h['payload'] as Map<String, dynamic>
                          : const <String, dynamic>{};
                      final reason = payload['reason']?.toString();
                      final reasons =
                          (payload['reasons'] as List<dynamic>? ?? const [])
                              .map((e) => e.toString())
                              .toList();
                      final detailText = [
                        if (reason != null && reason.isNotEmpty) reason,
                        ...reasons,
                      ].join(' • ');
                      final dt = h['createdAt'] != null
                          ? DateTime.tryParse(h['createdAt'].toString())
                          : null;
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.history_rounded, size: 18),
                        title: Text(ev.replaceAll('_', ' ')),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (detailText.isNotEmpty) Text(detailText),
                            if (dt != null)
                              Text(
                                df.format(dt.toLocal()),
                                style: const TextStyle(fontSize: 11),
                              ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12.5),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildActionButton(InspectionTaskItem task) {
    if (task.canClaim && task.isOpen) {
      return FilledButton.icon(
        onPressed: _acting ? null : _claim,
        icon: _acting
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.pan_tool_alt_outlined),
        label: const Text(MachineryInspectionStrings.claimTask),
      );
    }

    if (task.isAssigned || task.isInProgress || task.isReturned) {
      final label = task.isReturned || task.isInProgress
          ? MachineryInspectionStrings.resumeInspection
          : MachineryInspectionStrings.startInspection;
      return FilledButton.icon(
        onPressed: _acting ? null : _start,
        icon: _acting
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.play_arrow_rounded),
        label: Text(label),
      );
    }

    if (task.reportId != null && task.reportId!.isNotEmpty) {
      return OutlinedButton.icon(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  InspectionReportDetailScreen(reportId: task.reportId!),
            ),
          );
        },
        icon: const Icon(Icons.description_outlined),
        label: const Text(MachineryInspectionStrings.viewReport),
      );
    }

    return null;
  }
}
