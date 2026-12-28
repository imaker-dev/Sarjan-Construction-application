import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';

class ReportBreakdownScreen extends StatefulWidget {
  final MachineryAsset? preselectedMachine;

  const ReportBreakdownScreen({super.key, this.preselectedMachine});

  @override
  State<ReportBreakdownScreen> createState() => _ReportBreakdownScreenState();
}

class _ReportBreakdownScreenState extends State<ReportBreakdownScreen> {
  final _formKey = GlobalKey<FormState>();
  final MachineryRepository _repo = MachineryRepository();

  late MachineryAsset _selectedMachine;
  final _reportedByController = TextEditingController(
    text: MachineryStrings.sureshPrajapatiOperator,
  );
  final _operatorController = TextEditingController(
    text: MachineryStrings.sureshPrajapati,
  );
  final _meterReadingController = TextEditingController();
  final _descriptionController = TextEditingController();

  BreakdownCategory _selectedCategory = BreakdownCategory.hydraulic;

  @override
  void initState() {
    super.initState();
    _selectedMachine = widget.preselectedMachine ?? _repo.machinery.first;
    _meterReadingController.text = _selectedMachine.hourMeterReading.toString();
  }

  @override
  void dispose() {
    _reportedByController.dispose();
    _operatorController.dispose();
    _meterReadingController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final ticketNo = 'BD-MACH-${DateTime.now().millisecondsSinceEpoch % 10000}';
    final ticket = MachineBreakdownTicket(
      id: 'BD-${DateTime.now().millisecondsSinceEpoch % 10000}',
      ticketNo: ticketNo,
      machineId: _selectedMachine.id,
      machineName: _selectedMachine.machineName,
      reportedBy: _reportedByController.text.trim(),
      operatorName: _operatorController.text.trim(),
      project: _selectedMachine.currentProject,
      site: _selectedMachine.currentSite,
      breakdownDateTime: DateTime.now(),
      meterReading:
          double.tryParse(_meterReadingController.text.trim()) ??
          _selectedMachine.hourMeterReading,
      category: _selectedCategory,
      problemDescription: _descriptionController.text.trim(),
      isResolved: false,
    );

    _repo.reportBreakdown(ticket);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'BREAKDOWN REPORTED: Ticket #$ticketNo logged. ${_selectedMachine.machineCode} marked UNAVAILABLE.',
        ),
        backgroundColor: AppPalette.danger,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.reportMachineBreakdown,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.mach044UrgentStoppageTicket,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 14),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppPalette.danger.withValues(alpha: 0.3),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppPalette.danger,
                    size: 24,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      MachineryStrings.reportingABreakdownImmediatelyFlagsTheMa,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AppPalette.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const AppSectionHeader(
              title: MachineryStrings.equipmentUnderStoppage,
              badge: MachineryStrings.machine,
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<MachineryAsset>(
              isExpanded: true,
              initialValue: _selectedMachine,
              decoration: InputDecoration(
                labelText: MachineryStrings.selectMachineLabel,
                prefixIcon: const Icon(Icons.precision_manufacturing_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: _repo.machinery.map((m) {
                return DropdownMenuItem(
                  value: m,
                  child: Text(
                    '${m.machineCode} - ${m.machineName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedMachine = val;
                    _meterReadingController.text = val.hourMeterReading
                        .toString();
                  });
                }
              },
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _reportedByController,
                    labelText: MachineryStrings.reportedBy,
                    hintText: MachineryStrings.yourName,
                    prefixIcon: Icons.badge_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    controller: _meterReadingController,
                    labelText: MachineryStrings.hourMeter,
                    hintText: MachineryStrings.eG28905,
                    prefixIcon: Icons.timer_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter meter reading'
                        : null,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            const AppSectionHeader(
              title: MachineryStrings.failureSymptomsCategory,
              badge: MachineryStrings.diagnostics,
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<BreakdownCategory>(
              isExpanded: true,
              initialValue: _selectedCategory,
              decoration: InputDecoration(
                labelText: MachineryStrings.affectedSystemCategory,
                prefixIcon: const Icon(Icons.build_circle_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: BreakdownCategory.values.map((c) {
                return DropdownMenuItem(
                  value: c,
                  child: Text(c.label, style: const TextStyle(fontSize: 13)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategory = val);
              },
            ),
            const SizedBox(height: 14),

            AppTextField(
              controller: _descriptionController,
              labelText: MachineryStrings.detailedFailureSymptomsObservations,
              hintText:
                  MachineryStrings.describeWhatOccurredEGSuddenHydraulicPress,
              maxLines: 4,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter breakdown details'
                  : null,
            ),

            const SizedBox(height: 24),

            AppButton(
              text: MachineryStrings.submitBreakdownTicket,
              icon: Icons.report_problem_rounded,
              color: AppPalette.danger,
              onPressed: _submit,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
