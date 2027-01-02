import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/realtime_notification_listener.dart';
import 'package:sarjan_construction/features/tvt/domain/models/tvt_models.dart';
import 'package:sarjan_construction/features/tvt/domain/repositories/tvt_repository.dart';
import 'package:sarjan_construction/features/tvt/presentation/bloc/tvt_bloc.dart';
import 'package:sarjan_construction/features/tvt/presentation/bloc/tvt_event.dart';
import 'package:sarjan_construction/features/tvt/presentation/bloc/tvt_state.dart';
import 'package:sarjan_construction/features/tvt/presentation/constants/tvt_strings.dart';
import 'package:sarjan_construction/features/tvt/presentation/screens/tvt_session_detail_screen.dart';

class WorkforceTvtSection extends StatefulWidget {
  final String? siteId;

  const WorkforceTvtSection({
    super.key,
    this.siteId,
  });

  @override
  State<WorkforceTvtSection> createState() => _WorkforceTvtSectionState();
}

class _WorkforceTvtSectionState extends State<WorkforceTvtSection> {
  TvtBloc? _tvtBloc;
  String _statusFilter = TvtStrings.all;
  bool _todayOnly = false;
  String? _lastSiteId;

  TvtRepository? _tryGetTvtRepo() {
    try {
      return ServiceLocator.instance.get<TvtRepository>();
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _tvtBloc = TvtBloc(repository: _tryGetTvtRepo());
    _loadSessions();
  }

  @override
  void didUpdateWidget(covariant WorkforceTvtSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.siteId != _lastSiteId) {
      _loadSessions();
    }
  }

  @override
  void dispose() {
    _tvtBloc?.close();
    super.dispose();
  }

  void _loadSessions() {
    _lastSiteId = widget.siteId;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _tvtBloc?.add(
      LoadTvtSessionsListEvent(
        siteId: widget.siteId,
        status: _statusFilter == TvtStrings.all ? null : _statusFilter,
        dateFrom: _todayOnly ? today : null,
        dateTo: _todayOnly ? today : null,
      ),
    );
  }

