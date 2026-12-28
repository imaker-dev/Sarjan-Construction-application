import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';

class EscalateHazardDialog extends StatefulWidget {
  final Hazard hazard;
  final ValueChanged<String> onEscalate;

  const EscalateHazardDialog({
    super.key,
    required this.hazard,
    required this.onEscalate,
  });

  @override
  State<EscalateHazardDialog> createState() => _EscalateHazardDialogState();
}

class _EscalateHazardDialogState extends State<EscalateHazardDialog> {
  final TextEditingController _reasonController = TextEditingController();
  String _selectedReasonPreset = 'Exceeded SLA / Imminent Severe Risk';

  final List<String> _presets = [
    'Exceeded SLA / Imminent Severe Risk',
    'Repeated Non-compliance by Subcontractor',
    'Engineering Solution Requires Management Budget Approval',
    'Site Wide Work Stoppage Enforcement Needed',
    'Dispute over Corrective Action Adequacy',
    'Other / Custom Reason',
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppPalette.danger.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: AppPalette.danger,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              SafetyHazardStrings.escalateHazard,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ticket: ${widget.hazard.id} • ${widget.hazard.title}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              SafetyHazardStrings.selectPrimaryEscalationReason,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedReasonPreset,
                  isExpanded: true,
                  items: _presets.map((p) {
                    return DropdownMenuItem<String>(
                      value: p,
                      child: Text(p, style: const TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedReasonPreset = val);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              SafetyHazardStrings.detailedJustificationNotes,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: SafetyHazardStrings
                    .provideContextForProjectInChargeAndSeniorS,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(SafetyStrings.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            final reasonText = _reasonController.text.trim().isNotEmpty
                ? '$_selectedReasonPreset: ${_reasonController.text.trim()}'
                : _selectedReasonPreset;
            widget.onEscalate(reasonText);
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppPalette.danger,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(SafetyStrings.escalateTicket),
        ),
      ],
    );
  }
}
