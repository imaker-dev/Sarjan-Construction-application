import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_card.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/core/widgets/operation_gate.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_event.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_state.dart';
import 'package:sarjan_construction/features/attendance/presentation/constants/attendance_strings.dart';
import 'package:sarjan_construction/features/attendance/presentation/screens/daily_reports_screen.dart';
import 'package:sarjan_construction/features/auth/domain/models/access_context.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';

class AttendanceScreen extends StatelessWidget {
  final bool showAppBar;

  const AttendanceScreen({super.key, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc b) => b.state.user);
    final anchor =
        user?.resolveAttendanceAnchor() ?? const AttendanceAnchorResolution();

    AttendanceBloc? existingBloc;
    try {
      existingBloc = context.read<AttendanceBloc>();
    } catch (_) {
      existingBloc = null;
    }

    Widget view;
    if (existingBloc != null) {
      if (!existingBloc.state.hasLoaded && !existingBloc.state.isLoading) {
        existingBloc.add(
          AttendanceInitialized(
            siteId: anchor.siteId,
            headOfficeId: anchor.headOfficeId,
            projectIds: anchor.projectIds,
            requiresSite: anchor.requiresSite,
          ),
        );
      }
      view = BlocProvider<AttendanceBloc>.value(
        value: existingBloc,
        child: _AttendanceView(anchor: anchor),
      );
    } else {
      view = BlocProvider(
        create: (context) => AttendanceBloc(
          repository: context.read<AttendanceRepository>(),
          locationService: context.read<LocationService>(),
        )..add(
            AttendanceInitialized(
              siteId: anchor.siteId,
              headOfficeId: anchor.headOfficeId,
              projectIds: anchor.projectIds,
              requiresSite: anchor.requiresSite,
            ),
          ),
        child: _AttendanceView(anchor: anchor),
      );
    }

    if (!showAppBar) return view;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AttendanceStrings.attendanceAndTime),
        actions: [
          IconButton(
            tooltip: AttendanceStrings.dailySiteReports,
            icon: const Icon(Icons.assignment_turned_in_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DailyReportsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: view,
    );
  }
}

class _AttendanceView extends StatefulWidget {
  final AttendanceAnchorResolution anchor;

  const _AttendanceView({required this.anchor});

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
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  bottom: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                tabs: const [
                  Tab(
                    height: 38,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time_rounded, size: 17),
                        SizedBox(width: 6),
                        Text(AttendanceStrings.tabPunch),
                      ],
                    ),
                  ),
                  Tab(
                    height: 38,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_today_outlined, size: 16),
                        SizedBox(width: 6),
                        Text(AttendanceStrings.tabHistory),
                      ],
                    ),
                  ),
                  Tab(
                    height: 38,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bar_chart_rounded, size: 17),
                        SizedBox(width: 6),
                        Text(AttendanceStrings.tabSummary),
                      ],
                    ),
                  ),
                  Tab(
                    height: 38,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_user_outlined, size: 16),
                        SizedBox(width: 6),
                        Text(AttendanceStrings.tabSafetyTalk),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _PunchTab(
                    state: state,
                    anchor: widget.anchor,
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
  final AttendanceAnchorResolution anchor;

  const _PunchTab({
    required this.state,
    required this.anchor,
  });

  @override
  State<_PunchTab> createState() => _PunchTabState();
}

class _PunchTabState extends State<_PunchTab> {
  static const List<(String, String, IconData)> _breakTypes = [
    ('LUNCH', 'Lunch', Icons.restaurant_outlined),
    ('TEA', 'Tea', Icons.coffee_outlined),
    ('PRAYER', 'Prayer', Icons.volunteer_activism_outlined),
    ('EMERGENCY', 'Emergency', Icons.notifications_active_outlined),
    ('OTHER', 'Other', Icons.more_horiz_rounded),
  ];

  Timer? _ticker;
  String _selectedBreakType = 'LUNCH';
  String? _pendingAction;

