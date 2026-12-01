import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/constants/safety_hazard_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/domain/models/hazard.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/bloc/hazard_bloc.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/bloc/hazard_event.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/bloc/hazard_state.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_hazard/presentation/widgets/escalate_hazard_dialog.dart';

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

  final Map<String, bool> _checklist = {
    'Physical on-site inspection conducted': true,
    'Corrective work adheres to site safety standard': true,
    'Structural / electrical safety test passed': true,
    'Work area housekeeping & debris cleared': true,
    'Safe for workers to resume activity': true,
  };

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
              SafetyHazardStrings.pleaseProvideVerificationNotesDetailingW),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    final verification = HazardVerification(
      hazardId: hazard.id,
      checklistItems: _checklist,
      evidenceReviewed: true,
      isApproved: _isApproved,
      verificationNotes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : (_isApproved
              ? SafetyHazardStrings.physicalInspectionVerifiedAndAllChecklistC
              : SafetyHazardStrings.correctiveWorkDoesNotSatisfySiteSafetyStan),
      verifiedBy: user.name,
      verifiedByRole: user.role,
      verificationTimestamp: DateTime.now(),
    );

    context.read<HazardBloc>().add(VerifyResolutionEvent(verification));
    Navigator.of(context).pop();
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
    final nowFormatted =
        DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

    return BlocBuilder<AuthBloc, AuthState>(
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
                                fontSize: 16, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.15),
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
                      'Final Verification & Sign-off â€¢ ${hazard.id}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                actions: [

                  IconButton(
                    icon: const Icon(Icons.campaign_outlined,
                        color: AppPalette.danger),
                    tooltip: SafetyHazardStrings.escalateToManagement,
                    onPressed: () => _showEscalateDialog(hazard, currentUser),
                  ),
                ],
              ),
              body: Form(
                key: _formKey,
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
                          const Icon(Icons.verified_user_rounded,
                              color: AppPalette.success, size: 24),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  SafetyHazardStrings.mandatoryStep4SafetyFinalVerification,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  SafetyHazardStrings.physicalInspectionMustBeConductedApprovi,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black87,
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
                        '1. Original Report', Icons.description_outlined),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : Colors.grey.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? Colors.white10
                              : Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(hazard.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(hazard.description,
                              style: const TextStyle(
                                  fontSize: 12.5, color: Colors.grey)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text('${hazard.site} â€¢ ${hazard.workArea}',
                                  style: const TextStyle(fontSize: 11.5)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildSectionHeader(
                        '2. Engineer\'s Resolution', Icons.engineering_outlined),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : Colors.grey.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? Colors.white10
                              : Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.check_circle_outline,
                                  size: 16, color: AppPalette.success),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Submitted by: ${hazard.resolution?.submittedBy ?? hazard.assignedSiteEngineer ?? 'Site Engineer'}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            hazard.resolution?.workCompleted ??
                                'GI Steel guardrails with kick-boards installed. Rigidity tested.',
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

                    _buildSectionHeader(SafetyHazardStrings.txt3EvidenceReviewBeforeVsAfter,
                        Icons.compare_rounded),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.3)),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.broken_image_outlined,
                                    color: Colors.red, size: 28),
                                SizedBox(height: 4),
                                Text(
                                  SafetyHazardStrings.beforeReported,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: Colors.green.withValues(alpha: 0.3)),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    color: Colors.green, size: 28),
                                SizedBox(height: 4),
                                Text(
                                  SafetyHazardStrings.afterResolution,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    _buildSectionHeader(
                        '4. Corrective Action Checklist', Icons.checklist_rounded),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.03)
                            : Colors.grey.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? Colors.white10
                              : Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        children: _checklist.keys.map((item) {
                          final isChecked = _checklist[item] ?? false;
                          return CheckboxListTile(
                            dense: true,
                            value: isChecked,
                            activeColor: AppPalette.success,
                            title: Text(item,
                                style: const TextStyle(fontSize: 12.5)),
                            onChanged: (val) {
                              setState(() {
                                _checklist[item] = val ?? false;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 18),

                    _buildSectionHeader(SafetyHazardStrings.txt5SiteVerificationResult,
                        Icons.rule_folder_rounded),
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
                                  vertical: 14, horizontal: 10),
                              decoration: BoxDecoration(
                                color: _isApproved
                                    ? AppPalette.success.withValues(alpha: 0.15)
                                    : (isDark
                                        ? Colors.white.withValues(alpha: 0.04)
                                        : Colors.grey.withValues(alpha: 0.06)),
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
                                  Icon(Icons.verified_rounded,
                                      color: _isApproved
                                          ? AppPalette.success
                                          : Colors.grey,
                                      size: 26),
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
                                  vertical: 14, horizontal: 10),
                              decoration: BoxDecoration(
                                color: !_isApproved
                                    ? AppPalette.danger.withValues(alpha: 0.15)
                                    : (isDark
                                        ? Colors.white.withValues(alpha: 0.04)
                                        : Colors.grey.withValues(alpha: 0.06)),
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
                                  Icon(Icons.cancel_rounded,
                                      color: !_isApproved
                                          ? AppPalette.danger
                                          : Colors.grey,
                                      size: 26),
                                  const SizedBox(height: 6),
                                  Text(
                                    SafetyHazardStrings.rejectedReturnNforCorrection,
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
                        Icons.edit_note_rounded),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: _isApproved
                            ? SafetyHazardStrings.observationsFromSiteInspectionSignOffComme
                            : SafetyHazardStrings.mandatoryExplainWhatMustBeCorrectedBeforeR,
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
                              const Icon(Icons.person_pin_rounded,
                                  size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                'Verified By: ${currentUser.name} (${currentUser.role})',
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.access_time_rounded,
                                  size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                'Timestamp: $nowFormatted (System-Generated)',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey),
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
                        onPressed: () =>
                            _submitVerification(hazard, currentUser),
                      ),
                    ] else ...[
                      AppButton(
                        text: SafetyHazardStrings.rejectVerificationReturnToEngineer,
                        icon: Icons.replay_rounded,
                        backgroundColor: AppPalette.danger,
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
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
