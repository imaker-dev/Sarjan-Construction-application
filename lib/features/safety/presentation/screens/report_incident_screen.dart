import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_incident.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_bloc.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';

class ReportIncidentScreen extends StatefulWidget {
  const ReportIncidentScreen({super.key});

  @override
  State<ReportIncidentScreen> createState() => _ReportIncidentScreenState();
}

class _ReportIncidentScreenState extends State<ReportIncidentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _workAreaController = TextEditingController(text: SafetyStrings.towerBFloor12Slab);
  final _locationController = TextEditingController(text: SafetyStrings.gridB4ColumnJunction);
  final _personsController = TextEditingController();
  final _witnessesController = TextEditingController();
  final _immediateActionsController = TextEditingController();
  final _injuredCountController = TextEditingController(text: '1');

  IncidentType _selectedType = IncidentType.injury;
  IncidentSeverity _selectedSeverity = IncidentSeverity.high;
  bool _isInjuryInvolved = true;
  bool _emergencyServicesContacted = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _workAreaController.dispose();
    _locationController.dispose();
    _personsController.dispose();
    _witnessesController.dispose();
    _immediateActionsController.dispose();
    _injuredCountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final id = 'INC-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    final now = DateTime.now();
    final formattedTime = '${now.day.toString().padLeft(2, '0')} Nov ${now.year}, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final currentUser = context.read<AuthBloc>().state.user;
    final resolvedSiteId = currentUser?.resolveAttendanceAnchor().siteId ??
        currentUser?.assignments
            .where((a) => a.siteId != null && a.siteId!.isNotEmpty)
            .map((a) => a.siteId!)
            .firstOrNull;
    final reporterName = currentUser != null && currentUser.name.isNotEmpty
        ? currentUser.name
        : 'Authorized Site Personnel';
    final reporterRole = currentUser != null && currentUser.role.isNotEmpty
        ? currentUser.role
        : 'Safety Staff';
    final injuredCount = _isInjuryInvolved
        ? (int.tryParse(_injuredCountController.text.trim()) ?? 1)
        : 0;

    final incident = SafetyIncident(
      id: id,
      type: _selectedType,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      severity: _selectedSeverity,
      siteId: resolvedSiteId,
      site: currentUser?.primaryDepartment?.departmentName ?? 'Sarjan Sky Tower',
      workArea: _workAreaController.text.trim(),
      exactLocation: _locationController.text.trim(),
      dateTime: formattedTime,
      occurredAt: now.toUtc(),
      reportedBy: reporterName,
      reportedByRole: reporterRole,
      isInjuryInvolved: _isInjuryInvolved,
      injuredCount: injuredCount,
      personsInvolved: _personsController.text.trim().isNotEmpty
          ? [_personsController.text.trim()]
          : ['Prakash Rao (Bar Bender - LAB-0004)'],
      witnesses: _witnessesController.text.trim().isNotEmpty
          ? [_witnessesController.text.trim()]
          : [],
      immediateActionsTaken: _immediateActionsController.text.trim(),
      emergencyServicesContacted: _emergencyServicesContacted,
      evidenceAttachments: const ['incident_evidence_01.jpg'],
      investigationStatus: InvestigationStatus.pending,
      closureStatus: IncidentClosureStatus.open,
      auditTrail: [
        'Reported on $formattedTime by $reporterName ($reporterRole)',
      ],
    );

    context.read<SafetyOperationsBloc>().add(ReportIncidentEvent(incident));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Incident $id logged and safety alert dispatched'),
        backgroundColor: AppPalette.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.reportIncidentTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              '${AppStrings.screenIdSafety029} • Emergency & Incident Reporting',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(SizeUtil.getDynamicSpacing(context, 16)),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWarningBanner(theme),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                _buildSectionTitle(theme, SafetyStrings.incidentClassificationSeverity),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                _buildTypeSelector(theme, isDark),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                _buildSeveritySelector(theme),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
                _buildSectionTitle(theme, SafetyStrings.incidentDetails),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: SafetyStrings.incidentHeadlineTitle,
                    hintText: SafetyStrings.eGScaffoldingClampDroppedNearWalkway,
                    prefixIcon: const Icon(Icons.title_rounded),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter headline' : null,
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: SafetyStrings.incidentDescriptionSequenceOfEvents,
                    hintText: SafetyStrings.describeExactlyWhatTranspiredSequenceAndIm,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Icon(Icons.description_outlined),
                    ),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter description' : null,
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
                _buildSectionTitle(theme, SafetyStrings.siteLocationPersonsInvolved),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _workAreaController,
                        decoration: InputDecoration(
                          labelText: SafetyStrings.workArea,
                          filled: true,
                          fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _locationController,
                        decoration: InputDecoration(
                          labelText: SafetyStrings.exactLocation,
                          filled: true,
                          fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(SafetyStrings.incidentInjuryTitle),
                  subtitle: const Text(SafetyStrings.incidentInjurySubtitle),
                  value: _isInjuryInvolved,
                  activeThumbColor: AppPalette.danger,
                  onChanged: (val) {
                    setState(() {
                      _isInjuryInvolved = val;
                    });
                  },
                ),
                if (_isInjuryInvolved) ...[
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 10)),
                  TextFormField(
                    controller: _personsController,
                    decoration: InputDecoration(
                      labelText: SafetyStrings.injuredPersonNameWorkerId,
                      hintText: SafetyStrings.eGPrakashRaoLab0004,
                      prefixIcon: const Icon(Icons.personal_injury_outlined),
                      filled: true,
                      fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                TextFormField(
                  controller: _immediateActionsController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: SafetyStrings.immediateActionsTakenOnSite,
                    hintText: SafetyStrings.eGFirstAidAdministeredAreaBarricadedEquipm,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: Icon(Icons.flash_on_rounded),
                    ),
                    filled: true,
                    fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 14)),
                if (_isInjuryInvolved) ...[
                  TextFormField(
                    controller: _injuredCountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: SafetyStrings.injuredCountLabel,
                      prefixIcon: const Icon(Icons.personal_injury_outlined),
                      filled: true,
                      fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 12)),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(SafetyStrings.emergencyServicesTitle),
                  subtitle: const Text(SafetyStrings.emergencyServicesSubtitle),
                  value: _emergencyServicesContacted,
                  activeThumbColor: AppPalette.danger,
                  onChanged: (val) {
                    setState(() {
                      _emergencyServicesContacted = val;
                    });
                  },
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 30)),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppPalette.danger,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _submit,
                    icon: const Icon(Icons.report_problem_rounded),
                    label: const Text(
                      SafetyStrings.dispatchSubmitIncidentReport,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                SizedBox(height: SizeUtil.getDynamicSpacing(context, 20)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWarningBanner(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppPalette.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.emergency_rounded, color: AppPalette.danger, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              SafetyStrings.forActiveCriticalDangerEnsurePhysicalEme,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppPalette.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String text) {
    return Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTypeSelector(ThemeData theme, bool isDark) {
    return DropdownButtonFormField<IncidentType>(
      initialValue: _selectedType,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: SafetyStrings.incidentCategory,
        prefixIcon: Icon(_selectedType.icon, color: _selectedType.color),
        filled: true,
        fillColor: isDark ? AppPalette.darkBackground : AppPalette.grey100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: IncidentType.values.map((t) {
        return DropdownMenuItem(
          value: t,
          child: Row(
            children: [
              Icon(t.icon, color: t.color, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(t.label, overflow: TextOverflow.ellipsis)),
            ],
          ),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _selectedType = val;
            if (val == IncidentType.nearMiss || val == IncidentType.propertyDamage) {
              _isInjuryInvolved = false;
            }
          });
        }
      },
    );
  }

  Widget _buildSeveritySelector(ThemeData theme) {
    return Row(
      children: IncidentSeverity.values.map((sev) {
        final isSelected = _selectedSeverity == sev;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(
                sev.label.split('/')[0].trim(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : sev.color,
                ),
              ),
              selected: isSelected,
              selectedColor: sev.color,
              backgroundColor: sev.color.withValues(alpha: 0.1),
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedSeverity = sev;
                  });
                }
              },
            ),
          ),
        );
      }).toList(),
    );
  }
}