  @override
  void didUpdateWidget(covariant _PunchTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.state.isSubmitting && _pendingAction != null) {
      _pendingAction = null;
    }
  }

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.state.activeSession != null) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration diff) {
    final totalSeconds = diff.inSeconds < 0 ? 0 : diff.inSeconds;
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final mins = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$mins:$secs';
  }

  bool _isOnBreakFromActivity(AttendanceState state) {
    if (state.activeSession?.activeBreak != null) return true;
    var onBreak = false;
    for (final item in state.activityLog) {
      final t = item.type.toLowerCase();
      if (t == 'break_start') {
        onBreak = true;
      } else if (t == 'break_end' || t == 'clock_out' || t == 'check_out') {
        onBreak = false;
      }
    }
    return onBreak;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    final active = state.activeSession;
    final policy = state.effectivePolicy;
    final activeBreak = active?.activeBreak;
    final isOnBreak = _isOnBreakFromActivity(state);

    final siteMap = <String, String>{...widget.anchor.availableSites};
    for (final s in state.availableSites) {
      siteMap[s.id] = s.name;
    }
    final activeSiteId = state.selectedSiteId ?? widget.anchor.siteId;
    final hasResolvedSite = activeSiteId != null && activeSiteId.isNotEmpty;
    final hasResolvedHo = (state.selectedHeadOfficeId ??
            widget.anchor.headOfficeId) !=
        null;
    final resolvedAnchorLabel = active?.siteName ??
        (hasResolvedSite ? (siteMap[activeSiteId] ?? widget.anchor.siteName) : null) ??
        widget.anchor.headOfficeName;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<AttendanceBloc>().add(
              AttendanceInitialized(
                siteId: state.selectedSiteId,
                headOfficeId: state.selectedHeadOfficeId,
                projectIds: widget.anchor.projectIds,
                requiresSite: widget.anchor.requiresSite,
                force: true,
              ),
            );
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (state.isLoadingSites)
            const LinearProgressIndicator(minHeight: 3)
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: resolvedAnchorLabel == null
                      ? theme.colorScheme.error.withValues(alpha: 0.45)
                      : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    resolvedAnchorLabel == null
                        ? Icons.warning_amber_rounded
                        : (hasResolvedSite
                            ? Icons.location_on_outlined
                            : Icons.apartment_outlined),
                    size: 22,
                    color: resolvedAnchorLabel == null
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: siteMap.length > 1
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Work Site',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: siteMap.containsKey(state.selectedSiteId)
                                      ? state.selectedSiteId
                                      : null,
                                  isDense: true,
                                  isExpanded: true,
                                  icon: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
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
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hasResolvedSite
                                    ? 'Work Site'
                                    : (hasResolvedHo ? 'Office' : 'Location'),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                resolvedAnchorLabel ??
                                    (widget.anchor.requiresSite
                                        ? 'Site required. Contact admin.'
                                        : 'No site or office assigned. Contact admin.'),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          if (state.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            _StatusBannerCard(
              active: active,
              activeBreak: activeBreak,
              workElapsed: active != null
                  ? _formatDuration(active.netWorkedDuration())
                  : '00:00:00',
              breakElapsed: active != null
                  ? _formatDuration(active.activeBreakDuration())
                  : '00:00:00',
            ),
            if (policy != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _InfoTileCard(
                      icon: Icons.verified_user_outlined,
                      title: 'Attendance Policy',
                      subtitle: policy.name,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoTileCard(
                      icon: Icons.coffee_outlined,
                      title: 'Break Limit',
                      subtitle: policy.isDynamicBreak
                          ? 'Up to ${policy.maxDynamicBreakMins} minutes'
                          : '${policy.fixedBreakMins} min fixed',
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            if (active == null)
              AppButton(
                text: AttendanceStrings.punchIn,
                icon: Icons.login_rounded,
                isLoading: state.isSubmitting,
                onPressed: () {
                  context
                      .read<AttendanceBloc>()
                      .add(const PunchInRequested());
                },
              )
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isOnBreak) ...[
                      Text(
                        'Start a Break',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Choose a break type to pause your work time.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (var i = 0; i < _breakTypes.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _BreakTypeTile(
                                label: _breakTypes[i].$2,
                                icon: _breakTypes[i].$3,
                                selected:
                                    _selectedBreakType == _breakTypes[i].$1,
                                onTap: state.isSubmitting
                                    ? null
                                    : () {
                                        setState(() {
                                          _selectedBreakType =
                                              _breakTypes[i].$1;
                                        });
                                      },
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        text: AttendanceStrings.startBreak,
                        isOutlined: true,
                        icon: Icons.play_circle_outline_rounded,
                        isLoading:
                            state.isSubmitting && _pendingAction == 'break_start',
                        onPressed: state.isSubmitting
                            ? null
                            : () {
                                setState(() => _pendingAction = 'break_start');
                                context.read<AttendanceBloc>().add(
                                      StartBreakRequested(
                                        breakType: _selectedBreakType,
                                        remarks: _selectedBreakType,
                                      ),
                                    );
                              },
                      ),
                    ] else
                      AppButton(
                        text: AttendanceStrings.endBreak,
                        isOutlined: true,
                        icon: Icons.stop_circle_outlined,
                        isLoading:
                            state.isSubmitting && _pendingAction == 'break_end',
                        onPressed: state.isSubmitting
                            ? null
                            : () {
                                setState(() => _pendingAction = 'break_end');
                                context.read<AttendanceBloc>().add(
                                      const EndBreakRequested(),
                                    );
                              },
                      ),
                    const SizedBox(height: 12),
                    AppButton(
                      text: AttendanceStrings.punchOut,
                      icon: Icons.logout_rounded,
                      backgroundColor: context.semanticColors.danger,
                      isLoading:
                          state.isSubmitting && _pendingAction == 'punch_out',
                      onPressed: state.isSubmitting
                          ? null
                          : () {
                              setState(() => _pendingAction = 'punch_out');
                              context
                                  .read<AttendanceBloc>()
                                  .add(const PunchOutRequested());
                            },
                    ),
                  ],
                ),
              ),
          ],
          if (state.weeklyProgress != null) ...[
            const SizedBox(height: 18),
            _WeeklyProgressCard(progress: state.weeklyProgress!),
          ],
          if (state.activityLog.isNotEmpty || active != null) ...[
            const SizedBox(height: 18),
            _TodaysActivityCard(
              activityLog: state.activityLog,
              fallbackSession: active,
              isDelayedClockIn: state.isDelayedClockIn,
              scheduledClockInAt: state.scheduledClockInAt,
            ),
          ],
        ],
      ),
    );
  }
}

