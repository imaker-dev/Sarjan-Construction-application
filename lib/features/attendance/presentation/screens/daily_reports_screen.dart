import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/operation_gate.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/daily_reports_cubit.dart';
import 'package:sarjan_construction/features/attendance/presentation/constants/attendance_strings.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';

class DailyReportsScreen extends StatelessWidget {
  final bool showAppBar;

  const DailyReportsScreen({super.key, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    final assignments =
        context.select((AuthBloc b) => b.state.user?.assignments ?? const []);
    final siteId = assignments
        .where((a) => a.siteId != null && a.siteId!.isNotEmpty)
        .map((a) => a.siteId!)
        .firstOrNull;

    final view = BlocProvider(
      create: (context) => DailyReportsCubit(
        repository: context.read<AttendanceRepository>(),
      )..loadReports(siteId: siteId),
      child: _DailyReportsView(defaultSiteId: siteId),
    );

    if (!showAppBar) return view;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AttendanceStrings.dailySiteReports),
      ),
      body: view,
    );
  }
}

class _DailyReportsView extends StatelessWidget {
  final String? defaultSiteId;

  const _DailyReportsView({this.defaultSiteId});

  Future<void> _showRejectDialog(
    BuildContext context,
    DailySiteReport report,
  ) async {
    final reasonController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final cubit = context.read<DailyReportsCubit>();

    await AppBottomSheet.showContent<void>(
      context,
      title: AttendanceStrings.rejectDailyReport,
      icon: Icons.cancel_outlined,
      iconColor: Theme.of(context).colorScheme.error,
      builder: (dialogContext) => Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: reasonController,
              labelText: AttendanceStrings.rejectionReasonLabel,
              hintText: AttendanceStrings.rejectionReasonHint,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? AttendanceStrings.reasonRequiredError
                  : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => AppBottomSheet.pop<void>(dialogContext),
                    child: const Text(AttendanceStrings.cancel),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      cubit.rejectReport(
                        report.id,
                        reasonController.text.trim(),
                      );
                      AppBottomSheet.pop<void>(dialogContext);
                    },
                    child: const Text(AttendanceStrings.reject),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    reasonController.dispose();
  }

  Future<void> _showEditDraftDialog(
    BuildContext context,
    DailySiteReport report,
  ) async {
    final notesController =
        TextEditingController(text: report.workProgressNotes ?? '');
    final obstaclesController =
        TextEditingController(text: report.siteObstaclesRemarks ?? '');
    final cubit = context.read<DailyReportsCubit>();

    await AppBottomSheet.showContent<void>(
      context,
      title: AttendanceStrings.editDraftDsr,
      icon: Icons.edit_note_rounded,
      builder: (dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: notesController,
            labelText: AttendanceStrings.workProgressNotesLabel,
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: obstaclesController,
            labelText: AttendanceStrings.siteObstaclesRemarksLabel,
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => AppBottomSheet.pop<void>(dialogContext),
                  child: const Text(AttendanceStrings.cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    cubit.updateDraft(
                      reportId: report.id,
                      workProgressNotes: notesController.text.trim(),
                      siteObstaclesRemarks: obstaclesController.text.trim(),
                      version: report.version,
                    );
                    AppBottomSheet.pop<void>(dialogContext);
                  },
                  child: const Text(AttendanceStrings.save),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    notesController.dispose();
    obstaclesController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return BlocConsumer<DailyReportsCubit, DailyReportsState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        } else if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: theme.colorScheme.primary,
            ),
          );
        }
      },
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () => context
              .read<DailyReportsCubit>()
              .loadReports(siteId: defaultSiteId),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (defaultSiteId != null)
                OperationGate(
                  permission: 'ATTENDANCE_MANAGE',
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: AppButton(
                      text: AttendanceStrings.calculateTodaysDsr(today),
                      icon: Icons.calculate_outlined,
                      isLoading: state.isSubmitting,
                      onPressed: () {
                        context.read<DailyReportsCubit>().calculateReport(
                              siteId: defaultSiteId!,
                              businessDate: today,
                            );
                      },
                    ),
                  ),
                ),
              if (state.isLoading && state.reports.isEmpty)
                const AppShimmerList(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: 5,
                  showAvatar: false,
                  lines: 2,
                )
              else if (state.reports.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(AttendanceStrings.noDailyReportsFound),
                  ),
                )
              else
                for (final report in state.reports)
                  Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color:
                            theme.colorScheme.outline.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                report.businessDate,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              Chip(label: Text(report.status)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Headcount: ${report.totalWorkersHeadcount} · '
                            'Units: ${report.totalPresentUnits} P · '
                            'OT: ${report.totalOvertimeHours}h · '
                            'Flagged: ${report.totalFlaggedSessions}',
                            style: theme.textTheme.bodySmall,
                          ),
                          if (report.workProgressNotes != null &&
                              report.workProgressNotes!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(report.workProgressNotes!),
                          ],
                          if (report.rejectionReason != null &&
                              report.rejectionReason!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Rejected: ${report.rejectionReason}',
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (report.status == 'DRAFT') ...[
                                OperationGate(
                                  permission: 'ATTENDANCE_MANAGE',
                                  child: OutlinedButton(
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => _showEditDraftDialog(
                                              context,
                                              report,
                                            ),
                                    child: const Text(AttendanceStrings.edit),
                                  ),
                                ),
                                OperationGate(
                                  permission: 'ATTENDANCE_RECORD',
                                  child: FilledButton(
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => context
                                            .read<DailyReportsCubit>()
                                            .submitReport(report.id),
                                    child: const Text(AttendanceStrings.submit),
                                  ),
                                ),
                              ],
                              if (report.status == 'SUBMITTED') ...[
                                OperationGate(
                                  permission: 'ATTENDANCE_MANAGE',
                                  child: FilledButton(
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => context
                                            .read<DailyReportsCubit>()
                                            .approveReport(report.id),
                                    child: const Text(AttendanceStrings.approve),
                                  ),
                                ),
                                OperationGate(
                                  permission: 'ATTENDANCE_MANAGE',
                                  child: OutlinedButton(
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () =>
                                            _showRejectDialog(context, report),
                                    child: const Text(AttendanceStrings.reject),
                                  ),
                                ),
                              ],
                              if (report.status == 'APPROVED')
                                OperationGate(
                                  permission: 'ATTENDANCE_MANAGE',
                                  child: FilledButton.tonal(
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => context
                                            .read<DailyReportsCubit>()
                                            .lockReport(report.id),
                                    child: const Text(AttendanceStrings.lock),
                                  ),
                                ),
                            ],
                          ),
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
}
