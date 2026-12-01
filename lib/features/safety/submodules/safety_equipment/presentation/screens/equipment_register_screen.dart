import 'package:sarjan_construction/features/safety/submodules/safety_equipment/presentation/constants/safety_equipment_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_equipment/domain/models/equipment_models.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_equipment/presentation/screens/equipment_documents_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_equipment/presentation/screens/equipment_inspection_screen.dart';

class EquipmentRegisterScreen extends StatefulWidget {
  const EquipmentRegisterScreen({super.key});

  @override
  State<EquipmentRegisterScreen> createState() => _EquipmentRegisterScreenState();
}

class _EquipmentRegisterScreenState extends State<EquipmentRegisterScreen> {
  final List<SafetyEquipmentItem> _equipment = [
    SafetyEquipmentItem(
      id: 'EQ-TC-01',
      name: 'Tower Crane 1 (50m Jib)',
      category: 'Tower Crane',
      serialNumber: 'POT-MC85-2021-998',
      site: 'Sarjan Heights Phase 2',
      contractor: 'Apex Heavy Machinery',
      operatorName: 'Sunil Rathod (Lic #DL-0982)',
      safetyStatus: 'Safe / Certified',
      certStatus: 'Valid',
      lastInspection: DateTime.now().subtract(const Duration(days: 4)),
      nextInspection: DateTime.now().add(const Duration(days: 3)),
    ),
    SafetyEquipmentItem(
      id: 'EQ-PH-02',
      name: 'Twin Cage Passenger & Material Hoist',
      category: 'Passenger Hoist',
      serialNumber: 'ALIMAK-SC45-882',
      site: 'Sarjan Heights Phase 2',
      contractor: 'Apex Buildtech Ltd',
      operatorName: 'Ramesh Yadav',
      safetyStatus: 'Inspection Due',
      certStatus: 'Valid',
      lastInspection: DateTime.now().subtract(const Duration(days: 7)),
      nextInspection: DateTime.now(),
    ),
    SafetyEquipmentItem(
      id: 'EQ-DG-01',
      name: 'Silent Diesel Generator 250kVA',
      category: 'Diesel Generator',
      serialNumber: 'KIRL-KG250-112',
      site: 'Commercial Block A',
      contractor: 'PowerGrid Solutions',
      operatorName: 'Manoj Kumar',
      safetyStatus: 'Safe / Certified',
      certStatus: 'Valid',
      lastInspection: DateTime.now().subtract(const Duration(days: 10)),
      nextInspection: DateTime.now().add(const Duration(days: 4)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.safetyEquipmentTitle),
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
                Icon(Icons.precision_manufacturing_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    SafetyEquipmentStrings.safety047EquipmentSafetyRegisterCalibrat,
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

          ..._equipment.map((item) => _buildEquipmentCard(item, theme)),
        ],
      ),
    );
  }

  Widget _buildEquipmentCard(SafetyEquipmentItem item, ThemeData theme) {
    final isSafe = item.safetyStatus.contains('Safe');
    final statusColor = isSafe ? AppPalette.success : AppPalette.warning;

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
                    item.name,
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
                    item.safetyStatus,
                    style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${item.category} â€¢ SN: ${item.serialNumber} â€¢ ${item.site}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.person_pin_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Operator: ${item.operatorName}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.event_available_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Next Due: ${item.nextInspection.toString().split(" ")[0]}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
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
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => EquipmentDocumentsScreen(equipment: item),
                        ),
                      );
                    },
                    icon: const Icon(Icons.description_outlined, size: 16),
                    label: const Text(SafetyEquipmentStrings.safety048Docs, style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => EquipmentInspectionScreen(equipment: item),
                        ),
                      );
                    },
                    icon: const Icon(Icons.checklist_rounded, size: 16),
                    label: const Text(SafetyEquipmentStrings.safety049Inspect, style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
