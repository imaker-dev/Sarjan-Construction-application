import 'package:sarjan_construction/features/safety/submodules/emergency/presentation/constants/emergency_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety/submodules/emergency/domain/models/emergency_models.dart';

class EmergencyResponseLogScreen extends StatefulWidget {
  final EmergencyAlertItem alert;

  const EmergencyResponseLogScreen({
    super.key,
    required this.alert,
  });

  @override
  State<EmergencyResponseLogScreen> createState() => _EmergencyResponseLogScreenState();
}

class _EmergencyResponseLogScreenState extends State<EmergencyResponseLogScreen> {
  final _actionsCtrl = TextEditingController(text: EmergencyStrings.paramedicAdministeredRehydrationSaltsMonit);
  final _assistanceCtrl = TextEditingController(text: EmergencyStrings.siteAmbulanceStandbyNoHospitalTransferNeed);
  final _notesCtrl = TextEditingController(text: EmergencyStrings.patientRestingInAirConditionedMedicalRoomF);

  @override
  void dispose() {
    _actionsCtrl.dispose();
    _assistanceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(EmergencyStrings.emergencyResponseLog),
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
                        EmergencyStrings.safety046ResponseAuditLog,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(widget.alert.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Incident: ${widget.alert.alertType} (${widget.alert.location})', style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Acknowledged by: ${widget.alert.assignedResponseOwner}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _actionsCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: EmergencyStrings.emergencyActionsTaken,
              hintText: EmergencyStrings.detailMedicalCareEvacuationPowerIsolation,
            ),
          ),

          const SizedBox(height: 12),

          TextFormField(
            controller: _assistanceCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: EmergencyStrings.txtExternalAssistanceRequiredDispatched,
              hintText: EmergencyStrings.fireBrigade108AmbulanceLocalHospital,
            ),
          ),

          const SizedBox(height: 12),

          TextFormField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: EmergencyStrings.resolutionClearanceNotes,
              hintText: EmergencyStrings.conditionOfInjuredSiteClearancePiSignoff,
            ),
          ),

          const SizedBox(height: 24),

          AppButton(
            text: EmergencyStrings.saveResponseLog,
            icon: Icons.save_rounded,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(EmergencyStrings.emergencyResponseLogUpdatedSuccessfully)),
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
