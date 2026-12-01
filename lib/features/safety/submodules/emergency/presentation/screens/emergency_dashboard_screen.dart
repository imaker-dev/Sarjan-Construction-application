import 'package:sarjan_construction/features/safety/submodules/emergency/presentation/constants/emergency_strings.dart';
import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/emergency/domain/models/emergency_models.dart';
import 'package:sarjan_construction/features/safety/submodules/emergency/presentation/screens/emergency_response_log_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_dashboard/presentation/widgets/emergency_alert_dialog.dart';

class EmergencyDashboardScreen extends StatefulWidget {
  const EmergencyDashboardScreen({super.key});

  @override
  State<EmergencyDashboardScreen> createState() => _EmergencyDashboardScreenState();
}

class _EmergencyDashboardScreenState extends State<EmergencyDashboardScreen> {
  final List<EmergencyAlertItem> _alerts = [
    EmergencyAlertItem(
      id: 'EMG-2026-001',
      alertType: 'Medical Emergency',
      site: 'Sarjan Heights Phase 2',
      location: 'Tower B - Floor 14 Scaffolding',
      reportedAt: DateTime.now().subtract(const Duration(minutes: 25)),
      reportedBy: 'Kishore Mali (Labour Supervisor)',
      contactNumber: '+91 98200 11223',
      severity: EmergencySeverity.critical,
      responseStatus: EmergencyResponseStatus.responding,
      assignedResponseOwner: 'Dr. A. Verma (Site Paramedic) & Vikas Sharma',
      description: EmergencyStrings.workerDizzinessAndMildHeatExhaustionDuring,
    ),
    EmergencyAlertItem(
      id: 'EMG-2026-002',
      alertType: 'Fire / Spark Hazard',
      site: 'Commercial Block A',
      location: 'Basement 1 Electrical Panel B',
      reportedAt: DateTime.now().subtract(const Duration(hours: 3)),
      reportedBy: 'Rajesh Sen (Electrical Contractor)',
      contactNumber: '+91 97100 44556',
      severity: EmergencySeverity.high,
      responseStatus: EmergencyResponseStatus.resolved,
      assignedResponseOwner: 'Site Fire Warden Team',
      description: EmergencyStrings.co2FireExtinguisherDeployedImmediatelyOnSp,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.emergencyCommandTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppPalette.error,
        foregroundColor: Colors.white,
        onPressed: () {
          showDialog<void>(
            context: context,
            builder: (_) => const EmergencyAlertDialog(
              projectName: 'Sarjan Heights Phase 2',
              siteName: 'Tower B - Floor 14',
            ),
          );
        },
        icon: const Icon(Icons.emergency_rounded),
        label: const Text(AppStrings.raiseSosAction),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppPalette.error,
                  AppPalette.error.withValues(alpha: 0.8),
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
                        child: Text(
                          AppStrings.emergencyCommandCode,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  EmergencyStrings.siteEmergencyIncidentManagement,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  EmergencyStrings.immediateDispatchAmbulanceContactFireWar,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: _buildQuickContact(Icons.local_hospital_rounded, EmergencyStrings.firstAid, EmergencyStrings.txt1089820000001, theme),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _buildQuickContact(Icons.fire_truck_rounded, EmergencyStrings.fireStation, EmergencyStrings.txt1019820000002, theme),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _buildQuickContact(Icons.local_police_rounded, EmergencyStrings.police, EmergencyStrings.txt1009820000003, theme),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            AppStrings.activeEmergencyIncidents,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          ..._alerts.map((alert) => _buildAlertCard(alert, theme)),
        ],
      ),
    );
  }

  Widget _buildQuickContact(IconData icon, String title, String phone, ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
          child: Icon(icon, size: 18, color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          phone,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildAlertCard(EmergencyAlertItem alert, ThemeData theme) {
    Color statusColor;
    String statusText;
    switch (alert.responseStatus) {
      case EmergencyResponseStatus.active:
        statusColor = AppPalette.error;
        statusText = 'Active / Unacknowledged';
        break;
      case EmergencyResponseStatus.acknowledged:
        statusColor = AppPalette.warning;
        statusText = 'Acknowledged';
        break;
      case EmergencyResponseStatus.responding:
        statusColor = Colors.orange;
        statusText = 'Response In-Progress';
        break;
      case EmergencyResponseStatus.resolved:
        statusColor = AppPalette.success;
        statusText = 'Resolved & Closed';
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
                    alert.alertType,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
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
                    style: theme.textTheme.labelSmall?.copyWith(color: statusColor, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${alert.site} â€¢ ${alert.location}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const Divider(height: 20),
            Text(alert.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.person_outline_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Reported By: ${alert.reportedBy}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.medical_services_outlined, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Owner: ${alert.assignedResponseOwner}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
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
                          builder: (_) => EmergencyResponseLogScreen(alert: alert),
                        ),
                      );
                    },
                    icon: const Icon(Icons.history_edu_rounded, size: 16),
                    label: const Text(EmergencyStrings.safety046Log, style: TextStyle(fontSize: 12)),
                  ),
                  if (alert.responseStatus != EmergencyResponseStatus.resolved)
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          final idx = _alerts.indexWhere((a) => a.id == alert.id);
                          if (idx != -1) {
                            _alerts[idx] = alert.copyWith(
                              responseStatus: EmergencyResponseStatus.resolved,
                            );
                          }
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Emergency Alert ${alert.id} marked RESOLVED.')),
                        );
                      },
                      child: const Text(SafetyStrings.closeAlert),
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
