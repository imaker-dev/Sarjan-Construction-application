import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class DailyInspectionScreen extends StatefulWidget {
  final MachineryAsset? preselectedMachine;

  const DailyInspectionScreen({super.key, this.preselectedMachine});

  @override
  State<DailyInspectionScreen> createState() => _DailyInspectionScreenState();
}

class _DailyInspectionScreenState extends State<DailyInspectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final MachineryRepository _repo = MachineryRepository();

  late MachineryAsset _selectedMachine;
  final _inspectorController = TextEditingController(
    text: MachineryStrings.pankajDesaiSupervisor,
  );
  final _operatorController = TextEditingController(
    text: MachineryStrings.vikramYadavOperator,
  );
  final _hourMeterController = TextEditingController();
  final _remarksController = TextEditingController();

  final Map<String, bool> _checklistState = {
    'Engine oil & coolant levels': true,
    'Hydraulic oil tank level & zero leakage': true,
    'Engine fan belts & radiator hoses': true,
    'Headlights, worklamps & battery terminals': true,
    'Horn, indicators & reverse audible travel alarm': true,
    'Emergency Engine Stop functional': true,
    'Track tension / tyre condition & wheel nuts': true,
    'Cabin seatbelt & valid fire extinguisher': true,
    'Boom, bucket & hydraulic cylinders free from structural cracks': true,
  };

  @override
  void initState() {
    super.initState();
    _selectedMachine = widget.preselectedMachine ?? _repo.machinery.first;
    _hourMeterController.text = _selectedMachine.hourMeterReading.toString();
  }

  @override
  void dispose() {
    _inspectorController.dispose();
    _operatorController.dispose();
    _hourMeterController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final failedItems = _checklistState.entries
        .where((e) => !e.value)
        .map((e) => e.key)
        .toList();
    final hasFailed = failedItems.isNotEmpty;

    final inspection = MachineInspectionRecord(
      id: 'INSP-${DateTime.now().millisecondsSinceEpoch % 10000}',
      machineId: _selectedMachine.id,
      machineName: _selectedMachine.machineName,
      inspectorName: _inspectorController.text.trim(),
      operatorName: _operatorController.text.trim(),
      inspectionDateTime: DateTime.now(),
      hourMeter:
          double.tryParse(_hourMeterController.text.trim()) ??
          _selectedMachine.hourMeterReading,
      overallCondition: hasFailed
          ? MachineryCondition.damaged
          : MachineryCondition.good,
      result: hasFailed ? InspectionResult.failed : InspectionResult.good,
      passedItems: _checklistState.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList(),
      failedItems: failedItems,
      remarks: _remarksController.text.trim().isEmpty
          ? (hasFailed
                ? MachineryStrings.defectsDetectedDuringPreOpInspection
                : MachineryStrings.allPreOperationalSafetyChecksPassed)
          : _remarksController.text.trim(),
      requiresSafetyLockout: hasFailed,
    );

    _repo.logInspection(inspection);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          hasFailed
              ? 'SAFETY LOCKOUT APPLIED: Machine ${_selectedMachine.machineCode} blocked!'
              : 'Pre-op Inspection verified for ${_selectedMachine.machineCode}!',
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

    final failedCount = _checklistState.values.where((v) => !v).length;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.dailyInspectionTitle,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.dailyInspectionSubtitle,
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
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? Colors.white12
                      : Colors.grey.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    MachineryStrings.selectMachineForInspection,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<MachineryAsset>(
                    isExpanded: true,
                    initialValue: _selectedMachine,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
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
                      if (val != null) {
                        setState(() {
                          _selectedMachine = val;
                          _hourMeterController.text = val.hourMeterReading
                              .toString();
                        });
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const AppSectionHeader(
              title: MachineryStrings.inspectorMeterVerification,
              badge: MachineryStrings.verification,
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _inspectorController,
                    labelText: MachineryStrings.inspectorName,
                    hintText: MachineryStrings.supervisorInspector,
                    prefixIcon: Icons.badge_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    controller: _operatorController,
                    labelText: MachineryStrings.txtOperatorOnSite,
                    hintText: MachineryStrings.txtOperatorName1,
                    prefixIcon: Icons.person_outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            AppTextField(
              controller: _hourMeterController,
              labelText: MachineryStrings.currentHourMeterReading,
              hintText: MachineryStrings.eG14805,
              prefixIcon: Icons.timer_outlined,
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter meter reading'
                  : null,
            ),

            const SizedBox(height: 18),
            AppSectionHeader(
              title: MachineryStrings.preOpChecklistTitle,
              badge: MachineryStrings.standardProtocol,
              trailing: failedCount > 0
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.danger.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$failedCount Defect(s) flagged',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppPalette.danger,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 10),

            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? Colors.white12
                      : Colors.grey.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: _checklistState.keys.map((item) {
                  final isGood = _checklistState[item]!;
                  return CheckboxListTile(
                    title: Text(
                      item,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isGood
                            ? theme.colorScheme.onSurface
                            : AppPalette.danger,
                      ),
                    ),
                    subtitle: Text(
                      isGood
                          ? MachineryStrings.satisfactorySafe
                          : MachineryStrings.defectDetectedUnsafe,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isGood ? AppPalette.success : AppPalette.danger,
                      ),
                    ),
                    value: isGood,
                    activeColor: AppPalette.success,
                    checkColor: Colors.white,
                    secondary: Icon(
                      isGood
                          ? Icons.check_circle_outline
                          : Icons.cancel_outlined,
                      color: isGood ? AppPalette.success : AppPalette.danger,
                    ),
                    onChanged: (val) {
                      setState(() {
                        _checklistState[item] = val ?? false;
                      });
                    },
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),
            AppTextField(
              controller: _remarksController,
              labelText: MachineryStrings.inspectorRemarksCorrectiveDirectives,
              hintText:
                  MachineryStrings.enterAnyObservedLeaksLooseFittingsOrCommen,
              maxLines: 2,
            ),

            if (failedCount > 0) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppPalette.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppPalette.danger.withValues(alpha: 0.4),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.lock_person_rounded,
                      color: AppPalette.danger,
                      size: 24,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        MachineryStrings
                            .warningSubmittingWithFailedItemsWillAuto,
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
            ],

            const SizedBox(height: 24),

            AppButton(
              text: failedCount > 0
                  ? MachineryStrings.submitLockoutMachine
                  : MachineryStrings.certifyPassPreOpInspection,
              icon: failedCount > 0
                  ? Icons.lock_rounded
                  : Icons.verified_user_rounded,
              color: failedCount > 0 ? AppPalette.danger : null,
              onPressed: _submit,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
