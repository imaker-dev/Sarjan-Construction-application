import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:uuid/uuid.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart'
    as insp;
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_inspection_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';

String _fmtDateTime(DateTime? dt) {
  if (dt == null) return '—';
  return DateFormat('dd MMM, HH:mm').format(dt.toLocal());
}

String _fmtIsoRange(String? startIso, String? endIso) {
  final s = startIso != null ? DateTime.tryParse(startIso) : null;
  final e = endIso != null ? DateTime.tryParse(endIso) : null;
  if (s == null && e == null) return '—';
  final df = DateFormat('dd MMM, HH:mm');
  final sTxt = s != null ? df.format(s.toLocal()) : '—';
  final eTxt = e != null ? df.format(e.toLocal()) : '—';
  return '$sTxt → $eTxt';
}

String _humanize(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return s;
  return s
      .split('_')
      .where((p) => p.isNotEmpty)
      .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
      .join(' ');
}

Color _stateColor(String raw) {
  final u = raw.toUpperCase();
  if (u.contains('AVAILABLE') || u == 'READY' || u == 'COMPLETED' || u == 'CLOSED' || u == 'OK') {
    return AppPalette.success;
  }
  if (u.contains('HOLD') ||
      u.contains('BLOCK') ||
      u.contains('NOT_READY') ||
      u.contains('OVERDUE') ||
      u.contains('CANCEL') ||
      u.contains('NO_SHOW') ||
      u.contains('MAINT')) {
    return AppPalette.danger;
  }
  if (u.contains('RESERV') ||
      u.contains('IN_USE') ||
      u.contains('HANDED') ||
      u.contains('ADVISORY') ||
      u.contains('BUSY')) {
    return AppPalette.info;
  }
  if (u.contains('PARTIAL') || u.contains('PENDING') || u.contains('RETURN')) {
    return AppPalette.warning;
  }
  return Colors.blueGrey;
}

/// Machine Details -> Schedule & Bookings tab.
/// Calls:
/// - GET /machines/:id/availability
/// - GET /machinery/schedule/week?machineId={id}&from={iso}
/// - GET /machines/:id/schedule
/// - GET /machinery-allocations?machineId={id}&limit=50
class MachineScheduleBookingsTab extends StatefulWidget {
  final MachineRecord machine;

  const MachineScheduleBookingsTab({super.key, required this.machine});

  @override
  State<MachineScheduleBookingsTab> createState() =>
      _MachineScheduleBookingsTabState();
}

