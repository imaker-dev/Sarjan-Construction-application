import 'package:sarjan_construction/features/safety/submodules/contractor_safety/presentation/constants/contractor_safety_strings.dart';
import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/contractor_safety/domain/models/contractor_models.dart';

class ContractorPerformanceScreen extends StatelessWidget {
  final ContractorSafetyProfileItem contractor;

  const ContractorPerformanceScreen({
    super.key,
    required this.contractor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyStrings.safetyKpiPerformance),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          ContractorSafetyStrings.safety060ContractorSafetyScorecard,
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.speed_rounded, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  contractor.name,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${ContractorSafetyStrings.sitePrefix}${contractor.site} â€¢ ${ContractorSafetyStrings.overallIndexPrefix}${contractor.compliancePercentage}%',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _buildKpiTile(Icons.groups_rounded, ContractorSafetyStrings.activeDeployedWorkforce, '${contractor.workforceCount} ${ContractorSafetyStrings.workersSuffix}', theme),
          _buildKpiTile(Icons.school_rounded, ContractorSafetyStrings.safetyInductionCompletion, '${contractor.inductionRate}%', theme),
          _buildKpiTile(Icons.security_rounded, ContractorSafetyStrings.ppeComplianceAuditScore, '${contractor.ppeComplianceRate}%', theme),
          _buildKpiTile(Icons.assignment_turned_in_rounded, ContractorSafetyStrings.documentCompliance, '${contractor.documentComplianceCount} ${ContractorSafetyStrings.of8Verified}', theme),
          _buildKpiTile(Icons.report_problem_outlined, ContractorSafetyStrings.openSiteSafetyFindings, '${contractor.openFindings} ${ContractorSafetyStrings.itemsSuffix}', theme),
          _buildKpiTile(Icons.emergency_outlined, ContractorSafetyStrings.lostTimeIncidentsLti, '${contractor.incidentCount} ${ContractorSafetyStrings.recordedSuffix}', theme),
        ],
      ),
    );
  }

  Widget _buildKpiTile(IconData icon, String label, String value, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
            ),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
