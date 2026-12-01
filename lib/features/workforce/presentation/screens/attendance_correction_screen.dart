import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_entry.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_exception_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';

class AttendanceCorrectionScreen extends StatefulWidget {
  final AttendanceEntry? initialEntry;

  const AttendanceCorrectionScreen({super.key, this.initialEntry});

  @override
  State<AttendanceCorrectionScreen> createState() =>
      _AttendanceCorrectionScreenState();
}

class _AttendanceCorrectionScreenState
    extends State<AttendanceCorrectionScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialEntry != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openRequestCorrectionDialog(context, widget.initialEntry!);
      });
    }
  }

  void _openRequestCorrectionDialog(
      BuildContext context, AttendanceEntry entry) {
    final theme = Theme.of(context);
    final proposedTimeController = TextEditingController(text: WorkforceStrings.txt0800Am);
    final reasonController = TextEditingController();
    final evidenceController = TextEditingController();
    String proposedEvent = 'On-time TVT Attendance';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            padding: EdgeInsets.fromLTRB(
                20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.edit_calendar_rounded,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          WorkforceStrings.requestAttendanceCorrection,
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Submitting correction for ${entry.labourName} (${entry.labourId})',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          WorkforceStrings.originalRecordImmutableAudit,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Time: ${entry.checkInTime}',
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.bold)),
                            Text('Source: ${entry.source.label}',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                        Text('Status: ${entry.status}',
                            style: const TextStyle(fontSize: 11.5)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: proposedTimeController,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.proposedActualTime,
                      hintText: WorkforceStrings.eG0805Am,
                      prefixIcon: Icon(Icons.access_time_rounded),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 14),

                  DropdownButtonFormField<String>(
                    initialValue: proposedEvent,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.proposedAttendanceEvent,
                      prefixIcon: Icon(Icons.event_available_rounded),
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'On-time TVT Attendance',
                          child: Text(WorkforceStrings.onTimeTvtAttendance)),
                      DropdownMenuItem(
                          value: 'Present (Manual Entry)',
                          child: Text(WorkforceStrings.presentManualEntry)),
                      DropdownMenuItem(
                          value: 'Half Day Entry',
                          child: Text(WorkforceStrings.halfDayEntry)),
                      DropdownMenuItem(
                          value: 'Overtime Shift Check-in',
                          child: Text(WorkforceStrings.overtimeShiftCheckIn)),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => proposedEvent = val);
                      }
                    },
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: reasonController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.reasonForCorrection,
                      hintText:
                          WorkforceStrings.eGScannerNetworkTimeoutAtGateDirectEmergen,
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: evidenceController,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.supportingEvidenceSupervisorReference,
                      hintText: WorkforceStrings.eGVerifiedByKunalDaveSiteEng,
                      prefixIcon: Icon(Icons.attachment_rounded),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text(WorkforceStrings.btnCancelDeactivate),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (reasonController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(WorkforceStrings.pleaseEnterAValidReasonForCorrection),
                                  backgroundColor: AppPalette.danger,
                                ),
                              );
                              return;
                            }

                            final currentUser =
                                context.read<AuthBloc>().state.user;
                            final newRequest = AttendanceCorrectionRequest(
                              id: 'CORR-${DateTime.now().millisecondsSinceEpoch % 10000}',
                              attendanceId: entry.id,
                              labourId: entry.labourId,
                              labourName: entry.labourName,
                              contractor: entry.contractor,
                              originalTimestamp: entry.checkInTime,
                              proposedTimestamp:
                                  proposedTimeController.text.trim(),
                              originalEvent: entry.status,
                              proposedEvent: proposedEvent,
                              reason: reasonController.text.trim(),
                              evidenceNotes: evidenceController.text.trim().isEmpty
                                  ? 'Supervisor authorized'
                                  : evidenceController.text.trim(),
                              requestedBy: (currentUser?.name.isNotEmpty ?? false)
                                  ? currentUser!.name
                                  : 'Site Staff',
                              requestedAt: 'Today, ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                              status: CorrectionStatus.pending,
                            );

                            context.read<WorkforceBloc>().add(
                                  RequestAttendanceCorrectionEvent(newRequest),
                                );

                            Navigator.pop(ctx);
                          },
                          child: const Text(WorkforceStrings.btnSubmitRequest),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showReviewDialog(
      BuildContext context, AttendanceCorrectionRequest request, bool isApprove) {
    final remarksController = TextEditingController();
    final currentUser = context.read<AuthBloc>().state.user;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isApprove
                  ? Icons.check_circle_rounded
                  : Icons.cancel_outlined,
              color: isApprove ? AppPalette.success : AppPalette.danger,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isApprove ? WorkforceStrings.approveCorrection : WorkforceStrings.rejectCorrection,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${isApprove ? WorkforceStrings.approving : WorkforceStrings.rejecting} correction for ${request.labourName} (${request.labourId}):',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text('Proposed Time: ${request.proposedTimestamp}',
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.bold)),
            Text('Reason: ${request.reason}',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 14),
            TextField(
              controller: remarksController,
              decoration: InputDecoration(
                labelText: WorkforceStrings.reviewerRemarks,
                hintText: isApprove
                    ? WorkforceStrings.eGVerifiedWithSiteSupervisorLog
                    : WorkforceStrings.eGNoValidProofOfEarlyArrivalProvided,
                border: const OutlineInputBorder(),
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
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isApprove ? AppPalette.success : AppPalette.danger,
            ),
            onPressed: () {
              final remarks = remarksController.text.trim().isEmpty
                  ? (isApprove ? WorkforceStrings.approvedByReviewer : WorkforceStrings.rejectedByReviewer)
                  : remarksController.text.trim();

              context.read<WorkforceBloc>().add(
                    ReviewAttendanceCorrectionEvent(
                      requestId: request.id,
                      isApproved: isApprove,
                      reviewerName: currentUser?.name ?? 'Safety Reviewer',
                      remarks: remarks,
                    ),
                  );

              Navigator.pop(ctx);
            },
            child: Text(isApprove ? WorkforceStrings.confirmApproval : WorkforceStrings.confirmRejection),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentUser = context.watch<AuthBloc>().state.user;
    final canReview = currentUser?.roleType == UserRole.safetyManager ||
        currentUser?.roleType == UserRole.projectInCharge ||
        currentUser?.roleType == UserRole.admin ||
        currentUser?.roleType == UserRole.safetySupervisor;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Flexible(
                  child: Text(
                    AppStrings.attendanceCorrectionTitle,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    AppStrings.screenIdSafety010,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const Text(
              WorkforceStrings.auditTrailPreservedOriginalValuesImmutab,
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<WorkforceBloc, WorkforceState>(
          listener: (context, state) {
            if (state.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.successMessage!),
                  backgroundColor: AppPalette.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              context
                  .read<WorkforceBloc>()
                  .add(const ClearWorkforceMessagesEvent());
            }
          },
          builder: (context, state) {
            final list = state.corrections;

            if (list.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline_rounded,
                          size: 54, color: Colors.grey.withValues(alpha: 0.4)),
                      const SizedBox(height: 12),
                      const Text(
                        WorkforceStrings.noAttendanceCorrectionsRequested,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        WorkforceStrings.tapAnyRecordInAttendanceRegisterToPropos,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: context.pAll(4.0),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final req = list[index];
                final statusColor = req.status == CorrectionStatus.approved
                    ? AppPalette.success
                    : (req.status == CorrectionStatus.rejected
                        ? AppPalette.danger
                        : AppPalette.warning);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                        blurRadius: 6,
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
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              req.id,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              req.labourName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              req.status.label.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(WorkforceStrings.originalTime,
                                      style: TextStyle(
                                          fontSize: 9.5,
                                          color: Colors.grey,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 2),
                                  Text(req.originalTimestamp,
                                      style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600)),
                                  Text(req.originalEvent,
                                      style: const TextStyle(
                                          fontSize: 10.5, color: Colors.grey)),
                                ],
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(Icons.arrow_forward_rounded,
                                size: 16, color: Colors.grey),
                          ),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(WorkforceStrings.proposedTime,
                                      style: TextStyle(
                                          fontSize: 9.5,
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 2),
                                  Text(req.proposedTimestamp,
                                      style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.primary)),
                                  Text(req.proposedEvent,
                                      style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Text('Reason: ${req.reason}',
                          style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 2),
                      Text('Evidence: ${req.evidenceNotes}',
                          style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65))),
                      const SizedBox(height: 2),
                      Text('Requested by ${req.requestedBy} • ${req.requestedAt}',
                          style: const TextStyle(fontSize: 10, color: Colors.grey)),

                      if (req.reviewedBy != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                req.status == CorrectionStatus.approved
                                    ? Icons.verified_user_rounded
                                    : Icons.block_rounded,
                                size: 14,
                                color: statusColor,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${req.reviewedBy}: "${req.reviewRemarks ?? ""}" (${req.decisionTimestamp ?? ""})',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: statusColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (req.status == CorrectionStatus.pending && canReview) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppPalette.danger,
                                  side: BorderSide(
                                      color: AppPalette.danger.withValues(alpha: 0.5)),
                                ),
                                onPressed: () =>
                                    _showReviewDialog(context, req, false),
                                icon: const Icon(Icons.close_rounded, size: 14),
                                label: const Text(WorkforceStrings.btnRejectCorrection,
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppPalette.success,
                                ),
                                onPressed: () =>
                                    _showReviewDialog(context, req, true),
                                icon: const Icon(Icons.check_rounded, size: 14),
                                label: const Text(WorkforceStrings.btnApproveCorrection,
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
