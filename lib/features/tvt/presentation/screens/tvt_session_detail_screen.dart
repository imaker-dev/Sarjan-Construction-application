import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/realtime_notification_listener.dart';
import 'package:sarjan_construction/features/tvt/domain/models/tvt_models.dart';
import 'package:sarjan_construction/features/tvt/domain/repositories/tvt_repository.dart';
import 'package:sarjan_construction/features/tvt/presentation/bloc/tvt_bloc.dart';
import 'package:sarjan_construction/features/tvt/presentation/bloc/tvt_event.dart';
import 'package:sarjan_construction/features/tvt/presentation/bloc/tvt_state.dart';
import 'package:sarjan_construction/features/tvt/presentation/constants/tvt_strings.dart';

class TvtSessionDetailScreen extends StatefulWidget {
  final ScheduledTvtSession initialSession;

  const TvtSessionDetailScreen({
    super.key,
    required this.initialSession,
  });

  @override
  State<TvtSessionDetailScreen> createState() => _TvtSessionDetailScreenState();
}

class _TvtSessionDetailScreenState extends State<TvtSessionDetailScreen> {
  TvtBloc? _tvtBloc;
  final Set<String> _selectedEmployeeIds = <String>{};
  final TextEditingController _rosterSearchCtrl = TextEditingController();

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
    _tvtBloc = TvtBloc(repository: _tryGetTvtRepo())
      ..add(LoadTvtSessionDetailEvent(widget.initialSession.id));
  }

  @override
  void dispose() {
    _rosterSearchCtrl.dispose();
    _tvtBloc?.close();
    super.dispose();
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

  void _toggleEmployeeSelection(String employeeId) {
    setState(() {
      if (_selectedEmployeeIds.contains(employeeId)) {
        _selectedEmployeeIds.remove(employeeId);
      } else {
        _selectedEmployeeIds.add(employeeId);
      }
    });
  }

  Future<void> _openQrScannerSheet(String sessionId) async {
    final controller = MobileScannerController();
    bool handled = false;
    final qrValue = await AppBottomSheet.show<String>(
      context,
      builder: (ctx) => SizedBox(
        height: 400,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      TvtStrings.scanWorkerQr,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: MobileScanner(
                  controller: controller,
                  onDetect: (capture) {
                    if (handled) return;
                    for (final barcode in capture.barcodes) {
                      final raw = barcode.rawValue;
                      if (raw != null && raw.trim().isNotEmpty) {
                        handled = true;
                        Navigator.pop(ctx, raw.trim());
                        return;
                      }
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
    await controller.dispose();
    if (qrValue != null && qrValue.trim().isNotEmpty && mounted) {
      _tvtBloc?.add(ScanTvtQrEvent(sessionId, qrValue.trim()));
    }
  }

  Future<void> _confirmCloseSession(ScheduledTvtSession session) async {
    final confirmed = await AppBottomSheet.showContent<bool>(
      context,
      title: TvtStrings.finishAndCloseTitle,
      icon: Icons.task_alt_rounded,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(TvtStrings.finishAndCloseMessage),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => AppBottomSheet.pop<bool>(ctx, false),
                  child: const Text(TvtStrings.cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => AppBottomSheet.pop<bool>(ctx, true),
                  child: const Text(TvtStrings.closeSession),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      _tvtBloc?.add(CloseTvtSessionEvent(session.id, session.version));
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
            _tvtBloc?.add(
              LoadTvtSessionDetailEvent(
                widget.initialSession.id,
                rosterStatusFilter: _tvtBloc?.state.rosterStatusFilter,
              ),
            );
          }
        },
        onReconnect: () => _tvtBloc?.add(
          LoadTvtSessionDetailEvent(
            widget.initialSession.id,
            rosterStatusFilter: _tvtBloc?.state.rosterStatusFilter,
          ),
        ),
        child: BlocConsumer<TvtBloc, TvtState>(
        listenWhen: (prev, curr) =>
            (curr.successMessage != null &&
                curr.successMessage != prev.successMessage) ||
            (curr.errorMessage != null &&
                curr.errorMessage != prev.errorMessage),
        listener: (context, state) {
          final msg = state.errorMessage ?? state.successMessage;
          if (msg == null || msg.isEmpty) return;
          final isError = state.errorMessage != null;
          if (!isError) {
            setState(() => _selectedEmployeeIds.clear());
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: isError ? AppPalette.danger : AppPalette.success,
            ),
          );
          _tvtBloc?.add(const ClearTvtMessagesEvent());
        },
        builder: (context, state) {
          final session = (state.selectedSession?.id == widget.initialSession.id)
              ? state.selectedSession!
              : widget.initialSession;
          final isBusy = state.isLoadingDetail ||
              state.isSubmittingAction ||
              state.isMarkingAttendance;
          final presentCount = session.presentCount ??
              state.roster.where((r) => r.isPresent).length;
          final absentCount = session.absentCount ??
              state.roster.where((r) => r.isAbsent).length;
          final pendingCount = session.pendingCount ??
              state.roster.where((r) => r.isPending).length;
          final sColor = _statusColor(theme, session.status);
          final timeRange = [session.startTime, session.endTime]
              .where((e) => e != null && e.isNotEmpty)
              .join(' – ');
          final query = _rosterSearchCtrl.text.trim().toLowerCase();
          final filteredRoster = state.roster.where((r) {
            if (query.isEmpty) return true;
            return r.displayName.toLowerCase().contains(query) ||
                (r.employeeCode ?? '').toLowerCase().contains(query);
          }).toList();
          final unmarkedVisibleIds = filteredRoster
              .where((r) => session.isOpen && session.allowsManual && r.isPending)
              .map((r) => r.employeeId)
              .toList();

          final primary = theme.colorScheme.primary;
          final isDark = theme.brightness == Brightness.dark;
          final topPad = MediaQuery.paddingOf(context).top;

          return Scaffold(
            body: Column(
              children: [
                Container(height: topPad, color: primary),
                // Curved primary header
                Container(
                  width: double.infinity,
                  color: primary,
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                  child: Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(11),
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
                              session.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                            if ([
                              if (session.localDate != null) session.localDate!,
                              if (timeRange.isNotEmpty) timeRange,
                            ].isNotEmpty)
                              Text(
                                [
                                  if (session.localDate != null)
                                    session.localDate!,
                                  if (timeRange.isNotEmpty) timeRange,
                                ].join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          session.status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: sColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: isBusy
                            ? null
                            : () => _tvtBloc?.add(
                                  LoadTvtSessionDetailEvent(
                                    session.id,
                                    rosterStatusFilter:
                                        state.rosterStatusFilter,
                                  ),
                                ),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isBusy) const LinearProgressIndicator(minHeight: 2.5),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      // Overlapping 4-column KPI strip
                      Stack(
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 28,
                            child: Container(
                              decoration: BoxDecoration(
                                color: primary,
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(22),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 2, 14, 2),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: isDark ? 0.38 : 0.42),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isDark ? 0.24 : 0.06,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  _statCell(
                                    theme,
                                    TvtStrings.expected,
                                    '${session.expectedCount}',
                                    primary,
                                  ),
                                  _statCell(
                                    theme,
                                    TvtStrings.presentCode,
                                    '$presentCount',
                                    AppPalette.success,
                                  ),
                                  _statCell(
                                    theme,
                                    TvtStrings.absentCode,
                                    '$absentCount',
                                    AppPalette.danger,
                                  ),
                                  _statCell(
                                    theme,
                                    TvtStrings.unmarked,
                                    '$pendingCount',
                                    AppPalette.warning,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                        child: Column(
                          children: [
                            if (!session.isCancelled) ...[
                              _buildCompactStepBar(theme, session),
                              const SizedBox(height: 10),
                            ],
                            // Session details & actions card
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: isDark ? 0.38 : 0.42),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isDark ? 0.20 : 0.045,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (session.topic != null &&
                                      session.topic!.isNotEmpty) ...[
                                    Text(
                                      session.topic!,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                  ],
                                  if (session.meetingPoint != null &&
                                      session.meetingPoint!.isNotEmpty) ...[
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 14,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            session.meetingPoint!,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  if (session.isScheduled)
                                    SizedBox(
                                      width: double.infinity,
                                      height: 42,
                                      child: FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: isBusy
                                            ? null
                                            : () => _tvtBloc?.add(
                                                  StartTvtSessionEvent(
                                                    session.id,
                                                    session.version,
                                                  ),
                                                ),
                                        icon: const Icon(
                                          Icons.play_arrow_rounded,
                                          size: 19,
                                        ),
                                        label: const Text(
                                          TvtStrings.startSession,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (session.isOpen)
                                    Row(
                                      children: [
                                        if (session.allowsQr)
                                          Expanded(
                                            child: SizedBox(
                                              height: 40,
                                              child: FilledButton.icon(
                                                style: FilledButton.styleFrom(
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                  ),
                                                ),
                                                onPressed: isBusy
                                                    ? null
                                                    : () => _openQrScannerSheet(
                                                          session.id,
                                                        ),
                                                icon: const Icon(
                                                  Icons.qr_code_scanner_rounded,
                                                  size: 17,
                                                ),
                                                label: const Text(
                                                  TvtStrings.scanQr,
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (session.allowsQr)
                                          const SizedBox(width: 8),
                                        Expanded(
                                          child: SizedBox(
                                            height: 40,
                                            child: OutlinedButton.icon(
                                              style: OutlinedButton.styleFrom(
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              onPressed: isBusy
                                                  ? null
                                                  : () => _confirmCloseSession(
                                                        session,
                                                      ),
                                              icon: const Icon(
                                                Icons.lock_outline_rounded,
                                                size: 17,
                                              ),
                                              label: const Text(
                                                TvtStrings.finishAndClose,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            if (state.lastQrOutcome != null) ...[
                              const SizedBox(height: 8),
                              _buildQrOutcomeBanner(state.lastQrOutcome!),
                            ],
                            const SizedBox(height: 10),
                            // Workers card
                            Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: isDark ? 0.38 : 0.42),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isDark ? 0.20 : 0.045,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      10,
                                      12,
                                      8,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${TvtStrings.workers} (${filteredRoster.length})',
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            if (session.isOpen &&
                                                session.allowsManual &&
                                                unmarkedVisibleIds.isNotEmpty)
                                              TextButton(
                                                style: TextButton.styleFrom(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  padding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                    horizontal: 8,
                                                  ),
                                                ),
                                                onPressed: isBusy
                                                    ? null
                                                    : () {
                                                        setState(() {
                                                          final allSelected =
                                                              unmarkedVisibleIds
                                                                  .every(
                                                                    _selectedEmployeeIds
                                                                        .contains,
                                                                  );
                                                          if (allSelected) {
                                                            _selectedEmployeeIds
                                                                .removeAll(
                                                                  unmarkedVisibleIds,
                                                                );
                                                          } else {
                                                            _selectedEmployeeIds
                                                                .addAll(
                                                                  unmarkedVisibleIds,
                                                                );
                                                          }
                                                        });
                                                      },
                                                child: Text(
                                                  unmarkedVisibleIds.every(
                                                    _selectedEmployeeIds
                                                        .contains,
                                                  )
                                                      ? TvtStrings
                                                            .clearSelection
                                                      : '${TvtStrings.selectAllUnmarked} (${unmarkedVisibleIds.length})',
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        TextField(
                                          controller: _rosterSearchCtrl,
                                          onChanged: (_) => setState(() {}),
                                          style:
                                              const TextStyle(fontSize: 12.5),
                                          decoration: InputDecoration(
                                            hintText:
                                                TvtStrings.searchWorkerHint,
                                            prefixIcon: const Icon(
                                              Icons.search_rounded,
                                              size: 17,
                                            ),
                                            suffixIcon:
                                                _rosterSearchCtrl
                                                    .text.isNotEmpty
                                                ? IconButton(
                                                    icon: const Icon(
                                                      Icons.clear_rounded,
                                                      size: 16,
                                                    ),
                                                    onPressed: () {
                                                      _rosterSearchCtrl.clear();
                                                      setState(() {});
                                                    },
                                                  )
                                                : null,
                                            isDense: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 9,
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        SizedBox(
                                          height: 30,
                                          child: ListView(
                                            scrollDirection: Axis.horizontal,
                                            children: [
                                              TvtStrings.all,
                                              'PENDING',
                                              'PRESENT',
                                              'ABSENT',
                                            ].map((st) {
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 6,
                                                ),
                                                child: ChoiceChip(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  label: Text(
                                                    st == 'PENDING'
                                                        ? TvtStrings.unmarked
                                                        : st,
                                                    style: const TextStyle(
                                                      fontSize: 10.5,
                                                    ),
                                                  ),
                                                  selected:
                                                      (state.rosterStatusFilter ??
                                                          TvtStrings.all) ==
                                                      st,
                                                  onSelected: (_) {
                                                    _tvtBloc?.add(
                                                      LoadTvtSessionDetailEvent(
                                                        session.id,
                                                        rosterStatusFilter: st,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Divider(height: 1),
                                  if (filteredRoster.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 20,
                                      ),
                                      child: Center(
                                        child: Text(
                                          TvtStrings.noWorkersFound,
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    )
                                  else
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: filteredRoster.length,
                                      separatorBuilder: (_, __) =>
                                          const Divider(height: 1),
                                      itemBuilder: (_, idx) {
                                        final item = filteredRoster[idx];
                                        final canSelect =
                                            session.isOpen &&
                                            session.allowsManual &&
                                            item.isPending;
                                        final isSelected = _selectedEmployeeIds
                                            .contains(item.employeeId);
                                        final badgeColor = item.isPresent
                                            ? AppPalette.success
                                            : item.isAbsent
                                                ? AppPalette.danger
                                                : theme.colorScheme
                                                      .onSurfaceVariant;
                                        return InkWell(
                                          onTap: canSelect && !isBusy
                                              ? () => _toggleEmployeeSelection(
                                                    item.employeeId,
                                                  )
                                              : null,
                                          child: Container(
                                            color: isSelected
                                                ? primary.withValues(
                                                    alpha: 0.08,
                                                  )
                                                : null,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 9,
                                            ),
                                            child: Row(
                                              children: [
                                                if (canSelect)
                                                  Icon(
                                                    isSelected
                                                        ? Icons
                                                              .check_circle_rounded
                                                        : Icons
                                                              .radio_button_unchecked_rounded,
                                                    size: 20,
                                                    color: isSelected
                                                        ? primary
                                                        : theme
                                                              .colorScheme
                                                              .onSurfaceVariant,
                                                  )
                                                else
                                                  Container(
                                                    width: 28,
                                                    height: 28,
                                                    decoration: BoxDecoration(
                                                      color: badgeColor
                                                          .withValues(
                                                            alpha: 0.12,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            9,
                                                          ),
                                                    ),
                                                    alignment: Alignment.center,
                                                    child: Text(
                                                      item.displayCode.isEmpty
                                                          ? '—'
                                                          : item.displayCode,
                                                      style: TextStyle(
                                                        fontSize: 10.5,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: badgeColor,
                                                      ),
                                                    ),
                                                  ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        item.displayName,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                      Text(
                                                        [
                                                          if (item.employeeCode !=
                                                                  null &&
                                                              item.employeeCode!
                                                                  .isNotEmpty)
                                                            item.employeeCode!,
                                                          if (!item.expected)
                                                            TvtStrings.walkIn,
                                                          if (item.markMethod !=
                                                                  null &&
                                                              item.markMethod!
                                                                  .isNotEmpty)
                                                            item.markMethod!,
                                                        ].join(' • '),
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          color: theme
                                                              .colorScheme
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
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
              ],
            ),
            bottomNavigationBar: (session.isOpen &&
                    session.allowsManual &&
                    _selectedEmployeeIds.isNotEmpty)
                ? SafeArea(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        border: Border(
                          top: BorderSide(
                            color: theme.colorScheme.outline
                                .withValues(alpha: 0.18),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: isBusy
                                ? null
                                : () => setState(
                                    () => _selectedEmployeeIds.clear()),
                            child: const Text(TvtStrings.clearSelection),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SizedBox(
                              height: 42,
                              child: FilledButton.icon(
                                onPressed: isBusy
                                    ? null
                                    : () => _tvtBloc?.add(
                                          MarkTvtManualBatchEvent(
                                            session.id,
                                            _selectedEmployeeIds.toList(),
                                          ),
                                        ),
                                icon: const Icon(Icons.check_rounded, size: 18),
                                label: Text(
                                  '${TvtStrings.markPresentAction} (${_selectedEmployeeIds.length})',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : null,
          );
        },
      ),
      ),
    );
  }

  Widget _buildCompactStepBar(ThemeData theme, ScheduledTvtSession session) {
    final step = session.isScheduled
        ? 1
        : session.isOpen
            ? 2
            : 3;
    final hint = session.isScheduled
        ? TvtStrings.hintScheduled
        : session.isOpen
            ? TvtStrings.hintOpen
            : TvtStrings.hintClosed;

    Widget stepPill(int num, String label) {
      final done = step > num || (session.isClosed && num == 3);
      final active = step == num && !session.isClosed;
      final color = done
          ? AppPalette.success
          : active
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant;
      return Expanded(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 9,
              backgroundColor: color.withValues(alpha: 0.16),
              child: done
                  ? Icon(Icons.check, size: 11, color: color)
                  : Text(
                      '$num',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      (active || done) ? FontWeight.w700 : FontWeight.w500,
                  color: (active || done)
                      ? color
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              stepPill(1, TvtStrings.stepStart),
              Icon(Icons.chevron_right,
                  size: 14, color: theme.colorScheme.onSurfaceVariant),
              stepPill(2, TvtStrings.stepAttendance),
              Icon(Icons.chevron_right,
                  size: 14, color: theme.colorScheme.onSurfaceVariant),
              stepPill(3, TvtStrings.stepClose),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.76),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCell(
      ThemeData theme, String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrOutcomeBanner(TvtQrScanOutcome outcome) {
    final isAlready = outcome.outcome == 'ALREADY_MARKED';
    final color = isAlready ? AppPalette.warning : AppPalette.success;
    final name =
        outcome.displayName ?? outcome.employeeCode ?? TvtStrings.worker;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(
            isAlready
                ? Icons.info_outline_rounded
                : Icons.check_circle_rounded,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${outcome.outcome.replaceAll('_', ' ')}: $name',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