class _WeeklyProgressCard extends StatelessWidget {
  final WeeklyProgress progress;

  const _WeeklyProgressCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = progress.targetWeeklyHours > 0
        ? (progress.completedWeeklyHours / progress.targetWeeklyHours)
            .clamp(0.0, 1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: AttendanceStrings.weeklyProgressTitle,
          trailing: AppStatusChip(
            label: progress.status,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 6),
        AppCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 7,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${progress.completedWeeklyHours.toStringAsFixed(1)}h / ${progress.targetWeeklyHours.toStringAsFixed(1)}h',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${progress.remainingWorkDaysInWeek} work days left',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodaysActivityCard extends StatefulWidget {
  final List<AttendanceActivityItem> activityLog;
  final AttendanceSession? fallbackSession;
  final bool isDelayedClockIn;
  final DateTime? scheduledClockInAt;

  const _TodaysActivityCard({
    required this.activityLog,
    required this.fallbackSession,
    this.isDelayedClockIn = false,
    this.scheduledClockInAt,
  });

  @override
  State<_TodaysActivityCard> createState() => _TodaysActivityCardState();
}

class _TodaysActivityCardState extends State<_TodaysActivityCard> {
  String _filter = 'All'; // All | Shifts | Breaks

  String _titleFor(String type) {
    return switch (type) {
      'clock_in' => 'Clocked in',
      'clock_out' => 'Clocked out',
      'break_start' => 'Break started',
      'break_end' => 'Break ended',
      _ => type.replaceAll('_', ' '),
    };
  }

  String _lateByText(DateTime? clockInAt) {
    if (!widget.isDelayedClockIn ||
        widget.scheduledClockInAt == null ||
        clockInAt == null) {
      return '';
    }
    final diff = clockInAt.toUtc().difference(widget.scheduledClockInAt!.toUtc());
    if (diff.inMinutes <= 0) return '';
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return h > 0 ? 'Late by ${h}h ${m}m' : 'Late by ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allItems = widget.activityLog.isNotEmpty
        ? widget.activityLog
        : [
            if (widget.fallbackSession != null) ...[
              AttendanceActivityItem(
                id: '${widget.fallbackSession!.id}_in',
                type: 'clock_in',
                at: widget.fallbackSession!.punchInAt,
                siteName: widget.fallbackSession!.siteName,
                distanceM: widget.fallbackSession!.punchInDistanceM,
                withinGeofence: widget.fallbackSession!.punchInWithinGeofence,
              ),
              for (final b in widget.fallbackSession!.breaks) ...[
                AttendanceActivityItem(
                  id: '${b.id}_start',
                  type: 'break_start',
                  at: b.startedAt,
                  remarks: b.breakType,
                ),
                if (b.endedAt != null)
                  AttendanceActivityItem(
                    id: '${b.id}_end',
                    type: 'break_end',
                    at: b.endedAt,
                    remarks: b.breakType,
                  ),
              ],
              if (widget.fallbackSession!.punchOutAt != null)
                AttendanceActivityItem(
                  id: '${widget.fallbackSession!.id}_out',
                  type: 'clock_out',
                  at: widget.fallbackSession!.punchOutAt,
                  siteName: widget.fallbackSession!.siteName,
                  distanceM: widget.fallbackSession!.punchOutDistanceM,
                  withinGeofence: widget.fallbackSession!.punchOutWithinGeofence,
                ),
            ],
          ];

    if (allItems.isEmpty) return const SizedBox.shrink();

    final items = allItems.where((item) {
      final t = item.type.toLowerCase();
      if (_filter == 'Shifts') {
        return t == 'clock_in' ||
            t == 'clock_out' ||
            t == 'check_in' ||
            t == 'check_out';
      }
      if (_filter == 'Breaks') {
        return t.contains('break');
      }
      return true;
    }).toList();

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Activity log',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Every clock-in, break and clock-out',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final tab in const ['All', 'Shifts', 'Breaks']) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(tab),
                          selected: _filter == tab,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => setState(() => _filter = tab),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.14),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Today',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${items.length} event${items.length == 1 ? '' : 's'}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 58,
                color: theme.colorScheme.outline.withValues(alpha: 0.1),
              ),
            Builder(
              builder: (_) {
                final item = items[i];
                final t = item.type.toLowerCase();
                final isOut = t == 'clock_out' || t == 'check_out';
                final isBreak = t.contains('break');
                final iconColor = isOut
                    ? AppPalette.danger
                    : (isBreak ? Colors.amber.shade700 : AppPalette.success);
                final lateText = (t == 'clock_in' || t == 'check_in')
                    ? _lateByText(item.at)
                    : '';
                final breakSubtitle = [
                  if (item.remarks?.isNotEmpty == true) item.remarks!,
                  if (item.durationMins != null) '${item.durationMins}m',
                ].join(' · ');
                final rangeText = isBreak
                    ? (breakSubtitle.isNotEmpty ? breakSubtitle : 'Break')
                    : (item.withinGeofence == false
                        ? 'Outside allowed range'
                        : 'Within allowed range');

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isOut
                              ? Icons.logout_rounded
                              : (isBreak
                                  ? Icons.free_breakfast_outlined
                                  : Icons.login_rounded),
                          size: 17,
                          color: iconColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _titleFor(item.type),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rangeText,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (lateText.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                lateText,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.amber.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (item.at != null)
                        Text(
                          DateFormat.jm().format(item.at!.toLocal()),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _StatusBannerCard extends StatelessWidget {
  final AttendanceSession? active;
  final AttendanceBreak? activeBreak;
  final String workElapsed;
  final String breakElapsed;

  const _StatusBannerCard({
    required this.active,
    required this.activeBreak,
    required this.workElapsed,
    required this.breakElapsed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final isPunchedIn = active != null;
    final isOnBreak = activeBreak != null;
    final accent = isPunchedIn
        ? (isOnBreak ? semantic.warning : semantic.success)
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isPunchedIn
            ? LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.14),
                  accent.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isPunchedIn ? null : theme.colorScheme.surface,
        border: Border.all(
          color: isPunchedIn
              ? accent.withValues(alpha: 0.3)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isPunchedIn
                  ? accent
                  : theme.colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPunchedIn
                  ? (isOnBreak ? Icons.pause_rounded : Icons.check_rounded)
                  : Icons.access_time_rounded,
              color: isPunchedIn ? Colors.white : accent,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: isPunchedIn ? 'You are ' : 'Not Punched In',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    children: isPunchedIn
                        ? [
                            TextSpan(
                              text: isOnBreak ? 'On Break' : 'Punched In',
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isOnBreak
                      ? 'Work paused at $workElapsed'
                      : (active?.punchInAt != null
                          ? 'Started at ${DateFormat.jm().format(active!.punchInAt!.toLocal())} • Working duration'
                          : 'Tap Punch In to start your shift'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (isPunchedIn) ...[
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isOnBreak ? 'Break' : 'Active',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isOnBreak ? breakElapsed : workElapsed,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoTileCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoTileCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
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
}

class _BreakTypeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  const _BreakTypeTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? primary : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? primary
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected
                      ? Colors.white
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: -6,
                right: 2,
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 11,
                    color: primary,
                  ),
                ),
              ),
          ],
        ),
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
        title: const Text(AttendanceStrings.regularizeSession),
        content: Form(
          key: formKey,
          child: AppTextField(
            controller: remarksController,
            labelText: AttendanceStrings.remarksRequiredLabel,
            hintText: AttendanceStrings.remarksCorrectionHint,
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
            child: const Text(AttendanceStrings.cancel),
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
            child: const Text(AttendanceStrings.submit),
          ),
        ],
      ),
    );
    remarksController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.select((AuthBloc b) => b.state.user);
    final employeeId = user?.employeeId ?? state.activeSession?.employeeId;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (employeeId != null && employeeId.isNotEmpty) ...[
          _MonthlyCalendarCard(
            employeeId: employeeId,
            state: state,
          ),
          const SizedBox(height: 14),
        ],
        AppSectionHeader(
          title: 'Sessions',
          badge: '${state.sessions.length}',
        ),
        const SizedBox(height: 6),
        if (state.isLoading && state.sessions.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          )
        else if (state.sessions.isEmpty)
          const AppCard(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(AttendanceStrings.noAttendanceSessions),
              ),
            ),
          )
        else ...[
          for (var index = 0; index < state.sessions.length; index++) ...[
            if (index > 0) const SizedBox(height: 8),
            Builder(
              builder: (context) {
                final s = state.sessions[index];
                final inTime = s.punchInAt != null
                    ? DateFormat.jm().format(s.punchInAt!.toLocal())
                    : '--';
                final outTime = s.punchOutAt != null
                    ? DateFormat.jm().format(s.punchOutAt!.toLocal())
                    : 'In Progress';
                final statusColor = s.status == 'COMPLETED'
                    ? AppPalette.success
                    : (s.isFlagged ? AppPalette.danger : AppPalette.info);

                return AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  s.businessDate,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AppStatusChip(
                                  label: s.status,
                                  color: statusColor,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$inTime → $outTime',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (s.breaks.isNotEmpty ||
                                (s.breakDurationMins ?? 0) > 0) ...[
                              const SizedBox(height: 2),
                              Text(
                                s.breaks.isNotEmpty
                                    ? 'Breaks: ${s.breaks.map((b) {
                                        final bs = b.startedAt != null
                                            ? DateFormat.jm().format(b.startedAt!.toLocal())
                                            : '--';
                                        final be = b.endedAt != null
                                            ? DateFormat.jm().format(b.endedAt!.toLocal())
                                            : 'Open';
                                        return '${b.breakType} ($bs–$be)';
                                      }).join(', ')}'
                                    : 'Break: ${s.breakDurationMins} mins',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            if (s.totalPUnits != null)
                              Text(
                                'Units: ${s.totalPUnits} P · OT: ${s.overtimeHours ?? 0}h',
                                style: theme.textTheme.labelSmall,
                              ),
                            if (s.isFlagged && s.flagReason != null)
                              Text(
                                'Flag: ${s.flagReason}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                          ],
                        ),
                      ),
                      OperationGate(
                        permission: 'ATTENDANCE_MANAGE',
                        child: IconButton(
                          tooltip: 'Regularize',
                          icon: const Icon(Icons.edit_note_rounded),
                          onPressed: () => _showRegularizeDialog(context, s),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
          if (state.hasMoreSessions)
            Center(
              child: TextButton(
                onPressed: state.isLoadingMore
                    ? null
                    : () => context
                        .read<AttendanceBloc>()
                        .add(const LoadMoreSessionsRequested()),
                child: state.isLoadingMore
                    ? const CircularProgressIndicator()
                    : const Text(AttendanceStrings.loadMore),
              ),
            ),
        ],
      ],
    );
  }
}

class _MonthlyCalendarCard extends StatefulWidget {
  final String employeeId;
  final AttendanceState state;

