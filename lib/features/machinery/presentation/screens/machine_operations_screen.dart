import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/diesel_request_issue_screen.dart';

class MachineOperationsScreen extends StatefulWidget {
  const MachineOperationsScreen({super.key});

  @override
  State<MachineOperationsScreen> createState() =>
      _MachineOperationsScreenState();
}

class _MachineOperationsScreenState extends State<MachineOperationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MachineryRepository _repo = MachineryRepository();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {});
  }

  void _openStartOperationDialog() {
    final availableOrReserved = _repo.machinery
        .where(
          (m) =>
              m.status == MachineryStatus.available ||
              m.status == MachineryStatus.reserved,
        )
        .toList();

    if (availableOrReserved.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(MachineryStrings.noMachinesToStartMsg),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    MachineryAsset selectedMachine = availableOrReserved.first;
    final operatorController = TextEditingController(
      text: selectedMachine.currentOperator == 'Unassigned'
          ? 'Vikram Yadav'
          : selectedMachine.currentOperator,
    );
    final meterController = TextEditingController(
      text: selectedMachine.hourMeterReading.toString(),
    );
    final fuelController = TextEditingController(
      text: selectedMachine.currentFuelLevelPercent.toString(),
    );
    final descController = TextEditingController(
      text: MachineryStrings.foundationTrenchingAndRockClearance,
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text(MachineryStrings.startOperationTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    MachineryStrings.selectMachineLabel,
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
                    items: availableOrReserved.map((m) {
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
                      if (val != null) {
                        setDialogState(() {
                          selectedMachine = val;
                          meterController.text = val.hourMeterReading
                              .toString();
                          fuelController.text = val.currentFuelLevelPercent
                              .toString();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: operatorController,
                    labelText: MachineryStrings.txtOperatorName,
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: meterController,
                          labelText: MachineryStrings.startHourMeter,
                          prefixIcon: Icons.timer_outlined,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppTextField(
                          controller: fuelController,
                          labelText: MachineryStrings.fuelLevel,
                          prefixIcon: Icons.local_gas_station_outlined,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: descController,
                    labelText: MachineryStrings.workActivityDescription,
                    hintText: MachineryStrings.workPlannedForThisShift,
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
              ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(MachineryStrings.startOperation),
                onPressed: () {
                  final startMeter =
                      double.tryParse(meterController.text.trim()) ??
                      selectedMachine.hourMeterReading;
                  final startFuel =
                      double.tryParse(fuelController.text.trim()) ??
                      selectedMachine.currentFuelLevelPercent;

                  final op = MachineOperationRecord(
                    id: 'OPR-REC-${DateTime.now().millisecondsSinceEpoch % 10000}',
                    machineId: selectedMachine.id,
                    machineName: selectedMachine.machineName,
                    allocationId: 'ALC-DIRECT',
                    operatorName: operatorController.text.trim(),
                    startDateTime: DateTime.now(),
                    startingHourMeter: startMeter,
                    startingFuelPercent: startFuel,
                    workDescription: descController.text.trim(),
                    isClosed: false,
                  );

                  _repo.startOperation(op);
                  Navigator.of(ctx).pop();
                  _refresh();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'OPERATION STARTED: ${selectedMachine.machineCode} marked Running!',
                      ),
                      backgroundColor: Colors.blue,
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _openCloseOperationDialog(MachineOperationRecord op) {
    final endMeterController = TextEditingController(
      text: (op.startingHourMeter + 8.0).toStringAsFixed(1),
    );
    final endFuelController = TextEditingController(
      text: (op.startingFuelPercent - 35).clamp(0, 100).toString(),
    );
    final completedWorkController = TextEditingController(
      text: MachineryStrings.completed240M3BasementExcavationTrenching,
    );
    final quantityController = TextEditingController(
      text: MachineryStrings.txt240,
    );
    final unitController = TextEditingController(text: MachineryStrings.cum);

    MachineryCondition closingCondition = MachineryCondition.good;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final currentEndMeter =
              double.tryParse(endMeterController.text.trim()) ??
              op.startingHourMeter;
          final netHours = (currentEndMeter - op.startingHourMeter)
              .clamp(0, 24)
              .toStringAsFixed(1);

          return AlertDialog(
            title: Text('Close Operation (${op.machineName})'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Started at Meter: ${op.startingHourMeter} hrs • Fuel: ${op.startingFuelPercent}%',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: endMeterController,
                          labelText: MachineryStrings.endingHourMeter1,
                          prefixIcon: Icons.timer_off_outlined,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setDialogState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppTextField(
                          controller: endFuelController,
                          labelText: MachineryStrings.closingFuel,
                          prefixIcon: Icons.local_gas_station_rounded,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          MachineryStrings.calculatedRunningHours,
                          style: TextStyle(fontSize: 11),
                        ),
                        Text(
                          '$netHours Hours',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: quantityController,
                          labelText: MachineryStrings.workQuantityOutput,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppTextField(
                          controller: unitController,
                          labelText: MachineryStrings.workUnit,
                          hintText: MachineryStrings.cumSqmTrips,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: completedWorkController,
                    labelText: MachineryStrings.workSummaryCompleted,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    MachineryStrings.closingMachineCondition,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<MachineryCondition>(
                    isExpanded: true,
                    initialValue: closingCondition,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: MachineryCondition.values.map((c) {
                      return DropdownMenuItem(
                        value: c,
                        child: Text(
                          c.label,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => closingCondition = val);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text(MachineryStrings.cancel),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text(MachineryStrings.btnSubmitCloseLog),
                onPressed: () {
                  final endMeter =
                      double.tryParse(endMeterController.text.trim()) ??
                      (op.startingHourMeter + 8.0);
                  final endFuel =
                      double.tryParse(endFuelController.text.trim()) ?? 50.0;
                  final workQty =
                      double.tryParse(quantityController.text.trim()) ?? 0.0;

                  _repo.closeOperation(
                    operationId: op.id,
                    endingHourMeter: endMeter,
                    endingFuelPercent: endFuel,
                    workCompleted: completedWorkController.text.trim(),
                    workQuantity: workQty,
                    workUnit: unitController.text.trim(),
                    closingCondition: closingCondition,
                  );

                  Navigator.of(ctx).pop();
                  _refresh();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'OPERATION CLOSED: Logged $netHours net hours. ${op.machineName} released!',
                      ),
                      backgroundColor: AppPalette.success,
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeOps = _repo.operations.where((o) => !o.isClosed).toList();
    final closedOps = _repo.operations.where((o) => o.isClosed).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.machineOperationsHours,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.mach031036StartCloseLogsOperatingHours,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Active Operations (${activeOps.length})'),
            Tab(text: 'Closed Logs (${closedOps.length})'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: MachineryStrings.fuelOperations,
            icon: const Icon(
              Icons.local_gas_station_rounded,
              color: Colors.amber,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DieselRequestIssueScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: MachineryStrings.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openStartOperationDialog,
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text(MachineryStrings.btnStartMachine),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          activeOps.isEmpty
              ? const CommonEmptyState(
                  icon: Icons.pause_circle_outline_rounded,
                  title: MachineryStrings.noActiveOperations,
                  message: MachineryStrings
                      .tapStartMachineToLogStartingHourMeterAndBe,
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w(4),
                    vertical: 12,
                  ),
                  itemCount: activeOps.length,
                  itemBuilder: (context, index) {
                    final op = activeOps[index];
                    return _buildActiveOpCard(context, op);
                  },
                ),

          closedOps.isEmpty
              ? const CommonEmptyState(
                  icon: Icons.history_rounded,
                  title: MachineryStrings.noClosedOperations,
                  message: MachineryStrings
                      .completedShiftOperationsAndCalculatedRunti,
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w(4),
                    vertical: 12,
                  ),
                  itemCount: closedOps.length,
                  itemBuilder: (context, index) {
                    final op = closedOps[index];
                    return _buildClosedOpCard(context, op);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildActiveOpCard(BuildContext context, MachineOperationRecord op) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.3),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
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
                    op.machineName,
                    style: const TextStyle(
                      fontSize: 14,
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
                    color: Colors.blue.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.play_circle_fill,
                        size: 11,
                        color: Colors.blue,
                      ),
                      SizedBox(width: 4),
                      Text(
                        MachineryStrings.running1,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              op.workDescription,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 13,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Operator: ${op.operatorName}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Start Meter: ${op.startingHourMeter} hrs',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Started: ${dateFormat.format(op.startDateTime)}',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                ),
                Text(
                  'Fuel Tank: ${op.startingFuelPercent}%',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.stop_circle_outlined, size: 18),
                label: const Text(MachineryStrings.btnCloseOperationLog),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppPalette.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: () => _openCloseOperationDialog(op),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClosedOpCard(BuildContext context, MachineOperationRecord op) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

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
                  child: Text(
                    op.machineName,
                    style: const TextStyle(
                      fontSize: 14,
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
                    color: AppPalette.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${op.netRunningHours} HRS LOGGED',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppPalette.success,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              op.workCompleted.isEmpty ? op.workDescription : op.workCompleted,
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
                  'Operator: ${op.operatorName}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                Text(
                  '${op.startingHourMeter} → ${op.endingHourMeter} hrs',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            if (op.endDateTime != null) ...[
              const SizedBox(height: 2),
              Text(
                'Closed: ${dateFormat.format(op.endDateTime!)}',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
