import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/operation_gate.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_event.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_state.dart';
import 'package:sarjan_construction/features/auth/domain/models/access_context.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final assignments =
        context.select((AuthBloc b) => b.state.user?.assignments ?? const []);
    final siteChoices = assignments
        .where((a) => a.siteId != null && a.siteId!.isNotEmpty)
        .toList();
    final initialSiteId =
        siteChoices.isNotEmpty ? siteChoices.first.siteId : null;
    final initialHoId = initialSiteId == null
        ? assignments
            .where((a) => a.headOfficeId != null && a.headOfficeId!.isNotEmpty)
            .map((a) => a.headOfficeId)
            .firstOrNull
        : null;

    return BlocProvider(
      create: (context) => AttendanceBloc(
        repository: context.read<AttendanceRepository>(),
        locationService: context.read<LocationService>(),
      )..add(
          AttendanceInitialized(
            siteId: initialSiteId,
            headOfficeId: initialHoId,
          ),
        ),
      child: _AttendanceView(assignments: assignments),
    );
  }
}

class _AttendanceView extends StatefulWidget {
  final List<RoleAssignment> assignments;

  const _AttendanceView({required this.assignments});

  @override
  State<_AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<_AttendanceView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<AttendanceBloc, AttendanceState>(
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
        return Column(
          children: [
            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: const [
                Tab(text: 'Punch'),
                Tab(text: 'History'),
                Tab(text: 'Site Summary'),
                Tab(text: 'TVT'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _PunchTab(
                    state: state,
                    assignments: widget.assignments,
                  ),
                  _HistoryTab(state: state),
                  _SiteSummaryTab(state: state),
                  _TvtTab(state: state),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PunchTab extends StatefulWidget {
  final AttendanceState state;
  final List<RoleAssignment> assignments;

  const _PunchTab({required this.state, required this.assignments});

  @override
  State<_PunchTab> createState() => _PunchTabState();
}

class _PunchTabState extends State<_PunchTab> {
  Timer? _ticker;
  final _manualSiteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && widget.state.activeSession != null) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _manualSiteController.dispose();
    super.dispose();
  }

  String _elapsedText(DateTime? punchInAt) {
    if (punchInAt == null) return '0h 0m';
    final diff = DateTime.now().toUtc().difference(punchInAt.toUtc());
    final hours = diff.inHours;
    final mins = diff.inMinutes.remainder(60);
    return '${hours}h ${mins}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    final active = state.activeSession;
    final policy = state.effectivePolicy;
    final activeBreak = active?.activeBreak;

    final siteMap = <String, String>{};
    for (final a in widget.assignments) {
      if (a.siteId != null && a.siteId!.isNotEmpty) {
        siteMap[a.siteId!] = a.siteName ?? a.siteId!;
      }
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<AttendanceBloc>().add(
              AttendanceInitialized(
                siteId: state.selectedSiteId,
                headOfficeId: state.selectedHeadOfficeId,
              ),
            );
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (siteMap.isNotEmpty)
            DropdownButtonFormField<String>(
              initialValue: siteMap.containsKey(state.selectedSiteId)
                  ? state.selectedSiteId
                  : null,
              decoration: const InputDecoration(
                labelText: 'Active Site',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: siteMap.entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  context
                      .read<AttendanceBloc>()
                      .add(AttendanceAnchorChanged(siteId: val));
                }
              },
            )
          else
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _manualSiteController,
                    labelText: 'Site UUID',
                    hintText: 'Enter site ID to punch',
                    prefixIcon: Icons.location_on_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: FilledButton(
                    onPressed: () {
                      final id = _manualSiteController.text.trim();
                      if (id.isNotEmpty) {
                        context
                            .read<AttendanceBloc>()
                            .add(AttendanceAnchorChanged(siteId: id));
                      }
                    },
                    child: const Text('Load'),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 16),
          if (policy != null) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.policy_outlined, size: 16),
                  label: Text('${policy.name} (${policy.scope})'),
                ),
                Chip(
                  avatar: const Icon(Icons.coffee_outlined, size: 16),
                  label: Text(
                    policy.isDynamicBreak
                        ? 'Dynamic Break (max ${policy.maxDynamicBreakMins}m)'
                        : 'Fixed Break (${policy.fixedBreakMins}m)',
                  ),
                ),
                if (policy.requireTvtGate)
                  Chip(
                    avatar: const Icon(Icons.health_and_safety_outlined, size: 16),
                    label: Text('TVT Gate: ${policy.tvtGateAction}'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (state.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: (active != null
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline)
                      .withValues(alpha: 0.35),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          active != null
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: active != null
                              ? Colors.green
                              : theme.colorScheme.outline,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          active != null
                              ? (activeBreak != null
                                  ? 'On Break (${activeBreak.breakType})'
                                  : 'Punched In')
                              : 'Not Punched In',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (active != null)
                          Text(
                            _elapsedText(active.punchInAt),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                    if (active?.punchInAt != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Since ${DateFormat.jm().format(active!.punchInAt!.toLocal())} · '
                        '${active.punchInWithinGeofence == true ? "Inside geofence" : "Outside geofence"}'
                        '${active.punchInDistanceM != null ? " (${active.punchInDistanceM}m)" : ""}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    OperationGate(
                      permission: 'ATTENDANCE_RECORD',
                      child: active == null
                          ? AppButton(
                              text: 'Punch In',
                              icon: Icons.login_rounded,
                              isLoading: state.isSubmitting,
                              onPressed: () {
                                context
                                    .read<AttendanceBloc>()
                                    .add(const PunchInRequested());
                              },
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (policy?.isDynamicBreak ?? true) ...[
                                  if (activeBreak == null)
                                    AppButton(
                                      text: 'Start Lunch Break',
                                      isOutlined: true,
                                      icon: Icons.free_breakfast_outlined,
                                      isLoading: state.isSubmitting,
                                      onPressed: () {
                                        context.read<AttendanceBloc>().add(
                                              const StartBreakRequested(),
                                            );
                                      },
                                    )
                                  else
                                    AppButton(
                                      text: 'End Break',
                                      isOutlined: true,
                                      icon: Icons.play_arrow_rounded,
                                      isLoading: state.isSubmitting,
                                      onPressed: () {
                                        context.read<AttendanceBloc>().add(
                                              const EndBreakRequested(),
                                            );
                                      },
                                    ),
                                  const SizedBox(height: 12),
                                ],
                                AppButton(
                                  text: 'Punch Out',
                                  icon: Icons.logout_rounded,
                                  backgroundColor: theme.colorScheme.error,
                                  isLoading: state.isSubmitting,
                                  onPressed: () {
                                    context
                                        .read<AttendanceBloc>()
                                        .add(const PunchOutRequested());
                                  },
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  final AttendanceState state;

  const _HistoryTab({required this.state});

  Future<void> _showRegularizeDialog(
    BuildContext context,
    AttendanceSession session,
  ) async {
    final remarksController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final bloc = context.read<AttendanceBloc>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Regularize Session'),
        content: Form(
          key: formKey,
          child: AppTextField(
            controller: remarksController,
            labelText: 'Remarks (required)',
            hintText: 'Reason for correction (min 3 chars)',
            maxLines: 3,
            validator: (v) {
              if (v == null || v.trim().length < 3) {
                return 'Enter at least 3 characters';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              bloc.add(
                RegularizeSessionRequested(
                  sessionId: session.id,
                  punchOutAt: session.punchOutAt ?? DateTime.now().toUtc(),
                  remarks: remarksController.text.trim(),
                ),
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    remarksController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (state.isLoading && state.sessions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.sessions.isEmpty) {
      return const Center(child: Text('No attendance sessions found.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.sessions.length + (state.hasMoreSessions ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == state.sessions.length) {
          return Center(
            child: TextButton(
              onPressed: state.isLoadingMore
                  ? null
                  : () => context
                      .read<AttendanceBloc>()
                      .add(const LoadMoreSessionsRequested()),
              child: state.isLoadingMore
                  ? const CircularProgressIndicator()
                  : const Text('Load More'),
            ),
          );
        }

        final s = state.sessions[index];
        final inTime = s.punchInAt != null
            ? DateFormat.jm().format(s.punchInAt!.toLocal())
            : '--';
        final outTime = s.punchOutAt != null
            ? DateFormat.jm().format(s.punchOutAt!.toLocal())
            : 'In Progress';

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: ListTile(
            title: Text(
              '${s.businessDate} · ${s.status}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$inTime → $outTime'),
                if (s.totalPUnits != null)
                  Text(
                    'Units: ${s.totalPUnits} P · OT: ${s.overtimeHours ?? 0}h',
                  ),
                if (s.isFlagged && s.flagReason != null)
                  Text(
                    'Flag: ${s.flagReason}',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
              ],
            ),
            trailing: OperationGate(
              permission: 'ATTENDANCE_MANAGE',
              child: IconButton(
                tooltip: 'Regularize',
                icon: const Icon(Icons.edit_note_rounded),
                onPressed: () => _showRegularizeDialog(context, s),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SiteSummaryTab extends StatelessWidget {
  final AttendanceState state;

  const _SiteSummaryTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final siteId = state.selectedSiteId;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final summary = state.dailySummary;

    if (siteId == null || siteId.isEmpty) {
      return const Center(child: Text('Select a site on the Punch tab first.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppButton(
          text: 'Refresh Summary ($today)',
          isOutlined: true,
          isLoading: state.isLoading,
          onPressed: () {
            context.read<AttendanceBloc>().add(
                  LoadDailySummaryRequested(
                    siteId: siteId,
                    businessDate: today,
                  ),
                );
          },
        ),
        const SizedBox(height: 16),
        if (summary != null) ...[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _MetricCard(label: 'Workers', value: '${summary.totalWorkers}'),
              _MetricCard(
                label: 'In Progress',
                value: '${summary.inProgressSessions}',
              ),
              _MetricCard(
                label: 'Completed',
                value: '${summary.completedSessions}',
              ),
              _MetricCard(
                label: 'Total P-Units',
                value: summary.totalTotalPUnits.toStringAsFixed(1),
              ),
              _MetricCard(
                label: 'OT Hours',
                value: summary.totalOvertimeHours.toStringAsFixed(1),
              ),
            ],
          ),
        ] else
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Tap Refresh Summary to load today’s site stats.'),
            ),
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;

  const _MetricCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 145,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TvtTab extends StatelessWidget {
  final AttendanceState state;

  const _TvtTab({required this.state});

  Future<void> _showCreateTvtDialog(
    BuildContext context,
    String siteId,
  ) async {
    final topicController = TextEditingController();
    final remarksController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final bloc = context.read<AttendanceBloc>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Record Safety Talk (TVT)'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: topicController,
                labelText: 'Safety Topic',
                hintText: 'e.g. Working at heights — harness check',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: remarksController,
                labelText: 'Remarks (optional)',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              bloc.add(
                CreateTvtRequested(
                  siteId: siteId,
                  topic: topicController.text.trim(),
                  remarks: remarksController.text.trim(),
                ),
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    topicController.dispose();
    remarksController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final siteId = state.selectedSiteId;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (siteId == null || siteId.isEmpty) {
      return const Center(child: Text('Select a site on the Punch tab first.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                text: 'Load TVTs',
                isOutlined: true,
                onPressed: () {
                  context.read<AttendanceBloc>().add(
                        LoadTvtSessionsRequested(
                          siteId: siteId,
                          businessDate: today,
                        ),
                      );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OperationGate(
                permission: 'ATTENDANCE_RECORD',
                child: AppButton(
                  text: 'New TVT',
                  icon: Icons.add,
                  onPressed: () => _showCreateTvtDialog(context, siteId),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (state.tvtSessions.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No TVT briefings loaded for today.'),
            ),
          )
        else
          for (final tvt in state.tvtSessions)
            Card(
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.health_and_safety_outlined),
                title: Text(tvt.topic),
                subtitle: Text(
                  '${tvt.businessDate} · ${tvt.attendeeCount} attendees',
                ),
              ),
            ),
      ],
    );
  }
}
