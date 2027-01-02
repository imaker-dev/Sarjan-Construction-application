import 'package:sarjan_construction/features/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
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
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/escalate_hazard_dialog.dart';
import 'package:sarjan_construction/features/safety_hazard/presentation/widgets/hazard_document_image.dart';

class SafetyVerificationScreen extends StatefulWidget {
  final String hazardId;

  const SafetyVerificationScreen({super.key, required this.hazardId});

  @override
  State<SafetyVerificationScreen> createState() =>
      _SafetyVerificationScreenState();
}

class _SafetyVerificationScreenState extends State<SafetyVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _notesController = TextEditingController();

  bool _isApproved = true;
  bool _awaitingSubmitResult = false;

  @override
  void initState() {
    super.initState();
    context.read<HazardBloc>().add(SelectHazard(widget.hazardId));
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _submitVerification(Hazard hazard, AuthUser user) {
    if (!_isApproved && _notesController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            SafetyHazardStrings.pleaseProvideVerificationNotesDetailingW,
          ),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    final notes = _notesController.text.trim();

    setState(() => _awaitingSubmitResult = true);
    context.read<HazardBloc>().add(
      VerifyHazardApiEvent(
        hazardId: hazard.id,
        decision: _isApproved ? 'CLOSE' : 'RETURN',
        reason: _isApproved ? null : notes,
        notes: _isApproved && notes.isNotEmpty ? notes : null,
        expectedVersion: hazard.version,
      ),
    );
  }

  void _showEscalateDialog(Hazard hazard, AuthUser user) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final nowFormatted = DateFormat(
      'dd MMM yyyy, hh:mm a',
    ).format(DateTime.now());

    return BlocListener<HazardBloc, HazardState>(
      listener: (context, state) {
        if (!_awaitingSubmitResult) return;
        if (state.errorMessage != null) {
          setState(() => _awaitingSubmitResult = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppPalette.danger,
            ),
          );
          context.read<HazardBloc>().add(const ClearHazardMessages());
        } else if (!state.isSubmitting && state.successMessage != null) {
          final msg = state.successMessage!;
          setState(() => _awaitingSubmitResult = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppPalette.success),
          );
          context.read<HazardBloc>().add(const ClearHazardMessages());
          Navigator.of(context).pop();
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
                      title: '',
                      category: HazardCategory.workingAtHeight,
                      site: '',
                      workArea: '',
                      exactLocation: '',
                      description: '',
                      severity: HazardSeverity.critical,
                      priority: HazardPriority.p1Immediate,
                      reportedBy: '',
                      reportedByRole: '',
                      reportedAt: DateTime.now(),
                      immediateControls: '',
                      targetResolutionDate: DateTime.now(),
                    ),
              );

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
                              AppStrings.safetyVerificationTitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              AppStrings.screenIdSafety027,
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
                      Text(
                        'Final Verification & Sign-off • ${hazard.displayCode}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(
                        Icons.campaign_outlined,
                        color: AppPalette.danger,
                      ),
                      tooltip: SafetyHazardStrings.escalateToManagement,
                      onPressed: () => _showEscalateDialog(hazard, currentUser),
                    ),
                  ],
                ),
                body: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppPalette.success.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppPalette.success.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_user_rounded,
                              color: AppPalette.success,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    SafetyHazardStrings
                                        .mandatoryStep4SafetyFinalVerification,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    SafetyHazardStrings
                                        .physicalInspectionMustBeConductedApprovi,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      _buildSectionHeader(
                        '1. Original Report',
                        Icons.description_outlined,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(context)
                                .colorScheme
                                .outlineVariant
                                .withValues(alpha: isDark ? 0.35 : 0.45),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: isDark ? 0.18 : 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hazard.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hazard.description,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${hazard.site}${hazard.workArea.isNotEmpty ? ' • ${hazard.workArea}' : ''}',
                                    style: const TextStyle(fontSize: 11.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      _buildSectionHeader(
                        '2. Engineer\'s Resolution',
                        Icons.engineering_outlined,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.04)
                              : Colors.grey.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_outline,
                                  size: 16,
                                  color: AppPalette.success,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Submitted by: ${hazard.resolution?.submittedBy ?? hazard.assignedSiteEngineer ?? hazard.reportedBy}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (hazard.resolutionSubmittedAt != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Submitted at: ${DateFormat('dd MMM yyyy, hh:mm a').format(hazard.resolutionSubmittedAt!.toLocal())}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                            const SizedBox(height: 6),
                            Text(
                              (hazard.resolution?.workCompleted ?? '')
                                      .isNotEmpty
                                  ? hazard.resolution!.workCompleted
                                  : ((hazard.resolutionNotes ?? '').isNotEmpty
                                        ? hazard.resolutionNotes!
                                        : 'No resolution notes provided.'),
                              style: const TextStyle(fontSize: 12.5),
                            ),
                            if (hazard.resolution?.rootCause != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Root Cause: ${hazard.resolution!.rootCause}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      _buildSectionHeader(
                        SafetyHazardStrings.txt3EvidenceReviewBeforeVsAfter,
                        Icons.compare_rounded,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  SafetyHazardStrings.beforeReported,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                if (hazard.attachments.isNotEmpty ||
                                    hazard.documentIds.isNotEmpty)
                                  SizedBox(
                                    height: 100,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount:
                                          (hazard.attachments.isNotEmpty
                                                  ? hazard.attachments
                                                  : hazard.documentIds)
                                              .length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(width: 6),
                                      itemBuilder: (_, idx) {
                                        final ref =
                                            (hazard.attachments.isNotEmpty
                                            ? hazard.attachments
                                            : hazard.documentIds)[idx];
                                        return HazardDocumentImage(
                                          hazardId: hazard.id,
                                          documentIdOrUrl: ref,
                                          width: 100,
                                          height: 100,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        );
                                      },
                                    ),
                                  )
                                else
                                  Container(
                                    height: 100,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.red.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.red.withValues(
                                          alpha: 0.3,
                                        ),
                                      ),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'No initial photo',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  SafetyHazardStrings.afterResolution,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                if (hazard.resolutionDocumentUrls.isNotEmpty ||
                                    hazard.resolutionDocumentIds.isNotEmpty)
                                  SizedBox(
                                    height: 100,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount:
                                          (hazard
                                                      .resolutionDocumentUrls
                                                      .isNotEmpty
                                                  ? hazard
                                                        .resolutionDocumentUrls
                                                  : hazard
                                                        .resolutionDocumentIds)
                                              .length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(width: 6),
                                      itemBuilder: (_, idx) {
                                        final ref =
                                            (hazard
                                                .resolutionDocumentUrls
                                                .isNotEmpty
                                            ? hazard.resolutionDocumentUrls
                                            : hazard
                                                  .resolutionDocumentIds)[idx];
                                        return HazardDocumentImage(
                                          hazardId: hazard.id,
                                          documentIdOrUrl: ref,
                                          width: 100,
                                          height: 100,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        );
                                      },
                                    ),
                                  )
                                else
                                  Container(
                                    height: 100,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.green.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.green.withValues(
                                          alpha: 0.3,
                                        ),
                                      ),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'No resolution photo',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _buildSectionHeader(
                        '4. Site Verification Result',
                        Icons.rule_folder_rounded,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => _isApproved = true),
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _isApproved
                                      ? AppPalette.success.withValues(
                                          alpha: 0.15,
                                        )
                                      : (isDark
                                            ? Colors.white.withValues(
                                                alpha: 0.04,
                                              )
                                            : Colors.grey.withValues(
                                                alpha: 0.06,
                                              )),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _isApproved
                                        ? AppPalette.success
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      color: _isApproved
                                          ? AppPalette.success
                                          : Colors.grey,
                                      size: 26,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      SafetyHazardStrings.approvedNSatisfactory,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: _isApproved
                                            ? AppPalette.success
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => _isApproved = false),
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: !_isApproved
                                      ? AppPalette.danger.withValues(
                                          alpha: 0.15,
                                        )
                                      : (isDark
                                            ? Colors.white.withValues(
                                                alpha: 0.04,
                                              )
                                            : Colors.grey.withValues(
                                                alpha: 0.06,
                                              )),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: !_isApproved
                                        ? AppPalette.danger
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.cancel_rounded,
                                      color: !_isApproved
                                          ? AppPalette.danger
                                          : Colors.grey,
                                      size: 26,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      SafetyHazardStrings
                                          .rejectedReturnNforCorrection,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: !_isApproved
                                            ? AppPalette.danger
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _buildSectionHeader(
                        _isApproved
                            ? SafetyHazardStrings.verificationNotesOptional
                            : SafetyHazardStrings.rejectionReasonRequired,
                        Icons.edit_note_rounded,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _notesController,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: _isApproved
                              ? SafetyHazardStrings
                                    .observationsFromSiteInspectionSignOffComme
                              : SafetyHazardStrings
                                    .mandatoryExplainWhatMustBeCorrectedBeforeR,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: !_isApproved
                              ? AppPalette.danger.withValues(alpha: 0.04)
                              : null,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.person_pin_rounded,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Verified By: ${currentUser.name} (${currentUser.role})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Timestamp: $nowFormatted (System-Generated)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      if (_isApproved) ...[
                        AppButton(
                          text: SafetyHazardStrings.verifyAndCloseHazard,
                          icon: Icons.check_circle_rounded,
                          backgroundColor: AppPalette.success,
                          isLoading:
                              _awaitingSubmitResult || state.isSubmitting,
                          onPressed: () =>
                              _submitVerification(hazard, currentUser),
                        ),
                      ] else ...[
                        AppButton(
                          text: SafetyHazardStrings
                              .rejectVerificationReturnToEngineer,
                          icon: Icons.replay_rounded,
                          backgroundColor: AppPalette.danger,
                          isLoading:
                              _awaitingSubmitResult || state.isSubmitting,
                          onPressed: () =>
                              _submitVerification(hazard, currentUser),
                        ),
                      ],

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
