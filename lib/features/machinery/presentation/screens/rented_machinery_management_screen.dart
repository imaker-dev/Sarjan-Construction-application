import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class RentedMachineryManagementScreen extends StatefulWidget {
  const RentedMachineryManagementScreen({super.key});

  @override
  State<RentedMachineryManagementScreen> createState() =>
      _RentedMachineryManagementScreenState();
}

class _RentedMachineryManagementScreenState
    extends State<RentedMachineryManagementScreen> {
  final MachineryRepository _repo = MachineryRepository();
  String _activeFilter = 'Active';

  void _refresh() {
    setState(() {});
  }

  void _openOffHireDialog(MachineryAsset machine) {
    final meterController = TextEditingController(
      text: machine.hourMeterReading.toString(),
    );
    final handoverController = TextEditingController(
      text: MachineryStrings.dharmeshStorekeeper,
    );
    final remarksController = TextEditingController();
    String returnCondition = 'Good Condition';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          return AlertDialog(
            title: Text('Off-Hire: ${machine.machineCode}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vendor: ${machine.rentedDetails?.vendorName ?? "Rented Vendor"}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: meterController,
                    labelText: MachineryStrings.finalHourMeterReading,
                    prefixIcon: Icons.speed_outlined,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: returnCondition,
                    decoration: InputDecoration(
                      labelText: MachineryStrings.returnMachineCondition,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Good Condition',
                        child: Text(
                          MachineryStrings.conditionGoodNoDamage,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Minor Wear & Tear',
                        child: Text(
                          MachineryStrings.conditionMinorWearTear,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Damaged - Penalty Applicable',
                        child: Text(
                          MachineryStrings.conditionDamagedPenalty,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDlgState(() => returnCondition = val);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: handoverController,
                    labelText: MachineryStrings.siteHandoverOfficer,
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: remarksController,
                    labelText: MachineryStrings.vendorHandoverAcknowledgement,
                    hintText:
                        MachineryStrings.eGHandedOverToDriverRajuWithGatePass,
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
                  final meter =
                      double.tryParse(meterController.text.trim()) ??
                      machine.hourMeterReading;
                  _repo.offHireRentedMachine(
                    machineId: machine.id,
                    finalHourMeter: meter,
                    returnCondition: returnCondition,
                    handoverPerson: handoverController.text.trim(),
                    vendorRemarks: remarksController.text.trim(),
                  );
                  Navigator.of(ctx).pop();
                  _refresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Machine ${machine.machineCode} off-hired and returned to vendor!',
                      ),
                      backgroundColor: AppPalette.success,
                    ),
                  );
                },
                child: const Text(MachineryStrings.btnConfirmOffHire),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openExtensionDialog(MachineryAsset machine) {
    DateTime newEndDate = (machine.rentedDetails?.endDate ?? DateTime.now())
        .add(const Duration(days: 30));
    final costController = TextEditingController(
      text: (machine.rentedDetails?.rentalRate ?? 50000).toString(),
    );
    final reasonController = TextEditingController(
      text: MachineryStrings.workExtendedForContinuousStructuralFoundat,
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) {
          return AlertDialog(
            title: Text('Rental Extension: ${machine.machineCode}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Agreement: ${machine.rentedDetails?.agreementNo ?? "N/A"}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              MachineryStrings.currentExpiry,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              machine.rentedDetails?.endDate != null
                                  ? DateFormat(
                                      'dd MMM yyyy',
                                    ).format(machine.rentedDetails!.endDate)
                                  : 'N/A',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Icon(Icons.arrow_forward, size: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              MachineryStrings.newEndDate,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              DateFormat('dd MMM yyyy').format(newEndDate),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    icon: const Icon(Icons.edit_calendar, size: 16),
                    label: const Text(MachineryStrings.changeExtensionEndDate),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: newEndDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(
                          const Duration(days: 365 * 3),
                        ),
                      );
                      if (picked != null) {
                        setDlgState(() => newEndDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: costController,
                    labelText: MachineryStrings.expectedExtensionCost,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    controller: reasonController,
                    labelText: MachineryStrings.txtExtensionJustification,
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
                      double.tryParse(costController.text.trim()) ?? 0.0;
                  _repo.extendRentalAgreement(
                    machineId: machine.id,
                    newEndDate: newEndDate,
                    additionalCost: cost,
                    reason: reasonController.text.trim(),
                  );
                  Navigator.of(ctx).pop();
                  _refresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Rental agreement for ${machine.machineCode} extended to ${DateFormat("dd MMM yyyy").format(newEndDate)}!',
                      ),
                      backgroundColor: AppPalette.success,
                    ),
                  );
                },
                child: const Text(MachineryStrings.approveExtension),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final rentedList = _repo.machinery
        .where((m) => m.ownership == MachineryOwnership.rented)
        .toList();

    final filtered = rentedList.where((m) {
      final isOffHired = m.rentedDetails?.isOffHired ?? false;
      if (_activeFilter == 'Active') return !isOffHired;
      if (_activeFilter == 'OffHired') return isOffHired;
      return true;
    }).toList();

    double totalMonthlyRent = 0;
    for (final m in rentedList) {
      if (!(m.rentedDetails?.isOffHired ?? false)) {
        totalMonthlyRent += m.rentedDetails?.rentalRate ?? 0;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.rentedManagementTitle,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.rentedManagementSubtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: MachineryStrings.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            margin: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [const Color(0xFF0F766E), const Color(0xFF0D9488)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        MachineryStrings.totalRentedUnits,
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      Text(
                        '${rentedList.length} Units',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        MachineryStrings.monthlyRentCommitment,
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '₹${totalMonthlyRent.toStringAsFixed(0)} / mo',
                        style: const TextStyle(
                          color: Colors.amberAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.w(4)),
            child: Row(
              children: [
                _buildSegment(
                  MachineryStrings.active,
                  MachineryStrings.activeRented,
                  isDark,
                ),
                const SizedBox(width: 8),
                _buildSegment(
                  MachineryStrings.offhired,
                  MachineryStrings.offHiredReturned,
                  isDark,
                ),
                const SizedBox(width: 8),
                _buildSegment('All', 'All (${rentedList.length})', isDark),
              ],
            ),
          ),
          const SizedBox(height: 10),

          Expanded(
            child: filtered.isEmpty
                ? const CommonEmptyState(
                    icon: Icons.precision_manufacturing_outlined,
                    title: MachineryStrings.noRentedMachineryFound,
                    message: MachineryStrings
                        .thereAreCurrentlyNoMachinesMatchingThisRen,
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(4),
                      vertical: 6,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final machine = filtered[index];
                      return _buildRentedCard(context, machine, isDark);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(String key, String label, bool isDark) {
    final theme = Theme.of(context);
    final isSelected = _activeFilter == key;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _activeFilter = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.15)
                : (isDark ? const Color(0xFF1E293B) : Colors.white),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : (isDark ? Colors.white12 : Colors.grey.shade300),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRentedCard(
    BuildContext context,
    MachineryAsset machine,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final rent = machine.rentedDetails;
    final isOffHired = rent?.isOffHired ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOffHired
              ? Colors.grey.withValues(alpha: 0.3)
              : (isDark ? Colors.white12 : Colors.grey.shade200),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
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
                Text(
                  machine.machineCode,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Vendor: ${rent?.vendorName ?? "Independent"}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: isOffHired
                        ? Colors.grey.withValues(alpha: 0.15)
                        : Colors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isOffHired
                        ? MachineryStrings.offHired
                        : MachineryStrings.activeAgreement,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isOffHired ? Colors.grey : AppPalette.success,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Text(
              machine.machineName,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Agreement: ${rent?.agreementNo ?? "N/A"}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '₹${rent?.rentalRate.toStringAsFixed(0)} / ${rent?.rateType ?? "mo"}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),

            Row(
              children: [
                Icon(
                  Icons.date_range_outlined,
                  size: 13,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  rent != null
                      ? '${DateFormat("dd MMM yyyy").format(rent.startDate)}  →  ${DateFormat("dd MMM yyyy").format(rent.endDate)}'
                      : 'No active contract',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (!isOffHired)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(
                        Icons.assignment_return_outlined,
                        size: 16,
                      ),
                      label: const Text(MachineryStrings.btnOffHireMachine),
                      onPressed: () => _openOffHireDialog(machine),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.update_rounded, size: 16),
                      label: const Text(MachineryStrings.extendRental),
                      onPressed: () => _openExtensionDialog(machine),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
