import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';

class LabourReonboardingScreen extends StatefulWidget {
  final Labour labour;

  const LabourReonboardingScreen({
    super.key,
    required this.labour,
  });

  @override
  State<LabourReonboardingScreen> createState() =>
      _LabourReonboardingScreenState();
}

class _LabourReonboardingScreenState extends State<LabourReonboardingScreen> {
  late final TextEditingController _contractorController;
  late final TextEditingController _departmentController;
  late final TextEditingController _workAssignmentController;
  late final TextEditingController _remarksController;
  bool _reInductionRequired = false;

  @override
  void initState() {
    super.initState();
    _contractorController =
        TextEditingController(text: widget.labour.contractor);
    _departmentController =
        TextEditingController(text: widget.labour.department);
    _workAssignmentController =
        TextEditingController(text: widget.labour.jobRole);
    _remarksController =
        TextEditingController(text: WorkforceStrings.returningWorkerApprovedForSiteReEntry);
  }

  @override
  void dispose() {
    _contractorController.dispose();
    _departmentController.dispose();
    _workAssignmentController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _submitReonboarding() {
    final updated = widget.labour.copyWith(
      contractor: _contractorController.text.trim(),
      department: _departmentController.text.trim(),
      jobRole: _workAssignmentController.text.trim(),
      cardStatus: LabourCardStatus.active,
      consecutiveAbsences: 0,
      inductionStatus: _reInductionRequired
          ? InductionStatus.pending
          : InductionStatus.completed,
      lastTvTDate: 'Rejoining Today',
    );

    context.read<WorkforceBloc>().add(ReonboardLabourEvent(updated));

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppPalette.success),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                WorkforceStrings.reOnboardingComplete,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          'Worker ${widget.labour.name} (${widget.labour.id}) has been successfully re-activated for site operations without creating duplicate records.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text(WorkforceStrings.backToWorkforce),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labour = widget.labour;

    return Scaffold(
      appBar: AppBar(
        title: const Text(WorkforceStrings.labourReonboarding),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: theme.colorScheme.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Re-onboarding preserves the worker’s historical Labour ID (${labour.id}) and all previous attendance and safety records.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      labour.name.isNotEmpty ? labour.name[0].toUpperCase() : 'L',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          labour.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'ID: ${labour.id} • Trade: ${labour.skillCategory}',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Previous Site: ${labour.site}',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Text(
              WorkforceStrings.newAssignmentDetails,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _contractorController,
              decoration: InputDecoration(
                labelText: WorkforceStrings.contractorAgency,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _departmentController,
              decoration: InputDecoration(
                labelText: WorkforceStrings.department,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _workAssignmentController,
              decoration: InputDecoration(
                labelText: WorkforceStrings.jobRoleWorkAssignment,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _remarksController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: WorkforceStrings.reOnboardingRemarks,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            CheckboxListTile(
              value: _reInductionRequired,
              onChanged: (val) =>
                  setState(() => _reInductionRequired = val ?? false),
              title: const Text(
                WorkforceStrings.requireSafetyReInductionTraining,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                WorkforceStrings.checkIfWorkerHasBeenAbsentFor30Days,
                style: TextStyle(fontSize: 11),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _submitReonboarding,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                WorkforceStrings.activateSiteAssignmentCard,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
