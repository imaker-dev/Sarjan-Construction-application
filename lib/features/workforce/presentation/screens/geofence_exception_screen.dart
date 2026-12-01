import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_exception_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';

class GeofenceExceptionScreen extends StatefulWidget {
  const GeofenceExceptionScreen({super.key});

  @override
  State<GeofenceExceptionScreen> createState() =>
      _GeofenceExceptionScreenState();
}

class _GeofenceExceptionScreenState extends State<GeofenceExceptionScreen> {
  void _openRequestDialog(BuildContext context, WorkforceState state) {
    final theme = Theme.of(context);
    final reasonController = TextEditingController();
    final evidenceController = TextEditingController();
    String selectedLabourId = state.allLabours.isNotEmpty
        ? state.allLabours.first.id
        : 'LBR-1001';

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
                      Icon(Icons.location_off_rounded,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          WorkforceStrings.requestGeofenceException,
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    WorkforceStrings.requiresAuthorizedPiSignOffForAttendance,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: selectedLabourId,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.selectWorker,
                      prefixIcon: Icon(Icons.person_rounded),
                      border: OutlineInputBorder(),
                    ),
                    items: state.allLabours.map((l) {
                      return DropdownMenuItem(
                        value: l.id,
                        child: Text('${l.name} (${l.id})'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => selectedLabourId = val);
                      }
                    },
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: reasonController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.exceptionReason,
                      hintText:
                          WorkforceStrings.eGOffSitePrecastStorageYardRebarFabricatio,
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: evidenceController,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.supportingWorkOrderMemo,
                      hintText: WorkforceStrings.eGPiWorkAuthorizationMemoSect4Yard88,
                      prefixIcon: Icon(Icons.file_present_rounded),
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
                                  content: Text(WorkforceStrings.pleaseStateTheReasonForGeofenceException),
                                  backgroundColor: AppPalette.danger,
                                ),
                              );
                              return;
                            }

                            final labour = state.allLabours.firstWhere(
                              (l) => l.id == selectedLabourId,
                              orElse: () => state.allLabours.first,
                            );
                            final currentUser =
                                context.read<AuthBloc>().state.user;

                            final newReq = GeofenceExceptionRequest(
                              id: 'GEO-${DateTime.now().millisecondsSinceEpoch % 10000}',
                              labourId: labour.id,
                              labourName: labour.name,
                              contractor: labour.contractor,
                              site: labour.site,
                              currentCoordinates: '19.0805° N, 72.8820° E (External Yard)',
                              distanceFromPerimeterMeters: 410.0,
                              allowedRadiusMeters: 250.0,
                              reason: reasonController.text.trim(),
                              supportingEvidence: evidenceController.text.trim().isEmpty
                                  ? 'Site Supervisor approved offsite duty'
                                  : evidenceController.text.trim(),
                              requestedBy: (currentUser?.name.isNotEmpty ?? false)
                                  ? currentUser!.name
                                  : 'Site Staff',
                              requestedAt: 'Today, ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                              status: GeofenceExceptionStatus.pending,
                            );

                            context.read<WorkforceBloc>().add(
                                  RequestGeofenceExceptionEvent(newReq),
                                );

                            Navigator.pop(ctx);
                          },
                          child: const Text(WorkforceStrings.btnSubmitToPi),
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

  void _showPiReviewDialog(
      BuildContext context, GeofenceExceptionRequest req, bool isApprove) {
    final remarksController = TextEditingController();
    final currentUser = context.read<AuthBloc>().state.user;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isApprove
                  ? Icons.verified_rounded
                  : Icons.block_rounded,
              color: isApprove ? AppPalette.success : AppPalette.danger,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isApprove ? WorkforceStrings.piApproveGeofenceException : WorkforceStrings.piRejectException,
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
              '${isApprove ? WorkforceStrings.granting : WorkforceStrings.refusing} authorized off-site access for ${req.labourName} (${req.distanceFromPerimeterMeters.toStringAsFixed(0)}m outside perimeter):',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text('Reason: ${req.reason}',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 12),
            TextField(
              controller: remarksController,
              decoration: InputDecoration(
                labelText: WorkforceStrings.piDecisionRemarks,
                hintText: isApprove
                    ? WorkforceStrings.eGScopedFor8HourShiftAtYard
                    : WorkforceStrings.eGUnverifiedOffsitePresence,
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
                  ? (isApprove ? WorkforceStrings.approvedByProjectInCharge : WorkforceStrings.rejectedByPi)
                  : remarksController.text.trim();

              context.read<WorkforceBloc>().add(
                    ReviewGeofenceExceptionEvent(
                      requestId: req.id,
                      isApproved: isApprove,
                      piName: (currentUser?.name.isNotEmpty ?? false)
                          ? currentUser!.name
                          : 'Project In-charge',
                      remarks: remarks,
                    ),
                  );

              Navigator.pop(ctx);
            },
            child: Text(isApprove ? WorkforceStrings.confirmPiApproval : WorkforceStrings.confirmRejection),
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
    final isPiOrAdmin = currentUser?.roleType == UserRole.projectInCharge ||
        currentUser?.roleType == UserRole.admin ||
        currentUser?.roleType == UserRole.safetyManager;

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
                    AppStrings.geofenceExceptionTitle,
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
                    AppStrings.screenIdSafety013,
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
              WorkforceStrings.enforcedBoundary250mPiApprovalMandatory,
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final state = context.read<WorkforceBloc>().state;
          _openRequestDialog(context, state);
        },
        backgroundColor: theme.colorScheme.primary,
        icon: const Icon(Icons.add_location_alt_rounded, color: Colors.white),
        label: const Text(WorkforceStrings.btnRequestException,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
            final list = state.geofenceExceptions;

            return ListView(
              padding: context.pAll(4.0),
              children: [

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.radar_rounded,
                            color: theme.colorScheme.primary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              WorkforceStrings.geofenceRadius250Meters,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              WorkforceStrings.centerTowerBSiteMainGateAttendanceOutsid,
                              style: TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  'Off-site Exception Requests (${list.length})',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 10),

                if (list.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.location_on_outlined,
                              size: 48, color: Colors.grey.withValues(alpha: 0.4)),
                          const SizedBox(height: 10),
                          const Text(WorkforceStrings.noGeofenceExceptions,
                              style: TextStyle(fontSize: 14, color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                else
                  ...list.map((req) {
                    final statusColor =
                        req.status == GeofenceExceptionStatus.approved
                            ? AppPalette.success
                            : (req.status == GeofenceExceptionStatus.rejected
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

                          const SizedBox(height: 8),
                          const Divider(height: 1),
                          const SizedBox(height: 8),

                          Row(
                            children: [
                              const Icon(Icons.explore_outlined,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'GPS: ${req.currentCoordinates}',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppPalette.danger.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '+${req.distanceFromPerimeterMeters.toStringAsFixed(0)}m outside',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppPalette.danger,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),
                          Text('Duty Reason: ${req.reason}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 2),
                          Text('Auth Memo: ${req.supportingEvidence}',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.65))),
                          const SizedBox(height: 2),
                          Text('Requested by ${req.requestedBy} • ${req.requestedAt}',
                              style: const TextStyle(fontSize: 10, color: Colors.grey)),

                          if (req.piReviewerName != null) ...[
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
                                    req.status == GeofenceExceptionStatus.approved
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    size: 14,
                                    color: statusColor,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${req.piReviewerName}: "${req.piReviewRemarks ?? ""}" (${req.decisionTimestamp ?? ""})',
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

                          if (req.status == GeofenceExceptionStatus.pending && isPiOrAdmin) ...[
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
                                        _showPiReviewDialog(context, req, false),
                                    icon: const Icon(Icons.close_rounded, size: 14),
                                    label: const Text(WorkforceStrings.btnPiReject,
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
                                        _showPiReviewDialog(context, req, true),
                                    icon: const Icon(Icons.check_rounded, size: 14),
                                    label: const Text(WorkforceStrings.btnPiApprove,
                                        style: TextStyle(fontSize: 12)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  }),

                const SizedBox(height: 80),
              ],
            );
          },
        ),
      ),
    );
  }
}
