import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/safety/domain/models/ppe_and_permit_models.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_bloc.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_state.dart';

class PermitDetailsScreen extends StatelessWidget {
  final PermitToWork permit;

  const PermitDetailsScreen({
    super.key,
    required this.permit,
  });

  void _showApprovalDialog(BuildContext context, PermitToWork currentPermit, bool isApproving) {
    final remarksController = TextEditingController(
      text: isApproving
          ? SafetyStrings.physicalSitePrecautionsVerifiedAndAcceptab
          : SafetyStrings.hazardConditionsIdentifiedWorkHaltedUntilR,
    );

    final currentUser = context.read<AuthBloc>().state.user;
    final reviewerName = currentUser != null && currentUser.name.isNotEmpty
        ? currentUser.name
        : 'Authorized Reviewer';

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(isApproving ? SafetyStrings.approvePermitToWork : SafetyStrings.revokeClosePermit),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Permit: ${currentPermit.id} (${currentPermit.type.label})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Text(
                isApproving
                    ? SafetyStrings.confirmAllRequiredControlsArePhysicallyIns
                    : SafetyStrings.specifyReasonForPermitRevocationOrWorkClos,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: remarksController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: SafetyStrings.enterSafetyOfficerRemarks,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text(SafetyStrings.btnCancelPermit),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isApproving ? AppPalette.success : AppPalette.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                context.read<SafetyOperationsBloc>().add(
                      ReviewPermitEvent(
                        permitId: currentPermit.id,
                        isApproved: isApproving,
                        reviewerName: reviewerName,
                        remarks: remarksController.text.trim(),
                      ),
                    );
                Navigator.of(dialogCtx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isApproving
                          ? 'Permit ${currentPermit.id} approved & active!'
                          : 'Permit ${currentPermit.id} closed & area verified.',
                    ),
                    backgroundColor: isApproving ? AppPalette.success : AppPalette.neutralDark,
                  ),
                );
              },
              child: Text(isApproving ? SafetyStrings.approveActivate : SafetyStrings.btnConfirmClosure),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<SafetyOperationsBloc, SafetyOperationsState>(
      builder: (context, state) {

        final currentPermit = state.permits.firstWhere(
          (p) => p.id == permit.id,
          orElse: () => permit,
        );

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.permitDetailsTitle,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${AppStrings.screenIdSafety042} • ${currentPermit.id}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(SizeUtil.scale(16, context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? theme.colorScheme.surface : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: currentPermit.type.color.withValues(alpha: 0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: currentPermit.type.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                currentPermit.type.icon,
                                color: currentPermit.type.color,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentPermit.id,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    currentPermit.type.label,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: currentPermit.type.color,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: currentPermit.status.color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: currentPermit.status.color.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                currentPermit.status.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: currentPermit.status.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          currentPermit.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildSectionHeader(SafetyStrings.workPersonnelDetails, Icons.business_outlined),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? theme.colorScheme.surface : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow(SafetyStrings.siteLocation1, currentPermit.site, Icons.location_city_outlined),
                        const Divider(height: 16),
                        _buildDetailRow(SafetyStrings.workAreaZone, currentPermit.workArea, Icons.place_outlined),
                        const Divider(height: 16),
                        _buildDetailRow(SafetyStrings.contractorAgency1, currentPermit.contractor, Icons.apartment_outlined),
                        const Divider(height: 16),
                        _buildDetailRow(SafetyStrings.responsibleSupervisor, currentPermit.responsibleSupervisor, Icons.person_outline),
                        const Divider(height: 16),
                        _buildDetailRow(SafetyStrings.validityWindow, '${currentPermit.plannedStart} - ${currentPermit.plannedEnd}', Icons.access_time_outlined),
                        const Divider(height: 16),
                        _buildDetailRow(SafetyStrings.requestedBy, currentPermit.requestedBy, Icons.assignment_ind_outlined),
                        if (currentPermit.approvedBy != null) ...[
                          const Divider(height: 16),
                          _buildDetailRow(
                            'Approved By',
                            '${currentPermit.approvedBy!} (${currentPermit.approvalTimestamp ?? "Active"})',
                            Icons.verified_outlined,
                            valueColor: AppPalette.success,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  _buildSectionHeader(
                    'Verified Safety Controls (${currentPermit.requiredControls.length})',
                    Icons.rule_outlined,
                  ),
                  const SizedBox(height: 8),
                  ...currentPermit.requiredControls.map(
                    (control) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: isDark ? theme.colorScheme.surface : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppPalette.success.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: AppPalette.success, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              control,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (currentPermit.status == PermitStatus.requested) ...[
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            text: SafetyStrings.approveActivate,
                            icon: Icons.check_circle_outline,
                            color: AppPalette.success,
                            onPressed: () => _showApprovalDialog(context, currentPermit, true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            text: SafetyStrings.rejectPermit,
                            icon: Icons.cancel_outlined,
                            color: AppPalette.danger,
                            isOutlined: true,
                            onPressed: () => _showApprovalDialog(context, currentPermit, false),
                          ),
                        ),
                      ],
                    ),
                  ] else if (currentPermit.status == PermitStatus.approved) ...[
                    AppButton(
                      text: SafetyStrings.closeWorkVerifyAreaRestored,
                      icon: Icons.task_alt_rounded,
                      color: AppPalette.primary,
                      isFullWidth: true,
                      onPressed: () => _showApprovalDialog(context, currentPermit, false),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Text(
                          SafetyStrings.thisPermitHasBeenFormallyClosedAndVerifi,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppPalette.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
