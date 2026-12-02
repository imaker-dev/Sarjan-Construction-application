import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/digital_labour_card_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/labour_re_onboarding_screen.dart';

class LabourDetailsScreen extends StatefulWidget {
  final Labour labour;

  const LabourDetailsScreen({
    super.key,
    required this.labour,
  });

  @override
  State<LabourDetailsScreen> createState() => _LabourDetailsScreenState();
}

class _LabourDetailsScreenState extends State<LabourDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showDeactivateDialog(BuildContext context) {
    final reasonController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(WorkforceStrings.deactivateLabourCard),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to block access for ${widget.labour.name} (${widget.labour.id})?',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: WorkforceStrings.reasonForDeactivation,
                hintText: WorkforceStrings.eGDisciplinaryContractEndedSafetyViolation,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(WorkforceStrings.btnCancelDeactivate),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppPalette.danger),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<WorkforceBloc>().add(
                    DeactivateLabourEvent(
                      labourId: widget.labour.id,
                      reason: reasonController.text.trim().isEmpty
                          ? 'Site policy decision'
                          : reasonController.text.trim(),
                    ),
                  );
              Navigator.pop(context);
            },
            child: const Text(WorkforceStrings.btnConfirmDeactivate),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final labour = widget.labour;

    return Scaffold(
      appBar: AppBar(
        title: Text(labour.name),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.badge_rounded),
            tooltip: WorkforceStrings.digitalLabourCard,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => DigitalLabourCardScreen(labour: labour),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (val) {
              if (val == 'card') {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => DigitalLabourCardScreen(labour: labour),
                  ),
                );
              } else if (val == 'reonboard') {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => LabourReonboardingScreen(labour: labour),
                  ),
                );
              } else if (val == 'deactivate') {
                _showDeactivateDialog(context);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'card',
                child: Row(
                  children: [
                    Icon(Icons.badge_outlined, size: 18),
                    SizedBox(width: 8),
                    Text(WorkforceStrings.viewLabourCard),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'reonboard',
                child: Row(
                  children: [
                    Icon(Icons.replay_rounded, size: 18),
                    SizedBox(width: 8),
                    Text(WorkforceStrings.reOnboardWorker),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'deactivate',
                child: Row(
                  children: [
                    Icon(Icons.block_rounded, color: AppPalette.danger, size: 18),
                    SizedBox(width: 8),
                    Text(WorkforceStrings.deactivateCard,
                        style: TextStyle(color: AppPalette.danger)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [

            Container(
              padding: const EdgeInsets.all(16),
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      labour.name[0],
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              labour.id,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: labour.cardStatus == LabourCardStatus.active
                                    ? AppPalette.success.withValues(alpha: 0.12)
                                    : AppPalette.danger.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                labour.cardStatus.label.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color:
                                      labour.cardStatus == LabourCardStatus.active
                                          ? AppPalette.success
                                          : AppPalette.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          labour.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${labour.skillCategory} • ${labour.contractor}',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor:
                  theme.colorScheme.onSurface.withValues(alpha: 0.6),
              indicatorColor: theme.colorScheme.primary,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: const [
                Tab(text: WorkforceStrings.overview),
                Tab(text: WorkforceStrings.personal),
                Tab(text: WorkforceStrings.employment),
                Tab(text: WorkforceStrings.attendance),
                Tab(text: WorkforceStrings.safetyPpe),
              ],
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(theme, labour),
                  _buildPersonalTab(theme, labour),
                  _buildEmploymentTab(theme, labour),
                  _buildAttendanceTab(theme, labour),
                  _buildSafetyTab(theme, labour),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        Card(
          elevation: 0,
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  WorkforceStrings.siteAccessComplianceChecks,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _checkRow('Safety Induction', labour.inductionStatus.label,
                    labour.inductionStatus == InductionStatus.completed),
                const SizedBox(height: 8),
                _checkRow('Medical Fitness', labour.medicalStatus.label,
                    labour.medicalStatus == MedicalStatus.valid),
                const SizedBox(height: 8),
                _checkRow('PPE Compliance',
                    labour.ppeCompliance ? WorkforceStrings.compliant : WorkforceStrings.nonCompliant,
                    labour.ppeCompliance),
                const SizedBox(height: 8),
                _checkRow('Labour Card', labour.cardStatus.label,
                    labour.cardStatus == LabourCardStatus.active),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        Card(
          elevation: 0,
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  WorkforceStrings.currentSiteAssignment,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _infoTile(WorkforceStrings.project, labour.project),
                _infoTile(WorkforceStrings.siteLocation, labour.site),
                _infoTile(WorkforceStrings.department, labour.department),
                _infoTile(WorkforceStrings.supervisor, labour.assignedSupervisor),
                _infoTile(WorkforceStrings.jobRole, labour.jobRole),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoTile(WorkforceStrings.mobileNumber, labour.mobileNumber),
        _infoTile(WorkforceStrings.emergencyContact,
            '${labour.emergencyContactName} (${labour.emergencyContactNumber})'),
        _infoTile(WorkforceStrings.dateOfBirth, labour.dob),
        _infoTile(WorkforceStrings.gender, labour.gender),
        _infoTile(WorkforceStrings.bloodGroup, labour.bloodGroup),
        _infoTile(WorkforceStrings.identityDocument, '${labour.idDocType}: ${labour.idDocNumber}'),
        _infoTile(WorkforceStrings.currentCampAddress, labour.currentAddress),
        _infoTile(WorkforceStrings.permanentAddress, labour.permanentAddress),
      ],
    );
  }

  Widget _buildEmploymentTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoTile(WorkforceStrings.contractor, labour.contractor),
        _infoTile(WorkforceStrings.subcontractor, labour.subcontractor),
        _infoTile(WorkforceStrings.department, labour.department),
        _infoTile(WorkforceStrings.skillCategory1, labour.skillCategory),
        _infoTile(WorkforceStrings.skillLevel, labour.skillLevel),
        _infoTile(WorkforceStrings.jobRole, labour.jobRole),
        _infoTile(WorkforceStrings.joiningDate, labour.joiningDate),
        _infoTile(WorkforceStrings.assignedSupervisor, labour.assignedSupervisor),
      ],
    );
  }

  Widget _buildAttendanceTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoTile(WorkforceStrings.todayAttendanceStatus, labour.attendanceStatus.label),
        _infoTile(WorkforceStrings.lastTvtSessionTime, labour.lastTvTDate),
        _infoTile(WorkforceStrings.consecutiveAbsences, '${labour.consecutiveAbsences} Days'),
        _infoTile(WorkforceStrings.geofenceVerification, WorkforceStrings.insideSiteBoundaryRadius50m),
        _infoTile(WorkforceStrings.txtDefaultTvtWindow, WorkforceStrings.txt0800Am0830Am),
      ],
    );
  }

  Widget _buildSafetyTab(ThemeData theme, Labour labour) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoTile(WorkforceStrings.safetyInduction,
            '${labour.inductionStatus.label} (Conducted at Onboarding)'),
        _infoTile(WorkforceStrings.medicalExaminationDate, labour.medicalExamDate),
        _infoTile(WorkforceStrings.medicalCertificateValidUntil, labour.medicalValidUntil),
        const SizedBox(height: 12),
        const Text(
          WorkforceStrings.issuedPersonalProtectiveEquipmentPpe,
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...labour.issuedPpeList.map(
          (ppe) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    size: 16, color: AppPalette.success),
                const SizedBox(width: 8),
                Text(ppe, style: const TextStyle(fontSize: 12.5)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _checkRow(String title, String status, bool isValid) {
    final color = isValid ? AppPalette.success : AppPalette.warning;
    return Row(
      children: [
        Icon(isValid ? Icons.check_circle_rounded : Icons.warning_rounded,
            size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 12.5)),
        ),
        Text(
          status,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Divider(height: 16),
        ],
      ),
    );
  }
}
