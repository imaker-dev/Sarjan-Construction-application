import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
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
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    final df = DateFormat('dd MMM yyyy, hh:mm a');
    final task = _task;
    final actionBtn = task != null ? _buildActionButton(task, primary) : null;

    return Scaffold(
      bottomNavigationBar: actionBtn == null
          ? null
          : Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                border: Border(
                  top: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: isDark ? 0.3 : 0.45,
                    ),
                  ),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: PulseToConfirm(
                    trigger: !_acting,
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: actionBtn,
                    ),
                  ),
                ),
              ),
            ),
      body: Column(
        children: [
          // Top primary header bar
          Container(
            color: primary,
            padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 10),
            child: Row(
              children: [
                _headerIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task?.machine.name ?? 'Inspection Task',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      if (task != null) ...[
                        const SizedBox(height: 1),
                        Text(
                          '${task.machine.code} • ${_humanize(task.purpose)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (task != null && task.machine.id.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _headerIconButton(
                    icon: Icons.precision_manufacturing_outlined,
                    tooltip: 'Machine Health',
                    onTap: () {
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
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 48,
                            color: theme.colorScheme.error,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _load,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : task == null
                ? const SizedBox.shrink()
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        // Curved primary backdrop straddling behind machine summary card
                        Stack(
                          children: [
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: 46,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: primary,
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(24),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: theme.cardColor,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: theme.colorScheme.outlineVariant
                                        .withValues(alpha: isDark ? 0.35 : 0.42),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: isDark ? 0.24 : 0.06,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        MachinePhotoThumb(
                                          imageUrl:
                                              task.machine.primaryPhotoUrl,
                                          size: 74,
                                          borderRadius: 14,
                                          enablePreview: true,
                                          previewTitle: task.machine.name,
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      task.machine.code,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: primary,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  _statusPill(
                                                    theme,
                                                    _humanize(task.status),
                                                    _taskStatusColor(
                                                      task.status,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                task.machine.name,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 17.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: theme
                                                      .colorScheme.onSurface,
                                                ),
                                              ),
                                              if (task.machine.categoryName !=
                                                      null &&
                                                  task.machine.categoryName!
                                                      .isNotEmpty) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  task.machine.categoryName!,
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    color: theme.colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                              const SizedBox(height: 4),
                                              Text(
                                                [
                                                  if (task
                                                              .machine
                                                              .manufacturer !=
                                                          null &&
                                                      task
                                                          .machine
                                                          .manufacturer!
                                                          .isNotEmpty)
                                                    task.machine.manufacturer!,
                                                  if (task.machine.model !=
                                                          null &&
                                                      task.machine.model!
                                                          .isNotEmpty)
                                                    task.machine.model!,
                                                  if (task
                                                          .machine
                                                          .manufacturingYear !=
                                                      null)
                                                    '${task.machine.manufacturingYear}',
                                                ].join(' • '),
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (task.machine.photoUrls.length > 1) ...[
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        height: 54,
                                        child: ListView.separated(
                                          scrollDirection: Axis.horizontal,
                                          itemCount:
                                              task.machine.photoUrls.length,
                                          separatorBuilder: (_, __) =>
                                              const SizedBox(width: 8),
                                          itemBuilder: (_, idx) =>
                                              MachinePhotoThumb(
                                                imageUrl: task
                                                    .machine.photoUrls[idx],
                                                size: 54,
                                                borderRadius: 10,
                                                enablePreview: true,
                                                previewTitle:
                                                    '${task.machine.name} (${idx + 1}/${task.machine.photoUrls.length})',
                                              ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Quick status pills
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _statusPill(
                                    theme,
                                    task.overdue ? 'Overdue' : 'On schedule',
                                    task.overdue
                                        ? AppPalette.danger
                                        : AppPalette.success,
                                  ),
                                  _statusPill(
                                    theme,
                                    'Active holds: ${task.activeHoldCount}',
                                    task.activeHoldCount > 0
                                        ? AppPalette.warning
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                  if (task.origin.isNotEmpty)
                                    _statusPill(
                                      theme,
                                      _humanize(task.origin),
                                      AppPalette.info,
                                    ),
                                ],
                              ),

                              if (task.configurationGap != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppPalette.warning.withValues(
                                      alpha: isDark ? 0.16 : 0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppPalette.warning.withValues(
                                        alpha: 0.4,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.warning_amber_rounded,
                                        color: AppPalette.warning,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Checklist configuration gap',
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppPalette.warning,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              task.configurationGap!,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: theme
                                                    .colorScheme.onSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 14),

                              // Machine details card
                              _sectionCard(
                                theme,
                                title: 'Machine details',
                                icon: Icons.precision_manufacturing_outlined,
                                children: [
                                  if (task.machine.status != null &&
                                      task.machine.status!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Machine status',
                                      _humanize(task.machine.status!),
                                    ),
                                  if (task.machine.registerState != null &&
                                      task.machine.registerState!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Register state',
                                      _humanize(task.machine.registerState!),
                                    ),
                                  if (task.machine.ownershipType != null)
                                    _detailRow(
                                      theme,
                                      'Ownership',
                                      _humanize(task.machine.ownershipType!),
                                    ),
                                  if (task.machine.energyType != null)
                                    _detailRow(
                                      theme,
                                      'Energy / Fuel',
                                      _humanize(task.machine.energyType!),
                                    ),
                                  if (task.machine.tankCapacityLitres != null &&
                                      task.machine.tankCapacityLitres!
                                          .isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Tank capacity',
                                      '${task.machine.tankCapacityLitres!} L',
                                    ),
                                  if (task.machine.initialCondition != null)
                                    _detailRow(
                                      theme,
                                      'Condition',
                                      _humanize(
                                        task.machine.initialCondition!,
                                      ),
                                    ),
                                  if (task.machine.serialNumber != null &&
                                      task.machine.serialNumber!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Serial No.',
                                      task.machine.serialNumber!,
                                    ),
                                  if (task.machine.registrationNumber != null &&
                                      task.machine.registrationNumber!
                                          .isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Registration No.',
                                      task.machine.registrationNumber!,
                                    ),
                                  if (task.machine.engineNumber != null &&
                                      task.machine.engineNumber!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Engine No.',
                                      task.machine.engineNumber!,
                                    ),
                                  if (task.machine.chassisNumber != null &&
                                      task.machine.chassisNumber!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Chassis No.',
                                      task.machine.chassisNumber!,
                                    ),
                                  if (task.machine.capacityValue != null &&
                                      task.machine.capacityValue!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Capacity',
                                      '${task.machine.capacityValue!}${task.machine.capacityUnit != null && task.machine.capacityUnit!.isNotEmpty ? ' ${task.machine.capacityUnit!}' : ''}',
                                    ),
                                  if (task.machine.ratedPowerValue != null &&
                                      task.machine.ratedPowerValue!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Rated power',
                                      '${task.machine.ratedPowerValue!}${task.machine.ratedPowerUnit != null && task.machine.ratedPowerUnit!.isNotEmpty ? ' ${task.machine.ratedPowerUnit!}' : ''}',
                                    ),
                                  if (task.machine.initialHourMeterReading !=
                                          null &&
                                      task.machine.initialHourMeterReading!
                                          .isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Hour meter',
                                      '${task.machine.initialHourMeterReading!} hrs',
                                    ),
                                  if (task.machine.initialOdometerReading !=
                                          null &&
                                      task.machine.initialOdometerReading!
                                          .isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Odometer',
                                      '${task.machine.initialOdometerReading!} km',
                                    ),
                                  if (task.machine.readingAt != null)
                                    _detailRow(
                                      theme,
                                      'Last reading at',
                                      df.format(
                                        task.machine.readingAt!.toLocal(),
                                      ),
                                    ),
                                  if (task.machine.receiptSource != null &&
                                      task.machine.receiptSource!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Receipt source',
                                      _humanize(task.machine.receiptSource!),
                                    ),
                                  if (task.machine.receivedAt != null)
                                    _detailRow(
                                      theme,
                                      'Received date',
                                      DateFormat('dd/MM/yyyy').format(
                                        task.machine.receivedAt!.toLocal(),
                                      ),
                                    ),
                                  if (task.machine.observedDamage != null &&
                                      task.machine.observedDamage!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Observed damage',
                                      task.machine.observedDamage!,
                                    ),
                                  if (task.machine.conditionRemarks != null &&
                                      task.machine.conditionRemarks!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Condition remarks',
                                      task.machine.conditionRemarks!,
                                    ),
                                  if (task.machine.description != null &&
                                      task.machine.description!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Description',
                                      task.machine.description!,
                                    ),
                                  if (task.siteName != null)
                                    _detailRow(theme, 'Site', task.siteName!),
                                  if (task.machine.workArea != null &&
                                      task.machine.workArea!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Work area',
                                      task.machine.workArea!,
                                    ),
                                  if (task.machine.zone != null &&
                                      task.machine.zone!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Zone',
                                      task.machine.zone!,
                                    ),
                                  if (task.storageLocation != null)
                                    _detailRow(
                                      theme,
                                      'Location',
                                      task.storageLocation!,
                                    ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              // Task details card
                              _sectionCard(
                                theme,
                                title: 'Task details',
                                icon: Icons.assignment_outlined,
                                children: [
                                  if (task.reportCode != null &&
                                      task.reportCode!.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Report',
                                      '${task.reportCode}${task.reportStatus != null ? ' • ${_humanize(task.reportStatus!)}' : ''}',
                                    ),
                                  _detailRow(
                                    theme,
                                    'Purpose',
                                    _humanize(task.purpose),
                                  ),
                                  if (task.origin.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Origin',
                                      _humanize(task.origin),
                                    ),
                                  if (task.assignmentMode.isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Assignment',
                                      _humanize(task.assignmentMode),
                                    ),
                                  if (task.backingDepartmentName != null)
                                    _detailRow(
                                      theme,
                                      'Backing dept',
                                      task.backingDepartmentName!,
                                    ),
                                  if (task.assignedDepartmentName != null)
                                    _detailRow(
                                      theme,
                                      'Assigned dept',
                                      task.assignedDepartmentName!,
                                    ),
                                  if (task.leadName != null)
                                    _detailRow(
                                      theme,
                                      'Lead inspector',
                                      '${task.leadName}${task.callerRole != null ? ' (${_humanize(task.callerRole!)})' : ''}',
                                    ),
                                  if (task.instructions != null &&
                                      task.instructions!.trim().isNotEmpty)
                                    _detailRow(
                                      theme,
                                      'Instructions',
                                      task.instructions!,
                                    ),
                                  if (task.dueAt != null)
                                    _detailRow(
                                      theme,
                                      'Due at',
                                      df.format(task.dueAt!.toLocal()),
                                    ),
                                  if (task.deadlineAt != null)
                                    _detailRow(
                                      theme,
                                      'Deadline',
                                      df.format(task.deadlineAt!.toLocal()),
                                    ),
                                  if (task.createdAt != null)
                                    _detailRow(
                                      theme,
                                      'Created at',
                                      df.format(task.createdAt!.toLocal()),
                                    ),
                                  if (task.updatedAt != null)
                                    _detailRow(
                                      theme,
                                      'Updated at',
                                      df.format(task.updatedAt!.toLocal()),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              // Reminders card
                              _sectionCard(
                                theme,
                                title: 'Reminders (${_reminders.length})',
                                icon: Icons.notifications_active_outlined,
                                children: _reminders.isEmpty
                                    ? [
                                        Text(
                                          'No scheduled reminders.',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ]
                                    : [
                                        for (var i = 0;
                                            i < _reminders.length;
                                            i++) ...[
                                          if (i > 0)
                                            Divider(
                                              height: 18,
                                              color: theme
                                                  .colorScheme.outlineVariant
                                                  .withValues(
                                                alpha: isDark ? 0.25 : 0.35,
                                              ),
                                            ),
                                          _buildReminderRow(
                                            theme,
                                            _reminders[i],
                                            df,
                                          ),
                                        ],
                                      ],
                              ),

                              const SizedBox(height: 14),

                              // Task history card
                              _sectionCard(
                                theme,
                                title: 'Task history (${_history.length})',
                                icon: Icons.history_rounded,
                                children: _history.isEmpty
                                    ? [
                                        Text(
                                          'No history events yet.',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ]
                                    : [
                                        for (var i = 0;
                                            i < _history.length;
                                            i++) ...[
                                          if (i > 0)
                                            Divider(
                                              height: 18,
                                              color: theme
                                                  .colorScheme.outlineVariant
                                                  .withValues(
                                                alpha: isDark ? 0.25 : 0.35,
                                              ),
                                            ),
                                          _buildHistoryRow(
                                            theme,
                                            _history[i],
                                            df,
                                          ),
                                        ],
                                      ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderRow(
    ThemeData theme,
    Map<String, dynamic> r,
    DateFormat df,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final kind = (r['kind'] ?? '').toString();
    final st = (r['status'] ?? '').toString();
    final scheduledDt = r['scheduledForUtc'] != null
        ? DateTime.tryParse(r['scheduledForUtc'].toString())
        : null;
    final sentDt = r['sentAt'] != null
        ? DateTime.tryParse(r['sentAt'].toString())
        : null;
    final upperSt = st.toUpperCase();
    final tone = upperSt == 'SENT'
        ? AppPalette.success
        : upperSt == 'PENDING'
        ? AppPalette.warning
        : theme.colorScheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: tone.withValues(alpha: isDark ? 0.22 : 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            upperSt == 'SENT'
                ? Icons.check_rounded
                : upperSt == 'PENDING'
                ? Icons.schedule_rounded
                : Icons.notifications_off_outlined,
            size: 18,
            color: tone,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _humanize(kind),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  _statusPill(theme, _humanize(st), tone),
                ],
              ),
              if (scheduledDt != null) ...[
                const SizedBox(height: 3),
                Text(
                  'Scheduled: ${df.format(scheduledDt.toLocal())}',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (sentDt != null) ...[
                const SizedBox(height: 1),
                Text(
                  'Sent: ${df.format(sentDt.toLocal())}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: tone,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryRow(
    ThemeData theme,
    Map<String, dynamic> h,
    DateFormat df,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    final ev = (h['type'] ?? h['eventType'] ?? h['action'] ?? 'Event')
        .toString();
    final payload = h['payload'] is Map<String, dynamic>
        ? h['payload'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final reason = payload['reason']?.toString();
    final reasons = (payload['reasons'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final detailText = [
      if (reason != null && reason.isNotEmpty) reason,
      ...reasons,
    ].join(' • ');
    final dt = h['createdAt'] != null
        ? DateTime.tryParse(h['createdAt'].toString())
        : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(
              alpha: isDark ? 0.22 : 0.12,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.history_rounded,
            size: 18,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _humanize(ev),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              if (detailText.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  detailText,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
              if (dt != null) ...[
                const SizedBox(height: 2),
                Text(
                  df.format(dt.toLocal()),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _statusPill(ThemeData theme, String label, Color tone) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: isDark ? 0.24 : 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: tone,
        ),
      ),
    );
  }

  Widget _sectionCard(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.35 : 0.42,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(ThemeData theme, String label, String value) {
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 116,
                child: Text(
                  label,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(
          height: 10,
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.2 : 0.28,
          ),
        ),
      ],
    );
  }

  Color _taskStatusColor(String status) {
    final upper = status.toUpperCase();
    if (upper.contains('APPROVED') ||
        upper.contains('COMPLETE') ||
        upper.contains('CLOSED')) {
      return AppPalette.success;
    }
    if (upper.contains('REJECT') ||
        upper.contains('CANCEL') ||
        upper.contains('RETURN') ||
        upper.contains('OVERDUE')) {
      return AppPalette.danger;
    }
    if (upper.contains('ASSIGN') || upper.contains('PROGRESS')) {
      return AppPalette.warning;
    }
    return AppPalette.info;
  }

  String _humanize(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return cleaned;
    return cleaned
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  Widget? _buildActionButton(InspectionTaskItem task, Color primary) {
    if (task.canClaim && task.isOpen) {
      return FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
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
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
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
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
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
