import 'package:sarjan_construction/features/safety_audits/presentation/constants/safety_audits_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety_audits/domain/models/audit_models.dart';

class ConductAuditScreen extends StatefulWidget {
  const ConductAuditScreen({super.key});

  @override
  State<ConductAuditScreen> createState() => _ConductAuditScreenState();
}

class _ConductAuditScreenState extends State<ConductAuditScreen> {
  final _formKey = GlobalKey<FormState>();

  String _auditType = 'Quarterly Site Safety Compliance Audit';
  final _auditorCtrl = TextEditingController(text: SafetyAuditsStrings.vikasSharmaSafetyLead);
  final _scopeCtrl = TextEditingController(text: SafetyAuditsStrings.scaffoldingCranesElectricalDbsChemicalStor);
  final _nonConformityCtrl = TextEditingController();

  final Map<int, bool> _auditChecklist = {
    0: true,
    1: true,
    2: false,
    3: true,
    4: false,
  };

  final List<String> _checklistItems = [
    'Fall protection anchorages certified & harnesses 100% inspected',
    'Permit to Work (PTW) strictly active for all hot work and confined space',
    'Fire extinguishers tagged, pressure tested & unblocked within 30 days',
    'Labour induction certificates and digital cards active for all workers',
    'Emergency walkways, stairs & access routes cleared of debris & steel rebar',
  ];

  @override
  void dispose() {
    _auditorCtrl.dispose();
    _scopeCtrl.dispose();
    _nonConformityCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyAuditsStrings.conductSafetyAudit),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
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
                  Icon(Icons.edit_calendar_rounded, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      SafetyAuditsStrings.safety056LiveSiteAuditExecution,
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

            TextFormField(
              initialValue: _auditType,
              decoration: const InputDecoration(labelText: SafetyAuditsStrings.auditTitleType, prefixIcon: Icon(Icons.title_rounded)),
              onChanged: (v) => _auditType = v,
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _auditorCtrl,
              decoration: const InputDecoration(labelText: SafetyAuditsStrings.leadAuditorName, prefixIcon: Icon(Icons.person_outline_rounded)),
              validator: (v) => v == null || v.trim().isEmpty ? 'Auditor required' : null,
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _scopeCtrl,
              decoration: const InputDecoration(labelText: SafetyAuditsStrings.scopeTargetSiteAreas, prefixIcon: Icon(Icons.explore_outlined)),
              maxLines: 2,
            ),

            const SizedBox(height: 16),

            const Text(SafetyAuditsStrings.auditProtocolChecklistObservations, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),

            ...List.generate(_checklistItems.length, (idx) {
              final isCompliant = _auditChecklist[idx] ?? false;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: SwitchListTile(
                  title: Text(_checklistItems[idx], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  subtitle: Text(
                    isCompliant ? SafetyAuditsStrings.compliantConforming : SafetyAuditsStrings.nonConformityIdentifiedRequiresCapa,
                    style: TextStyle(fontSize: 11, color: isCompliant ? AppPalette.success : AppPalette.error),
                  ),
                  value: isCompliant,
                  onChanged: (val) {
                    setState(() => _auditChecklist[idx] = val);
                  },
                ),
              );
            }),

            const SizedBox(height: 12),

            TextFormField(
              controller: _nonConformityCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: SafetyAuditsStrings.observedNonConformitiesCorrectiveRequireme,
                hintText: SafetyAuditsStrings.describeDeviationsObservedDuringSiteWalk,
              ),
            ),

            const SizedBox(height: 24),

            AppButton(
              text: SafetyAuditsStrings.submitCompletedAuditReport,
              icon: Icons.check_circle_rounded,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  final failedCount = _auditChecklist.values.where((v) => !v).length;
                  final newAudit = SafetyAuditItem(
                    id: 'AUD-2026-00${DateTime.now().millisecondsSinceEpoch % 1000}',
                    auditType: _auditType,
                    site: 'Sarjan Heights Phase 2',
                    auditDate: DateTime.now(),
                    auditor: _auditorCtrl.text.trim(),
                    scope: _scopeCtrl.text.trim(),
                    auditStatus: AuditStatus.completed,
                    findingsCount: failedCount,
                    openActionsCount: failedCount,
                    isClosed: false,
                  );
                  Navigator.of(context).pop(newAudit);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
