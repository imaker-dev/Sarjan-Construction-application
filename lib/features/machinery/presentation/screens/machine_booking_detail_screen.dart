import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_booking_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_booking_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_booking_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/allocation_evidence_report_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/completion_review_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_booking_action_sheets.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class MachineBookingDetailScreen extends StatefulWidget {
  final String requestId;
  final MachineryBookingRequestItem? initialItem;

  const MachineBookingDetailScreen({
    super.key,
    required this.requestId,
    this.initialItem,
  });

  @override
  State<MachineBookingDetailScreen> createState() =>
      _MachineBookingDetailScreenState();
}

class _MachineBookingDetailScreenState
    extends State<MachineBookingDetailScreen> {
  late final MachineryBookingBloc _bloc;
  bool _isMachineExpanded = false;
  String? _activeActionKey;
  final Set<String> _submittedPreWorkAllocIds = {};
  final Set<String> _submittedCompletionAllocIds = {};

  @override
  void initState() {
    super.initState();
    _bloc = MachineryBookingBloc(
      bookingRepository: ServiceLocator.instance.get<MachineryBookingRepository>(),
      onboardingRepository:
      ServiceLocator.instance.get<MachineryOnboardingRepository>(),
    )..add(LoadMachineryBookingDetailRequested(widget.requestId));
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  String _formatDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $hh:$mm';
  }

  Color _requestStatusColor(MachineryRequestStatus status) {
    switch (status) {
      case MachineryRequestStatus.submitted:
        return Colors.blue;
      case MachineryRequestStatus.underReview:
        return Colors.indigo;
      case MachineryRequestStatus.onHold:
        return Colors.orange;
      case MachineryRequestStatus.clarificationRequired:
        return Colors.deepOrange;
      case MachineryRequestStatus.alternativeProposed:
        return Colors.purple;
      case MachineryRequestStatus.accepted:
        return AppPalette.success;
      case MachineryRequestStatus.rejected:
      case MachineryRequestStatus.cancelled:
        return AppPalette.danger;
      case MachineryRequestStatus.draft:
        return Colors.grey;
    }
  }

  Color _priorityColor(MachineryRequestPriority priority) {
    switch (priority) {
      case MachineryRequestPriority.urgent:
        return AppPalette.danger;
      case MachineryRequestPriority.high:
        return Colors.deepOrange;
      case MachineryRequestPriority.normal:
        return Colors.blueGrey;
      case MachineryRequestPriority.low:
        return Colors.grey;
    }
  }

  Future<void> _showMinLengthReasonDialog({
    required String title,
    required String label,
    required String hint,
    required String confirmLabel,
    Color? confirmColor,
    required void Function(String value) onConfirm,
  }) async {
    final result = await showMinLengthReasonSheet(
      context,
      title: title,
      label: label,
      hint: hint,
      confirmLabel: confirmLabel,
      confirmColor: confirmColor,
    );
    if (result != null && mounted) {
      onConfirm(result);
    }
  }

  Future<void> _showAcceptDialog(MachineryBookingRequestItem request) async {
    final result = await showAcceptBookingSheet(context, request: request);
    if (result != null && mounted) {
      setState(() => _activeActionKey = 'accept');
      _bloc.add(
        AcceptBookingRequestRequested(
          requestId: request.id,
          expectedVersion: request.version,
          machineId: result.machineId,
          approvedStartAt: result.approvedStartAt,
          approvedEndAt: result.approvedEndAt,
          operatorEmployeeId: result.operatorEmployeeId,
          bufferBeforeMinutes: result.bufferBeforeMinutes,
          bufferAfterMinutes: result.bufferAfterMinutes,
          note: result.note,
        ),
      );
    }
  }

  Future<void> _showHoldDialog(MachineryBookingRequestItem request) async {
    final result = await showHoldBookingSheet(context);
    if (result != null && mounted) {
      setState(() => _activeActionKey = 'hold');
      _bloc.add(
        HoldBookingRequestRequested(
          requestId: request.id,
          expectedVersion: request.version,
          reason: result.reason,
          reviewAt: result.reviewAt,
        ),
      );
    }
  }

  Future<void> _showAlternativeDialog(
    MachineryBookingRequestItem request,
  ) async {
    final result = await showAlternativeBookingSheet(
      context,
      request: request,
    );
    if (result != null && mounted) {
      setState(() => _activeActionKey = 'alternative');
      _bloc.add(
        ProposeBookingAlternativeRequested(
          requestId: request.id,
          expectedVersion: request.version,
          proposedStartAt: result.proposedStartAt,
          proposedEndAt: result.proposedEndAt,
          note: result.note,
          machineId: result.machineId,
        ),
      );
    }
  }

  Future<void> _showHandoverDialog(
    MachineryBookingRequestItem request,
    MachineryAllocationRecord allocation,
  ) async {
    final result = await showHandoverBookingSheet(context, request: request);
    if (result != null && mounted) {
      setState(() => _activeActionKey = 'handover');
      _bloc.add(
        HandoverAllocationRequested(
          allocationId: allocation.id,
          requestId: request.id,
          expectedVersion: allocation.version,
          handoverToEmployeeId: result.handoverToEmployeeId,
          conditionObservations: result.conditionObservations,
          notes: result.notes,
        ),
      );
    }
  }

  Future<void> _showOptionalRemarksDialog({
    required String title,
    required String label,
    required String confirmLabel,
    required void Function(String? remarks) onConfirm,
  }) async {
    final (confirmed, remarks) = await showOptionalRemarksSheet(
      context,
      title: title,
      label: label,
      confirmLabel: confirmLabel,
    );
    if (confirmed && mounted) {
      onConfirm(remarks);
    }
  }

  Future<void> _handleStartWork(
    MachineryBookingRequestItem request,
    MachineryAllocationRecord alloc,
    bool preWorkDone,
  ) async {
    if (!preWorkDone) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please submit the Pre-Work Evidence Report before starting work.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    String? selectedOperatorId;
    final hasAssignedOperator =
        (alloc.operatorEmployeeId != null &&
            alloc.operatorEmployeeId!.trim().isNotEmpty) ||
        alloc.operatorState?.toUpperCase() == 'ASSIGNED';
    final needsOperator = !hasAssignedOperator || alloc.operatorPending;
    if (needsOperator) {
      selectedOperatorId = await showSelectOperatorSheet(
        context,
        siteId: request.siteId,
      );
      if (selectedOperatorId == null || !mounted) return;
    }

    await _showOptionalRemarksDialog(
      title: 'Start Machine Work',
      label: 'Remarks (optional)',
      confirmLabel: 'Start Work',
      onConfirm: (remarks) {
        setState(() => _activeActionKey = 'start_work');
        _bloc.add(
          StartAllocationWorkRequested(
            allocationId: alloc.id,
            requestId: request.id,
            expectedVersion: alloc.version,
            remarks: remarks,
            operatorEmployeeId: selectedOperatorId,
          ),
        );
      },
    );
  }

  Future<void> _showFinishWorkDialog(
    MachineryBookingRequestItem request,
    MachineryAllocationRecord allocation,
  ) async {
    final result = await showFinishWorkSheet(
      context,
      request: request,
      allocation: allocation,
    );
    if (result != null && mounted) {
      setState(() => _activeActionKey = 'finish_work');
      _bloc.add(
        FinishAllocationWorkRequested(
          allocationId: allocation.id,
          requestId: request.id,
          expectedVersion: allocation.version,
          workFinishedAt: result.workFinishedAt,
          description: result.description,
          workQuantity: result.workQuantity,
          workQuantityUnit: result.workQuantityUnit,
          photoDocumentIds: result.photoDocumentIds,
          remarks: result.remarks,
        ),
      );
    }
  }

  List<Widget> _buildActionButtons(
      MachineryBookingRequestItem request,
      bool isActing,
      ) {
    final buttons = <Widget>[];

    void addBtn({
      required String actionKey,
      required String label,
      required IconData icon,
      required VoidCallback onPressed,
      Color? backgroundColor,
      bool outlined = false,
    }) {
      buttons.add(
        AppButton(
          text: label,
          icon: icon,
          isOutlined: outlined,
          backgroundColor: backgroundColor,
          isLoading: isActing && _activeActionKey == actionKey,
          onPressed: isActing ? null : onPressed,
        ),
      );
    }

    switch (request.status) {
      case MachineryRequestStatus.submitted:
        addBtn(
          actionKey: 'review',
          label: 'Start Review',
          icon: Icons.rate_review_outlined,
          backgroundColor: Colors.indigo,
          onPressed: () {
            setState(() => _activeActionKey = 'review');
            _bloc.add(
              StartBookingReviewRequested(
                requestId: request.id,
                expectedVersion: request.version,
              ),
            );
          },
        );
        break;

      case MachineryRequestStatus.underReview:
        addBtn(
          actionKey: 'accept',
          label: 'Accept Request',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: AppPalette.success,
          onPressed: () => _showAcceptDialog(request),
        );
        addBtn(
          actionKey: 'hold',
          label: 'Put On Hold',
          icon: Icons.pause_circle_outline_rounded,
          backgroundColor: Colors.orange,
          outlined: true,
          onPressed: () => _showHoldDialog(request),
        );
        addBtn(
          actionKey: 'clarification',
          label: 'Ask Clarification',
          icon: Icons.help_outline_rounded,
          outlined: true,
          onPressed: () => _showMinLengthReasonDialog(
            title: 'Ask Clarification',
            label: 'Question (min 10 chars)',
            hint: 'Enter clarification question for requester...',
            confirmLabel: 'Send',
            onConfirm: (q) {
              setState(() => _activeActionKey = 'clarification');
              _bloc.add(
                AskBookingClarificationRequested(
                  requestId: request.id,
                  expectedVersion: request.version,
                  question: q,
                ),
              );
            },
          ),
        );
        addBtn(
          actionKey: 'alternative',
          label: 'Propose Alternative',
          icon: Icons.swap_horiz_rounded,
          outlined: true,
          onPressed: () => _showAlternativeDialog(request),
        );
        addBtn(
          actionKey: 'reject',
          label: 'Reject Request',
          icon: Icons.cancel_outlined,
          backgroundColor: AppPalette.danger,
          outlined: true,
          onPressed: () => _showMinLengthReasonDialog(
            title: 'Reject Request',
            label: 'Rejection Reason (min 10 chars)',
            hint: 'Provide reason for rejection...',
            confirmLabel: 'Reject',
            confirmColor: AppPalette.danger,
            onConfirm: (reason) {
              setState(() => _activeActionKey = 'reject');
              _bloc.add(
                RejectBookingRequestRequested(
                  requestId: request.id,
                  expectedVersion: request.version,
                  reason: reason,
                ),
              );
            },
          ),
        );
        break;

      case MachineryRequestStatus.onHold:
        addBtn(
          actionKey: 'resume',
          label: 'Resume Review',
          icon: Icons.play_arrow_rounded,
          backgroundColor: Colors.indigo,
          onPressed: () {
            setState(() => _activeActionKey = 'resume');
            _bloc.add(
              ResumeBookingRequestRequested(
                requestId: request.id,
                expectedVersion: request.version,
              ),
            );
          },
        );
        addBtn(
          actionKey: 'reject',
          label: 'Reject Request',
          icon: Icons.cancel_outlined,
          backgroundColor: AppPalette.danger,
          outlined: true,
          onPressed: () => _showMinLengthReasonDialog(
            title: 'Reject Request',
            label: 'Rejection Reason (min 10 chars)',
            hint: 'Provide reason for rejection...',
            confirmLabel: 'Reject',
            confirmColor: AppPalette.danger,
            onConfirm: (reason) {
              setState(() => _activeActionKey = 'reject');
              _bloc.add(
                RejectBookingRequestRequested(
                  requestId: request.id,
                  expectedVersion: request.version,
                  reason: reason,
                ),
              );
            },
          ),
        );
        break;

      case MachineryRequestStatus.clarificationRequired:
        addBtn(
          actionKey: 'hold',
          label: 'Put On Hold',
          icon: Icons.pause_circle_outline_rounded,
          backgroundColor: Colors.orange,
          outlined: true,
          onPressed: () => _showHoldDialog(request),
        );
        addBtn(
          actionKey: 'reject',
          label: 'Reject Request',
          icon: Icons.cancel_outlined,
          backgroundColor: AppPalette.danger,
          outlined: true,
          onPressed: () => _showMinLengthReasonDialog(
            title: 'Reject Request',
            label: 'Rejection Reason (min 10 chars)',
            hint: 'Provide reason for rejection...',
            confirmLabel: 'Reject',
            confirmColor: AppPalette.danger,
            onConfirm: (reason) {
              setState(() => _activeActionKey = 'reject');
              _bloc.add(
                RejectBookingRequestRequested(
                  requestId: request.id,
                  expectedVersion: request.version,
                  reason: reason,
                ),
              );
            },
          ),
        );
        break;

      case MachineryRequestStatus.alternativeProposed:
        addBtn(
          actionKey: 'accept',
          label: 'Accept Request',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: AppPalette.success,
          onPressed: () => _showAcceptDialog(request),
        );
        addBtn(
          actionKey: 'hold',
          label: 'Put On Hold',
          icon: Icons.pause_circle_outline_rounded,
          backgroundColor: Colors.orange,
          outlined: true,
          onPressed: () => _showHoldDialog(request),
        );
        addBtn(
          actionKey: 'reject',
          label: 'Reject Request',
          icon: Icons.cancel_outlined,
          backgroundColor: AppPalette.danger,
          outlined: true,
          onPressed: () => _showMinLengthReasonDialog(
            title: 'Reject Request',
            label: 'Rejection Reason (min 10 chars)',
            hint: 'Provide reason for rejection...',
            confirmLabel: 'Reject',
            confirmColor: AppPalette.danger,
            onConfirm: (reason) {
              setState(() => _activeActionKey = 'reject');
              _bloc.add(
                RejectBookingRequestRequested(
                  requestId: request.id,
                  expectedVersion: request.version,
                  reason: reason,
                ),
              );
            },
          ),
        );
        break;

      case MachineryRequestStatus.accepted:
        final alloc = request.allocation;
        if (alloc != null) {
          switch (alloc.status) {
            case MachineryAllocationStatus.reserved:
              final preWorkDone = request.preWorkAccepted ||
                  alloc.preWorkReportSubmitted ||
                  _submittedPreWorkAllocIds.contains(alloc.id);
              if (!preWorkDone) {
                addBtn(
                  actionKey: 'pre_work_report',
                  label: 'Pre-Work Evidence Report',
                  icon: Icons.fact_check_outlined,
                  backgroundColor: Colors.teal,
                  onPressed: () async {
                    final submitted = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AllocationEvidenceReportScreen(
                          allocation: alloc,
                          siteId: request.siteId,
                          isCompletion: false,
                          hasHourMeter: request.machine?.hasHourMeter,
                          hasOdometer: request.machine?.hasOdometer,
                        ),
                      ),
                    );
                    if (submitted == true && mounted) {
                      setState(() => _submittedPreWorkAllocIds.add(alloc.id));
                      _bloc.add(
                        LoadMachineryBookingDetailRequested(request.id),
                      );
                    }
                  },
                );
              }
              if (preWorkDone) {
                addBtn(
                  actionKey: 'start_work',
                  label: 'Start Work',
                  icon: Icons.play_circle_outline_rounded,
                  backgroundColor: AppPalette.success,
                  onPressed: () =>
                      _handleStartWork(request, alloc, preWorkDone),
                );
              }
              addBtn(
                actionKey: 'handover',
                label: 'Handover Machine',
                icon: Icons.handshake_outlined,
                backgroundColor: Colors.teal,
                onPressed: () => _showHandoverDialog(request, alloc),
              );
              addBtn(
                actionKey: 'reschedule',
                label: 'Reschedule',
                icon: Icons.event_repeat_rounded,
                backgroundColor: Colors.indigo,
                outlined: true,
                onPressed: () async {
                  final res = await showRescheduleBookingSheet(
                    context,
                    allocation: alloc,
                  );
                  if (res != null && mounted) {
                    setState(() => _activeActionKey = 'reschedule');
                    _bloc.add(
                      RescheduleAllocationRequested(
                        allocationId: alloc.id,
                        requestId: request.id,
                        expectedVersion: alloc.version,
                        newStartAt: res.newStartAt,
                        newEndAt: res.newEndAt,
                        reason: res.reason,
                      ),
                    );
                  }
                },
              );
              addBtn(
                actionKey: 'release',
                label: 'Release Allocation',
                icon: Icons.lock_open_rounded,
                backgroundColor: Colors.orange,
                outlined: true,
                onPressed: () => _showMinLengthReasonDialog(
                  title: 'Release Allocation',
                  label: 'Release Reason (min 10 chars)',
                  hint: 'Reason for releasing reserved machine...',
                  confirmLabel: 'Release',
                  confirmColor: Colors.orange,
                  onConfirm: (reason) {
                    setState(() => _activeActionKey = 'release');
                    _bloc.add(
                      ReleaseAllocationRequested(
                        allocationId: alloc.id,
                        requestId: request.id,
                        expectedVersion: alloc.version,
                        reason: reason,
                      ),
                    );
                  },
                ),
              );
              addBtn(
                actionKey: 'noshow',
                label: 'Mark No-Show',
                icon: Icons.person_off_outlined,
                backgroundColor: AppPalette.danger,
                outlined: true,
                onPressed: () => _showMinLengthReasonDialog(
                  title: 'Mark No-Show',
                  label: 'No-Show Reason (min 10 chars)',
                  hint: 'Explain why requester did not show up...',
                  confirmLabel: 'Mark No-Show',
                  confirmColor: AppPalette.danger,
                  onConfirm: (reason) {
                    setState(() => _activeActionKey = 'noshow');
                    _bloc.add(
                      MarkAllocationNoShowRequested(
                        allocationId: alloc.id,
                        requestId: request.id,
                        expectedVersion: alloc.version,
                        reason: reason,
                      ),
                    );
                  },
                ),
              );
              break;

            case MachineryAllocationStatus.handedOver:
              final preWorkDone = request.preWorkAccepted ||
                  alloc.preWorkReportSubmitted ||
                  _submittedPreWorkAllocIds.contains(alloc.id);
              if (!preWorkDone) {
                addBtn(
                  actionKey: 'pre_work_report',
                  label: 'Pre-Work Evidence Report',
                  icon: Icons.fact_check_outlined,
                  backgroundColor: Colors.teal,
                  onPressed: () async {
                    final submitted = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AllocationEvidenceReportScreen(
                          allocation: alloc,
                          siteId: request.siteId,
                          isCompletion: false,
                          hasHourMeter: request.machine?.hasHourMeter,
                          hasOdometer: request.machine?.hasOdometer,
                        ),
                      ),
                    );
                    if (submitted == true && mounted) {
                      setState(() => _submittedPreWorkAllocIds.add(alloc.id));
                      _bloc.add(
                        LoadMachineryBookingDetailRequested(request.id),
                      );
                    }
                  },
                );
              }
              addBtn(
                actionKey: 'start_work',
                label: 'Start Work',
                icon: Icons.play_circle_outline_rounded,
                backgroundColor:
                    preWorkDone ? AppPalette.success : Colors.grey,
                outlined: !preWorkDone,
                onPressed: () => _handleStartWork(request, alloc, preWorkDone),
              );
              break;

            case MachineryAllocationStatus.inUse:
              if (alloc.requestedEndAtExtension != null &&
                  alloc.requestedEndAtExtension!.isNotEmpty) {
                addBtn(
                  actionKey: 'ext_approve',
                  label: 'Approve Extension',
                  icon: Icons.more_time_rounded,
                  backgroundColor: AppPalette.success,
                  onPressed: () async {
                    final res = await showDecideExtensionSheet(
                      context,
                      allocation: alloc,
                      initialDecision: 'APPROVED',
                    );
                    if (res != null && mounted) {
                      setState(
                        () => _activeActionKey = res.decision == 'APPROVED'
                            ? 'ext_approve'
                            : 'ext_reject',
                      );
                      _bloc.add(
                        DecideAllocationExtensionRequested(
                          allocationId: alloc.id,
                          requestId: request.id,
                          expectedVersion: alloc.version,
                          decision: res.decision,
                          approvedEndAt: res.approvedEndAt,
                          reason: res.reason,
                        ),
                      );
                    }
                  },
                );
                addBtn(
                  actionKey: 'ext_reject',
                  label: 'Reject Extension',
                  icon: Icons.event_busy_rounded,
                  backgroundColor: AppPalette.danger,
                  outlined: true,
                  onPressed: () async {
                    final res = await showDecideExtensionSheet(
                      context,
                      allocation: alloc,
                      initialDecision: 'REJECTED',
                    );
                    if (res != null && mounted) {
                      setState(
                        () => _activeActionKey = res.decision == 'APPROVED'
                            ? 'ext_approve'
                            : 'ext_reject',
                      );
                      _bloc.add(
                        DecideAllocationExtensionRequested(
                          allocationId: alloc.id,
                          requestId: request.id,
                          expectedVersion: alloc.version,
                          decision: res.decision,
                          approvedEndAt: res.approvedEndAt,
                          reason: res.reason,
                        ),
                      );
                    }
                  },
                );
              }
              if (!alloc.workFinishedPendingReturn) {
                addBtn(
                  actionKey: 'finish_work',
                  label: 'Finish Work',
                  icon: Icons.task_alt_rounded,
                  backgroundColor: Colors.indigo,
                  onPressed: () => _showFinishWorkDialog(request, alloc),
                );
              } else {
                final isReturnedForFix =
                    alloc.completionReviewStatus == 'RETURNED';
                final completionDone = !isReturnedForFix &&
                    (alloc.completionReportSubmitted ||
                        alloc.completionReviewStatus == 'PENDING_REVIEW' ||
                        alloc.completionReviewStatus == 'ACCEPTED' ||
                        _submittedCompletionAllocIds.contains(alloc.id));
                if (completionDone) {
                  addBtn(
                    actionKey: 'completion_report',
                    label: 'View Submitted Completion Report',
                    icon: Icons.assignment_turned_in_outlined,
                    backgroundColor: Colors.teal,
                    outlined: true,
                    onPressed: () async {
                      await Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CompletionReviewScreen(
                            allocationId: alloc.id,
                            siteId: request.siteId,
                            isReviewer: false,
                            allowDisputeResolve: true,
                          ),
                        ),
                      );
                      if (mounted) {
                        _bloc.add(
                          LoadMachineryBookingDetailRequested(request.id),
                        );
                      }
                    },
                  );
                } else {
                  addBtn(
                    actionKey: 'completion_report',
                    label: isReturnedForFix
                        ? 'Revise & Resubmit Completion Report'
                        : 'Completion Evidence Report',
                    icon: Icons.assignment_turned_in_outlined,
                    backgroundColor:
                        isReturnedForFix ? Colors.orange : Colors.teal,
                    onPressed: () async {
                      final submitted = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AllocationEvidenceReportScreen(
                            allocation: alloc,
                            siteId: request.siteId,
                            isCompletion: true,
                            hasHourMeter: request.machine?.hasHourMeter,
                            hasOdometer: request.machine?.hasOdometer,
                          ),
                        ),
                      );
                      if (submitted == true && mounted) {
                        setState(
                          () => _submittedCompletionAllocIds.add(alloc.id),
                        );
                        _bloc.add(
                          LoadMachineryBookingDetailRequested(request.id),
                        );
                      }
                    },
                  );
                }
                // Temporarily hidden: physical return flow is disabled for now.
                // if (!alloc.returnPendingConfirmation &&
                //     (alloc.returnedAt == null || alloc.returnedAt!.isEmpty)) {
                //   addBtn(
                //     actionKey: 'submit_return',
                //     label: 'Submit Physical Return',
                //     icon: Icons.assignment_return_outlined,
                //     backgroundColor: Colors.teal,
                //     onPressed: () async {
                //       final res = await showReturnActionSheet(
                //         context,
                //         isConfirm: false,
                //       );
                //       if (res != null && mounted) {
                //         setState(() => _activeActionKey = 'submit_return');
                //         _bloc.add(
                //           SubmitAllocationReturnRequested(
                //             allocationId: alloc.id,
                //             requestId: request.id,
                //             expectedVersion: alloc.version,
                //             returnedAt: res.returnedAt,
                //             returnLocation: res.returnLocation,
                //             conditionObservations: res.conditionObservations,
                //             damage: res.damage,
                //             remarks: res.remarks,
                //           ),
                //         );
                //       }
                //     },
                //   );
                // }
              }
              // Temporarily hidden: physical return confirmation is disabled for now.
              // if (alloc.returnPendingConfirmation) {
              //   addBtn(
              //     actionKey: 'confirm_return',
              //     label: 'Confirm Physical Return',
              //     icon: Icons.verified_outlined,
              //     backgroundColor: AppPalette.success,
              //     onPressed: () async {
              //       final res = await showReturnActionSheet(
              //         context,
              //         isConfirm: true,
              //       );
              //       if (res != null && mounted) {
              //         setState(() => _activeActionKey = 'confirm_return');
              //         _bloc.add(
              //           ConfirmAllocationReturnRequested(
              //             allocationId: alloc.id,
              //             requestId: request.id,
              //             expectedVersion: alloc.version,
              //             conditionObservations: res.conditionObservations,
              //             damage: res.damage,
              //             remarks: res.remarks,
              //           ),
              //         );
              //       }
              //     },
              //   );
              // }
              if (alloc.completionReviewStatus == 'DISPUTED') {
                addBtn(
                  actionKey: 'resolve_dispute',
                  label: 'Resolve Dispute',
                  icon: Icons.gavel_rounded,
                  backgroundColor: Colors.indigo,
                  onPressed: () async {
                    final res = await showResolveDisputeSheet(context);
                    if (res != null && mounted) {
                      setState(() => _activeActionKey = 'resolve_dispute');
                      _bloc.add(
                        ResolveCompletionDisputeRequested(
                          allocationId: alloc.id,
                          requestId: request.id,
                          decision: res.decision,
                          remarks: res.remarks,
                        ),
                      );
                    }
                  },
                );
              }
              break;

            case MachineryAllocationStatus.completed:
              final needsCompletionSubmit =
                  alloc.completionReviewStatus == 'RETURNED' ||
                      ((alloc.completionReviewStatus == null ||
                              alloc.completionReviewStatus == 'NONE') &&
                          !alloc.completionReportSubmitted &&
                          !_submittedCompletionAllocIds.contains(alloc.id));
              if (needsCompletionSubmit) {
                final isReturned =
                    alloc.completionReviewStatus == 'RETURNED';
                addBtn(
                  actionKey: 'completion_report',
                  label: isReturned
                      ? 'Revise & Resubmit Completion Report'
                      : 'Completion Evidence Report',
                  icon: Icons.assignment_turned_in_outlined,
                  backgroundColor: isReturned ? Colors.orange : Colors.teal,
                  onPressed: () async {
                    final submitted = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AllocationEvidenceReportScreen(
                          allocation: alloc,
                          siteId: request.siteId,
                          isCompletion: true,
                          hasHourMeter: request.machine?.hasHourMeter,
                          hasOdometer: request.machine?.hasOdometer,
                        ),
                      ),
                    );
                    if (submitted == true && mounted) {
                      setState(
                        () => _submittedCompletionAllocIds.add(alloc.id),
                      );
                      _bloc.add(
                        LoadMachineryBookingDetailRequested(request.id),
                      );
                    }
                  },
                );
              }
              if (alloc.completionReviewStatus == 'DISPUTED') {
                addBtn(
                  actionKey: 'resolve_dispute',
                  label: 'Resolve Dispute',
                  icon: Icons.gavel_rounded,
                  backgroundColor: Colors.indigo,
                  onPressed: () async {
                    final res = await showResolveDisputeSheet(context);
                    if (res != null && mounted) {
                      setState(() => _activeActionKey = 'resolve_dispute');
                      _bloc.add(
                        ResolveCompletionDisputeRequested(
                          allocationId: alloc.id,
                          requestId: request.id,
                          decision: res.decision,
                          remarks: res.remarks,
                        ),
                      );
                    }
                  },
                );
              }
              break;

            case MachineryAllocationStatus.released:
            case MachineryAllocationStatus.noShow:
            case MachineryAllocationStatus.cancelled:
              break;
          }
          addBtn(
            actionKey: 'view_review',
            label: 'View Evidence & Closure',
            icon: Icons.fact_check_outlined,
            backgroundColor: Colors.blueGrey,
            outlined: true,
            onPressed: () async {
              await Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => CompletionReviewScreen(
                    allocationId: alloc.id,
                    siteId: request.siteId,
                    isReviewer: false,
                    allowDisputeResolve: true,
                  ),
                ),
              );
              if (mounted) {
                _bloc.add(LoadMachineryBookingDetailRequested(request.id));
              }
            },
          );
        }
        break;

      case MachineryRequestStatus.draft:
      case MachineryRequestStatus.rejected:
      case MachineryRequestStatus.cancelled:
        break;
    }

    return buttons;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<MachineryBookingBloc, MachineryBookingState>(
        listener: (context, state) {
          if (!state.isActing && _activeActionKey != null) {
            setState(() => _activeActionKey = null);
          }
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: AppPalette.success,
              ),
            );
            _bloc.add(const ClearMachineryBookingMessages());
          }
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppPalette.danger,
              ),
            );
            _bloc.add(const ClearMachineryBookingMessages());
          }
        },
        builder: (context, state) {
          final request = state.selectedRequest ?? widget.initialItem;
          final primary = theme.colorScheme.primary;
          final topPad = MediaQuery.paddingOf(context).top;
          final statusSubtitle = request == null
              ? null
              : () {
                  final alloc = request.allocation;
                  final statusLabel = alloc != null && alloc.isClosureComplete
                      ? 'Closed'
                      : alloc != null && alloc.isWorkAccepted
                          ? 'Work Accepted'
                          : request.status.label;
                  return 'v${request.version} • $statusLabel';
                }();

          return Scaffold(
            body: Column(
              children: [
                // Cohesive curved primary header matching Machine Details & Fuel Detail.
                Container(
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(22),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 14),
                  child: Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              request?.code.isNotEmpty == true
                                  ? request!.code
                                  : 'Booking Details',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                height: 1.15,
                              ),
                            ),
                            if (statusSubtitle != null)
                              Text(
                                statusSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: state.isLoadingDetail
                            ? null
                            : () => _bloc.add(
                                  LoadMachineryBookingDetailRequested(
                                    widget.requestId,
                                  ),
                                ),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: state.isLoadingDetail && request == null
                      ? const Center(child: CircularProgressIndicator())
                      : request == null
                          ? Center(
                              child: CommonEmptyState(
                                icon: Icons.assignment_outlined,
                                title: 'Request Not Found',
                                message: state.errorMessage ??
                                    'Unable to load booking request details.',
                              ),
                            )
                          : Column(
                              children: [
                                if (state.isLoadingDetail || state.isActing)
                                  const LinearProgressIndicator(minHeight: 2),
                                Expanded(
                                  child: RefreshIndicator(
                                    onRefresh: () async {
                                      _bloc.add(
                                        LoadMachineryBookingDetailRequested(
                                          widget.requestId,
                                        ),
                                      );
                                    },
                                    child: ListView(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: context.w(4),
                                        vertical: 12,
                                      ),
                                      children: [
                        _buildHeaderCard(context, request, isDark),
                        if (request.allocation != null) ...[
                          const SizedBox(height: 12),
                          _buildLifecycleStepper(
                            context,
                            request.allocation!,
                            isDark,
                          ),
                        ],
                        const SizedBox(height: 16),
                        const AppSectionHeader(
                          title: 'Machine & Schedule',
                          badge: 'Booking',
                        ),
                        const SizedBox(height: 8),
                        _buildMachineScheduleCard(context, request),
                        const SizedBox(height: 16),
                        const AppSectionHeader(
                          title: 'Site, People & Work Scope',
                          badge: 'Details',
                        ),
                        const SizedBox(height: 8),
                        _buildScopeCard(context, request),
                        if (request.allocation != null) ...[
                          const SizedBox(height: 16),
                          AppSectionHeader(
                            title: 'Allocation & Custody',
                            badge: request.allocation!.isClosureComplete
                                ? 'Closed'
                                : request.allocation!.isWorkAccepted
                                    ? 'Work Accepted'
                                    : request.allocation!.status.label,
                          ),
                          const SizedBox(height: 8),
                          _buildAllocationCard(
                            context,
                            request.allocation!,
                          ),
                        ],
                        if (_buildActionButtons(
                          request,
                          state.isActing,
                        ).isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const AppSectionHeader(
                            title: 'Actions',
                            badge: 'Workflow',
                          ),
                          const SizedBox(height: 8),
                          ..._buildActionButtons(
                            request,
                            state.isActing,
                          ).map(
                                (btn) => Padding(
                              padding:
                              const EdgeInsets.only(bottom: 8),
                              child: btn,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        AppSectionHeader(
                          title: 'Timeline & History',
                          badge: '${state.history.length}',
                        ),
                        const SizedBox(height: 8),
                        if (state.history.isEmpty)
                          _buildInfoCard(
                            context,
                            children: const [
                              Padding(
                                padding:
                                EdgeInsets.symmetric(vertical: 8),
                                child: Text(
                                  'No history events recorded.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          ...state.history.map(
                                (ev) => _buildEventTile(context, ev),
                          ),
                        if (state.allocationHistory.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          AppSectionHeader(
                            title: 'Activity Log',
                            badge: '${state.allocationHistory.length}',
                          ),
                          const SizedBox(height: 8),
                          ...state.allocationHistory.map(
                            (ev) => _buildEventTile(context, ev),
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(
      BuildContext context,
      MachineryBookingRequestItem request,
      bool isDark,
      ) {
    final theme = Theme.of(context);
    final statusColor = _requestStatusColor(request.status);
    final priorityColor = _priorityColor(request.priority);
    final primary = theme.colorScheme.primary;
    final machine = request.machine;

    final decoration = BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: primary.withValues(alpha: isDark ? 0.35 : 0.25),
        width: 1.2,
      ),
    );

    final topSummary = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 84,
          height: 84,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: primary.withValues(alpha: 0.18),
            ),
          ),
          child: MachineryImageThumbnail(
            imagePath: machine?.primaryPhotoUrl ?? '',
            width: 76,
            height: 76,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      request.status.label,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (request.allocation != null &&
                      (request.allocation!.isClosureComplete ||
                          request.allocation!.isWorkAccepted))
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.success.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        request.allocation!.isClosureComplete
                            ? 'Closed'
                            : 'Work Accepted',
                        style: const TextStyle(
                          color: AppPalette.success,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: priorityColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${request.priority.label} Priority',
                      style: TextStyle(
                        color: priorityColor,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (request.operatorRequired)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Operator Required',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                request.workTitle,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (request.workDescription != null &&
                  request.workDescription!.trim().isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  request.workDescription!,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ],
    );

    if (machine == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: decoration,
        child: topSummary,
      );
    }

    final photoUrls = machine.photoUrls;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _isMachineExpanded = !_isMachineExpanded),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: decoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              topSummary,
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: isDark ? 0.14 : 0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.precision_manufacturing_outlined,
                      size: 18,
                      color: primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${machine.code} • ${machine.name}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (machine.categoryName != null ||
                              machine.manufacturer.isNotEmpty)
                            Text(
                              [
                                if (machine.categoryName != null &&
                                    machine.categoryName!.isNotEmpty)
                                  machine.categoryName!,
                                if (machine.manufacturer.isNotEmpty)
                                  '${machine.manufacturer} ${machine.model}'
                                      .trim(),
                              ].join(' • '),
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      _isMachineExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: primary,
                    ),
                  ],
                ),
              ),
              if (_isMachineExpanded) ...[
                const SizedBox(height: 12),
                if (photoUrls.length > 1) ...[
                  SizedBox(
                    height: 76,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: photoUrls.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) => MachineryImageThumbnail(
                        imagePath: photoUrls[idx],
                        width: 76,
                        height: 76,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                _buildInfoRow('Machine Code', machine.code, isBold: true),
                if (machine.categoryName != null)
                  _buildInfoRow('Category', machine.categoryName!),
                _buildInfoRow('Ownership', machine.ownershipType.label),
                if (machine.manufacturer.isNotEmpty)
                  _buildInfoRow('Manufacturer', machine.manufacturer),
                if (machine.model.isNotEmpty)
                  _buildInfoRow('Model', machine.model),
                if (machine.manufacturingYear != null)
                  _buildInfoRow('Mfg. Year', '${machine.manufacturingYear}'),
                if (machine.serialNumber.isNotEmpty)
                  _buildInfoRow(
                    'Serial No.',
                    machine.serialNumber,
                    isBold: true,
                  ),
                if (machine.registrationNumber != null &&
                    machine.registrationNumber!.isNotEmpty)
                  _buildInfoRow(
                    'Registration No.',
                    machine.registrationNumber!,
                  ),
                if (machine.engineNumber != null &&
                    machine.engineNumber!.isNotEmpty)
                  _buildInfoRow('Engine No.', machine.engineNumber!),
                if (machine.chassisNumber != null &&
                    machine.chassisNumber!.isNotEmpty)
                  _buildInfoRow('Chassis No.', machine.chassisNumber!),
                _buildInfoRow('Energy Type', machine.energyType.label),
                if (machine.tankCapacityLitres != null &&
                    machine.tankCapacityLitres!.isNotEmpty)
                  _buildInfoRow(
                    'Tank Capacity',
                    '${machine.tankCapacityLitres} L',
                  ),
                if (machine.hasHourMeter)
                  _buildInfoRow(
                    'Hour Meter',
                    machine.initialHourMeterReading ?? 'Yes',
                  ),
                if (machine.hasOdometer)
                  _buildInfoRow(
                    'Odometer',
                    machine.initialOdometerReading ?? 'Yes',
                  ),
                if (machine.initialCondition != null)
                  _buildInfoRow('Condition', machine.initialCondition!.label),
                _buildInfoRow('Machine Status', machine.status.label),
                if (machine.registerState != null)
                  _buildInfoRow('Register State', machine.registerState!.label),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMachineScheduleCard(
      BuildContext context,
      MachineryBookingRequestItem request,
      ) {
    final machineDisplay = [
      if (request.machineCode != null) request.machineCode,
      if (request.machineName != null) request.machineName,
    ].join(' • ');

    return _buildInfoCard(
      context,
      children: [
        _buildInfoRow('Request Code', request.code, isBold: true),
        _buildInfoRow('Selection Mode', request.selectionMode),
        if (machineDisplay.isNotEmpty || request.machineId != null)
          _buildInfoRow(
            'Machine',
            machineDisplay.isNotEmpty ? machineDisplay : request.machineId!,
            isBold: true,
          ),
        if (request.categoryName != null || request.categoryId != null)
          _buildInfoRow(
            'Category',
            request.categoryName ?? request.categoryId!,
          ),
        _buildInfoRow(
          'Requested Start',
          _formatDateTime(request.requestedStartAt),
        ),
        _buildInfoRow(
          'Requested End',
          _formatDateTime(request.requestedEndAt),
        ),
        if (request.decidedStartAt != null)
          _buildInfoRow(
            'Approved Start',
            _formatDateTime(request.decidedStartAt),
            isBold: true,
          ),
        if (request.decidedEndAt != null)
          _buildInfoRow(
            'Approved End',
            _formatDateTime(request.decidedEndAt),
            isBold: true,
          ),
        if (request.submittedAt != null)
          _buildInfoRow(
            'Submitted At',
            _formatDateTime(request.submittedAt),
          ),
      ],
    );
  }

  String _formatEmployee(String? name, String? code) {
    if (name == null || name.trim().isEmpty) return '';
    if (code != null && code.trim().isNotEmpty) {
      return '$name ($code)';
    }
    return name;
  }

  Widget _buildScopeCard(
      BuildContext context,
      MachineryBookingRequestItem request,
      ) {
    final qtyDisplay = request.workQuantity != null
        ? '${request.workQuantity} ${request.workQuantityUnit ?? ''}'.trim()
        : null;
    final capacityDisplay = request.capacityRequiredValue != null
        ? '${request.capacityRequiredValue} ${request.capacityRequiredUnit ?? ''}'
        .trim()
        : null;
    final locationDisplay = [
      request.workZone,
      if (request.workBlock != null && request.workBlock!.trim().isNotEmpty)
        'Block ${request.workBlock}',
      if (request.workFloor != null && request.workFloor!.trim().isNotEmpty)
        'Floor ${request.workFloor}',
      request.workLandmark,
    ].where((e) => e != null && e.trim().isNotEmpty).join(' • ');
    final gpsDisplay =
    (request.workGpsLat != null && request.workGpsLng != null)
        ? '${request.workGpsLat}, ${request.workGpsLng}'
        : null;
    final requesterDisplay = _formatEmployee(
      request.requesterName,
      request.requesterEmployeeCode,
    );
    final responsibleDisplay = _formatEmployee(
      request.responsibleEmployeeName,
      request.responsibleEmployeeCode,
    );
    final supervisorDisplay = _formatEmployee(
      request.supervisorEmployeeName,
      request.supervisorEmployeeCode,
    );

    return _buildInfoCard(
      context,
      children: [
        _buildInfoRow('Site', request.siteName ?? request.siteId),
        _buildInfoRow(
          'Requesting Dept',
          request.requestingDepartmentName ?? request.requestingDepartmentId,
        ),
        if (requesterDisplay.isNotEmpty)
          _buildInfoRow('Requester', requesterDisplay),
        if (responsibleDisplay.isNotEmpty)
          _buildInfoRow('Responsible', responsibleDisplay),
        if (supervisorDisplay.isNotEmpty)
          _buildInfoRow('Supervisor', supervisorDisplay),
        if (request.purpose != null && request.purpose!.isNotEmpty)
          _buildInfoRow('Purpose', request.purpose!),
        if (request.purposeDetails != null &&
            request.purposeDetails!.isNotEmpty)
          _buildInfoRow('Purpose Details', request.purposeDetails!),
        if (locationDisplay.isNotEmpty)
          _buildInfoRow('Work Location', locationDisplay),
        if (gpsDisplay != null) _buildInfoRow('GPS Coordinates', gpsDisplay),
        if (qtyDisplay != null) _buildInfoRow('Work Quantity', qtyDisplay),
        if (capacityDisplay != null)
          _buildInfoRow('Capacity Req.', capacityDisplay),
        if (request.estimatedProductiveMinutes != null)
          _buildInfoRow(
            'Est. Productive',
            '${request.estimatedProductiveMinutes} mins',
          ),
        if (request.attachmentRequirements.isNotEmpty)
          _buildInfoRow(
            'Attachment Req.',
            request.attachmentRequirements.join(', '),
          ),
        if (request.attachmentDocumentIds.isNotEmpty)
          _buildInfoRow(
            'Attachments',
            '${request.attachmentDocumentIds.length} document(s)',
          ),
        if (request.justification != null && request.justification!.isNotEmpty)
          _buildInfoRow('Justification', request.justification!),
        if (request.remarks != null && request.remarks!.isNotEmpty)
          _buildInfoRow('Remarks', request.remarks!),
      ],
    );
  }

  Widget _buildAllocationCard(
      BuildContext context,
      MachineryAllocationRecord alloc,
      ) {
    final reviewStatus = (alloc.completionReviewStatus ?? 'NONE').toUpperCase();
    String? bannerText;
    Color? bannerColor;
    if (alloc.isClosureComplete) {
      bannerText = 'Work accepted & booking closed.';
      bannerColor = AppPalette.success;
    } else if (alloc.isWorkAccepted) {
      bannerText = 'Work accepted & closed by requester.';
      bannerColor = AppPalette.success;
    } else if (reviewStatus == 'PENDING_REVIEW') {
      bannerText =
          'Completion report submitted — waiting for requester review.';
      bannerColor = Colors.indigo;
    } else if (reviewStatus == 'RETURNED') {
      bannerText =
          'Completion report returned for correction — please revise & resubmit.';
      bannerColor = Colors.orange;
    } else if (reviewStatus == 'DISPUTED') {
      bannerText = 'Dispute opened — independent resolution required.';
      bannerColor = AppPalette.danger;
    }

    Color reviewColor = Colors.blueGrey;
    if (reviewStatus == 'ACCEPTED') {
      reviewColor = AppPalette.success;
    } else if (reviewStatus == 'RETURNED') {
      reviewColor = Colors.orange;
    } else if (reviewStatus == 'DISPUTED') {
      reviewColor = AppPalette.danger;
    } else if (reviewStatus == 'PENDING_REVIEW') {
      reviewColor = Colors.indigo;
    }

    final closureText = alloc.isClosureComplete
        ? 'Closed'
        : alloc.isWorkAccepted
            ? 'Work Accepted'
            : 'Pending';
    final closureColor = (alloc.isClosureComplete || alloc.isWorkAccepted)
        ? AppPalette.success
        : Colors.orange;

    return _buildInfoCard(
      context,
      children: [
        if (bannerText != null && bannerColor != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: bannerColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: bannerColor.withValues(alpha: 0.35)),
            ),
            child: Text(
              bannerText,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: bannerColor,
              ),
            ),
          ),
        _buildInfoRow('Allocation Code', alloc.code, isBold: true),
        _buildInfoRow('Status', alloc.status.label, isBold: true),
        _buildInfoRow(
          'Custody',
          alloc.custodyOpen ? 'Open' : 'Closed',
        ),
        if (alloc.operatorState != null && alloc.operatorState!.isNotEmpty)
          _buildInfoRow(
            'Operator State',
            _formatReadableLabel(alloc.operatorState!),
          ),
        if (alloc.operatorName != null && alloc.operatorName!.isNotEmpty)
          _buildInfoRow(
            'Operator',
            alloc.operatorCode != null && alloc.operatorCode!.isNotEmpty
                ? '${alloc.operatorName} (${alloc.operatorCode})'
                : alloc.operatorName!,
          ),
        if (alloc.overdue)
          _buildInfoRow(
            'Schedule Status',
            'Overdue',
            isBold: true,
            valueColor: AppPalette.danger,
          ),
        if (alloc.completionReviewStatus != null &&
            alloc.completionReviewStatus!.isNotEmpty &&
            reviewStatus != 'NONE')
          _buildInfoRow(
            'Completion Review',
            _formatReadableLabel(alloc.completionReviewStatus!),
            isBold: true,
            valueColor: reviewColor,
          ),
        if (alloc.workAcceptedAt != null)
          _buildInfoRow(
            'Work Accepted',
            _formatDateTime(alloc.workAcceptedAt),
            valueColor: AppPalette.success,
          ),
        _buildInfoRow(
          'Closure',
          closureText,
          isBold: true,
          valueColor: closureColor,
        ),
        if (alloc.reservedStartAt != null)
          _buildInfoRow(
            'Reserved Start',
            _formatDateTime(alloc.reservedStartAt),
          ),
        if (alloc.reservedEndAt != null)
          _buildInfoRow(
            'Reserved End',
            _formatDateTime(alloc.reservedEndAt),
          ),
        if (alloc.bufferBeforeMinutes != null ||
            alloc.bufferAfterMinutes != null)
          _buildInfoRow(
            'Prep & Cleanup Buffer (Before / After)',
            '${alloc.bufferBeforeMinutes ?? 0} min / ${alloc.bufferAfterMinutes ?? 0} min',
          ),
        if (alloc.effectiveStartAt != null || alloc.effectiveEndAt != null)
          _buildInfoRow(
            'Blocked Window (Incl. Buffer)',
            '${_formatDateTime(alloc.effectiveStartAt)} → ${_formatDateTime(alloc.effectiveEndAt)}',
          ),
        if (alloc.requestedEndAtExtension != null)
          _buildInfoRow(
            'Extension Requested',
            _formatDateTime(alloc.requestedEndAtExtension),
            isBold: true,
          ),
        if (alloc.handoverAt != null)
          _buildInfoRow('Handover At', _formatDateTime(alloc.handoverAt)),
        if (alloc.workStartedAt != null)
          _buildInfoRow('Work Started', _formatDateTime(alloc.workStartedAt)),
        if (alloc.workFinishedAt != null)
          _buildInfoRow(
            'Work Finished',
            _formatDateTime(alloc.workFinishedAt),
          ),
        if (alloc.returnedAt != null)
          _buildInfoRow('Returned At', _formatDateTime(alloc.returnedAt)),
        if (alloc.returnConfirmedAt != null)
          _buildInfoRow(
            'Return Confirmed',
            _formatDateTime(alloc.returnConfirmedAt),
          ),
        if (alloc.actualReleaseAt != null)
          _buildInfoRow(
            'Released At',
            _formatDateTime(alloc.actualReleaseAt),
          ),
      ],
    );
  }

  Widget _buildLifecycleStepper(
    BuildContext context,
    MachineryAllocationRecord alloc,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    const steps = [
      'Reserved',
      'Handed Over',
      'In Use',
      'Work Finished',
      'Return Submitted',
      'Completed',
    ];

    int activeStep;
    if (alloc.isClosureComplete ||
        alloc.status == MachineryAllocationStatus.released) {
      activeStep = 5;
    } else if (alloc.returnedAt != null && alloc.returnedAt!.isNotEmpty) {
      activeStep = 4;
    } else if (alloc.workFinishedAt != null &&
        alloc.workFinishedAt!.isNotEmpty) {
      activeStep = 3;
    } else if (alloc.status == MachineryAllocationStatus.inUse ||
        (alloc.workStartedAt != null && alloc.workStartedAt!.isNotEmpty)) {
      activeStep = 2;
    } else if (alloc.status == MachineryAllocationStatus.handedOver ||
        (alloc.handoverAt != null && alloc.handoverAt!.isNotEmpty)) {
      activeStep = 1;
    } else {
      activeStep = 0;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.4 : 0.6),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              Builder(
                builder: (_) {
                  final isCurrent = i == activeStep;
                  final isDone = i < activeStep;
                  final circleColor = isCurrent || isDone
                      ? primary
                      : theme.colorScheme.surfaceContainerHighest;
                  final textColor = isCurrent
                      ? primary
                      : isDone
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant;
                  return Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: circleColor,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: isDone
                            ? const Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: Colors.white,
                              )
                            : Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: isCurrent
                                      ? Colors.white
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        steps[i],
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: isCurrent || isDone
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (i < steps.length - 1)
                Container(
                  width: 18,
                  height: 1.5,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: i < activeStep
                      ? primary
                      : theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.55),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatReadableLabel(String raw) {
    final words = raw
        .trim()
        .replaceAll('_', ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty);
    return words
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  Widget _buildEventTile(
      BuildContext context,
      MachineryBookingHistoryEvent ev,
      ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final fromLabel =
        ev.fromStatus != null ? _formatReadableLabel(ev.fromStatus!) : 'Start';
    final toLabel =
        ev.toStatus != null ? _formatReadableLabel(ev.toStatus!) : '';
    final transition = (ev.fromStatus != null || ev.toStatus != null)
        ? '$fromLabel → $toLabel'.trim()
        : null;
    final actorLabel = (ev.actorName != null && ev.actorName!.isNotEmpty)
        ? (ev.actorEmployeeCode != null
        ? '${ev.actorName} (${ev.actorEmployeeCode})'
        : ev.actorName!)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.45 : 0.6),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.history_rounded, size: 16, color: primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _formatReadableLabel(ev.eventType),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (transition != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          transition,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: primary,
                          ),
                        ),
                      ),
                  ],
                ),
                if (ev.message != null && ev.message!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(ev.message!, style: const TextStyle(fontSize: 11.2)),
                ],
                const SizedBox(height: 3),
                Text(
                  [
                    if (actorLabel != null) actorLabel,
                    if (ev.createdAt.isNotEmpty) _formatDateTime(ev.createdAt),
                  ].join(' • '),
                  style: TextStyle(
                    fontSize: 10.3,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
      BuildContext context, {
        required List<Widget> children,
      }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.45 : 0.65),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 1,
                color: theme.colorScheme.outlineVariant
                    .withValues(alpha: isDark ? 0.25 : 0.4),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                color: valueColor,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