  Future<void> _openSessionDetail(ScheduledTvtSession session) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TvtSessionDetailScreen(initialSession: session),
      ),
    );
    if (mounted) {
      _loadSessions();
    }
  }

  Color _statusColor(ThemeData theme, String status) {
    switch (status.toUpperCase()) {
      case 'OPEN':
        return AppPalette.success;
      case 'SCHEDULED':
        return theme.colorScheme.primary;
      case 'CANCELLED':
        return AppPalette.danger;
      case 'CLOSED':
      default:
        return theme.colorScheme.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocProvider<TvtBloc>.value(
      value: _tvtBloc!,
      child: RealtimeNotificationListener(
        onNotification: (notif) {
          final evt = notif.eventType.toUpperCase();
          final res = (notif.resourceType ?? '').toUpperCase();
          if (evt.startsWith('TVT_') ||
              res == 'SAFETY_TVT_SESSION' ||
              res == 'TVT_REMINDER') {
            _tvtBloc?.add(LoadTvtSessionsListEvent(siteId: widget.siteId));
          }
        },
        onReconnect: () =>
            _tvtBloc?.add(LoadTvtSessionsListEvent(siteId: widget.siteId)),
        child: BlocConsumer<TvtBloc, TvtState>(
        listenWhen: (prev, curr) =>
            curr.errorMessage != null && curr.errorMessage != prev.errorMessage,
        listener: (context, state) {
          final msg = state.errorMessage;
          if (msg == null || msg.isEmpty) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: AppPalette.danger,
            ),
          );
          _tvtBloc?.add(const ClearTvtMessagesEvent());
        },
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 3.5,
                    height: 14,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Expanded(
                    child: Text(
                      TvtStrings.tvtSessions,
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                  FilterChip(
                    visualDensity: VisualDensity.compact,
                    label: const Text(TvtStrings.today,
                        style: TextStyle(fontSize: 11)),
                    selected: _todayOnly,
                    onSelected: (v) {
                      setState(() => _todayOnly = v);
                      _loadSessions();
                    },
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: TvtStrings.refreshTvtSessions,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    onPressed: state.isLoadingList ? null : _loadSessions,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 30,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    TvtStrings.all,
                    'SCHEDULED',
                    'OPEN',
                    'CLOSED',
                    'CANCELLED',
                  ].map((st) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(st, style: const TextStyle(fontSize: 10.5)),
                        selected: _statusFilter == st,
                        onSelected: (_) {
                          setState(() => _statusFilter = st);
                          _loadSessions();
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              if (state.isLoadingList)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              if (!state.isLoadingList && state.sessions.isEmpty)
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: theme.colorScheme.outline.withValues(alpha: 0.16),
                    ),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        TvtStrings.noTvtSessionsFound,
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                )
              else
                ...state.sessions.map((s) => _buildSessionCard(theme, s)),
            ],
          );
        },
      ),
      ),
    );
  }

  String? _formatSessionDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw.trim();
    return DateFormat('dd MMM yyyy').format(dt);
  }

  Widget _buildMetaChip({
    required ThemeData theme,
    required IconData icon,
    required String label,
    Color? color,
  }) {
    final fg = color ?? theme.colorScheme.onSurfaceVariant;
    final bg = (color ?? theme.colorScheme.primary).withValues(alpha: 0.08);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.2,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(ThemeData theme, ScheduledTvtSession session) {
    final sColor = _statusColor(theme, session.status);
    final isDark = theme.brightness == Brightness.dark;
    final formattedDate = _formatSessionDate(session.localDate);
    final timeRange = [session.startTime, session.endTime]
        .where((e) => e != null && e.trim().isNotEmpty)
        .join(' – ');
    final trainer = session.trainerName?.trim();
    final meetingPoint = session.meetingPoint?.trim();
    final methodLabel = session.attendanceMethod.toUpperCase() == 'BOTH'
        ? 'QR & Manual'
        : session.attendanceMethod.toUpperCase();
    final startModeLabel = session.startMode.toUpperCase() == 'AUTOMATIC'
        ? 'Auto Start'
        : 'Manual Start';
    final actionHint = session.isScheduled
        ? TvtStrings.tapToStart
        : session.isOpen
            ? TvtStrings.liveTapToMark
            : session.isClosed
                ? TvtStrings.closedTapToView
                : TvtStrings.cancelled;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.3 : 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _openSessionDetail(session),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: sColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.record_voice_over_rounded,
                        size: 18,
                        color: sColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  session.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: sColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  session.status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: sColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (formattedDate != null ||
                              timeRange.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 10,
                              runSpacing: 2,
                              children: [
                                if (formattedDate != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.calendar_today_rounded,
                                        size: 11.5,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        formattedDate,
                                        style: TextStyle(
                                          fontSize: 11.2,
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                if (timeRange.isNotEmpty)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.schedule_rounded,
                                        size: 12,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        timeRange,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if ((trainer != null && trainer.isNotEmpty) ||
                    (meetingPoint != null && meetingPoint.isNotEmpty)) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (trainer != null && trainer.isNotEmpty)
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.person_outline_rounded,
                                size: 13.5,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  trainer,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.2,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (trainer != null &&
                          trainer.isNotEmpty &&
                          meetingPoint != null &&
                          meetingPoint.isNotEmpty)
                        const SizedBox(width: 8),
                      if (meetingPoint != null && meetingPoint.isNotEmpty)
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 13.5,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  meetingPoint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.2,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Divider(
                  height: 1,
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.25 : 0.45),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _buildMetaChip(
                            theme: theme,
                            icon: Icons.groups_outlined,
                            label: '${session.expectedCount} workers',
                            color: theme.colorScheme.primary,
                          ),
                          _buildMetaChip(
                            theme: theme,
                            icon: Icons.qr_code_2_rounded,
                            label: methodLabel,
                          ),
                          _buildMetaChip(
                            theme: theme,
                            icon: Icons.bolt_rounded,
                            label: startModeLabel,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      actionHint,
                      style: TextStyle(
                        fontSize: 10.8,
                        fontWeight: FontWeight.w700,
                        color: sColor,
                      ),
                    ),
                    const SizedBox(width: 1),
                    Icon(Icons.chevron_right_rounded, size: 16, color: sColor),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
