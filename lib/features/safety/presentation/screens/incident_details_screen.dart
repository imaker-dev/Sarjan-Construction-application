import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/domain/models/safety_incident.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_bloc.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_event.dart';
import 'package:sarjan_construction/features/safety/presentation/bloc/safety_operations_state.dart';

class IncidentDetailsScreen extends StatefulWidget {
  final String incidentId;

  const IncidentDetailsScreen({
    super.key,
    required this.incidentId,
  });

  @override
  State<IncidentDetailsScreen> createState() => _IncidentDetailsScreenState();
}

class _IncidentDetailsScreenState extends State<IncidentDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context
        .read<SafetyOperationsBloc>()
        .add(LoadIncidentDetailEvent(widget.incidentId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<SafetyOperationsBloc, SafetyOperationsState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppPalette.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<SafetyOperationsBloc>().add(const ClearSafetyMessagesEvent());
        } else if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppPalette.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.read<SafetyOperationsBloc>().add(const ClearSafetyMessagesEvent());
        }
      },
      builder: (context, state) {
        final matches = state.incidents.where((i) => i.id == widget.incidentId).toList();
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text(SafetyStrings.incidentDetails)),
            body: const Center(child: Text(SafetyStrings.incidentRecordNotFound)),
          );
        }

        final incident = matches.first;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  incident.displayCode,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${AppStrings.screenIdSafety030} • Investigation & Closure',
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(context, incident, theme, isDark),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                  _buildDescriptionCard(context, incident, theme, isDark),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                  _buildInvestigationSection(context, incident, theme, isDark),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                  _buildClosureSection(context, incident, theme, isDark),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 16)),
                  _buildAuditTrailCard(context, incident, theme, isDark),
                  SizedBox(height: SizeUtil.getDynamicSpacing(context, 80)),
                ],
              ),
            ),
          ),
          bottomNavigationBar: _buildBottomBar(context, incident, theme, isDark),
        );
      },
    );
  }

  Widget _buildHeaderCard(BuildContext context, SafetyIncident incident, ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: incident.type.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(incident.type.icon, size: 14, color: incident.type.color),
                    const SizedBox(width: 4),
                    Text(
                      incident.type.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: incident.type.color,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: incident.severity.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  incident.severity.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: incident.severity.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            incident.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: incident.closureStatus.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  incident.closureStatus.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: incident.closureStatus.color,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: incident.investigationStatus.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  incident.investigationStatus.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: incident.investigationStatus.color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(BuildContext context, SafetyIncident incident, ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 20, color: Colors.blueGrey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${incident.site} • ${incident.workArea}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Exact Spot: ${incident.exactLocation}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const Divider(height: 20),
          Text(
            SafetyStrings.incidentDescription,
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            incident.description,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
          ),
          if (incident.immediateActionsTaken != null && incident.immediateActionsTaken!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              SafetyStrings.immediateActionsTaken,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              incident.immediateActionsTaken!,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.3),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInvestigationSection(BuildContext context, SafetyIncident incident, ThemeData theme, bool isDark) {
    final hasInvestigation = incident.investigationStatus == InvestigationStatus.completed;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasInvestigation
            ? AppPalette.success.withValues(alpha: 0.08)
            : Colors.amber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasInvestigation
              ? AppPalette.success.withValues(alpha: 0.3)
              : Colors.amber.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasInvestigation ? Icons.fact_check_rounded : Icons.search_rounded,
                color: hasInvestigation ? AppPalette.success : Colors.amber,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  SafetyStrings.safety030RootCauseInvestigation,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: hasInvestigation ? AppPalette.success : Colors.amber.shade900,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (incident.investigationOwner != null) ...[
            Text(
              'Lead Investigator: ${incident.investigationOwner}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 8),
          ],
          if (incident.rootCause != null) ...[
            Text(
              SafetyStrings.directRootCause,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(incident.rootCause!, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
          ],
          if (incident.contributingFactors != null) ...[
            Text(
              SafetyStrings.contributingFactors,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(incident.contributingFactors!, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
          ],
          if (incident.correctiveActionReference != null) ...[
            Text(
              'Linked Corrective Action (CAPA): ${incident.correctiveActionReference}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
          if (incident.reviewNotes != null &&
              incident.reviewNotes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              SafetyStrings.reviewNotesSectionLabel,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(incident.reviewNotes!, style: theme.textTheme.bodyMedium),
          ],
          if (!hasInvestigation) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showInvestigationDialog(context, incident),
                icon: const Icon(Icons.edit_note_rounded, size: 18),
                label: const Text(SafetyStrings.btnConductInvestigation),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildClosureSection(BuildContext context, SafetyIncident incident, ThemeData theme, bool isDark) {
    final isClosed = incident.closureStatus == IncidentClosureStatus.closed;

    if (!isClosed) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPalette.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.verified_user_rounded, color: AppPalette.success, size: 22),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  SafetyStrings.safety031IncidentFormallyClosed,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppPalette.success,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Closed By: ${incident.closedBy ?? "Safety Manager"} on ${incident.closedAt ?? "Recent"}',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          if (incident.closureRemarks != null) ...[
            const SizedBox(height: 4),
            Text(
              'Remarks: ${incident.closureRemarks}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAuditTrailCard(BuildContext context, SafetyIncident incident, ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history_rounded, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  SafetyStrings.incidentTimelineAuditRecords,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...incident.auditTrail.reversed.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(entry, style: theme.textTheme.bodySmall)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget? _buildBottomBar(BuildContext context, SafetyIncident incident, ThemeData theme, bool isDark) {
    if (incident.apiStatus == 'CLOSED' ||
        incident.closureStatus == IncidentClosureStatus.closed) {
      return null;
    }

    final isReadyToClose = incident.apiStatus == 'UNDER_REVIEW' ||
        incident.closureStatus == IncidentClosureStatus.underReview;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkBackground : theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: isReadyToClose
            ? SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppPalette.success),
                  onPressed: () => _showClosureDialog(context, incident),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text(SafetyStrings.btnApproveCloseIncident),
                ),
              )
            : Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => _showInvestigationDialog(context, incident),
                        icon: const Icon(Icons.search_rounded, size: 18),
                        label: const Text(SafetyStrings.btnInvestigate),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => _showReviewDialog(context, incident),
                        icon: const Icon(Icons.rate_review_outlined, size: 18),
                        label: const Text(SafetyStrings.btnReview),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _showInvestigationDialog(BuildContext context, SafetyIncident incident) {
    final ownerController = TextEditingController(text: SafetyStrings.indrajitsinhChhasatia);
    final rootCauseController = TextEditingController(text: incident.rootCause ?? '');
    final immediateActionController =
        TextEditingController(text: incident.immediateActionsTaken ?? '');
    final factorsController = TextEditingController();
    final capaController = TextEditingController(text: SafetyStrings.act20260105);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              left: 20,
              right: 20,
              top: 16,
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
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    SafetyStrings.incidentInvestigationSafety030,
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    SafetyStrings.recordInvestigationFindingsDirectRootCau,
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: ownerController,
                    decoration: const InputDecoration(
                      labelText: SafetyStrings.leadInvestigatorName,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: rootCauseController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: SafetyStrings.directRootCause1,
                      hintText: SafetyStrings.eGInadequateCutResistantLevel5GlovesProvid,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: immediateActionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: SafetyStrings.immediateActionInvestigationLabel,
                      hintText: SafetyStrings.immediateActionInvestigationHint,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: factorsController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: SafetyStrings.contributingFactorsEnvironment,
                      hintText: SafetyStrings.eGPoorLightingInBayWorkerFatiguedLackOfMor,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: capaController,
                    decoration: const InputDecoration(
                      labelText: SafetyStrings.correctiveActionCapaReference,
                      hintText: SafetyStrings.eGAct20260105,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (rootCauseController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text(SafetyStrings.pleaseEnterDirectRootCause)),
                          );
                          return;
                        }
                        Navigator.of(ctx).pop();
                        final immediateText =
                            immediateActionController.text.trim();
                        context.read<SafetyOperationsBloc>().add(
                              InvestigateIncidentEvent(
                                incidentId: incident.id,
                                rootCause: rootCauseController.text.trim(),
                                immediateAction: immediateText.isNotEmpty
                                    ? immediateText
                                    : rootCauseController.text.trim(),
                                expectedVersion: incident.version,
                              ),
                            );
                      },
                      child: const Text(SafetyStrings.btnSaveInvestigationFindings),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showReviewDialog(BuildContext context, SafetyIncident incident) {
    final notesController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text(SafetyStrings.reviewIncident),
          content: TextField(
            controller: notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: SafetyStrings.reviewNotesLabel,
              hintText: SafetyStrings.reviewNotesHint,
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(SafetyStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                final notes = notesController.text.trim();
                if (notes.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text(SafetyStrings.pleaseEnterReviewNotes)),
                  );
                  return;
                }
                Navigator.of(ctx).pop();
                context.read<SafetyOperationsBloc>().add(
                      ReviewIncidentEvent(
                        incidentId: incident.id,
                        reviewNotes: notes,
                        expectedVersion: incident.version,
                      ),
                    );
              },
              child: const Text(SafetyStrings.submitReview),
            ),
          ],
        );
      },
    );
  }

  void _showClosureDialog(BuildContext context, SafetyIncident incident) {
    final remarksController = TextEditingController(text: SafetyStrings.allCorrectiveMeasuresVerifiedAndClosed);

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.verified_rounded, color: AppPalette.success),
              SizedBox(width: 8),
              Expanded(child: Text(SafetyStrings.closeIncident, overflow: TextOverflow.ellipsis)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                SafetyStrings.confirmThatAllRootCausesHaveBeenAddresse,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: remarksController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: SafetyStrings.txtFinalClosureRemarks,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(SafetyStrings.btnCancelPermit),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppPalette.success),
              onPressed: () {
                Navigator.of(ctx).pop();
                context.read<SafetyOperationsBloc>().add(
                      CloseIncidentEvent(
                        incidentId: incident.id,
                        closedBy: 'Indrajitsinh Chhasatia',
                        remarks: remarksController.text.trim(),
                        expectedVersion: incident.version,
                      ),
                    );
              },
              child: const Text(SafetyStrings.btnConfirmClosure),
            ),
          ],
        );
      },
    );
  }
}
