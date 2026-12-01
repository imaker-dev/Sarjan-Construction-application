import 'package:sarjan_construction/features/safety/submodules/safety_audits/presentation/constants/safety_audits_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_audits/domain/models/audit_models.dart';

class AuditFindingsScreen extends StatefulWidget {
  final SafetyAuditItem audit;

  const AuditFindingsScreen({
    super.key,
    required this.audit,
  });

  @override
  State<AuditFindingsScreen> createState() => _AuditFindingsScreenState();
}

class _AuditFindingsScreenState extends State<AuditFindingsScreen> {
  late List<AuditFindingItem> _findings;

  @override
  void initState() {
    super.initState();
    _findings = [
      AuditFindingItem(
        id: 'FND-01',
        auditId: widget.audit.id,
        description: SafetyAuditsStrings.basement1WalkwayPartiallyObstructedByExces,
        nonConformity: 'Housekeeping & Egress Standards Non-Compliance',
        severity: 'Medium',
        responsibleDepartment: 'Civil / Scaffolding Team',
        responsiblePerson: 'Sunil Rao (Site Engineer)',
        targetDate: DateTime.now().add(const Duration(days: 2)),
        verificationResult: 'Pending Verification',
      ),
      AuditFindingItem(
        id: 'FND-02',
        auditId: widget.audit.id,
        description: SafetyAuditsStrings.fireExtinguisherInBlockBGeneratorShedTagEx,
        nonConformity: 'Fire Prevention Equipment Inspection Protocol',
        severity: 'High',
        responsibleDepartment: 'Safety & Plant Department',
        responsiblePerson: 'Pooja Mehta (Safety Inspector)',
        targetDate: DateTime.now().add(const Duration(days: 1)),
        verificationResult: 'Verified Compliant',
        closureRemarks: 'Extinguisher replaced with certified 6kg ABC powder unit.',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyAuditsStrings.auditFindingsClosure),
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
                        SafetyAuditsStrings.safety057ActionableAuditFindings,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(widget.audit.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Audit: ${widget.audit.auditType}', style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Site: ${widget.audit.site} â€¢ Auditor: ${widget.audit.auditor}', style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          ..._findings.map((fnd) => _buildFindingCard(fnd, theme)),
        ],
      ),
    );
  }

  Widget _buildFindingCard(AuditFindingItem fnd, ThemeData theme) {
    final isVerified = fnd.verificationResult == 'Verified Compliant';
    final statusColor = isVerified ? AppPalette.success : AppPalette.warning;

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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${fnd.severity} Severity',
                    style: const TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold),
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
                    fnd.verificationResult,
                    style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(fnd.description, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 6),
            Text('Non-Conformity: ${fnd.nonConformity}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.person_pin_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Owner: ${fnd.responsiblePerson}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.alarm_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Target: ${fnd.targetDate.toString().split(" ")[0]}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            if (fnd.closureRemarks != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppPalette.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Closure Note: ${fnd.closureRemarks}', style: const TextStyle(fontSize: 12)),
              ),
            ],
            const SizedBox(height: 12),
            if (!isVerified)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        final idx = _findings.indexWhere((f) => f.id == fnd.id);
                        if (idx != -1) {
                          _findings[idx] = fnd.copyWith(
                            verificationResult: 'Verified Compliant',
                            closureRemarks: 'Verified cleared by Safety Officer Vikas Sharma',
                          );
                        }
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Finding ${fnd.id} verified compliant and closed!')),
                      );
                    },
                    icon: const Icon(Icons.verified_rounded, size: 16),
                    label: const Text(SafetyAuditsStrings.verifyCloseFinding),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
