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

  Widget _buildSessionCard(ThemeData theme, ScheduledTvtSession session) {
    final sColor = _statusColor(theme, session.status);
    final timeRange = [session.startTime, session.endTime]
        .where((e) => e != null && e.isNotEmpty)
        .join(' – ');
    final subtitleParts = [
      if (session.localDate != null) session.localDate!,
      if (timeRange.isNotEmpty) timeRange,
      '${session.expectedCount} ${TvtStrings.workers.toLowerCase()}',
    ];
    final actionHint = session.isScheduled
        ? TvtStrings.tapToStart
        : session.isOpen
            ? TvtStrings.liveTapToMark
            : session.isClosed
                ? TvtStrings.closedTapToView
                : TvtStrings.cancelled;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.16),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openSessionDetail(session),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: sColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      session.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: sColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      subtitleParts.join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    actionHint,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: sColor,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 16, color: sColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
