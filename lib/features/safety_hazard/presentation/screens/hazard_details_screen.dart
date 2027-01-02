import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_bloc.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/bloc/hazard_state.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/engineer_resolution_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/report_hazard_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/screens/safety_verification_screen.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/escalate_hazard_dialog.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_document_image.dart';

class HazardDetailsScreen extends StatefulWidget {
  final String hazardId;
  final int initialTab;

  const HazardDetailsScreen({
    super.key,
    required this.hazardId,
    this.initialTab = 0,
  });

  @override
  State<HazardDetailsScreen> createState() => _HazardDetailsScreenState();
}

class _HazardDetailsScreenState extends State<HazardDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    )..addListener(() {
        if (mounted) setState(() {});
      });
    context.read<HazardBloc>()
      ..add(SelectHazard(widget.hazardId))
      ..add(LoadDetailHazardLifecycle(widget.hazardId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showEscalateDialog(BuildContext context, Hazard hazard, AuthUser user) {
    showDialog<void>(
      context: context,
      builder: (_) => EscalateHazardDialog(
        hazard: hazard,
        onEscalate: (reason) {
          context.read<HazardBloc>().add(
            EscalateHazardEvent(
              hazardId: hazard.id,
              reason: reason,
              escalatedBy: user.name,
              escalatedByRole: user.role,
            ),
          );
        },
      ),
    );
  }

  void _showReturnToWorkDialog(
    BuildContext context,
    Hazard hazard,
    AuthUser user,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppPalette.success),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                SafetyHazardStrings.liftWorkStoppage,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to authorize resumption of work for ${hazard.workArea}?\n\nThis will record a signed Return to Work event in the audit trail.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(SafetyHazardStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<HazardBloc>().add(
                ReturnToWorkEvent(
                  hazardId: hazard.id,
                  authorizedBy: user.name,
                  authorizedByRole: user.role,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.success,
              foregroundColor: Colors.white,
            ),
            child: const Text(SafetyHazardStrings.authorizeReturnToWork),
          ),
        ],
      ),
    );
  }

  Future<void> _showReviewDialog(BuildContext context, Hazard hazard) async {
    final notesController = TextEditingController();
    String selectedStatus = hazard.apiStatus == 'OPEN'
        ? 'MITIGATED'
        : 'MITIGATED';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text(SafetyHazardStrings.reviewMitigateHazard),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedStatus,
                decoration: const InputDecoration(
                  labelText: SafetyHazardStrings.targetStatus,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'UNDER_REVIEW',
                    child: Text(SafetyHazardStrings.statusUnderReview),
                  ),
                  DropdownMenuItem(
                    value: 'MITIGATED',
                    child: Text(SafetyHazardStrings.statusMitigated),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedStatus = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: SafetyHazardStrings.reviewMitigationNotes,
                  hintText: SafetyHazardStrings.reviewNotesHint,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(AppStrings.cancel),
            ),
            FilledButton(
              onPressed: () {
                final notes = notesController.text.trim();
                Navigator.of(ctx).pop();
                context.read<HazardBloc>().add(
                  ReviewHazardEvent(
                    hazardId: hazard.id,
                    status: selectedStatus,
                    notes: notes.isNotEmpty
                        ? notes
                        : 'Reviewed on site ($selectedStatus)',
                    expectedVersion: hazard.version,
                  ),
                );
              },
              child: const Text(SafetyHazardStrings.submitReview),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(
      const Duration(milliseconds: 500),
      notesController.dispose,
    );
  }

  Future<void> _showCloseDialog(BuildContext context, Hazard hazard) async {
    final notes = await showPopoverDialog<String>(
      context: context,
      builder: (_) => const _HazardNoteDialog(
        title: SafetyHazardStrings.closeHazard,
        labelText: SafetyHazardStrings.closureNotes,
        hintText: SafetyHazardStrings.closureNotesHint,
        confirmLabel: 'Close Hazard',
        confirmColor: AppPalette.success,
      ),
    );
    if (notes == null || !context.mounted) return;
    context.read<HazardBloc>().add(
      CloseHazardEvent(
        hazardId: hazard.id,
        closureNotes: notes.isNotEmpty ? notes : 'Verified safe on site',
        expectedVersion: hazard.version,
      ),
    );
  }

  Future<void> _showProgressDialog(BuildContext context, Hazard hazard) async {
    final note = await showPopoverDialog<String>(
      context: context,
      builder: (_) => const _HazardNoteDialog(
        title: 'Update Hazard Progress',
        labelText: 'Progress Note',
        hintText: 'e.g., Area barricaded, replacing planks',
        confirmLabel: 'Save Progress',
      ),
    );
    if (note == null || !context.mounted) return;
    context.read<HazardBloc>().add(
      StartHazardProgressEvent(
        hazardId: hazard.id,
        note: note.isNotEmpty ? note : 'Work started on hazard mitigation',
        expectedVersion: hazard.version,
      ),
    );
  }

  Future<void> _showReopenDialog(BuildContext context, Hazard hazard) async {
    final reason = await showPopoverDialog<String>(
      context: context,
      builder: (_) => const _HazardNoteDialog(
        title: 'Reopen Hazard',
        labelText: 'Reopen Reason *',
        hintText: 'Why is this hazard being reopened?',
        confirmLabel: 'Reopen',
        confirmColor: AppPalette.danger,
        requiredError: 'Please enter a reason to reopen.',
      ),
    );
    if (reason == null || reason.isEmpty || !context.mounted) return;
    context.read<HazardBloc>().add(
      ReopenHazardEvent(
        hazardId: hazard.id,
        reason: reason,
        expectedVersion: hazard.version,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocListener<HazardBloc, HazardState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppPalette.danger,
            ),
          );
          context.read<HazardBloc>().add(const ClearHazardMessages());
        } else if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppPalette.success,
            ),
          );
          context.read<HazardBloc>().add(const ClearHazardMessages());
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          final currentUser = authState.user ?? const AuthUser.empty();

          return BlocBuilder<HazardBloc, HazardState>(
            builder: (context, state) {
              final hazard = state.allHazards.firstWhere(
                (h) => h.id == widget.hazardId,
                orElse: () =>
                    state.selectedHazard ??
                    Hazard(
                      id: widget.hazardId,
                      title: SafetyHazardStrings.loading,
                      category: HazardCategory.workingAtHeight,
                      site: '',
                      workArea: '',
                      exactLocation: '',
                      description: '',
                      severity: HazardSeverity.medium,
                      priority: HazardPriority.p3Normal,
                      reportedBy: '',
                      reportedByRole: '',
                      reportedAt: DateTime.now(),
                      immediateControls: '',
                      targetResolutionDate: DateTime.now(),
                    ),
              );

              final severityColor = _severityColor(hazard.severity);
              final statusColor = _statusColor(hazard.workflowStatus);

              final canResolve =
                  (currentUser.roleType == UserRole.siteEngineer ||
                      currentUser.roleType == UserRole.admin) &&
                  (hazard.workflowStatus == HazardWorkflowStatus.assigned ||
                      hazard.workflowStatus ==
                          HazardWorkflowStatus.correctionRequired);

              final isCreator = hazard.isCreatedBy(
                employeeId: currentUser.employeeId,
                principalId: currentUser.id,
              );

              final canVerify =
                  isCreator &&
                  (hazard.workflowStatus ==
                          HazardWorkflowStatus.resolutionSubmitted ||
                      hazard.workflowStatus ==
                          HazardWorkflowStatus.underVerification);

              final canReviewOrClose =
                  isCreator &&
                  (authState.access.hasOperation('SAFETY_HAZARD_REVIEW') ||
                      currentUser.roleType == UserRole.safetyOfficer ||
                      currentUser.roleType == UserRole.safetyManager ||
                      currentUser.roleType == UserRole.admin);

              final primary = theme.colorScheme.primary;
              final topPad = MediaQuery.paddingOf(context).top;
              final timelineCount = state.detailLifecycleItems.isNotEmpty
                  ? state.detailLifecycleItems.length
                  : hazard.timeline.length;

              return Scaffold(
                bottomNavigationBar: _buildBottomActionBar(
                  context: context,
                  hazard: hazard,
                  user: currentUser,
                  canResolve: canResolve,
                  canVerify: canVerify,
                  canReviewOrClose: canReviewOrClose,
                  isSubmitting: state.isSubmitting,
                ),
                body: Column(
                  children: [
                    // Compact curved primary header with segmented pill tabs
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(20),
                        ),
                      ),
                      padding: EdgeInsets.fromLTRB(14, topPad + 6, 14, 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => Navigator.of(context).maybePop(),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.black.withValues(alpha: 0.16),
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
                                      hazard.displayCode,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w800,
                                        fontFamily: 'monospace',
                                        color: Colors.white,
                                        height: 1.15,
                                      ),
                                    ),
                                    Text(
                                      hazard.category.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white
                                            .withValues(alpha: 0.85),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (hazard.apiStatus.toUpperCase() == 'OPEN' &&
                                  isCreator) ...[
                                const SizedBox(width: 6),
                                Tooltip(
                                  message: 'Edit Hazard',
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => ReportHazardScreen(
                                            editingHazard: hazard,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withValues(alpha: 0.16),
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.edit_outlined,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(width: 6),
                              Tooltip(
                                message: SafetyHazardStrings.escalateHazard,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => _showEscalateDialog(
                                    context,
                                    hazard,
                                    currentUser,
                                  ),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.campaign_outlined,
                                      color: Colors.white,
                                      size: 19,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: AnimatedBuilder(
                              animation: _tabController,
                              builder: (context, _) {
                                final tabs = [
                                  'Details',
                                  'Timeline ($timelineCount)',
                                ];
                                return Row(
                                  children: [
                                    for (var i = 0; i < tabs.length; i++)
                                      Expanded(
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(9),
                                          onTap: () =>
                                              _tabController.animateTo(i),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 160,
                                            ),
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: _tabController.index == i
                                                  ? Colors.white
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(9),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              tabs[i],
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: _tabController.index == i
                                                    ? primary
                                                    : Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (state.status == HazardStatus.loading)
                      const LinearProgressIndicator(minHeight: 2),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          RefreshIndicator(
                            onRefresh: () async {
                              final bloc = context.read<HazardBloc>();
                              bloc.add(SelectHazard(widget.hazardId));
                              await bloc.stream.firstWhere(
                                (s) => s.status != HazardStatus.loading,
                              );
                            },
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                12,
                                10,
                                12,
                                16,
                              ),
                              children: [
                                _buildTopStatusBanner(
                                  hazard,
                                  severityColor,
                                  statusColor,
                                  isDark,
                                ),

                                const SizedBox(height: 10),

                                _buildSectionCard(
                                  title:
                                      SafetyHazardStrings.txt1HazardInformation,
                                  icon: Icons.info_outline_rounded,
                                  children: [
                                    _buildDetailRow(
                                      SafetyHazardStrings.hazardId,
                                      hazard.displayCode,
                                      isMonospace: true,
                                    ),
                                    _buildDetailRow(
                                      SafetyHazardStrings.title,
                                      hazard.title,
                                    ),
                                    _buildDetailRow(
                                      SafetyHazardStrings.category,
                                      hazard.category.label,
                                    ),
                                    _buildDetailRow(
                                      SafetyHazardStrings.severity,
                                      hazard.severity.label,
                                      badgeColor: severityColor,
                                    ),
                                    _buildDetailRow(
                                      SafetyHazardStrings.priority,
                                      hazard.priority.label,
                                    ),
                                    _buildDetailRow(
                                      'Status',
                                      hazard.displayStatusLabel,
                                      badgeColor: statusColor,
                                    ),
                                    _buildDetailRow(
                                      'Reported By',
                                      hazard.reportedBy,
                                    ),
                                    if (hazard.reportingDepartmentName !=
                                            null &&
                                        hazard
                                            .reportingDepartmentName!
                                            .isNotEmpty)
                                      _buildDetailRow(
                                        'Reporting Department',
                                        hazard.reportingDepartmentName!,
                                      ),
                                    _buildDetailRow(
                                      'Reported Date',
                                      DateFormat(
                                        'dd MMM yyyy, hh:mm a',
                                      ).format(hazard.reportedAt),
                                    ),
                                    _buildDetailRow(
                                      'Target Resolution SLA',
                                      DateFormat(
                                        'dd MMM yyyy, hh:mm a',
                                      ).format(hazard.targetResolutionDate),
                                      textColor: hazard.isOverdue
                                          ? AppPalette.danger
                                          : null,
                                      suffixBadge: hazard.isOverdue
                                          ? 'OVERDUE'
                                          : null,
                                    ),
                                    if (hazard.projectName != null &&
                                        hazard.projectName!.isNotEmpty)
                                      _buildDetailRow(
                                        'Project',
                                        hazard.projectName!,
                                      ),
                                    if (hazard.observedAt != null)
                                      _buildDetailRow(
                                        'Observed At',
                                        '${DateFormat('dd MMM yyyy, hh:mm a').format(hazard.observedAt!.toLocal())}${(hazard.observedTimezone ?? '').isNotEmpty ? ' (${hazard.observedTimezone})' : ''}',
                                      ),
                                    if (hazard.workActivity != null &&
                                        hazard.workActivity!.isNotEmpty)
                                      _buildDetailRow(
                                        'Work Activity',
                                        hazard.workActivity!,
                                      ),
                                    if (hazard.linkedEquipment != null &&
                                        hazard.linkedEquipment!.isNotEmpty)
                                      _buildDetailRow(
                                        'Linked Equipment',
                                        hazard.linkedEquipment!,
                                      ),
                                    if (hazard.additionalRemarks != null &&
                                        hazard.additionalRemarks!.isNotEmpty)
                                      _buildDetailRow(
                                        'Additional Remarks',
                                        hazard.additionalRemarks!,
                                      ),
                                  ],
                                ),

                                const SizedBox(height: 14),

                                _buildSectionCard(
                                  title:
                                      SafetyHazardStrings.txt2LocationEvidence,
                                  icon: Icons.location_on_outlined,
                                  children: [
                                    _buildDetailRow(
                                      SafetyHazardStrings.site,
                                      hazard.site,
                                    ),
                                    if (hazard.floor != null &&
                                        hazard.floor!.isNotEmpty)
                                      _buildDetailRow('Floor', hazard.floor!),
                                    if (hazard.zone != null &&
                                        hazard.zone!.isNotEmpty)
                                      _buildDetailRow('Zone', hazard.zone!),
                                    _buildDetailRow(
                                      SafetyHazardStrings.workArea,
                                      hazard.workArea,
                                    ),
                                    _buildDetailRow(
                                      'Exact Location',
                                      hazard.exactLocation,
                                    ),
                                    if (hazard.gpsLat != null &&
                                        hazard.gpsLng != null)
                                      _buildDetailRow(
                                        'GPS Coordinates',
                                        '${hazard.gpsLat!.toStringAsFixed(6)}, ${hazard.gpsLng!.toStringAsFixed(6)}',
                                        isMonospace: true,
                                      ),
                                    _buildDetailRow(
                                      'Description',
                                      hazard.description,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      SafetyHazardStrings.initialEvidencePhotos,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    if (hazard.documentIds.isEmpty &&
                                        hazard.attachments.isEmpty)
                                      const Text(
                                        SafetyHazardStrings
                                            .noPhotosAttachedAtInitialReporting,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      )
                                    else
                                      SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children:
                                              (hazard.attachments.isNotEmpty
                                                      ? hazard.attachments
                                                      : hazard.documentIds)
                                                  .map((ref) {
                                                    return Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            right: 8,
                                                          ),
                                                      child: HazardDocumentImage(
                                                        hazardId: hazard.id,
                                                        documentIdOrUrl: ref,
                                                        width: 100,
                                                        height: 85,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                      ),
                                                    );
                                                  })
                                                  .toList(),
                                        ),
                                      ),
                                  ],
                                ),

                                const SizedBox(height: 14),

                                _buildSectionCard(
                                  title: SafetyHazardStrings.txt3RiskAssessment,
                                  icon: Icons.shield_outlined,
                                  children: [
                                    _buildDetailRow(
                                      'Severity Rating',
                                      hazard.severity.label,
                                      badgeColor: severityColor,
                                    ),
                                    _buildDetailRow(
                                      'Work Stoppage Applied',
                                      hazard.workStoppageRequired
                                          ? SafetyHazardStrings
                                                .yesWorkHaltingEnforced
                                          : SafetyHazardStrings.no,
                                      textColor: hazard.workStoppageRequired
                                          ? AppPalette.danger
                                          : null,
                                    ),
                                    if (hazard.immediateRisks.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      const Text(
                                        SafetyHazardStrings
                                            .immediateRisksIdentified,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: hazard.immediateRisks.map((
                                          risk,
                                        ) {
                                          return Chip(
                                            label: Text(
                                              risk,
                                              style: const TextStyle(
                                                fontSize: 11,
                                              ),
                                            ),
                                            visualDensity:
                                                VisualDensity.compact,
                                            backgroundColor: severityColor
                                                .withValues(alpha: 0.1),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ],
                                ),

                                const SizedBox(height: 14),

                                _buildSectionCard(
                                  title:
                                      SafetyHazardStrings.txt4ImmediateControls,
                                  icon: Icons.handyman_outlined,
                                  children: [
                                    Text(
                                      hazard.immediateControls.isNotEmpty
                                          ? hazard.immediateControls
                                          : 'No immediate control measures entered.',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 14),

                                _buildSectionCard(
                                  title: SafetyHazardStrings.txt5Assignment,
                                  icon: Icons.engineering_outlined,
                                  children: [
                                    _buildDetailRow(
                                      'Assigned Site Engineer',
                                      (hazard.assignedSiteEngineer ?? '')
                                              .trim()
                                              .isNotEmpty
                                          ? hazard.assignedSiteEngineer!
                                          : hazard.reportedBy,
                                    ),
                                    _buildDetailRow(
                                      'Target Audience',
                                      switch (hazard.audienceMode
                                          .toUpperCase()) {
                                        'EMPLOYEES' =>
                                          hazard
                                                  .audienceEmployeeNames
                                                  .isNotEmpty
                                              ? hazard.audienceEmployeeNames
                                                    .join(', ')
                                              : (hazard
                                                        .audienceEmployeeIds
                                                        .isNotEmpty
                                                    ? '${hazard.audienceEmployeeIds.length} Employee(s)'
                                                    : 'Selected Employees'),
                                        'DEPARTMENT' =>
                                          hazard.audienceDepartmentName ??
                                              hazard.audienceDepartmentId ??
                                              'Department',
                                        _ => 'All at Site',
                                      },
                                    ),
                                    if (hazard.assignmentDate != null)
                                      _buildDetailRow(
                                        'Assignment Date',
                                        DateFormat(
                                          'dd MMM yyyy, hh:mm a',
                                        ).format(hazard.assignmentDate!),
                                      ),
                                    _buildDetailRow(
                                      'Resolution Status',
                                      hazard.resolutionStatus.label,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 14),

                                _buildSectionCard(
                                  title: SafetyHazardStrings
                                      .txt6ResolutionEvidence,
                                  icon: Icons.build_circle_outlined,
                                  children: [
                                    if (hazard.resolution == null &&
                                        (hazard.resolutionNotes == null ||
                                            hazard.resolutionNotes!.isEmpty) &&
                                        hazard.resolutionDocumentIds.isEmpty)
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.withValues(
                                            alpha: 0.08,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.pending_actions_rounded,
                                              color: Colors.grey,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                hazard.assignedSiteEngineer !=
                                                        null
                                                    ? 'Awaiting resolution submission by ${hazard.assignedSiteEngineer}.'
                                                    : 'Pending assignment to Site Engineer.',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else if (hazard.resolution == null) ...[
                                      if (hazard.resolutionSubmittedAt != null)
                                        _buildDetailRow(
                                          'Submitted At',
                                          DateFormat(
                                            'dd MMM yyyy, hh:mm a',
                                          ).format(
                                            hazard.resolutionSubmittedAt!
                                                .toLocal(),
                                          ),
                                        ),
                                      if (hazard.resolutionNotes != null &&
                                          hazard.resolutionNotes!.isNotEmpty)
                                        _buildDetailRow(
                                          SafetyHazardStrings.resolutionNotes,
                                          hazard.resolutionNotes!,
                                        ),
                                      if (hazard
                                              .resolutionDocumentIds
                                              .isNotEmpty ||
                                          hazard
                                              .resolutionDocumentUrls
                                              .isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        const Text(
                                          SafetyHazardStrings.afterResolution,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children:
                                                (hazard
                                                            .resolutionDocumentUrls
                                                            .isNotEmpty
                                                        ? hazard
                                                              .resolutionDocumentUrls
                                                        : hazard
                                                              .resolutionDocumentIds)
                                                    .map((docRef) {
                                                      return Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              right: 8,
                                                            ),
                                                        child: HazardDocumentImage(
                                                          hazardId: hazard.id,
                                                          documentIdOrUrl:
                                                              docRef,
                                                          width: 100,
                                                          height: 85,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                      );
                                                    })
                                                    .toList(),
                                          ),
                                        ),
                                      ],
                                    ] else ...[
                                      _buildDetailRow(
                                        SafetyHazardStrings.workCompleted1,
                                        hazard.resolution!.workCompleted,
                                      ),
                                      if (hazard.resolution!.rootCause != null)
                                        _buildDetailRow(
                                          'Root Cause',
                                          hazard.resolution!.rootCause!,
                                        ),
                                      _buildDetailRow(
                                        SafetyHazardStrings.resolutionNotes,
                                        hazard.resolution!.resolutionNotes,
                                      ),
                                      _buildDetailRow(
                                        'Completion Date',
                                        DateFormat(
                                          'dd MMM yyyy, hh:mm a',
                                        ).format(
                                          hazard.resolution!.completionDate,
                                        ),
                                      ),
                                      _buildDetailRow(
                                        SafetyHazardStrings.submittedBy,
                                        '${hazard.resolution!.submittedBy} (${hazard.resolution!.submittedByRole})',
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        SafetyHazardStrings
                                            .beforeAfterPhotoEvidence,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Container(
                                              height: 90,
                                              decoration: BoxDecoration(
                                                color: Colors.red.withValues(
                                                  alpha: 0.08,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: Colors.red.withValues(
                                                    alpha: 0.3,
                                                  ),
                                                ),
                                              ),
                                              child: const Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.broken_image_outlined,
                                                    color: Colors.red,
                                                    size: 24,
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    SafetyHazardStrings.before,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Container(
                                              height: 90,
                                              decoration: BoxDecoration(
                                                color: Colors.green.withValues(
                                                  alpha: 0.08,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: Colors.green
                                                      .withValues(alpha: 0.3),
                                                ),
                                              ),
                                              child: const Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.verified_rounded,
                                                    color: Colors.green,
                                                    size: 24,
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    SafetyHazardStrings
                                                        .afterResolution,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.green,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (hazard
                                          .resolution!
                                          .supportingDocuments
                                          .isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        const Text(
                                          SafetyHazardStrings
                                              .supportingDocuments,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        ...hazard
                                            .resolution!
                                            .supportingDocuments
                                            .map(
                                              (doc) => Row(
                                                children: [
                                                  const Icon(
                                                    Icons
                                                        .insert_drive_file_outlined,
                                                    size: 14,
                                                    color: Colors.blue,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(
                                                      doc,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.blue,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                      ],
                                    ],
                                  ],
                                ),

                                const SizedBox(height: 14),

                                _buildSectionCard(
                                  title: SafetyHazardStrings
                                      .txt7SafetyVerification,
                                  icon: Icons.verified_outlined,
                                  children: [
                                    if (hazard.verification == null) ...[
                                      if ((hazard.returnReason ?? '')
                                              .isNotEmpty ||
                                          (hazard.reviewNotes ?? '')
                                              .isNotEmpty ||
                                          (hazard.closureNotes ?? '')
                                              .isNotEmpty ||
                                          (hazard.reopenReason ?? '')
                                              .isNotEmpty) ...[
                                        if ((hazard.returnReason ?? '')
                                            .isNotEmpty) ...[
                                          _buildDetailRow(
                                            'Verification Result',
                                            SafetyHazardStrings
                                                .rejectedReturnedForCorrection,
                                            badgeColor: AppPalette.danger,
                                          ),
                                          _buildDetailRow(
                                            'Return Reason',
                                            hazard.returnReason!,
                                          ),
                                          if (hazard.returnCount > 0)
                                            _buildDetailRow(
                                              'Return Count',
                                              '${hazard.returnCount}',
                                            ),
                                        ],
                                        if ((hazard.reviewNotes ?? '')
                                            .isNotEmpty) ...[
                                          _buildDetailRow(
                                            'Review Notes',
                                            hazard.reviewNotes!,
                                          ),
                                          if (hazard.reviewedAt != null)
                                            _buildDetailRow(
                                              'Reviewed At',
                                              DateFormat(
                                                'dd MMM yyyy, hh:mm a',
                                              ).format(
                                                hazard.reviewedAt!.toLocal(),
                                              ),
                                            ),
                                        ],
                                        if ((hazard.closureNotes ?? '')
                                            .isNotEmpty) ...[
                                          _buildDetailRow(
                                            'Closure Notes',
                                            hazard.closureNotes!,
                                          ),
                                          if (hazard.closedAt != null)
                                            _buildDetailRow(
                                              'Closed At',
                                              DateFormat(
                                                'dd MMM yyyy, hh:mm a',
                                              ).format(
                                                hazard.closedAt!.toLocal(),
                                              ),
                                            ),
                                        ],
                                        if ((hazard.reopenReason ?? '')
                                            .isNotEmpty)
                                          _buildDetailRow(
                                            'Reopen Reason',
                                            hazard.reopenReason!,
                                          ),
                                      ] else
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.withValues(
                                              alpha: 0.08,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.shield_outlined,
                                                color: Colors.grey,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  hazard.workflowStatus ==
                                                          HazardWorkflowStatus
                                                              .resolutionSubmitted
                                                      ? SafetyHazardStrings
                                                            .resolutionSubmittedReady
                                                      : SafetyHazardStrings
                                                            .verificationWillCommence,
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ] else ...[
                                      _buildDetailRow(
                                        'Verification Result',
                                        hazard.verification!.isApproved
                                            ? SafetyHazardStrings
                                                  .approvedVerified
                                            : SafetyHazardStrings
                                                  .rejectedReturnedForCorrection,
                                        badgeColor:
                                            hazard.verification!.isApproved
                                            ? AppPalette.success
                                            : AppPalette.danger,
                                      ),
                                      _buildDetailRow(
                                        SafetyHazardStrings.verificationNotes,
                                        hazard.verification!.verificationNotes,
                                      ),
                                      _buildDetailRow(
                                        SafetyHazardStrings.verifiedBy,
                                        '${hazard.verification!.verifiedBy} (${hazard.verification!.verifiedByRole})',
                                      ),
                                      _buildDetailRow(
                                        'Verification Timestamp',
                                        DateFormat(
                                          'dd MMM yyyy, hh:mm a',
                                        ).format(
                                          hazard
                                              .verification!
                                              .verificationTimestamp,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        SafetyHazardStrings
                                            .correctiveChecklistVerification,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      ...hazard
                                          .verification!
                                          .checklistItems
                                          .entries
                                          .map(
                                            (e) => Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 2,
                                                  ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    e.value
                                                        ? Icons
                                                              .check_circle_rounded
                                                        : Icons.cancel_rounded,
                                                    size: 14,
                                                    color: e.value
                                                        ? AppPalette.success
                                                        : AppPalette.danger,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: Text(
                                                      e.key,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: e.value
                                                            ? null
                                                            : AppPalette.danger,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                    ],
                                  ],
                                ),

                                const SizedBox(height: 14),

                                _buildSectionCard(
                                  title:
                                      '8. Progress & Activity Reports (${hazard.timeline.length})',
                                  icon: Icons.timeline_rounded,
                                  children: [
                                    if (hazard.timeline.isEmpty)
                                      const Text(
                                        'No progress or activity reports recorded yet.',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: Colors.grey,
                                        ),
                                      )
                                    else
                                      ...hazard.timeline.map((evt) {
                                        final color = _timelineColor(
                                          evt.eventType,
                                        );
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: color.withValues(
                                                alpha: 0.06,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: color.withValues(
                                                  alpha: 0.25,
                                                ),
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Icon(
                                                      _timelineIcon(
                                                        evt.eventType,
                                                      ),
                                                      size: 14,
                                                      color: color,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: Text(
                                                        evt.title,
                                                        style: TextStyle(
                                                          fontSize: 12.5,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: color,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      DateFormat(
                                                        'dd MMM, hh:mm a',
                                                      ).format(
                                                        evt.timestamp.toLocal(),
                                                      ),
                                                      style: const TextStyle(
                                                        fontSize: 10.5,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                if (evt.description
                                                    .trim()
                                                    .isNotEmpty) ...[
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    evt.description,
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      height: 1.35,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                  ],
                                ),

                                const SizedBox(height: 40),
                              ],
                            ),
                          ),

                          RefreshIndicator(
                            onRefresh: () async {
                              final bloc = context.read<HazardBloc>();
                              bloc.add(
                                LoadDetailHazardLifecycle(
                                  widget.hazardId,
                                  eventType: state.detailEventTypeFilter,
                                ),
                              );
                              await bloc.stream.firstWhere(
                                (s) => !s.isLoadingDetailLifecycle,
                              );
                            },
                            child: _buildActivityTimelineView(
                              hazard,
                              state,
                              isDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTopStatusBanner(
    Hazard hazard,
    Color severityColor,
    Color statusColor,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hazard.isOverdue
              ? AppPalette.danger
              : (Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                ),
                child: Text(
                  hazard.displayStatusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: severityColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: severityColor.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  hazard.severity.label.toUpperCase(),
                  style: TextStyle(
                    color: severityColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              if (hazard.isOverdue)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.danger,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    SafetyHazardStrings.overdue,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          if (hazard.workStoppageRequired) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppPalette.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.front_hand_rounded,
                    color: AppPalette.danger,
                    size: 16,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      SafetyHazardStrings
                          .workStoppageActiveOperationsInThisZoneAr,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppPalette.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.35 : 0.42),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.035),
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
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary
                      .withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(
            height: 1,
            color: theme.colorScheme.outlineVariant
                .withValues(alpha: isDark ? 0.25 : 0.35),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color? textColor,
    Color? badgeColor,
    String? suffixBadge,
    bool isMonospace = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: badgeColor != null
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                      ),
                    ),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Text(
                          value,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: isMonospace ? 'monospace' : null,
                            color: textColor,
                          ),
                        ),
                      ),
                      if (suffixBadge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.danger,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            suffixBadge,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTimelineView(
    Hazard hazard,
    HazardState state,
    bool isDark,
  ) {
    final events =
        (state.detailLifecycleItems.isNotEmpty ||
            state.detailEventTypeFilter != null ||
            state.isLoadingDetailLifecycle)
        ? state.detailLifecycleItems
        : hazard.timeline;

    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    if (state.isLoadingDetailLifecycle && events.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (events.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        children: const [
          SizedBox(height: 48),
          Center(child: Text(SafetyHazardStrings.noTimelineEventsRecordedYet)),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: events.length + (state.hasMoreDetailLifecycle ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= events.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: state.isLoadingMoreDetailLifecycle
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : OutlinedButton.icon(
                      onPressed: () {
                        context.read<HazardBloc>().add(
                          LoadMoreDetailHazardLifecycle(widget.hazardId),
                        );
                      },
                      icon: const Icon(Icons.expand_more_rounded),
                      label: const Text(SafetyHazardStrings.loadMoreEvents),
                    ),
            ),
          );
        }

        final evt = events[index];
        final isLast = index == events.length - 1;
        final iconData = _timelineIcon(evt.eventType);
        final color = _timelineColor(evt.eventType);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 1.5),
                    ),
                    child: Icon(iconData, size: 16, color: color),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: Colors.grey.withValues(alpha: 0.3),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              evt.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          Text(
                            dateFormat.format(evt.timestamp.toLocal()),
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        evt.description,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_pin_rounded,
                            size: 13,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${evt.actorName} • ${evt.actorRole}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                      if (evt.notes != null && evt.notes!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            evt.notes!,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget? _buildBottomActionBar({
    required BuildContext context,
    required Hazard hazard,
    required AuthUser user,
    required bool canResolve,
    required bool canVerify,
    required bool canReviewOrClose,
    required bool isSubmitting,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final actions = <Widget>[];

    if (hazard.workStoppageRequired) {
      actions.add(
        OutlinedButton.icon(
          onPressed: isSubmitting
              ? null
              : () => _showReturnToWorkDialog(context, hazard, user),
          icon: const Icon(
            Icons.play_circle_outline_rounded,
            size: 16,
            color: AppPalette.success,
          ),
          label: const Text(
            SafetyHazardStrings.liftStoppage,
            style: TextStyle(fontSize: 12),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppPalette.success),
          ),
        ),
      );
      actions.add(const SizedBox(width: 8));
    }

    final apiStatus = hazard.apiStatus.toUpperCase();
    final audienceMode = hazard.audienceMode.toUpperCase();
    final myEmpId = (user.employeeId ?? '').trim();
    final isAssignedToMe =
        hazard.assignedEngineerId != null &&
        hazard.assignedEngineerId!.trim().isNotEmpty &&
        hazard.assignedEngineerId!.trim() == myEmpId;
    final hasAssignedEngineer =
        hazard.assignedEngineerId != null &&
        hazard.assignedEngineerId!.trim().isNotEmpty;

    final hasRespondRoleOrPermission =
        user.permissions.contains('SAFETY_HAZARD_RESPOND') ||
        user.operations.contains('SAFETY_HAZARD_RESPOND') ||
        user.isSafetyUser ||
        user.roleType == UserRole.admin ||
        user.roleType == UserRole.projectInCharge ||
        user.roleType == UserRole.safetyOfficer ||
        user.roleType == UserRole.safetySupervisor ||
        user.roleType == UserRole.safetyManager;

    bool isAudienceEligible = false;
    if (audienceMode == 'EMPLOYEES') {
      isAudienceEligible =
          myEmpId.isNotEmpty && hazard.audienceEmployeeIds.contains(myEmpId);
    } else if (audienceMode == 'DEPARTMENT') {
      final deptId = (hazard.audienceDepartmentId ?? '').trim();
      isAudienceEligible =
          deptId.isNotEmpty &&
          (user.primaryDepartment?.departmentId == deptId ||
              user.departments.any((d) => d.departmentId == deptId));
    } else {
      isAudienceEligible = true;
    }

    final canAccept =
        hasRespondRoleOrPermission &&
        (!hasAssignedEngineer ? isAudienceEligible : isAssignedToMe);

    if (apiStatus == 'CLOSED' || hazard.isClosed) {
      actions.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isSubmitting
                ? null
                : () => _showReopenDialog(context, hazard),
            icon: isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded, color: AppPalette.danger),
            label: const Text('Reopen Hazard'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppPalette.danger,
              side: const BorderSide(color: AppPalette.danger),
            ),
          ),
        ),
      );
    } else if (canVerify) {
      actions.add(
        Expanded(
          child: AppButton(
            text: SafetyHazardStrings.performFinalVerification,
            icon: Icons.fact_check_rounded,
            backgroundColor: AppPalette.success,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SafetyVerificationScreen(hazardId: hazard.id),
                ),
              );
            },
          ),
        ),
      );
    } else if (apiStatus == 'OPEN') {
      if (canAccept) {
        actions.add(
          Expanded(
            child: AppButton(
              text: 'Accept / Claim',
              icon: Icons.pan_tool_alt_outlined,
              backgroundColor: AppPalette.info,
              isLoading: isSubmitting,
              onPressed: () {
                context.read<HazardBloc>().add(
                  AcceptHazardEvent(
                    hazardId: hazard.id,
                    expectedVersion: hazard.version,
                  ),
                );
              },
            ),
          ),
        );
      }
    } else if (apiStatus == 'ACCEPTED' || apiStatus == 'RETURNED') {
      if (isAssignedToMe) {
        actions.add(
          Expanded(
            child: AppButton(
              text: apiStatus == 'ACCEPTED' ? 'Start Work' : 'Resume Work',
              icon: Icons.play_arrow_rounded,
              backgroundColor: AppPalette.info,
              isLoading: isSubmitting,
              onPressed: () => _showProgressDialog(context, hazard),
            ),
          ),
        );
      }
    } else if (apiStatus == 'IN_PROGRESS' || canResolve) {
      if (isAssignedToMe || hazard.assignedEngineerId == null) {
        actions.add(
          Expanded(
            child: OutlinedButton.icon(
              onPressed: isSubmitting
                  ? null
                  : () => _showProgressDialog(context, hazard),
              icon: isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.trending_up_rounded, size: 18),
              label: const Text('Update Progress'),
            ),
          ),
        );
        actions.add(const SizedBox(width: 8));
        actions.add(
          Expanded(
            child: AppButton(
              text: SafetyHazardStrings.submitResolution,
              icon: Icons.engineering_rounded,
              backgroundColor: AppPalette.info,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        EngineerResolutionScreen(hazardId: hazard.id),
                  ),
                );
              },
            ),
          ),
        );
      }
    } else if (canReviewOrClose) {
      if (apiStatus != 'MITIGATED') {
        actions.add(
          Expanded(
            child: OutlinedButton.icon(
              onPressed: isSubmitting
                  ? null
                  : () => _showReviewDialog(context, hazard),
              icon: const Icon(Icons.rate_review_outlined, size: 17),
              label: const Text(SafetyHazardStrings.reviewMitigate),
            ),
          ),
        );
        actions.add(const SizedBox(width: 8));
      }
      actions.add(
        Expanded(
          child: AppButton(
            text: SafetyHazardStrings.closeHazard,
            icon: Icons.check_circle_outline_rounded,
            backgroundColor: AppPalette.success,
            isLoading: isSubmitting,
            onPressed: () => _showCloseDialog(context, hazard),
          ),
        ),
      );
    }

    if (actions.isEmpty) return null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
          ),
        ),
      ),
      child: Row(children: actions),
    );
  }

  IconData _timelineIcon(String eventType) {
    switch (eventType) {
      case 'reported':
        return Icons.warning_amber_rounded;
      case 'assignmentCreated':
        return Icons.person_add_alt_1_rounded;
      case 'engineerAccepted':
        return Icons.thumb_up_alt_outlined;
      case 'resolutionSubmitted':
        return Icons.engineering_rounded;
      case 'verificationStarted':
        return Icons.search_rounded;
      case 'verificationApproved':
        return Icons.check_circle_rounded;
      case 'verificationRejected':
        return Icons.cancel_rounded;
      case 'hazardClosed':
        return Icons.lock_outline_rounded;
      case 'escalated':
        return Icons.campaign_rounded;
      case 'returnToWork':
        return Icons.play_arrow_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  Color _timelineColor(String eventType) {
    switch (eventType) {
      case 'reported':
        return AppPalette.warning;
      case 'assignmentCreated':
      case 'engineerAccepted':
        return AppPalette.info;
      case 'resolutionSubmitted':
      case 'verificationStarted':
        return const Color(0xFF8B5CF6);
      case 'verificationApproved':
      case 'hazardClosed':
      case 'returnToWork':
        return AppPalette.success;
      case 'verificationRejected':
      case 'escalated':
        return AppPalette.danger;
      default:
        return Colors.grey;
    }
  }

  Color _severityColor(HazardSeverity severity) {
    switch (severity) {
      case HazardSeverity.critical:
        return AppPalette.danger;
      case HazardSeverity.high:
        return const Color(0xFFF97316);
      case HazardSeverity.medium:
        return AppPalette.warning;
      case HazardSeverity.low:
        return AppPalette.info;
    }
  }

  Color _statusColor(HazardWorkflowStatus status) {
    switch (status) {
      case HazardWorkflowStatus.draft:
        return Colors.grey;
      case HazardWorkflowStatus.reported:
        return AppPalette.warning;
      case HazardWorkflowStatus.assigned:
        return AppPalette.info;
      case HazardWorkflowStatus.resolutionSubmitted:
      case HazardWorkflowStatus.underVerification:
        return const Color(0xFF8B5CF6);
      case HazardWorkflowStatus.correctionRequired:
        return AppPalette.danger;
      case HazardWorkflowStatus.escalated:
        return Colors.deepPurple;
      case HazardWorkflowStatus.closed:
        return AppPalette.success;
    }
  }
}

class _HazardNoteDialog extends StatefulWidget {
  final String title;
  final String labelText;
  final String hintText;
  final String confirmLabel;
  final Color? confirmColor;
  final String? requiredError;

  const _HazardNoteDialog({
    required this.title,
    required this.labelText,
    required this.hintText,
    required this.confirmLabel,
    this.confirmColor,
    this.requiredError,
  });

  @override
  State<_HazardNoteDialog> createState() => _HazardNoteDialogState();
}

class _HazardNoteDialogState extends State<_HazardNoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: widget.labelText,
          hintText: widget.hintText,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          style: widget.confirmColor != null
              ? FilledButton.styleFrom(backgroundColor: widget.confirmColor)
              : null,
          onPressed: () {
            final value = _controller.text.trim();
            if (widget.requiredError != null && value.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(widget.requiredError!),
                  backgroundColor: AppPalette.danger,
                ),
              );
              return;
            }
            Navigator.of(context).pop(value);
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
