import 'package:sarjan_construction/features/safety/submodules/safety_equipment/presentation/constants/safety_equipment_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_equipment/domain/models/equipment_models.dart';

class EquipmentDocumentsScreen extends StatelessWidget {
  final SafetyEquipmentItem equipment;

  const EquipmentDocumentsScreen({
    super.key,
    required this.equipment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final List<Map<String, String>> docs = [
      {
        'title': 'Third-Party Competent Person Stability Certificate (Form 11)',
        'number': 'CERT-3P-2025-998',
        'validity': 'Valid until 15-Dec-2026',
        'status': 'Verified Compliant',
      },
      {
        'title': 'Crane Wire Rope & Hook Non-Destructive Testing (NDT) Report',
        'number': 'NDT-ROP-8812',
        'validity': 'Valid until 10-Aug-2026',
        'status': 'Verified Compliant',
      },
      {
        'title': 'Designated Operator Heavy Vehicle Driving & Rigging License',
        'number': 'LIC-DL-0982-HMV',
        'validity': 'Valid until 22-Oct-2028',
        'status': 'Verified Compliant',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('${equipment.id} Documents'),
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
                Icon(Icons.folder_shared_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    SafetyEquipmentStrings.safety048MachineryCertificatesTestReport,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...docs.map((d) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: ListTile(
              leading: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
              title: Text(d['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: Text('${d['number']} â€¢ ${d['validity']}', style: const TextStyle(fontSize: 11)),
              trailing: const Icon(Icons.verified_rounded, color: AppPalette.success),
            ),
          )),
        ],
      ),
    );
  }
}
