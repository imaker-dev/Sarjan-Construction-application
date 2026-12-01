import 'package:sarjan_construction/features/safety/submodules/safety_equipment/presentation/constants/safety_equipment_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_equipment/domain/models/equipment_models.dart';

class EquipmentInspectionScreen extends StatefulWidget {
  final SafetyEquipmentItem equipment;

  const EquipmentInspectionScreen({
    super.key,
    required this.equipment,
  });

  @override
  State<EquipmentInspectionScreen> createState() => _EquipmentInspectionScreenState();
}

class _EquipmentInspectionScreenState extends State<EquipmentInspectionScreen> {
  final Map<int, bool> _inspectionItems = {
    0: true,
    1: true,
    2: true,
    3: true,
    4: true,
  };

  final List<String> _items = [
    'Emergency Stop Pushbutton & Cabin Interlock Functional',
    'Upper & Lower Hoist Limit Switches, Anti-Two-Block Sensor',
    'Main Hoisting Wire Rope Integrity & Sheave Alignment',
    'Hydraulic Braking System & Counterweight Anchor Bolts',
    'Operator Cabin First Aid Kit & Tested 2kg CO2 Extinguisher',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyEquipmentStrings.weeklyEquipmentInspection),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        SafetyEquipmentStrings.safety049WeeklyMachineryInspection,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(widget.equipment.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(widget.equipment.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text('Operator: ${widget.equipment.operatorName} â€¢ Serial: ${widget.equipment.serialNumber}', style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(SafetyEquipmentStrings.preOperationalInspectionChecklist, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          ...List.generate(_items.length, (idx) {
            final isPass = _inspectionItems[idx] ?? false;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: SwitchListTile(
                title: Text(_items[idx], style: const TextStyle(fontSize: 13)),
                subtitle: Text(
                  isPass ? SafetyEquipmentStrings.conditionPass : SafetyEquipmentStrings.conditionDefectDetected,
                  style: TextStyle(fontSize: 11, color: isPass ? AppPalette.success : AppPalette.danger),
                ),
                value: isPass,
                onChanged: (val) => setState(() => _inspectionItems[idx] = val),
              ),
            );
          }),
          const SizedBox(height: 20),
          AppButton(
            text: SafetyEquipmentStrings.submitWeeklyInspectionResult,
            icon: Icons.check_circle_rounded,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(SafetyEquipmentStrings.weeklyEquipmentInspectionLogRecordedSafe)),
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
