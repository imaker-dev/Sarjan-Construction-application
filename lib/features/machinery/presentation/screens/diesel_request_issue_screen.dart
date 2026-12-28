import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class DieselRequestIssueScreen extends StatefulWidget {
  const DieselRequestIssueScreen({super.key});

  @override
  State<DieselRequestIssueScreen> createState() =>
      _DieselRequestIssueScreenState();
}

class _DieselRequestIssueScreenState extends State<DieselRequestIssueScreen>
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

  void _openNewDieselRequestSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _NewDieselRequestSheet(onSubmitted: _refresh),
    );
  }

  void _openIssueDieselDialog(DieselRequest req) {
    final qtyController = TextEditingController(
      text: req.requestedQuantityLiters.toString(),
    );
    final slipController = TextEditingController(
      text: MachineryStrings.ioclDisp,
    );
    final meterController = TextEditingController(
      text: req.meterReading.toString(),
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Issue Diesel (${req.machineName})'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Request #${req.requestNo} • Requested: ${req.requestedQuantityLiters} L',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: qtyController,
                labelText: MachineryStrings.quantityToIssueLiters,
                prefixIcon: Icons.local_gas_station_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: slipController,
                labelText: MachineryStrings.dispenserSlipReceiptNo,
                prefixIcon: Icons.receipt_long_rounded,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: meterController,
                labelText: MachineryStrings.machineHourMeterReading,
                prefixIcon: Icons.timer_outlined,
                keyboardType: TextInputType.number,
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
              final issuedQty =
                  double.tryParse(qtyController.text.trim()) ??
                  req.requestedQuantityLiters;
              final voucher = DieselIssueVoucher(
                id: 'DIV-${DateTime.now().millisecondsSinceEpoch % 10000}',
                voucherNo:
                    'VOUCHER-DSL-${DateTime.now().millisecondsSinceEpoch % 1000}',
                requestId: req.id,
                machineId: req.machineId,
                machineName: req.machineName,
                operatorName: req.operatorName,
                issuedQuantityLiters: issuedQty,
                issueDateTime: DateTime.now(),
                issuedBy: 'Site Fuel Dispatcher',
                meterReading:
                    double.tryParse(meterController.text.trim()) ??
                    req.meterReading,
                slipReceiptNo: slipController.text.trim(),
                remarks: 'Dispensed at Site Yard Fuel Point.',
              );

              _repo.issueDiesel(voucher);
              Navigator.of(ctx).pop();
              _refresh();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Diesel Issued: $issuedQty Liters to ${req.machineName}!',
                  ),
                  backgroundColor: AppPalette.success,
                ),
              );
            },
            child: const Text(MachineryStrings.btnConfirmIssue),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requests = _repo.dieselRequests;
    final vouchers = _repo.dieselVouchers;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.dieselOperationsTitle,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.dieselOperationsSubtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Requests (${requests.length})'),
            Tab(text: 'Issue Vouchers (${vouchers.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewDieselRequestSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text(MachineryStrings.btnRequestDiesel),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          requests.isEmpty
              ? const CommonEmptyState(
                  icon: Icons.local_gas_station_outlined,
                  title: MachineryStrings.noDieselRequests,
                  message:
                      MachineryStrings.tapRequestDieselToSubmitAFuelRequisition,
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w(4),
                    vertical: 12,
                  ),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final req = requests[index];
                    return _buildDieselRequestCard(context, req);
                  },
                ),

          vouchers.isEmpty
              ? const CommonEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: MachineryStrings.noIssueVouchers,
                  message:
                      MachineryStrings.approvedAndIssuedFuelSlipsWillAppearHere,
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w(4),
                    vertical: 12,
                  ),
                  itemCount: vouchers.length,
                  itemBuilder: (context, index) {
                    final v = vouchers[index];
                    return _buildVoucherCard(context, v);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildDieselRequestCard(BuildContext context, DieselRequest req) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPending = req.status == FuelRequestStatus.pending;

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
                    req.requestNo,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isPending
                        ? Colors.orange.withValues(alpha: 0.15)
                        : AppPalette.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    req.status.label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: isPending ? Colors.orange : AppPalette.success,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              req.machineName,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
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
                    'Operator: ${req.operatorName}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${req.requestedQuantityLiters} Liters',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.speed_rounded,
                  size: 13,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  'Current Fuel Level: ${req.currentFuelPercent}% • Meter: ${req.meterReading} hrs',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
            if (isPending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _repo.rejectDieselRequest(
                          req.id,
                          'Fuel quota exceeded for current shift',
                        );
                        _refresh();
                      },
                      child: const Text(
                        MachineryStrings.btnRejectDiesel,
                        style: TextStyle(color: AppPalette.danger),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text(MachineryStrings.issueDiesel),
                      onPressed: () => _openIssueDieselDialog(req),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVoucherCard(BuildContext context, DieselIssueVoucher v) {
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
                    v.voucherNo,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: theme.colorScheme.primary,
                    ),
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
                  child: const Text(
                    MachineryStrings.issuedDispensed,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppPalette.success,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              v.machineName,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dispensed: ${v.issuedQuantityLiters} Liters',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                Text(
                  'Slip: ${v.slipReceiptNo}',
                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Issued by: ${v.issuedBy} • Meter: ${v.meterReading} hrs',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            Text(
              dateFormat.format(v.issueDateTime),
              style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewDieselRequestSheet extends StatefulWidget {
  final VoidCallback onSubmitted;

  const _NewDieselRequestSheet({required this.onSubmitted});

  @override
  State<_NewDieselRequestSheet> createState() => _NewDieselRequestSheetState();
}

class _NewDieselRequestSheetState extends State<_NewDieselRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final MachineryRepository _repo = MachineryRepository();

  late MachineryAsset _selectedMachine;
  final _operatorController = TextEditingController(
    text: MachineryStrings.vikramYadavOperator,
  );
  final _qtyController = TextEditingController(text: MachineryStrings.txt80);
  final _meterController = TextEditingController();
  final _purposeController = TextEditingController(
    text: MachineryStrings.routineEarthworkExcavationOperations,
  );

  @override
  void initState() {
    super.initState();
    _selectedMachine = _repo.machinery.first;
    _meterController.text = _selectedMachine.hourMeterReading.toString();
  }

  @override
  void dispose() {
    _operatorController.dispose();
    _qtyController.dispose();
    _meterController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final req = DieselRequest(
      id: 'DFR-${DateTime.now().millisecondsSinceEpoch % 10000}',
      requestNo: 'DFR-2025-${DateTime.now().millisecondsSinceEpoch % 1000}',
      machineId: _selectedMachine.id,
      machineName: _selectedMachine.machineName,
      operatorName: _operatorController.text.trim(),
      project: _selectedMachine.currentProject,
      site: _selectedMachine.currentSite,
      currentFuelPercent: _selectedMachine.currentFuelLevelPercent,
      requestedQuantityLiters:
          double.tryParse(_qtyController.text.trim()) ?? 80.0,
      purpose: _purposeController.text.trim(),
      requestDate: DateTime.now(),
      meterReading:
          double.tryParse(_meterController.text.trim()) ??
          _selectedMachine.hourMeterReading,
      status: FuelRequestStatus.pending,
    );

    _repo.createDieselRequest(req);
    Navigator.of(context).pop();
    widget.onSubmitted();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Fuel Request #${req.requestNo} created!'),
        backgroundColor: AppPalette.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
        top: 16,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                MachineryStrings.requestDieselForMachinery,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                MachineryStrings.mach038FuelRequisitionVoucher,
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 14),

              DropdownButtonFormField<MachineryAsset>(
                isExpanded: true,
                initialValue: _selectedMachine,
                decoration: InputDecoration(
                  labelText: MachineryStrings.selectMachineLabel,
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
                  if (val != null) {
                    setState(() {
                      _selectedMachine = val;
                      _meterController.text = val.hourMeterReading.toString();
                    });
                  }
                },
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _qtyController,
                      labelText: MachineryStrings.quantityLiters,
                      hintText: MachineryStrings.eG80,
                      prefixIcon: Icons.local_gas_station_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Enter qty' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppTextField(
                      controller: _meterController,
                      labelText: MachineryStrings.hourMeter,
                      hintText: MachineryStrings.txt14805,
                      prefixIcon: Icons.timer_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              AppTextField(
                controller: _purposeController,
                labelText: MachineryStrings.purposeScope,
                hintText: MachineryStrings.workActivityUsingThisFuel,
                prefixIcon: Icons.description_outlined,
              ),
              const SizedBox(height: 16),

              AppButton(
                text: MachineryStrings.submitFuelRequest,
                icon: Icons.send_rounded,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
