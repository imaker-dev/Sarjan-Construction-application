import 'package:sarjan_construction/features/safety/submodules/safety_audits/presentation/constants/safety_audits_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_audits/domain/models/audit_models.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_audits/presentation/screens/audit_findings_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_audits/presentation/screens/conduct_audit_screen.dart';

class AuditRegisterScreen extends StatefulWidget {
  const AuditRegisterScreen({super.key});

  @override
  State<AuditRegisterScreen> createState() => _AuditRegisterScreenState();
}

class _AuditRegisterScreenState extends State<AuditRegisterScreen> {
  final List<SafetyAuditItem> _audits = [
    SafetyAuditItem(
      id: 'AUD-2026-001',
      auditType: 'Comprehensive Monthly Safety Audit',
      site: 'Sarjan Heights Phase 2',
      auditDate: DateTime.now().subtract(const Duration(days: 4)),
      auditor: 'Rajendra Joshi (Corporate Safety Lead)',
      scope: 'Entire Site: Scaffolding, Electrical, PPE compliance and Fire prevention',
      auditStatus: AuditStatus.completed,
      findingsCount: 4,
      openActionsCount: 2,
      isClosed: false,
    ),
    SafetyAuditItem(
      id: 'AUD-2026-002',
      auditType: 'Contractor Safety Compliance Audit',
      site: 'Commercial Block A',
      auditDate: DateTime.now().add(const Duration(days: 3)),
      auditor: 'Anil Desai (Senior Safety Officer)',
      scope: 'SteelCore Contractors & PowerGrid Solutions workforce documents',
      auditStatus: AuditStatus.scheduled,
      findingsCount: 0,
      openActionsCount: 0,
      isClosed: false,
    ),
    SafetyAuditItem(
      id: 'AUD-2025-012',
      auditType: 'External Regulatory ISO 45001 Audit',
      site: 'Sarjan Heights Phase 2',
      auditDate: DateTime.now().subtract(const Duration(days: 60)),
      auditor: 'Bureau Veritas Inspector',
      scope: 'OH&S Management System, Site risk registers and induction compliance',
      auditStatus: AuditStatus.closed,
      findingsCount: 6,
      openActionsCount: 0,
      isClosed: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.safetyAuditsTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<dynamic>(builder: (_) => const ConductAuditScreen()),
          ).then((newAudit) {
            if (newAudit is SafetyAuditItem) {
              setState(() => _audits.insert(0, newAudit));
            }
          });
        },
        icon: const Icon(Icons.add_task_rounded),
        label: const Text(AppStrings.conductSafetyAudit),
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
                Icon(Icons.fact_check_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    SafetyAuditsStrings.safety055SafetyAuditsFindingsComplianceR,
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

          ..._audits.map((audit) => _buildAuditCard(audit, theme)),
        ],
      ),
    );
  }

  Widget _buildAuditCard(SafetyAuditItem audit, ThemeData theme) {
    Color statusColor;
    String statusText;
    switch (audit.auditStatus) {
      case AuditStatus.completed:
        statusColor = audit.openActionsCount > 0 ? AppPalette.warning : AppPalette.success;
        statusText = audit.openActionsCount > 0 ? 'Findings Open (${audit.openActionsCount})' : 'Completed';
        break;
      case AuditStatus.scheduled:
        statusColor = theme.colorScheme.primary;
        statusText = 'Scheduled';
        break;
      case AuditStatus.inProgress:
        statusColor = Colors.orange;
        statusText = 'In Progress';
        break;
      case AuditStatus.closed:
        statusColor = Colors.grey;
        statusText = 'Closed';
        break;
    }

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
                    audit.auditType,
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
                    statusText,
                    style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${audit.site} â€¢ ${audit.id}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
            ),
            const Divider(height: 20),
            Text(
              'Scope: ${audit.scope}',
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_pin_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Auditor: ${audit.auditor}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.report_problem_outlined, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Text('${audit.findingsCount} Findings', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AuditFindingsScreen(audit: audit),
                      ),
                    );
                  },
                  icon: const Icon(Icons.playlist_add_check_rounded, size: 16),
                  label: const Text(SafetyAuditsStrings.safety057Findings, style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