class _MachineScheduleBookingsTabState extends State<MachineScheduleBookingsTab>
    with AutomaticKeepAliveClientMixin {
  final _inspRepo = ServiceLocator.instance.get<MachineryInspectionRepository>();
  final _bookingRepo = ServiceLocator.instance.get<MachineryBookingRepository>();

  late DateTime _weekStartUtc;
  String? _selectedDayDate;
  String _daySlotFilter = 'ALL'; // ALL | BOOKED | FREE
  bool _dayScheduleExpanded = true;

  bool _loadingAvail = true;
  bool _loadingWeek = true;
  bool _loadingSchedule = true;
  bool _loadingAllocs = true;

  insp.MachineAvailabilityDetail? _availability;
  insp.MachineryScheduleWeekResponse? _weekGrid;
  insp.MachineScheduleResponse? _schedule;
  List<MachineryAllocationRecord> _allocations = const [];

  String? _weekError;
  String? _allocError;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _weekStartUtc = DateTime(now.year, now.month, now.day).toUtc();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final machineId = widget.machine.id;
    final from = _weekStartUtc;
    final to = from.add(const Duration(days: 7));

    setState(() {
      _loadingAvail = true;
      _loadingWeek = true;
      _loadingSchedule = true;
      _loadingAllocs = true;
      _weekError = null;
      _allocError = null;
    });

    // Fire all 4 calls in parallel so each card renders immediately.
    await Future.wait([
      _inspRepo
          .getMachineAvailability(machineId, from: from, to: to)
          .then((res) {
        if (!mounted) return;
        setState(() {
          _availability = res;
          _loadingAvail = false;
        });
      }).catchError((_) {
        if (!mounted) return;
        setState(() => _loadingAvail = false);
      }),
      _loadWeekOnly(),
      _inspRepo
          .getMachineSchedule(
            machineId,
            from: from,
            to: to.add(const Duration(days: 23)),
          )
          .then((res) {
        if (!mounted) return;
        setState(() {
          _schedule = res;
          _loadingSchedule = false;
        });
      }).catchError((_) {
        if (!mounted) return;
        setState(() => _loadingSchedule = false);
      }),
      _bookingRepo.listAllocations(machineId: machineId, limit: 50).then((res) {
        if (!mounted) return;
        res.fold(
          (f) => setState(() {
            _allocError = f.message;
            _loadingAllocs = false;
          }),
          (list) => setState(() {
            _allocations = list;
            _loadingAllocs = false;
          }),
        );
      }),
    ]);
  }

  Future<void> _loadWeekOnly() async {
    setState(() {
      _loadingWeek = true;
      _weekError = null;
    });
    try {
      final res = await _inspRepo.getMachineryScheduleWeek(
        machineId: widget.machine.id,
        from: _weekStartUtc,
      );
      if (!mounted) return;
      setState(() {
        _weekGrid = res;
        final dates = res.days.map((d) => d.date).toList();
        if (dates.isNotEmpty &&
            (_selectedDayDate == null || !dates.contains(_selectedDayDate))) {
          _selectedDayDate = dates.first;
        }
        _loadingWeek = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _weekError = e.toString();
        _loadingWeek = false;
      });
    }
  }

  void _shiftWeek(int days) {
    setState(() {
      _weekStartUtc = _weekStartUtc.add(Duration(days: days));
      _selectedDayDate = null;
      _daySlotFilter = 'ALL';
    });
    _loadWeekOnly();
  }

  String _formatHourLabel(int hour) {
    final normalized = hour % 24;
    final dt = DateTime(2000, 1, 1, normalized);
    return DateFormat('ha').format(dt).toLowerCase();
  }

  MachineryAllocationRecord? _matchAllocationForSlot(
    DateTime slotStartUtc,
    DateTime slotEndUtc,
  ) {
    for (final alloc in _allocations) {
      final sRaw = alloc.effectiveStartAt ?? alloc.reservedStartAt;
      final eRaw = alloc.effectiveEndAt ?? alloc.reservedEndAt;
      final aStart = sRaw != null ? DateTime.tryParse(sRaw)?.toUtc() : null;
      final aEnd = eRaw != null ? DateTime.tryParse(eRaw)?.toUtc() : null;
      if (aStart == null || aEnd == null) continue;
      if (slotStartUtc.isBefore(aEnd) && slotEndUtc.isAfter(aStart)) {
        return alloc;
      }
    }
    return null;
  }

  insp.MachineScheduleEntry? _matchScheduleEntryForSlot(
    DateTime slotStartUtc,
    DateTime slotEndUtc,
  ) {
    final timeline = _schedule?.timeline ?? const [];
    for (final ev in timeline) {
      final eStart = ev.from?.toUtc();
      final eEnd = ev.to?.toUtc();
      if (eStart == null || eEnd == null) continue;
      if (slotStartUtc.isBefore(eEnd) && slotEndUtc.isAfter(eStart)) {
        return ev;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
        children: [
          _buildAvailabilityCard(theme, isDark),
          const SizedBox(height: 12),
          _buildWeekGridCard(theme, isDark),
          const SizedBox(height: 12),
          _buildAllocationsCard(theme, isDark),
          const SizedBox(height: 12),
          _buildScheduleTimelineCard(theme, isDark),
        ],
      ),
    );
  }

  Widget _buildAvailabilityCard(ThemeData theme, bool isDark) {
    final avail = _availability;
    final statusColor = _stateColor(avail?.availabilityNow ?? '');

    return _card(
      theme,
      isDark,
      icon: Icons.event_available_rounded,
      title: 'Free / Busy Window',
      badge: avail != null ? _humanize(avail.availabilityNow) : 'LIVE',
      badgeColor: avail != null ? statusColor : theme.colorScheme.primary,
      child: _loadingAvail
          ? const AppShimmer(child: AppShimmerBox(height: 44))
          : avail == null
              ? Text(
                  'Availability unavailable right now.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _humanize(avail.availabilityNow),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: statusColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            avail.expectedReleaseAt != null
                                ? 'Next free: ${_fmtDateTime(avail.expectedReleaseAt)}'
                                : 'Maint. episodes: ${avail.openMaintenanceEpisodes}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (avail.flags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: avail.flags
                            .map(
                              (f) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: _stateColor(f).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _humanize(f),
                                  style: TextStyle(
                                    fontSize: 9.8,
                                    fontWeight: FontWeight.w700,
                                    color: _stateColor(f),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    if (avail.windows.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...avail.windows.take(4).map(
                        (w) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: _stateColor(w.kind),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  '${_fmtDateTime(w.from)} → ${_fmtDateTime(w.to)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                _humanize(w.kind),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: _stateColor(w.kind),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }

  Widget _buildWeekGridCard(ThemeData theme, bool isDark) {
    final grid = _weekGrid;
    final weekLabel =
        '${DateFormat('dd MMM').format(_weekStartUtc.toLocal())} – ${DateFormat('dd MMM').format(_weekStartUtc.add(const Duration(days: 6)).toLocal())}';
    final machineSched = grid?.machines.isNotEmpty == true
        ? grid!.machines.first
        : null;

    // Aggregate per-day availability ratio from WeekMachineCell[]
    final cellsByDate = <String, List<insp.WeekMachineCell>>{};
    if (machineSched != null) {
      for (final c in machineSched.cells) {
        cellsByDate.putIfAbsent(c.date, () => []).add(c);
      }
    }

    return _card(
      theme,
      isDark,
      icon: Icons.calendar_view_week_rounded,
      title: 'Week Schedule Grid',
      badge: grid?.timeZone ?? '7 Days',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: _loadingWeek ? null : () => _shiftWeek(-7),
              ),
              Expanded(
                child: Text(
                  weekLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: _loadingWeek ? null : () => _shiftWeek(7),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (_loadingWeek)
            const AppShimmer(child: AppShimmerBox(height: 64))
          else if (_weekError != null)
            Text(
              _weekError!,
              style: const TextStyle(fontSize: 11, color: AppPalette.danger),
            )
          else if (grid == null || grid.days.isEmpty)
            Text(
              'No week grid data for this period.',
              style: TextStyle(
                fontSize: 11.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            Row(
              children: grid.days.take(7).map((day) {
                final dayCells = cellsByDate[day.date] ?? const [];
                final availCells =
                    dayCells.where((c) => c.isAvailable).length;
                final totalCells = dayCells.length;
                final allFree = totalCells > 0 && availCells == totalCells;
                final allBusy = totalCells > 0 && availCells == 0;
                final color = allFree
                    ? AppPalette.success
                    : allBusy
                        ? AppPalette.danger
                        : totalCells > 0
                            ? AppPalette.warning
                            : Colors.blueGrey;
                final dt = DateTime.tryParse(day.date);
                final shortDay =
                    dt != null ? DateFormat('E').format(dt) : day.date;
                final shortNum = dt != null ? '${dt.day}' : '';
                final isSelected = _selectedDayDate == day.date;

                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() {
                      _selectedDayDate = day.date;
                      _daySlotFilter = 'ALL';
                      _dayScheduleExpanded = true;
                    }),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withValues(alpha: isDark ? 0.30 : 0.20)
                            : color.withValues(alpha: isDark ? 0.14 : 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? color
                              : color.withValues(alpha: 0.32),
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            shortDay,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? color
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            shortNum,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            allFree
                                ? 'Free'
                                : allBusy
                                    ? 'Busy'
                                    : totalCells > 0
                                        ? '${totalCells - availCells} bk'
                                        : '—',
                            style: TextStyle(
                              fontSize: 8.8,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            _buildSelectedDaySchedule(
              theme: theme,
              isDark: isDark,
              selectedDate: _selectedDayDate ?? grid.days.first.date,
              cellsByDate: cellsByDate,
            ),
          ],
          if (machineSched != null && machineSched.intervals.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...machineSched.intervals.take(4).map((iv) {
              final c = _stateColor(iv.state);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${_fmtDateTime(iv.startUtc)} → ${iv.openEnded ? 'Open' : _fmtDateTime(iv.endUtc)}',
                        style: const TextStyle(
                          fontSize: 10.8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      _humanize(iv.state.isNotEmpty ? iv.state : iv.kind),
                      style: TextStyle(
                        fontSize: 9.8,
                        fontWeight: FontWeight.w700,
                        color: c,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectedDaySchedule({
    required ThemeData theme,
    required bool isDark,
    required String selectedDate,
    required Map<String, List<insp.WeekMachineCell>> cellsByDate,
  }) {
    final rawCells = List<insp.WeekMachineCell>.of(
      cellsByDate[selectedDate] ?? const [],
    )..sort((a, b) => a.hour.compareTo(b.hour));

    final bookedCount = rawCells.where((c) => !c.isAvailable).length;
    final freeCount = rawCells.where((c) => c.isAvailable).length;
    final parsedDate = DateTime.tryParse(selectedDate);
    final dayTitle = parsedDate != null
        ? DateFormat('EEE, dd MMM yyyy').format(parsedDate)
        : selectedDate;

    final visibleCells = switch (_daySlotFilter) {
      'BOOKED' => rawCells.where((c) => !c.isAvailable).toList(),
      'FREE' => rawCells.where((c) => c.isAvailable).toList(),
      _ => rawCells,
    };

    Widget filterChip(String key, String label, Color color) {
      final active = _daySlotFilter == key;
      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _daySlotFilter = key),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: active ? color : color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: color.withValues(alpha: active ? 1.0 : 0.3),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : color,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.4 : 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(
              () => _dayScheduleExpanded = !_dayScheduleExpanded,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 15,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Day Schedule • $dayTitle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    _dayScheduleExpanded ? 'Hide' : 'Show',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  Icon(
                    _dayScheduleExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: _dayScheduleExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            secondChild: const SizedBox(width: double.infinity),
            firstChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    filterChip(
                      'ALL',
                      'All (${rawCells.length})',
                      theme.colorScheme.primary,
                    ),
                    filterChip(
                      'BOOKED',
                      'Booked ($bookedCount)',
                      AppPalette.danger,
                    ),
                    filterChip(
                      'FREE',
                      'Free ($freeCount)',
                      AppPalette.success,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (visibleCells.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      _daySlotFilter == 'BOOKED'
                          ? 'No booked slots on this day.'
                          : _daySlotFilter == 'FREE'
                              ? 'No free slots on this day.'
                              : 'No hourly slots returned for this day.',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: visibleCells.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                      childAspectRatio: 1.38,
                    ),
                    itemBuilder: (_, idx) {
                      final cell = visibleCells[idx];
                      final isFree = cell.isAvailable;
                      final slotStart = cell.startUtc ??
                          (parsedDate != null
                              ? DateTime.utc(
                                  parsedDate.year,
                                  parsedDate.month,
                                  parsedDate.day,
                                  cell.hour,
                                )
                              : null);
                      final slotEnd = cell.endUtc ??
                          slotStart?.add(const Duration(hours: 1));

                      final matchedAlloc =
                          (!isFree && slotStart != null && slotEnd != null)
                              ? _matchAllocationForSlot(slotStart, slotEnd)
                              : null;
                      final matchedEntry = (!isFree &&
                              matchedAlloc == null &&
                              slotStart != null &&
                              slotEnd != null)
                          ? _matchScheduleEntryForSlot(slotStart, slotEnd)
                          : null;

                      final requestId =
                          matchedAlloc?.requestId.isNotEmpty == true
                              ? matchedAlloc!.requestId
                              : (matchedEntry?.raw['requestId']?.toString() ??
                                  '');
                      final canOpenDetail = !isFree && requestId.isNotEmpty;

                      final color = isFree
                          ? AppPalette.success
                          : _stateColor(
                              matchedAlloc?.status.apiValue ?? cell.state,
                            );
                      final timeRange =
                          '${_formatHourLabel(cell.hour)}–${_formatHourLabel(cell.hour + 1)}';
                      final titleText = isFree
                          ? 'Available'
                          : (matchedAlloc?.workTitle?.trim().isNotEmpty == true
                              ? matchedAlloc!.workTitle!.trim()
                              : (matchedAlloc?.code.isNotEmpty == true
                                  ? matchedAlloc!.code
                                  : (matchedEntry?.title ??
                                      _humanize(cell.state))));
                      final badgeText = isFree
                          ? 'Free'
                          : (matchedAlloc?.status.label ??
                              _humanize(
                                cell.partial ? 'PARTIAL' : cell.state,
                              ));

                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: canOpenDetail
                            ? () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => MachineBookingDetailScreen(
                                      requestId: requestId,
                                    ),
                                  ),
                                );
                                if (mounted) await _loadAll();
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: isDark ? 0.16 : 0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: color.withValues(
                                alpha: canOpenDetail ? 0.45 : 0.25,
                              ),
                              width: canOpenDetail ? 1.2 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      timeRange,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 9.8,
                                        fontWeight: FontWeight.w800,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  if (canOpenDetail)
                                    Icon(
                                      Icons.open_in_new_rounded,
                                      size: 11,
                                      color: color,
                                    )
                                  else
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              Text(
                                titleText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isFree
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                  color: isFree
                                      ? theme.colorScheme.onSurfaceVariant
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  badgeText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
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
    );
  }

  Widget _buildAllocationsCard(ThemeData theme, bool isDark) {
    return _card(
      theme,
      isDark,
      icon: Icons.assignment_outlined,
      title: 'Allocations & Bookings',
      badge: '${_allocations.length}',
      child: _loadingAllocs
          ? const AppShimmerList(
              itemCount: 3,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
            )
          : _allocations.isEmpty
              ? Text(
                  _allocError ?? 'No allocations found for this machine.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              : Column(
                  children: _allocations.map((alloc) {
                    final color = _stateColor(alloc.status.apiValue);
                    final dateRange = _fmtIsoRange(
                      alloc.reservedStartAt ?? alloc.effectiveStartAt,
                      alloc.reservedEndAt ?? alloc.effectiveEndAt,
                    );
                    final workTitle =
                        (alloc.workTitle?.trim().isNotEmpty ?? false)
                            ? alloc.workTitle!.trim()
                            : alloc.code;
                    final metaParts = [
                      if (alloc.siteName?.trim().isNotEmpty ?? false)
                        alloc.siteName!.trim(),
                      if (alloc.requestingDepartmentName?.trim().isNotEmpty ??
                          false)
                        alloc.requestingDepartmentName!.trim(),
                    ];

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: alloc.requestId.isEmpty
                          ? null
                          : () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => MachineBookingDetailScreen(
                                    requestId: alloc.requestId,
                                  ),
                                ),
                              );
                              if (mounted) await _loadAll();
                            },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: color.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    dateRange,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    alloc.status.label,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: color,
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
                                    workTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (alloc.requestId.isNotEmpty)
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 16,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                              ],
                            ),
                            if (metaParts.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                metaParts.join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
    );
  }

  Widget _buildScheduleTimelineCard(ThemeData theme, bool isDark) {
    final timeline = _schedule?.timeline ?? const [];
    return _card(
      theme,
      isDark,
      icon: Icons.event_note_rounded,
      title: 'Calendar Events',
      badge: '${timeline.length}',
      child: _loadingSchedule
          ? const AppShimmer(child: AppShimmerBox(height: 44))
          : timeline.isEmpty
              ? Text(
                  'No upcoming calendar events.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              : Column(
                  children: timeline.take(10).map((ev) {
                    final color = _stateColor(ev.status ?? ev.kind);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ev.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.8,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${_fmtDateTime(ev.from)} → ${_fmtDateTime(ev.to)}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (ev.status != null && ev.status!.isNotEmpty)
                            Text(
                              _humanize(ev.status!),
                              style: TextStyle(
                                fontSize: 9.8,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
    );
  }
}

/// Machine Details -> Readiness & Health History tab.
/// Calls:
/// - GET /machines/:machineId/readiness
/// - GET /machines/:machineId/health-history
class MachineHealthReadinessTab extends StatefulWidget {
  final MachineRecord machine;

  const MachineHealthReadinessTab({super.key, required this.machine});

  @override
  State<MachineHealthReadinessTab> createState() =>
      _MachineHealthReadinessTabState();
}

class _MachineHealthReadinessTabState extends State<MachineHealthReadinessTab>
    with AutomaticKeepAliveClientMixin {
  final _inspRepo = ServiceLocator.instance.get<MachineryInspectionRepository>();

  bool _loadingReadiness = true;
  bool _loadingHistory = true;
  bool _loadingExams = true;
  Map<String, dynamic>? _readiness;
  List<Map<String, dynamic>> _history = const [];
  List<Map<String, dynamic>> _exams = const [];
  String? _readinessError;
  String? _historyError;
  String? _examsError;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loadingReadiness = true;
      _loadingHistory = true;
      _loadingExams = true;
      _readinessError = null;
      _historyError = null;
      _examsError = null;
    });

    await Future.wait([
      _inspRepo.getMachineReadiness(widget.machine.id).then((res) {
        if (!mounted) return;
        setState(() {
          _readiness = res;
          _loadingReadiness = false;
        });
      }).catchError((Object e) {
        if (!mounted) return;
        setState(() {
          _readinessError = e.toString();
          _loadingReadiness = false;
        });
      }),
      _inspRepo
          .getMachineHealthHistory(
            widget.machine.id,
            kinds: const ['INSPECTION', 'HOLD'],
          )
          .then((res) {
        if (!mounted) return;
        setState(() {
          _history = res;
          _loadingHistory = false;
        });
      }).catchError((Object e) {
        if (!mounted) return;
        setState(() {
          _historyError = e.toString();
          _loadingHistory = false;
        });
      }),
      _inspRepo.listExternalExaminations(widget.machine.id).then((res) {
        if (!mounted) return;
        setState(() {
          _exams = res;
          _loadingExams = false;
        });
      }).catchError((Object e) {
        if (!mounted) return;
        setState(() {
          _examsError = e.toString();
          _loadingExams = false;
        });
      }),
    ]);
  }

  Future<void> _openAddExternalExamSheet() async {
    final created = await AppBottomSheet.showContent<bool>(
      context,
      title: 'Add External Examination',
      subtitle: '${widget.machine.code} • ${widget.machine.name}',
      icon: Icons.verified_outlined,
      builder: (_) => _AddExternalExaminationForm(
        machineId: widget.machine.id,
        inspRepo: _inspRepo,
      ),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('External examination recorded.'),
          backgroundColor: AppPalette.success,
        ),
      );
      await _loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final stateStr = (_readiness?['state'] ??
            _readiness?['readinessState'] ??
            _readiness?['status'] ??
            '')
        .toString();
    final blockers = (_readiness?['blockers'] as List?) ?? const [];
    final warnings = (_readiness?['warnings'] as List?) ?? const [];
    final stateColor = _stateColor(stateStr);

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
        children: [
          _card(
            theme,
            isDark,
            icon: Icons.health_and_safety_outlined,
            title: 'Ready-to-Work State',
            badge: stateStr.isNotEmpty ? _humanize(stateStr) : 'LIVE',
            badgeColor: stateStr.isNotEmpty ? stateColor : theme.colorScheme.primary,
            child: _loadingReadiness
                ? const AppShimmer(child: AppShimmerBox(height: 52))
                : _readiness == null
                    ? Text(
                        _readinessError ?? 'Readiness state unavailable.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: stateColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: stateColor.withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        stateStr.isNotEmpty
                                            ? _humanize(stateStr)
                                            : 'Unknown',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: stateColor,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        'Status',
                                        style: TextStyle(
                                          fontSize: 9.2,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.danger
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppPalette.danger
                                          .withValues(alpha: 0.22),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${blockers.length}',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppPalette.danger,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        'Blockers',
                                        style: TextStyle(
                                          fontSize: 9.2,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.warning
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppPalette.warning
                                          .withValues(alpha: 0.22),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${warnings.length}',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppPalette.warning,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        'Warnings',
                                        style: TextStyle(
                                          fontSize: 9.2,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (blockers.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'Blockers',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.danger,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ...blockers.map((b) {
                              final msg = b is Map
                                  ? (b['message'] ??
                                          b['reason'] ??
                                          b['label'] ??
                                          b['code'] ??
                                          b.toString())
                                      .toString()
                                  : b.toString();
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.block_rounded,
                                      size: 14,
                                      color: AppPalette.danger,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        msg,
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                          if (warnings.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'Advisories / Warnings',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.warning,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ...warnings.map((w) {
                              final msg = w is Map
                                  ? (w['message'] ??
                                          w['reason'] ??
                                          w['label'] ??
                                          w['code'] ??
                                          w.toString())
                                      .toString()
                                  : w.toString();
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      size: 14,
                                      color: AppPalette.warning,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        msg,
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                          if (blockers.isEmpty && warnings.isEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'No active blockers or advisories.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
          ),
          const SizedBox(height: 12),
          _card(
            theme,
            isDark,
            icon: Icons.history_rounded,
            title: 'Health History',
            badge: '${_history.length}',
            child: _loadingHistory
                ? const AppShimmerList(
                    itemCount: 3,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                  )
                : _history.isEmpty
                    ? Text(
                        _historyError ?? 'No health history recorded.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : Column(
                        children: _history.map((ev) {
                          final kind =
                              (ev['kind'] ?? ev['type'] ?? 'EVENT').toString();
                          final title = (ev['title'] ??
                                  ev['summary'] ??
                                  ev['reason'] ??
                                  ev['outcome'] ??
                                  _humanize(kind))
                              .toString();
                          final status =
                              (ev['status'] ?? ev['outcome'] ?? '').toString();
                          final ts = DateTime.tryParse(
                            (ev['occurredAt'] ??
                                    ev['createdAt'] ??
                                    ev['updatedAt'] ??
                                    '')
                                .toString(),
                          );
                          final color = _stateColor(status.isNotEmpty ? status : kind);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: color.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    kind.toUpperCase().contains('HOLD')
                                        ? Icons.shield_outlined
                                        : Icons.fact_check_outlined,
                                    size: 16,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        [
                                          _humanize(kind),
                                          if (ts != null) _fmtDateTime(ts),
                                        ].join(' • '),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (status.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _humanize(status),
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: color,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
          ),
          const SizedBox(height: 12),
          _card(
            theme,
            isDark,
            icon: Icons.verified_outlined,
            title: 'External Examinations',
            badge: '${_exams.length}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_loadingExams)
                  const AppShimmer(child: AppShimmerBox(height: 44))
                else if (_exams.isEmpty)
                  Text(
                    _examsError ?? 'No external examinations recorded yet.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  ..._exams.map((ex) {
                    final result = (ex['result'] ?? '').toString().toUpperCase();
                    final rColor = result == 'PASS'
                        ? AppPalette.success
                        : result == 'FAIL'
                            ? AppPalette.danger
                            : AppPalette.warning;
                    final agency = (ex['agencyName'] ?? '').toString();
                    final examiner = (ex['examinerName'] ?? '').toString();
                    final examType =
                        (ex['examinationType'] ?? 'Examination').toString();
                    final reportNo = (ex['reportNumber'] ?? '').toString();
                    final examDt = DateTime.tryParse(
                      (ex['examinationAt'] ?? '').toString(),
                    );
                    final expDt = DateTime.tryParse(
                      (ex['expiryAt'] ?? '').toString(),
                    );
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: rColor.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  examType,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (result.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: rColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    result,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: rColor,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            [
                              if (agency.isNotEmpty) agency,
                              if (examiner.isNotEmpty) examiner,
                              if (reportNo.isNotEmpty) reportNo,
                            ].join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.8,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (examDt != null || expDt != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (examDt != null)
                                  'Exam: ${DateFormat('dd MMM yyyy').format(examDt.toLocal())}',
                                if (expDt != null)
                                  'Expiry: ${DateFormat('dd MMM yyyy').format(expDt.toLocal())}',
                              ].join(' • '),
                              style: TextStyle(
                                fontSize: 10,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 8),
                AppButton(
                  text: 'Add External Examination',
                  icon: Icons.add_rounded,
                  isOutlined: true,
                  onPressed: _openAddExternalExamSheet,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddExternalExaminationForm extends StatefulWidget {
  final String machineId;
  final MachineryInspectionRepository inspRepo;

  const _AddExternalExaminationForm({
    required this.machineId,
    required this.inspRepo,
  });

  @override
  State<_AddExternalExaminationForm> createState() =>
      _AddExternalExaminationFormState();
}

class _AddExternalExaminationFormState
    extends State<_AddExternalExaminationForm> {
  final _formKey = GlobalKey<FormState>();
  final _agencyCtrl = TextEditingController();
  final _typeCtrl = TextEditingController(text: 'Pre Examination');
  final _examinerCtrl = TextEditingController();
  final _reportNoCtrl = TextEditingController();
  final _examDateCtrl = TextEditingController();
  final _expiryDateCtrl = TextEditingController();

  DateTime _examDate = DateTime.now();
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 30));
  String _result = 'PASS';
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _examDateCtrl.text = DateFormat('yyyy-MM-dd').format(_examDate);
    _expiryDateCtrl.text = DateFormat('yyyy-MM-dd').format(_expiryDate);
  }

  @override
  void dispose() {
    _agencyCtrl.dispose();
    _typeCtrl.dispose();
    _examinerCtrl.dispose();
    _reportNoCtrl.dispose();
    _examDateCtrl.dispose();
    _expiryDateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isExam}) async {
    final initial = isExam ? _examDate : _expiryDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isExam) {
        _examDate = picked;
        _examDateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      } else {
        _expiryDate = picked;
        _expiryDateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      }
    });
  }

  String _toUtcMidnightIso(DateTime d) {
    return DateTime.utc(d.year, d.month, d.day).toIso8601String();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.inspRepo.createExternalExamination(
        widget.machineId,
        {
          'agencyName': _agencyCtrl.text.trim(),
          'examinationAt': _toUtcMidnightIso(_examDate),
          'examinationType': _typeCtrl.text.trim(),
          'examinerName': _examinerCtrl.text.trim(),
          'expiryAt': _toUtcMidnightIso(_expiryDate),
          'idempotencyKey': 'ext-exam-${const Uuid().v4()}',
          'reportNumber': _reportNoCtrl.text.trim(),
          'result': _result,
        },
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppPalette.danger,
                  ),
                ),
              ),
            ],
            TextFormField(
              controller: _agencyCtrl,
              decoration: const InputDecoration(
                labelText: 'Agency Name *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _typeCtrl,
              decoration: const InputDecoration(
                labelText: 'Examination Type *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _examinerCtrl,
              decoration: const InputDecoration(
                labelText: 'Examiner Name *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _reportNoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Report Number *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _result,
                    decoration: const InputDecoration(
                      labelText: 'Result *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'PASS', child: Text('PASS')),
                      DropdownMenuItem(value: 'FAIL', child: Text('FAIL')),
                      DropdownMenuItem(
                        value: 'CONDITIONAL',
                        child: Text('CONDITIONAL'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _result = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _examDateCtrl,
                    readOnly: true,
                    onTap: () => _pickDate(isExam: true),
                    decoration: const InputDecoration(
                      labelText: 'Exam Date *',
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 16),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _expiryDateCtrl,
                    readOnly: true,
                    onTap: () => _pickDate(isExam: false),
                    decoration: const InputDecoration(
                      labelText: 'Expiry Date *',
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 16),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppButton(
              text: 'Save Examination',
              icon: Icons.verified_outlined,
              isLoading: _submitting,
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// Machine Details -> Read-only Holds, Damage Reports & Readiness Preview tab.
/// Calls ONLY GET endpoints:
/// - GET /machinery/inspection/machines/:machineId/holds?limit=25
/// - GET /machinery/inspection/machines/:machineId/damage-reports?limit=25
/// - GET /machinery/inspection/machines/:machineId/readiness-preview
class MachineHoldsDamageTab extends StatefulWidget {
  final MachineRecord machine;

  const MachineHoldsDamageTab({super.key, required this.machine});

  @override
  State<MachineHoldsDamageTab> createState() => _MachineHoldsDamageTabState();
}

class _MachineHoldsDamageTabState extends State<MachineHoldsDamageTab>
    with AutomaticKeepAliveClientMixin {
  final _inspRepo = ServiceLocator.instance.get<MachineryInspectionRepository>();

  bool _loadingPreview = true;
  bool _loadingHolds = true;
  bool _loadingReports = true;

  Map<String, dynamic>? _preview;
  List<MachineSafetyHoldItem> _holds = const [];
  List<MachineDamageReportItem> _reports = const [];

  String? _previewError;
  String? _holdsError;
  String? _reportsError;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loadingPreview = true;
      _loadingHolds = true;
      _loadingReports = true;
      _previewError = null;
      _holdsError = null;
      _reportsError = null;
    });

    await Future.wait([
      _inspRepo.getMachineReadinessPreview(widget.machine.id).then((res) {
        if (!mounted) return;
        setState(() {
          _preview = res;
          _loadingPreview = false;
        });
      }).catchError((Object e) {
        if (!mounted) return;
        setState(() {
          _previewError = e.toString();
          _loadingPreview = false;
        });
      }),
      _inspRepo.listMachineHolds(widget.machine.id, limit: 25).then((res) {
        if (!mounted) return;
        setState(() {
          _holds = res;
          _loadingHolds = false;
        });
      }).catchError((Object e) {
        if (!mounted) return;
        setState(() {
          _holdsError = e.toString();
          _loadingHolds = false;
        });
      }),
      _inspRepo
          .listMachineDamageReports(widget.machine.id, limit: 25)
          .then((res) {
        if (!mounted) return;
        setState(() {
          _reports = res.items;
          _loadingReports = false;
        });
      }).catchError((Object e) {
        if (!mounted) return;
        setState(() {
          _reportsError = e.toString();
          _loadingReports = false;
        });
      }),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final previewState = (_preview?['state'] ??
            _preview?['readinessState'] ??
            _preview?['status'] ??
            '')
        .toString();
    final previewColor = _stateColor(previewState);
    final blockers = (_preview?['blockers'] as List?) ?? const [];
    final warnings = (_preview?['warnings'] as List?) ?? const [];
    final activeHolds =
        _holds.where((h) => h.status.toUpperCase() == 'ACTIVE').length;

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
        children: [
          // 1. Readiness Preview card
          _card(
            theme,
            isDark,
            icon: Icons.visibility_outlined,
            title: 'Readiness Preview',
            badge: previewState.isNotEmpty ? _humanize(previewState) : 'GET',
            badgeColor:
                previewState.isNotEmpty ? previewColor : theme.colorScheme.primary,
            child: _loadingPreview
                ? const AppShimmer(child: AppShimmerBox(height: 52))
                : _preview == null
                    ? Text(
                        _previewError ?? 'Readiness preview unavailable.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _miniTabStat(
                                theme,
                                'State',
                                previewState.isNotEmpty
                                    ? _humanize(previewState)
                                    : 'Unknown',
                                previewColor,
                              ),
                              const SizedBox(width: 6),
                              _miniTabStat(
                                theme,
                                'Active Holds',
                                '$activeHolds',
                                activeHolds > 0
                                    ? AppPalette.danger
                                    : AppPalette.success,
                              ),
                              const SizedBox(width: 6),
                              _miniTabStat(
                                theme,
                                'Blockers',
                                '${blockers.length}',
                                blockers.isNotEmpty
                                    ? AppPalette.danger
                                    : AppPalette.success,
                              ),
                            ],
                          ),
                          if (blockers.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            ...blockers.map((b) {
                              final txt = b is Map
                                  ? (b['message'] ??
                                          b['reason'] ??
                                          b['label'] ??
                                          b['code'] ??
                                          b.toString())
                                      .toString()
                                  : b.toString();
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.block_rounded,
                                      size: 14,
                                      color: AppPalette.danger,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        txt,
                                        style: const TextStyle(fontSize: 11.3),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                          if (warnings.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            ...warnings.map((w) {
                              final txt = w is Map
                                  ? (w['message'] ??
                                          w['reason'] ??
                                          w['label'] ??
                                          w['code'] ??
                                          w.toString())
                                      .toString()
                                  : w.toString();
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      size: 14,
                                      color: AppPalette.warning,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        txt,
                                        style: const TextStyle(fontSize: 11.3),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
          ),
          const SizedBox(height: 12),

          // 2. Safety Holds card
          _card(
            theme,
            isDark,
            icon: Icons.shield_outlined,
            title: 'Safety Holds',
            badge: '${_holds.length}',
            badgeColor: activeHolds > 0 ? AppPalette.danger : AppPalette.success,
            child: _loadingHolds
                ? const AppShimmerList(
                    itemCount: 2,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                  )
                : _holds.isEmpty
                    ? Text(
                        _holdsError ?? 'No safety holds recorded.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : Column(
                        children: _holds.map((h) {
                          final isActive = h.status.toUpperCase() == 'ACTIVE';
                          final c = isActive
                              ? AppPalette.danger
                              : AppPalette.success;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: c.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: c.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.shield_outlined,
                                    size: 16,
                                    color: c,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        h.reason.isNotEmpty
                                            ? h.reason
                                            : 'Safety Hold',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        [
                                          if (h.source?.isNotEmpty ?? false)
                                            _humanize(h.source!),
                                          if (h.createdAt != null)
                                            _fmtDateTime(h.createdAt),
                                        ].join(' • '),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    _humanize(h.status),
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: c,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
          ),
          const SizedBox(height: 12),

          // 3. Damage Reports card
          _card(
            theme,
            isDark,
            icon: Icons.report_problem_outlined,
            title: 'Damage Reports',
            badge: '${_reports.length}',
            badgeColor: _reports.isNotEmpty ? AppPalette.warning : AppPalette.success,
            child: _loadingReports
                ? const AppShimmerList(
                    itemCount: 2,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                  )
                : _reports.isEmpty
                    ? Text(
                        _reportsError ?? 'No damage reports recorded.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : Column(
                        children: _reports.map((r) {
                          final sev = r.severity.toUpperCase();
                          final c = sev == 'CRITICAL' || sev == 'HIGH'
                              ? AppPalette.danger
                              : sev == 'MEDIUM'
                                  ? AppPalette.warning
                                  : AppPalette.info;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: c.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        _humanize(r.severity),
                                        style: TextStyle(
                                          fontSize: 9.2,
                                          fontWeight: FontWeight.w800,
                                          color: c,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme
                                            .colorScheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        _humanize(r.status),
                                        style: TextStyle(
                                          fontSize: 9.2,
                                          fontWeight: FontWeight.w700,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    if (r.createdAt != null)
                                      Text(
                                        _fmtDateTime(r.createdAt),
                                        style: TextStyle(
                                          fontSize: 9.8,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  r.description.isNotEmpty
                                      ? r.description
                                      : 'Damage reported',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (r.immediateAction?.isNotEmpty ?? false) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    'Action: ${r.immediateAction}',
                                    style: TextStyle(
                                      fontSize: 10.8,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                      ),
          ),
        ],
      ),
    );
  }
}

Widget _miniTabStat(
  ThemeData theme,
  String label,
  String value,
  Color color,
) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _card(
  ThemeData theme,
  bool isDark, {
  required IconData icon,
  required String title,
  required String badge,
  Color? badgeColor,
  required Widget child,
}) {
  final effectiveBadgeColor = badgeColor ?? theme.colorScheme.primary;
  return Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: theme.colorScheme.outlineVariant
            .withValues(alpha: isDark ? 0.45 : 0.65),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 17, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: effectiveBadgeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: effectiveBadgeColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}