  const _MonthlyCalendarCard({
    required this.employeeId,
    required this.state,
  });

  @override
  State<_MonthlyCalendarCard> createState() => _MonthlyCalendarCardState();
}

class _MonthlyCalendarCardState extends State<_MonthlyCalendarCard> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchMonth();
    });
  }

  void _fetchMonth() {
    context.read<AttendanceBloc>().add(
          LoadMusterRollRequested(
            employeeId: widget.employeeId,
            year: _currentMonth.year,
            month: _currentMonth.month,
          ),
        );
  }

  void _changeMonth(int delta) {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + delta, 1);
    });
    _fetchMonth();
  }

  Future<void> _pickMonthYear() async {
    final now = DateTime.now();
    var selectedYear = _currentMonth.year;
    final selectedMonth = _currentMonth.month;
    final years = [for (var y = 2020; y <= now.year + 1; y++) y];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    final picked = await showDialog<DateTime>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final theme = Theme.of(dialogCtx);
          return AlertDialog(
            title: const Text('Select Month & Year'),
            content: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: years.contains(selectedYear)
                        ? selectedYear
                        : now.year,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: years
                        .map(
                          (y) => DropdownMenuItem<int>(
                            value: y,
                            child: Text('$y'),
                          ),
                        )
                        .toList(),
                    onChanged: (y) {
                      if (y != null) setDialogState(() => selectedYear = y);
                    },
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 12,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.2,
                    ),
                    itemBuilder: (_, idx) {
                      final m = idx + 1;
                      final isSelected = m == selectedMonth;
                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => Navigator.of(dialogCtx).pop(
                          DateTime(selectedYear, m, 1),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            months[idx],
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: const Text(AttendanceStrings.cancel),
              ),
            ],
          );
        },
      ),
    );

    if (picked != null && mounted) {
      setState(() => _currentMonth = picked);
      _fetchMonth();
    }
  }

  void _openDayDetail(BuildContext context, String dateStr, String? sessionId) {
    context.read<AttendanceBloc>().add(
          LoadSessionDetailRequested(
            sessionId: sessionId,
            employeeId: widget.employeeId,
            businessDate: dateStr,
          ),
        );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<AttendanceBloc>(),
        child: _SessionDetailModal(businessDate: dateStr),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muster = widget.state.musterRoll;
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final firstWeekday = _currentMonth.weekday % 7; // Sunday = 0
    final totalCells = ((firstWeekday + daysInMonth + 6) ~/ 7) * 7;

    final dayMap = <String, MusterRollDay>{
      for (final d in muster?.days ?? const <MusterRollDay>[])
        d.businessDate: d,
    };
    final sessionByDate = <String, AttendanceSession>{
      for (final s in muster?.sessions ?? const <AttendanceSession>[])
        s.businessDate: s,
    };
    final holidayMap = <String, MusterHoliday>{
      for (final h in muster?.holidays ?? const <MusterHoliday>[]) h.date: h,
    };
    final leaves = (muster?.leaves.isNotEmpty ?? false)
        ? muster!.leaves
        : widget.state.approvedLeaves;
    final weeklyOff =
        (muster?.weeklyOffDays.isNotEmpty ?? false) ? muster!.weeklyOffDays : const [0];

    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final gridBorderColor = theme.colorScheme.outline.withValues(alpha: 0.22);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(title: 'Attendance Info'),
        const SizedBox(height: 6),
        AppCard(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left_rounded, size: 18),
                    label: const Text('Prev'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _pickMonthYear,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateFormat('MMMM yyyy').format(_currentMonth),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _changeMonth(1),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Next'),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right_rounded, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
              if (widget.state.isLoadingMusterRoll)
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: gridBorderColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.35),
                        border: Border(
                          bottom: BorderSide(color: gridBorderColor),
                        ),
                      ),
                      child: Row(
                        children: [
                          for (var i = 0; i < weekdays.length; i++)
                            Expanded(
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                decoration: BoxDecoration(
                                  border: i > 0
                                      ? Border(
                                          left: BorderSide(
                                            color: gridBorderColor,
                                          ),
                                        )
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    weekdays[i],
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    for (var week = 0; week < totalCells ~/ 7; week++)
                      Container(
                        decoration: BoxDecoration(
                          border: week > 0
                              ? Border(
                                  top: BorderSide(color: gridBorderColor),
                                )
                              : null,
                        ),
                        child: Row(
                          children: [
                            for (var col = 0; col < 7; col++)
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final cellIndex = week * 7 + col;
                                    final dayOffset =
                                        cellIndex - firstWeekday + 1;
                                    final cellDate = DateTime(
                                      _currentMonth.year,
                                      _currentMonth.month,
                                      dayOffset,
                                    );
                                    final isCurrentMonth =
                                        cellDate.month == _currentMonth.month &&
                                            cellDate.year == _currentMonth.year;
                                    final dateStr = DateFormat('yyyy-MM-dd')
                                        .format(cellDate);
                                    final dayNum = cellDate.day
                                        .toString()
                                        .padLeft(2, '0');

                                    final dayInfo =
                                        isCurrentMonth ? dayMap[dateStr] : null;
                                    final sessionInfo = isCurrentMonth
                                        ? sessionByDate[dateStr]
                                        : null;
                                    final holiday = isCurrentMonth
                                        ? holidayMap[dateStr]
                                        : null;
                                    LeaveRequestItem? leaveMatch;
                                    if (isCurrentMonth) {
                                      for (final l in leaves) {
                                        if (l.coversDate(dateStr)) {
                                          leaveMatch = l;
                                          break;
                                        }
                                      }
                                    }
                                    final isWeeklyOff = weeklyOff
                                        .contains(cellDate.weekday % 7);

                                    String code = '';
                                    Color codeColor =
                                        theme.colorScheme.onSurface;
                                    String shiftLabel = '';
                                    if (isCurrentMonth) {
                                      if (dayInfo != null) {
                                        switch (dayInfo.status) {
                                          case 'PRESENT':
                                            code = 'P';
                                            codeColor =
                                                theme.colorScheme.onSurface;
                                            shiftLabel = 'GEN';
                                            break;
                                          case 'LEAVE':
                                            code = (dayInfo.leaveCode ?? 'L')
                                                .toUpperCase();
                                            codeColor = const Color(0xFF6366F1);
                                            break;
                                          case 'HOLIDAY':
                                            code = 'H';
                                            codeColor = const Color(0xFF38BDF8);
                                            break;
                                          case 'REST_DAY':
                                          case 'WEEKLY_OFF':
                                            code = 'O';
                                            codeColor = theme
                                                .colorScheme.onSurfaceVariant;
                                            break;
                                          case 'ABSENT':
                                            code = 'A';
                                            codeColor = const Color(0xFFF43F5E);
                                            shiftLabel = 'GEN';
                                            break;
                                        }
                                      } else if (sessionInfo != null &&
                                          ((sessionInfo.presentUnits ?? 0) >
                                                  0 ||
                                              sessionInfo.punchInAt != null)) {
                                        code = 'P';
                                        codeColor =
                                            theme.colorScheme.onSurface;
                                        shiftLabel = 'GEN';
                                      } else if (leaveMatch != null) {
                                        code = (leaveMatch.leaveCode ?? 'L')
                                            .toUpperCase();
                                        codeColor = const Color(0xFF6366F1);
                                      } else if (holiday != null) {
                                        code = 'H';
                                        codeColor = const Color(0xFF38BDF8);
                                      } else if (isWeeklyOff) {
                                        code = 'O';
                                        codeColor =
                                            theme.colorScheme.onSurfaceVariant;
                                      } else if (dateStr.compareTo(todayStr) <=
                                          0) {
                                        code = 'A';
                                        codeColor = const Color(0xFFF43F5E);
                                        shiftLabel = 'GEN';
                                      }
                                    }

                                    final showLateOrEarly = isCurrentMonth &&
                                        ((dayInfo?.isLate ?? false) ||
                                            (dayInfo?.isEarlyLeave ?? false) ||
                                            (sessionInfo
                                                    ?.hasLateOrEarlyIndicator ??
                                                false));
                                    final showOvertime = isCurrentMonth &&
                                        ((dayInfo?.overtimePUnits ?? 0) > 0 ||
                                            (sessionInfo
                                                    ?.hasOvertimeIndicator ??
                                                false));
                                    final isToday = isCurrentMonth &&
                                        dateStr == todayStr;

                                    return InkWell(
                                      onTap: isCurrentMonth
                                          ? () => _openDayDetail(
                                                context,
                                                dateStr,
                                                dayInfo?.sessionId ??
                                                    sessionInfo?.id,
                                              )
                                          : null,
                                      child: Container(
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: isToday
                                              ? theme.colorScheme.primary
                                                  .withValues(alpha: 0.08)
                                              : null,
                                          border: col > 0
                                              ? Border(
                                                  left: BorderSide(
                                                    color: gridBorderColor,
                                                  ),
                                                )
                                              : null,
                                        ),
                                        child: Stack(
                                          children: [
                                            Positioned(
                                              top: 3,
                                              left: 4,
                                              child: Text(
                                                dayNum,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: isCurrentMonth
                                                      ? FontWeight.w700
                                                      : FontWeight.w400,
                                                  color: isCurrentMonth
                                                      ? (isToday
                                                          ? theme.colorScheme
                                                              .primary
                                                          : theme.colorScheme
                                                              .onSurface)
                                                      : theme.colorScheme
                                                          .onSurfaceVariant
                                                          .withValues(
                                                              alpha: 0.45),
                                                ),
                                              ),
                                            ),
                                            if (showOvertime)
                                              Positioned(
                                                top: 4,
                                                right: 4,
                                                child: Container(
                                                  width: 6,
                                                  height: 6,
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Color(0xFFFACC15),
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              ),
                                            if (code.isNotEmpty)
                                              Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4),
                                                  child: Text(
                                                    code,
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: codeColor,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            if (shiftLabel.isNotEmpty)
                                              Positioned(
                                                bottom: 2,
                                                right: 3,
                                                child: Text(
                                                  shiftLabel,
                                                  style: TextStyle(
                                                    fontSize: 7.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: theme.colorScheme
                                                        .onSurfaceVariant
                                                        .withValues(alpha: 0.7),
                                                  ),
                                                ),
                                              ),
                                            if (showLateOrEarly)
                                              const Positioned(
                                                bottom: 0,
                                                left: 0,
                                                child: CustomPaint(
                                                  size: Size(8, 8),
                                                  painter:
                                                      _CornerTrianglePainter(
                                                    color: Color(0xFFEC4899),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Legends',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CustomPaint(
                        size: Size(9, 9),
                        painter: _CornerTrianglePainter(
                          color: Color(0xFFEC4899),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Late / Early leave',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFACC15),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text('Overtime', style: theme.textTheme.labelSmall),
                    ],
                  ),
                  const _LegendLetterItem(
                    letter: 'A',
                    color: Color(0xFFF43F5E),
                    label: 'Absent',
                  ),
                  _LegendLetterItem(
                    letter: 'O',
                    color: theme.colorScheme.onSurfaceVariant,
                    label: 'Rest Day',
                  ),
                  _LegendLetterItem(
                    letter: 'P',
                    color: theme.colorScheme.onSurface,
                    label: 'Present',
                  ),
                  const _LegendLetterItem(
                    letter: 'L',
                    color: Color(0xFF6366F1),
                    label: 'Leave',
                  ),
                  const _LegendLetterItem(
                    letter: 'H',
                    color: Color(0xFF38BDF8),
                    label: 'Holiday',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendLetterItem extends StatelessWidget {
  final String letter;
  final Color color;
  final String label;

  const _LegendLetterItem({
    required this.letter,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          letter,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _CornerTrianglePainter extends CustomPainter {
  final Color color;

  const _CornerTrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornerTrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SessionDetailModal extends StatelessWidget {
  final String businessDate;

  const _SessionDetailModal({required this.businessDate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: BlocBuilder<AttendanceBloc, AttendanceState>(
          builder: (context, state) {
            if (state.isLoadingSessionDetail) {
              return const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final session = state.selectedSessionDetail;
            if (session == null) {
              return SizedBox(
                height: 150,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_busy_outlined,
                          size: 32, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(height: 8),
                      Text(
                        AttendanceStrings.noSessionForDay,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              );
            }
            final inTime = session.punchInAt != null
                ? DateFormat.jm().format(session.punchInAt!.toLocal())
                : '--';
            final outTime = session.punchOutAt != null
                ? DateFormat.jm().format(session.punchOutAt!.toLocal())
                : 'In Progress';
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${AttendanceStrings.sessionDetailsTitle} · $businessDate',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        session.status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _InfoTileCard(
                        icon: Icons.login_rounded,
                        title: AttendanceStrings.punchIn,
                        subtitle: inTime,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _InfoTileCard(
                        icon: Icons.logout_rounded,
                        title: AttendanceStrings.punchOut,
                        subtitle: outTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Builder(
                  builder: (_) {
                    var computedBreakMins = 0;
                    for (final b in session.breaks) {
                      if (b.durationMins != null) {
                        computedBreakMins += b.durationMins!;
                      } else if (b.startedAt != null && b.endedAt != null) {
                        final d = b.endedAt!
                            .toUtc()
                            .difference(b.startedAt!.toUtc())
                            .inMinutes;
                        if (d > 0) computedBreakMins += d;
                      }
                    }
                    final breakMins =
                        session.breakDurationMins ?? computedBreakMins;
                    final netMins = session.netDurationMins ??
                        session.netWorkedDuration().inMinutes;
                    return Row(
                      children: [
                        Expanded(
                          child: _InfoTileCard(
                            icon: Icons.timer_outlined,
                            title: 'Net Work',
                            subtitle: '$netMins mins',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _InfoTileCard(
                            icon: Icons.coffee_outlined,
                            title: 'Break',
                            subtitle: '$breakMins mins',
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (session.breaks.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  AppSectionHeader(
                    title: 'Breaks',
                    badge: '${session.breaks.length}',
                  ),
                  const SizedBox(height: 4),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < session.breaks.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              color: theme.colorScheme.outline
                                  .withValues(alpha: 0.14),
                            ),
                          ListTile(
                            dense: true,
                            leading: Icon(
                              Icons.free_breakfast_outlined,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            title: Text(
                              session.breaks[i].breakType,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${session.breaks[i].startedAt != null ? DateFormat.jm().format(session.breaks[i].startedAt!.toLocal()) : '--'}'
                              ' → '
                              '${session.breaks[i].endedAt != null ? DateFormat.jm().format(session.breaks[i].endedAt!.toLocal()) : 'In Progress'}',
                              style: theme.textTheme.labelSmall,
                            ),
                            trailing: session.breaks[i].durationMins != null
                                ? Text(
                                    '${session.breaks[i].durationMins}m',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (session.punchInLatitude != null &&
                    session.punchInLongitude != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Location: ${session.punchInLatitude!.toStringAsFixed(6)}, ${session.punchInLongitude!.toStringAsFixed(6)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    if ((session.lateMins ?? 0) > 0)
                      Chip(
                        label: Text(
                          '${AttendanceStrings.lateBadge} (${session.lateMins}m)',
                        ),
                      ),
                    if ((session.earlyLeaveMins ?? 0) > 0)
                      Chip(
                        label: Text(
                          '${AttendanceStrings.earlyLeaveBadge} (${session.earlyLeaveMins}m)',
                        ),
                      ),
                    if ((session.overtimeHours ?? 0) > 0)
                      Chip(
                        label: Text(
                          '${AttendanceStrings.overtimeBadge} (${session.overtimeHours}h)',
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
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
      return const Center(child: Text(AttendanceStrings.selectSiteFirst));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppButton(
          text: AttendanceStrings.refreshSummary(today),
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
              child: Text(AttendanceStrings.tapRefreshSummary),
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
        title: const Text(AttendanceStrings.recordSafetyTalk),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: topicController,
                labelText: AttendanceStrings.safetyTopicLabel,
                hintText: AttendanceStrings.safetyTopicHint,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: remarksController,
                labelText: AttendanceStrings.remarksOptionalLabel,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AttendanceStrings.cancel),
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
            child: const Text(AttendanceStrings.create),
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
      return const Center(child: Text(AttendanceStrings.selectSiteFirst));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                text: AttendanceStrings.loadTvts,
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
                  text: AttendanceStrings.newTvt,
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
              child: Text(AttendanceStrings.noTvtBriefings),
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
