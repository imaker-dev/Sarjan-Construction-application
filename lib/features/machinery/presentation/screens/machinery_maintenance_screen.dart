import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/report_breakdown_screen.dart';

class MachineryMaintenanceScreen extends StatefulWidget {
  const MachineryMaintenanceScreen({super.key});

  @override
  State<MachineryMaintenanceScreen> createState() =>
      _MachineryMaintenanceScreenState();
}

class _MachineryMaintenanceScreenState extends State<MachineryMaintenanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MachineryRepository _repo = MachineryRepository();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {});
  }

  void _openResolveBreakdownDialog(MachineBreakdownTicket ticket) {
    final notesController = TextEditingController(
      text: MachineryStrings.replacedRupturedHydraulicHoseAssemblyPress,
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Clear Breakdown Ticket (${ticket.ticketNo})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Machine: ${ticket.machineName}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'Reported Defect: ${ticket.problemDescription}',
              style: const TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: InputDecoration(
                labelText: MachineryStrings.repairClearanceNotes,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(MachineryStrings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.success,
            ),
            onPressed: () {
              if (notesController.text.trim().isEmpty) return;
              _repo.resolveBreakdown(ticket.id, notesController.text.trim());
              Navigator.of(ctx).pop();
              _refresh();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'BREAKDOWN RESOLVED: ${ticket.machineName} released back to Available!',
                  ),
                  backgroundColor: AppPalette.success,
                ),
              );
            },
            child: const Text(MachineryStrings.certifyAndRelease),
          ),
        ],
      ),
    );
  }

  void _openCreateJobDialog() {
    if (_repo.machinery.isEmpty) return;
    MachineryAsset selectedMachine = _repo.machinery.first;
    MaintenanceType selectedType = MaintenanceType.periodicService;
    final problemController = TextEditingController(
      text: MachineryStrings.periodic500HourServiceAndFilterReplacement,
    );
    final workController = TextEditingController(
      text: MachineryStrings.replaceEngineOilLubePinsAndCheckHydraulicP,
    );
    final techController = TextEditingController(
      text: MachineryStrings.santoshHeavyPlantMechanic,
    );
    final costController = TextEditingController(
      text: MachineryStrings.txt12500,
    );
    DateTime scheduledDate = DateTime.now().add(const Duration(days: 2));

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          return AlertDialog(
            title: const Text(
              MachineryStrings.scheduleMaintenanceJob,
              style: TextStyle(fontSize: 15),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    MachineryStrings.selectMachineRequired,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<MachineryAsset>(
                    isExpanded: true,
                    initialValue: selectedMachine,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: _repo.machinery.map((m) {
                      return DropdownMenuItem(
                        value: m,
                        child: Text(
                          '${m.machineCode} - ${m.machineName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDlgState(() => selectedMachine = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    MachineryStrings.maintenanceTypeRequired,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<MaintenanceType>(
                    isExpanded: true,
                    initialValue: selectedType,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: MaintenanceType.values.map((t) {
                      return DropdownMenuItem(
                        value: t,
                        child: Text(
                          t.label,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDlgState(() => selectedType = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: problemController,
                    decoration: InputDecoration(
                      labelText: MachineryStrings.reportedProblemServiceScope,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: workController,
                    decoration: InputDecoration(
                      labelText: MachineryStrings.txtRequiredMaintenanceWork,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: techController,
                    decoration: InputDecoration(
                      labelText: MachineryStrings.assignedMechanicVendor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: costController,
                          decoration: InputDecoration(
                            labelText: MachineryStrings.estCost,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final d = await showDatePicker(
                              context: ctx,
                              initialDate: scheduledDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            );
                            if (d != null) setDlgState(() => scheduledDate = d);
                          },
                          child: Text(
                            DateFormat('dd MMM').format(scheduledDate),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text(MachineryStrings.cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  final newJob = MaintenanceJob(
                    id: 'MJ-${DateTime.now().millisecondsSinceEpoch % 10000}',
                    jobNo:
                        'JOB-MAINT-${100 + _repo.maintenanceJobs.length + 1}',
                    machineId: selectedMachine.id,
                    machineName: selectedMachine.machineName,
                    type: selectedType,
                    reportedProblem: problemController.text.trim(),
                    requiredWork: workController.text.trim(),
                    technicianName: techController.text.trim(),
                    scheduledDate: scheduledDate,
                    estimatedCost:
                        double.tryParse(costController.text.trim()) ?? 0.0,
                    status: MaintenanceStatus.scheduled,
                  );

                  _repo.createMaintenanceJob(newJob);
                  Navigator.of(ctx).pop();
                  _refresh();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Maintenance Job ${newJob.jobNo} scheduled successfully!',
                      ),
                      backgroundColor: AppPalette.success,
                    ),
                  );
                },
                child: const Text(MachineryStrings.scheduleJob),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openCompleteJobDialog(MaintenanceJob job) {
    final costController = TextEditingController(
      text: job.estimatedCost.toString(),
    );
    final partsController = TextEditingController(
      text: MachineryStrings.engineOilFilterPrimaryFuelFilter20l15w40Oi,
    );
    final remarksController = TextEditingController(
      text: MachineryStrings.serviceCompletedTestedEngineIdleAndFullLoa,
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Complete Job (${job.jobNo})'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Job: ${job.reportedProblem} (${job.machineName})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: costController,
                decoration: InputDecoration(
                  labelText: MachineryStrings.actualServiceCost,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: partsController,
                decoration: InputDecoration(
                  labelText: MachineryStrings.partsConsumablesReplaced,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: remarksController,
                decoration: InputDecoration(
                  labelText: MachineryStrings.mechanicSignOffRemarks,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(MachineryStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final cost =
                  double.tryParse(costController.text.trim()) ??
                  job.estimatedCost;
              final parts = partsController.text
                  .split(',')
                  .map((p) => p.trim())
                  .where((p) => p.isNotEmpty)
                  .toList();

              _repo.completeMaintenanceJob(
                jobId: job.id,
                actualCost: cost,
                partsReplaced: parts,
                remarks: remarksController.text.trim(),
              );

              Navigator.of(ctx).pop();
              _refresh();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'MAINTENANCE COMPLETED: Job #${job.jobNo} closed and machine released!',
                  ),
                  backgroundColor: AppPalette.success,
                ),
              );
            },
            child: const Text(MachineryStrings.completeJob),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final breakdowns = _repo.breakdowns;
    final jobs = _repo.maintenanceJobs;
    final inspections = _repo.inspections;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.inspectionsMaintenance,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.maintenanceSubtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Breakdowns (${breakdowns.length})'),
            Tab(text: 'Service Jobs (${jobs.length})'),
            Tab(text: 'Inspections (${inspections.length})'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: MachineryStrings.scheduleServiceJobMach047,
            icon: const Icon(Icons.add_task_rounded),
            onPressed: _openCreateJobDialog,
          ),
          IconButton(
            tooltip: MachineryStrings.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context)
              .push(
                MaterialPageRoute<void>(
                  builder: (_) => const ReportBreakdownScreen(),
                ),
              )
              .then((_) => _refresh());
        },
        icon: const Icon(Icons.car_crash_rounded),
        label: const Text(MachineryStrings.reportBreakdown),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          breakdowns.isEmpty
              ? const CommonEmptyState(
                  icon: Icons.check_circle_outline_rounded,
                  title: MachineryStrings.noActiveBreakdowns,
                  message: MachineryStrings
                      .allEquipmentIsOperationalWithZeroReportedS,
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w(4),
                    vertical: 12,
                  ),
                  itemCount: breakdowns.length,
                  itemBuilder: (context, index) {
                    final bd = breakdowns[index];
                    return _buildBreakdownCard(context, bd);
                  },
                ),

          jobs.isEmpty
              ? const CommonEmptyState(
                  icon: Icons.build_circle_outlined,
                  title: MachineryStrings.noMaintenanceJobs,
                  message: MachineryStrings
                      .scheduledServicesAndRepairTasksWillShowHer,
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w(4),
                    vertical: 12,
                  ),
                  itemCount: jobs.length,
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    return _buildJobCard(context, job);
                  },
                ),

          inspections.isEmpty
              ? const CommonEmptyState(
                  icon: Icons.checklist_rounded,
                  title: MachineryStrings.noInspectionsLogged,
                  message: MachineryStrings
                      .dailyPreOperationFitnessRecordsWillAppearH,
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w(4),
                    vertical: 12,
                  ),
                  itemCount: inspections.length,
                  itemBuilder: (context, index) {
                    final insp = inspections[index];
                    return _buildInspectionCard(context, insp);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildBreakdownCard(BuildContext context, MachineBreakdownTicket bd) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: bd.isResolved
              ? Colors.grey.withValues(alpha: 0.2)
              : AppPalette.danger.withValues(alpha: 0.4),
          width: bd.isResolved ? 1.0 : 1.3,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          bd.ticketNo,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            color: theme.colorScheme.primary,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppPalette.danger.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          bd.category.label,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppPalette.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: bd.isResolved
                        ? AppPalette.success.withValues(alpha: 0.15)
                        : AppPalette.danger.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    bd.isResolved
                        ? MachineryStrings.resolved
                        : MachineryStrings.unavailableCritical,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: bd.isResolved
                          ? AppPalette.success
                          : AppPalette.danger,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Text(
              bd.machineName,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),

            Text(
              bd.problemDescription,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Operator: ${bd.operatorName}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                Text(
                  'Meter: ${bd.meterReading} hrs',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Reported: ${dateFormat.format(bd.breakdownDateTime)} by ${bd.reportedBy}',
              style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
            ),

            if (!bd.isResolved) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle_outline, size: 16),
                  label: const Text(MachineryStrings.certifyAndRelease),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPalette.success,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _openResolveBreakdownDialog(bd),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, MaintenanceJob job) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDone = job.status == MaintenanceStatus.completed;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          job.jobNo,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            color: theme.colorScheme.primary,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          job.type.label,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isDone
                        ? AppPalette.success.withValues(alpha: 0.15)
                        : Colors.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    job.status.label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: isDone ? AppPalette.success : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Text(
              job.reportedProblem,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),

            Text(
              job.requiredWork,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Technician: ${job.technicianName}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                Text(
                  'Est: ₹${job.estimatedCost.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),

            if (!isDone) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.done_all_rounded, size: 16),
                  label: const Text(MachineryStrings.completeJobAndRelease),
                  onPressed: () => _openCompleteJobDialog(job),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInspectionCard(
    BuildContext context,
    MachineInspectionRecord insp,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPassed = insp.result == InspectionResult.good;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPassed
              ? (isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2))
              : AppPalette.danger.withValues(alpha: 0.4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    insp.machineName,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isPassed
                        ? AppPalette.success.withValues(alpha: 0.15)
                        : AppPalette.danger.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    insp.result.label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isPassed ? AppPalette.success : AppPalette.danger,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              insp.remarks,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Inspector: ${insp.inspectorName}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                Text(
                  'Meter: ${insp.hourMeter} hrs',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              dateFormat.format(insp.inspectionDateTime),
              style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}
