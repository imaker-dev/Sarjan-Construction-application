import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';

class PpeInspectionScreen extends StatefulWidget {
  const PpeInspectionScreen({super.key});

  @override
  State<PpeInspectionScreen> createState() => _PpeInspectionScreenState();
}

class _PpeInspectionScreenState extends State<PpeInspectionScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedPpeItem = 'Safety Helmet (Hard Hat)';
  final _labourIdController = TextEditingController(text: SafetyStrings.lab0982);
  final _inspectorController = TextEditingController(text: SafetyStrings.vikasSharmaSafetyOfficer);
  String _condition = 'Good';
  bool _damageDetected = false;
  bool _isExpired = false;
  String _requiredAction = 'Pass / Keep in Service';
  final _remarksController = TextEditingController();

  final List<String> _ppeItems = [
    'Safety Helmet (Hard Hat)',
    'Full Body Safety Harness',
    'Reflective High-Vis Vest',
    'Steel Toe Safety Shoes',
    'Impact-resistant Goggles',
    'Cut-resistant Gloves',
    'Ear Defenders / Plugs',
    'Dust Mask / Respirator',
  ];

  final List<String> _conditionOptions = ['Good', 'Minor Wear', 'Damaged / Degraded', 'Expired / Unsafe'];
  final List<String> _actionOptions = [
    'Pass / Keep in Service',
    'Mark Defective',
    'Remove from Service Immediately',
    'Request Store Replacement',
    'Create Corrective Action (CAPA)',
  ];

  @override
  void dispose() {
    _labourIdController.dispose();
    _inspectorController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.ppeInspectionTitle),
      ),
      body: Form(
        key: _formKey,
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
                  Icon(Icons.verified_user_rounded, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      SafetyStrings.safety022PersonalProtectiveEquipmentInsp,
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

            DropdownButtonFormField<String>(
              initialValue: _selectedPpeItem,
              decoration: const InputDecoration(
                labelText: SafetyStrings.ppeItemCategory,
                prefixIcon: Icon(Icons.shield_outlined),
              ),
              items: _ppeItems.map((item) {
                return DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 13)));
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedPpeItem = val);
              },
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _labourIdController,
              decoration: const InputDecoration(
                labelText: SafetyStrings.assignedWorkerLabourId,
                hintText: SafetyStrings.eGLab0982,
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Labour ID required' : null,
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _inspectorController,
              decoration: const InputDecoration(
                labelText: SafetyStrings.inspectorName,
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _condition,
              decoration: const InputDecoration(
                labelText: SafetyStrings.observedPhysicalCondition,
                prefixIcon: Icon(Icons.health_and_safety_outlined),
              ),
              items: _conditionOptions.map((c) {
                return DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13)));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _condition = val;
                    if (val == 'Damaged / Degraded' || val == 'Expired / Unsafe') {
                      _damageDetected = true;
                      _requiredAction = 'Remove from Service Immediately';
                    } else {
                      _damageDetected = false;
                      _requiredAction = 'Pass / Keep in Service';
                    }
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            SwitchListTile(
              title: const Text(SafetyStrings.ppeCheckDefectCrackTear, style: TextStyle(fontSize: 14)),
              subtitle: const Text(SafetyStrings.ppeCheckDefectSubtitle, style: TextStyle(fontSize: 12)),
              value: _damageDetected,
              onChanged: (val) => setState(() => _damageDetected = val),
            ),

            SwitchListTile(
              title: const Text(SafetyStrings.ppeCheckExpiryExceeded, style: TextStyle(fontSize: 14)),
              subtitle: const Text(SafetyStrings.ppeCheckExpirySubtitle, style: TextStyle(fontSize: 12)),
              value: _isExpired,
              onChanged: (val) => setState(() => _isExpired = val),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: _requiredAction,
              decoration: const InputDecoration(
                labelText: SafetyStrings.inspectorDecisionRequiredAction,
                prefixIcon: Icon(Icons.rule_rounded),
              ),
              items: _actionOptions.map((act) {
                return DropdownMenuItem(value: act, child: Text(act, style: const TextStyle(fontSize: 13)));
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _requiredAction = val);
              },
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _remarksController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: SafetyStrings.inspectionNotesFindingsEvidence,
                hintText: SafetyStrings.describePhysicalDefectsShellIntegrityHarne,
              ),
            ),

            const SizedBox(height: 24),

            AppButton(
              text: SafetyStrings.submitPpeInspectionLog,
              icon: Icons.check_circle_outline_rounded,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'PPE Inspection recorded: $_selectedPpeItem for ${_labourIdController.text} -> Result: $_requiredAction',
                      ),
                      backgroundColor: _damageDetected ? AppPalette.error : AppPalette.success,
                    ),
                  );
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
