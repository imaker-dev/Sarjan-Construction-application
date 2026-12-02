import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/services/location_service.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/operation_gate.dart';
import 'package:sarjan_construction/features/attendance/domain/models/attendance_models.dart';
import 'package:sarjan_construction/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_event.dart';
import 'package:sarjan_construction/features/attendance/presentation/bloc/attendance_state.dart';
import 'package:sarjan_construction/features/attendance/presentation/constants/attendance_strings.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    final active = state.activeSession;
    final policy = state.effectivePolicy;
    final activeBreak = active?.activeBreak;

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
            OperationGate(
              customCheck: (access) =>
                  access.hasPermission('ATTENDANCE_RECORD') ||
                  access.hasOperation(OperationKeys.selfAttendancePunch),
              child: active == null
                  ? AppButton(
                      text: AttendanceStrings.punchIn,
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
                          if (activeBreak == null) ...[
                            Text(
                              'Start a Break',
                              style: theme.textTheme.titleMedium?.copyWith(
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
                            const SizedBox(height: 16),
                            AppButton(
                              text: AttendanceStrings.startBreak,
                              isOutlined: true,
                              icon: Icons.play_circle_outline_rounded,
                              isLoading: state.isSubmitting,
                              onPressed: () {
                                context.read<AttendanceBloc>().add(
                                      StartBreakRequested(
                                        breakType: _selectedBreakType,
                                      ),
                                    );
                              },
                            ),
                          ] else
                            AppButton(
                              text: AttendanceStrings.endBreak,
                              isOutlined: true,
                              icon: Icons.stop_circle_outlined,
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
                          text: AttendanceStrings.punchOut,
                          icon: Icons.logout_rounded,
                          backgroundColor: context.semanticColors.danger,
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
    if (state.isLoading && state.sessions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.sessions.isEmpty) {
      return const Center(
        child: Text(AttendanceStrings.noAttendanceSessions),
      );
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
                  : const Text(AttendanceStrings.loadMore),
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
