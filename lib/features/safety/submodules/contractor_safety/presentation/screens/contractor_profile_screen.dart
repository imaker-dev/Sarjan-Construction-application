import 'package:sarjan_construction/features/safety/submodules/contractor_safety/presentation/constants/contractor_safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/contractor_safety/domain/models/contractor_models.dart';
import 'package:sarjan_construction/features/safety/submodules/contractor_safety/presentation/screens/contractor_documents_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/contractor_safety/presentation/screens/contractor_performance_screen.dart';

class ContractorProfileScreen extends StatefulWidget {
  const ContractorProfileScreen({super.key});

  @override
  State<ContractorProfileScreen> createState() => _ContractorProfileScreenState();
}

class _ContractorProfileScreenState extends State<ContractorProfileScreen> {
  final List<ContractorSafetyProfileItem> _contractors = [
    const ContractorSafetyProfileItem(
      id: 'CON-001',
      name: 'Apex Buildtech Ltd',
      contactPerson: 'Mahesh Solanki (Project Lead)',
      contactPhone: '+91 98201 22334',
      site: 'Sarjan Heights Phase 2',
      responsiblePI: 'Er. Rajesh K. (Project In-Charge)',
      workforceCount: 142,
      compliancePercentage: 96.0,
      documentComplianceCount: 8,
      openFindings: 1,
      incidentCount: 0,
      inductionRate: 98.5,
      ppeComplianceRate: 97.0,
    ),
    const ContractorSafetyProfileItem(
      id: 'CON-002',
      name: 'SteelCore Contractors',
      contactPerson: 'Devendra Patel (Safety Supervisor)',
      contactPhone: '+91 98202 33445',
      site: 'Sarjan Heights Phase 2',
      responsiblePI: 'Er. Rajesh K. (Project In-Charge)',
      workforceCount: 68,
      compliancePercentage: 88.0,
      documentComplianceCount: 6,
      openFindings: 3,
      incidentCount: 1,
      inductionRate: 91.0,
      ppeComplianceRate: 86.5,
    ),
    const ContractorSafetyProfileItem(
      id: 'CON-003',
      name: 'PowerGrid Solutions',
      contactPerson: 'Karan Dave (MEP Head)',
      contactPhone: '+91 98203 44556',
      site: 'Commercial Block A',
      responsiblePI: 'Er. Sanjay Mehta (Project In-Charge)',
      workforceCount: 35,
      compliancePercentage: 93.0,
      documentComplianceCount: 7,
      openFindings: 0,
      incidentCount: 0,
      inductionRate: 95.0,
      ppeComplianceRate: 94.0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.contractorSafetyTitle),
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
                Icon(Icons.handshake_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ContractorSafetyStrings.safety058ContractorComplianceSafetyProfi,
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

          ..._contractors.map((con) => _buildContractorCard(con, theme)),
        ],
      ),
    );
  }

  Widget _buildContractorCard(ContractorSafetyProfileItem con, ThemeData theme) {
    final isGood = con.compliancePercentage >= 90;
    final scoreColor = isGood ? AppPalette.success : AppPalette.warning;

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
                    con.name,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: scoreColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: scoreColor),
                  ),
                  child: Text(
                    '${con.compliancePercentage}${ContractorSafetyStrings.percentCompliance}',
                    style: theme.textTheme.labelSmall?.copyWith(color: scoreColor, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${con.site} â€¢ ${ContractorSafetyStrings.responsiblePiPrefix}${con.responsiblePI}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.people_alt_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Text('${ContractorSafetyStrings.activeWorkforcePrefix}${con.workforceCount}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const Spacer(),
                const Icon(Icons.warning_amber_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Text('${con.openFindings} ${ContractorSafetyStrings.openFindingsSuffix}', style: const TextStyle(fontSize: 12, color: Colors.red)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${con.contactPerson} (${con.contactPhone})',
                    style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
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
                          builder: (_) => ContractorDocumentsScreen(contractor: con),
                        ),
                      );
                    },
                    icon: const Icon(Icons.folder_shared_rounded, size: 16),
                    label: const Text(ContractorSafetyStrings.safety059Docs, style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ContractorPerformanceScreen(contractor: con),
                        ),
                      );
                    },
                    icon: const Icon(Icons.analytics_rounded, size: 16),
                    label: const Text(ContractorSafetyStrings.safety060Kpi, style: TextStyle(fontSize: 12)),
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
