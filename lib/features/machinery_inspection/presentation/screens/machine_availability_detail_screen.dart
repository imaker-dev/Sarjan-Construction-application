import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_booking_form_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_request_detail_screen.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/repositories/safety_documents_repository.dart';

class MachineAvailabilityDetailScreen extends StatefulWidget {
  final String machineId;
  final String? initialName;
  final String? initialCode;
  final String? siteId;
  final String? initialDepartmentId;
  final DateTime? initialFrom;
  final DateTime? initialTo;

  const MachineAvailabilityDetailScreen({
    super.key,
    required this.machineId,
    this.initialName,
    this.initialCode,
    this.siteId,
    this.initialDepartmentId,
    this.initialFrom,
    this.initialTo,
  });

  @override
  State<MachineAvailabilityDetailScreen> createState() =>
      _MachineAvailabilityDetailScreenState();
}

class _MachineAvailabilityDetailScreenState
    extends State<MachineAvailabilityDetailScreen> {
  final _repo = ServiceLocator.instance.get<MachineryInspectionRepository>();
  final _docsRepo = ServiceLocator.instance.get<SafetyDocumentsRepository>();
  final _df = DateFormat('dd MMM yyyy, hh:mm a');
  final _dateOnlyFmt = DateFormat('dd MMM');
  final _monthYearFmt = DateFormat('MMMM yyyy');
  final _timeFmt = DateFormat('h:mm a');

  late DateTime _from;
  late DateTime _to;
  bool _loading = true;
  bool _loadingWeek = false;
  bool _loadingMoreSchedule = false;
  bool _detailsExpanded = false;
  String? _error;

  MachineAvailabilityDetail? _availability;
  MachineryScheduleWeekResponse? _weekSchedule;
  List<MachineScheduleEntry> _schedule = const [];
  List<Map<String, dynamic>> _openPlacements = const [];
  List<Map<String, dynamic>> _openMaintenance = const [];
  List<Map<String, dynamic>> _activeHolds = const [];
  String? _scheduleNextCursor;
  Future<Uint8List?>? _photoFuture;
  String? _loadedPhotoDocId;

  int _selectedDayIndex = 0;
  final Set<int> _selectedHours = <int>{};
  bool _showAllHours = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    _from = widget.initialFrom ?? todayStart;
    _to = widget.initialTo ?? _from.add(const Duration(days: 7));
    _loadData();
  }

  Future<Uint8List?> _fetchMachinePhoto(String siteId, String docId) async {
    try {
      final docs = await _docsRepo.listRegisterDocuments(
        scopeType: RegisterScopeType.site,
        scopeId: siteId,
      );
      for (final d in docs) {
        if (d.documentId == docId || d.id == docId) {
          return await _docsRepo.downloadRegisterDocumentBytes(
            scopeType: RegisterScopeType.site,
            scopeId: siteId,
            linkId: d.id,
            disposition: 'inline',
          );
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _repo.getMachineAvailability(widget.machineId, from: _from, to: _to),
        _repo.getMachineSchedule(widget.machineId, from: _from, to: _to),
        _repo
            .getMachineryScheduleWeek(machineId: widget.machineId, from: _from)
            .catchError(
              (_) =>
                  const MachineryScheduleWeekResponse(timeZone: 'Asia/Kolkata'),
            ),
      ]);
      if (!mounted) return;
      final avail = results[0] as MachineAvailabilityDetail;
      final sched = results[1] as MachineScheduleResponse;
      final week = results[2] as MachineryScheduleWeekResponse;

      final photoId = avail.machine.photoDocumentId;
      final siteId = avail.site?.id ?? avail.machine.siteId ?? widget.siteId;
      if (photoId != null &&
          photoId.isNotEmpty &&
          siteId != null &&
          siteId.isNotEmpty &&
          _loadedPhotoDocId != photoId) {
        _loadedPhotoDocId = photoId;
        _photoFuture = _fetchMachinePhoto(siteId, photoId);
      }

      setState(() {
        _availability = avail;
        _schedule = sched.timeline;
        _openPlacements = sched.openPlacements;
        _openMaintenance = sched.openMaintenanceEpisodes;
        _activeHolds = sched.activeHolds;
        _scheduleNextCursor = sched.nextCursor;
        _weekSchedule = week;
        if (_selectedDayIndex >= week.days.length) {
          _selectedDayIndex = 0;
        }
        _selectedHours.clear();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _shiftWeek(int deltaDays) async {
    if (_loadingWeek) return;
    final nextFrom = _from.add(Duration(days: deltaDays));
    final nextTo = nextFrom.add(const Duration(days: 7));
    setState(() {
      _from = nextFrom;
      _to = nextTo;
      _selectedDayIndex = 0;
      _selectedHours.clear();
      _loadingWeek = true;
    });
    try {
      final week = await _repo.getMachineryScheduleWeek(
        machineId: widget.machineId,
        from: nextFrom,
      );
      if (!mounted) return;
      setState(() {
        _weekSchedule = week;
        _selectedDayIndex = 0;
        _loadingWeek = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingWeek = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load week schedule: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    }
  }

  Future<void> _loadMoreSchedule() async {
    if (_scheduleNextCursor == null || _loadingMoreSchedule) return;
    setState(() => _loadingMoreSchedule = true);
    try {
      final res = await _repo.getMachineSchedule(
        widget.machineId,
        from: _from,
        to: _to,
        cursor: _scheduleNextCursor,
      );
      if (!mounted) return;
      setState(() {
        _schedule = [..._schedule, ...res.timeline];
        _scheduleNextCursor = res.nextCursor;
        _loadingMoreSchedule = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMoreSchedule = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load more schedule: $e'),
          backgroundColor: AppPalette.danger,
        ),
      );
    }
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 180)),
      initialDateRange: DateTimeRange(start: _from, end: _to),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _from = DateTime(picked.start.year, picked.start.month, picked.start.day);
      _to = DateTime(
        picked.end.year,
        picked.end.month,
        picked.end.day,
        23,
        59,
        59,
      );
      _selectedDayIndex = 0;
      _selectedHours.clear();
    });
    await _loadData();
  }

  Color _availabilityColor(String status) {
    switch (status) {
      case 'AVAILABLE':
        return AppPalette.success;
      case 'RESERVED_NOW':
      case 'HANDED_OVER':
      case 'IN_USE':
      case 'AWAITING_RETURN_CONFIRM':
      case 'AWAITING_REQUESTER_REVIEW':
        return AppPalette.warning;
      case 'LATE_RETURN':
      case 'SAFETY_HOLD':
      case 'NOT_READY':
      case 'UNAVAILABLE':
        return AppPalette.danger;
      default:
        return AppPalette.info;
    }
  }

  List<WeekMachineCell> _cellsForSelectedDay() {
    final week = _weekSchedule;
    if (week == null || week.days.isEmpty || week.machines.isEmpty) {
      return const [];
    }
    final dayDate = week.days[_selectedDayIndex].date;
    final machineSched = week.machines.first;
    final dayCells = machineSched.cells.where((c) => c.date == dayDate).toList()
      ..sort((a, b) => a.hour.compareTo(b.hour));
    if (_showAllHours) return dayCells;
    final working = dayCells.where((c) => c.hour >= 6 && c.hour <= 21).toList();
    return working.isNotEmpty ? working : dayCells;
  }

  void _toggleHourSlot(WeekMachineCell cell) {
    if (!cell.isAvailable) return;
    setState(() {
      if (_selectedHours.contains(cell.hour)) {
        _selectedHours.remove(cell.hour);
      } else {
        if (_selectedHours.isEmpty) {
          _selectedHours.add(cell.hour);
        } else {
          final sorted = _selectedHours.toList()..sort();
          final minH = sorted.first;
          final maxH = sorted.last;
          if (cell.hour == minH - 1 || cell.hour == maxH + 1) {
            _selectedHours.add(cell.hour);
          } else {
            _selectedHours
              ..clear()
              ..add(cell.hour);
          }
        }
      }
    });
  }

  ({DateTime start, DateTime end, int hours})? _selectedRange(
    List<WeekMachineCell> dayCells,
  ) {
    if (_selectedHours.isEmpty) return null;
    final sorted = _selectedHours.toList()..sort();
    final firstCell = dayCells.where((c) => c.hour == sorted.first).firstOrNull;
    final lastCell = dayCells.where((c) => c.hour == sorted.last).firstOrNull;
    if (firstCell?.startUtc == null || lastCell?.endUtc == null) return null;
    return (
      start: firstCell!.startUtc!,
      end: lastCell!.endUtc!,
      hours: sorted.length,
    );
  }

  Future<void> _openCreateBooking({DateTime? startAt, DateTime? endAt}) async {
    final machineRef =
        _availability?.machine ??
        AvailableMachineRef(
          id: widget.machineId,
          code: widget.initialCode ?? '',
          name: widget.initialName ?? 'Machine',
          siteId: widget.siteId,
        );
    final created = await Navigator.of(context).push<MachineryRequestItem>(
      MaterialPageRoute<MachineryRequestItem>(
        builder: (_) => MachineryBookingFormScreen(
          initialMachine: machineRef,
          siteId: machineRef.siteId ?? widget.siteId,
          initialDepartmentId: widget.initialDepartmentId,
          initialStartAt: startAt,
          initialEndAt: endAt,
        ),
      ),
    );
    if (created != null && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MachineryRequestDetailScreen(requestId: created.id),
        ),
      );
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final machineName = _availability?.machine.name.isNotEmpty == true
        ? _availability!.machine.name
        : (widget.initialName ?? 'Book machine');
    final machineCode = _availability?.machine.code.isNotEmpty == true
        ? _availability!.machine.code
        : (widget.initialCode ?? '');

    final dayCells = _cellsForSelectedDay();
    final selectedRange = _selectedRange(dayCells);

    final isDark = theme.brightness == Brightness.dark;
    final topPad = MediaQuery.paddingOf(context).top;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(topPad + 56),
        child: Container(
          decoration: BoxDecoration(
            color: cs.primary,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
          ),
          padding: EdgeInsets.fromLTRB(14, topPad + 6, 14, 10),
          child: Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Book machine',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.15,
                          ),
                        ),
                        if (_availability != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _titleCase(
                                formatApiLabel(_availability!.availabilityNow),
                              ),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      machineCode.isNotEmpty
                          ? '$machineName • $machineCode'
                          : machineName,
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
              Tooltip(
                message: 'Change Window',
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: _pickDateRange,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.date_range_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border(
            top: BorderSide(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.45),
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selectedRange != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selected time',
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${_timeFmt.format(selectedRange.start.toLocal())} – ${_timeFmt.format(selectedRange.end.toLocal())}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 15,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${selectedRange.hours} hour${selectedRange.hours > 1 ? 's' : ''}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: selectedRange != null
                          ? cs.primary
                          : cs.surfaceContainerHighest,
                      foregroundColor: selectedRange != null
                          ? cs.onPrimary
                          : cs.onSurfaceVariant,
                      disabledBackgroundColor: cs.surfaceContainerHighest,
                      disabledForegroundColor: cs.onSurfaceVariant,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onPressed: (_loading || selectedRange == null)
                        ? null
                        : () => _openCreateBooking(
                            startAt: selectedRange.start,
                            endAt: selectedRange.end,
                          ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(
                      selectedRange != null
                          ? 'Review booking'
                          : 'Select a time slot',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 48),
                const Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: AppPalette.danger,
                ),
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Center(
                  child: FilledButton.tonal(
                    onPressed: _loadData,
                    child: const Text('Retry'),
                  ),
                ),
              ],
            )
          : _buildBookSlotBody(theme, dayCells),
    );
  }

  String _titleCase(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return cleaned;
    return cleaned
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  Widget _buildExpandableMachineCard(ThemeData theme) {
    final cs = theme.colorScheme;
    final avail = _availability;
    final m = avail?.machine;
    final name = m?.name.isNotEmpty == true
        ? m!.name
        : (widget.initialName ?? 'Machine');
    final code = m?.code.isNotEmpty == true
        ? m!.code
        : (widget.initialCode ?? '');
    final status = avail?.availabilityNow ?? 'UNKNOWN';
    final statusColor = _availabilityColor(status);

    final cardBg = theme.cardColor;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.42),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.038),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _detailsExpanded = !_detailsExpanded),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _buildMachinePhoto(cs, statusColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (code.isNotEmpty) code,
                            if (m?.categoryName != null &&
                                m!.categoryName!.isNotEmpty)
                              m.categoryName!,
                            if (m?.subcategory != null &&
                                m!.subcategory!.isNotEmpty)
                              m.subcategory!,
                            if (m?.capacityValue != null)
                              '${m!.capacityValue} ${m.capacityUnit ?? ''}'
                                  .trim(),
                          ].join(' • '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (avail?.site != null &&
                            avail!.site!.name.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: cs.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  avail.site!.name,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _titleCase(formatApiLabel(status)),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        _detailsExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: cs.onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_detailsExpanded && avail != null) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: _buildExpandedDetailsContent(theme, avail),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMachinePhoto(ColorScheme cs, Color statusColor) {
    final cardBg = Theme.of(context).cardColor;
    final fallback = Container(
      width: 76,
      height: 76,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Icon(
        Icons.precision_manufacturing_rounded,
        size: 32,
        color: statusColor,
      ),
    );
    if (_photoFuture == null) return fallback;
    return FutureBuilder<Uint8List?>(
      future: _photoFuture,
      builder: (_, snap) {
        final bytes = snap.data;
        if (bytes != null && bytes.isNotEmpty) {
          return Container(
            width: 76,
            height: 76,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.memory(
                bytes,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => fallback,
              ),
            ),
          );
        }
        return fallback;
      },
    );
  }

  Widget _buildExpandedDetailsContent(
    ThemeData theme,
    MachineAvailabilityDetail avail,
  ) {
    final cs = theme.colorScheme;
    final m = avail.machine;
    final readiness = avail.readiness;
    final slot = avail.requestedSlot;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (m.ownershipType != null)
              Chip(
                label: Text(
                  formatApiLabel(m.ownershipType),
                  style: const TextStyle(fontSize: 11),
                ),
                visualDensity: VisualDensity.compact,
              ),
            if (m.condition != null)
              Chip(
                label: Text(
                  'Condition: ${formatApiLabel(m.condition)}',
                  style: const TextStyle(fontSize: 11),
                ),
                visualDensity: VisualDensity.compact,
              ),
            if (m.registrationStatus != null)
              Chip(
                label: Text(
                  formatApiLabel(m.registrationStatus),
                  style: const TextStyle(fontSize: 11),
                ),
                visualDensity: VisualDensity.compact,
              ),
            if (m.registerState != null)
              Chip(
                label: Text(
                  formatApiLabel(m.registerState),
                  style: const TextStyle(fontSize: 11),
                ),
                visualDensity: VisualDensity.compact,
              ),
            ...avail.flags.map(
              (f) => Chip(
                label: Text(
                  formatApiLabel(f),
                  style: const TextStyle(fontSize: 11),
                ),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
        if (readiness != null) ...[
          const SizedBox(height: 10),
          _buildReadinessCard(theme, readiness),
        ],
        if (slot != null) ...[
          const SizedBox(height: 10),
          _buildRequestedSlotCard(theme, slot),
        ],
        if (avail.placement != null ||
            avail.currentAllocation != null ||
            avail.nextReservation != null) ...[
          const SizedBox(height: 10),
          _buildOccupancyCard(theme, avail),
        ],
        const SizedBox(height: 10),
        _buildDateRangeCard(theme),
        if (avail.windows.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'Availability Windows (${avail.windows.length})',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          ...avail.windows.map(
            (w) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                leading: const Icon(
                  Icons.schedule_rounded,
                  color: AppPalette.warning,
                  size: 18,
                ),
                title: Text(
                  formatApiLabel(w.label.isNotEmpty ? w.label : w.kind),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  [
                    if (w.from != null) _df.format(w.from!.toLocal()),
                    if (w.to != null) _df.format(w.to!.toLocal()),
                  ].join(' → '),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Text(
          'Schedule Timeline (${_schedule.length})',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        if (_openPlacements.isNotEmpty ||
            _openMaintenance.isNotEmpty ||
            _activeHolds.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (_openPlacements.isNotEmpty)
                Chip(label: Text('Placements: ${_openPlacements.length}')),
              if (_openMaintenance.isNotEmpty)
                Chip(label: Text('Maintenance: ${_openMaintenance.length}')),
              if (_activeHolds.isNotEmpty)
                Chip(label: Text('Holds: ${_activeHolds.length}')),
            ],
          ),
          const SizedBox(height: 6),
        ],
        if (_schedule.isEmpty)
          Text(
            'No scheduled reservations, tasks, or holds in this window.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          )
        else ...[
          ..._schedule.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                title: Text(
                  '${formatApiLabel(item.kind)} • ${item.title}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  [
                    if (item.from != null) _df.format(item.from!.toLocal()),
                    if (item.to != null) _df.format(item.to!.toLocal()),
                  ].join(' → '),
                ),
                trailing: item.status != null
                    ? Text(
                        formatApiLabel(item.status),
                        style: theme.textTheme.labelSmall,
                      )
                    : null,
              ),
            ),
          ),
          if (_scheduleNextCursor != null)
            Center(
              child: OutlinedButton(
                onPressed: _loadingMoreSchedule ? null : _loadMoreSchedule,
                child: _loadingMoreSchedule
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Load More Schedule'),
              ),
            ),
        ],
        if (avail.evaluatedAt != null) ...[
          const SizedBox(height: 8),
          Text(
            'Evaluated: ${_df.format(avail.evaluatedAt!.toLocal())}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBookSlotBody(ThemeData theme, List<WeekMachineCell> dayCells) {
    final cs = theme.colorScheme;
    final week = _weekSchedule;
    final days = week?.days ?? const <WeekWindowDay>[];
    final selectedDayDate = days.isNotEmpty
        ? DateTime.tryParse(days[_selectedDayIndex].date)
        : _from;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _buildExpandableMachineCard(theme),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 18),
              const SizedBox(width: 8),
              Text(
                _monthYearFmt.format(selectedDayDate ?? _from),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Previous Week',
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: _loadingWeek ? null : () => _shiftWeek(-7),
              ),
              IconButton(
                tooltip: 'Next Week',
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: _loadingWeek ? null : () => _shiftWeek(7),
              ),
            ],
          ),
          if (_loadingWeek) ...[
            const SizedBox(height: 4),
            const LinearProgressIndicator(minHeight: 2.5),
          ],
          const SizedBox(height: 8),
          if (days.isNotEmpty)
            SizedBox(
              height: 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: days.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final d = DateTime.tryParse(days[idx].date);
                  final isSelected = idx == _selectedDayIndex;
                  final dayName = d != null ? DateFormat('E').format(d) : '';
                  final dayNum = d != null ? DateFormat('d').format(d) : '';
                  final cardBg = theme.brightness == Brightness.dark
                      ? Colors.black
                      : Colors.white;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedDayIndex = idx;
                      _selectedHours.clear();
                    }),
                    child: Container(
                      width: 54,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? cs.primary : cs.outlineVariant,
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            dayName,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isSelected
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dayNum,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: isSelected ? cs.primary : null,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Time slots',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _showAllHours = !_showAllHours),
                child: Text(_showAllHours ? 'Day hours' : 'All 24 hrs'),
              ),
              const Icon(Icons.access_time_rounded, size: 15),
              const SizedBox(width: 4),
              Text('1 hr each', style: theme.textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: 8),
          if (dayCells.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No hourly schedule slots returned for this day.'),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.75,
              ),
              itemCount: dayCells.length,
              itemBuilder: (context, idx) {
                final cell = dayCells[idx];
                final baseDate = selectedDayDate ?? _from;
                final slotStart = DateTime(
                  baseDate.year,
                  baseDate.month,
                  baseDate.day,
                  cell.hour,
                );
                final isTimeOver = !slotStart.isAfter(DateTime.now());
                final isSelected =
                    !isTimeOver && _selectedHours.contains(cell.hour);
                final isAvail = !isTimeOver && cell.isAvailable;
                final startStr = cell.hour.toString().padLeft(2, '0');
                final endStr = ((cell.hour + 1) % 24).toString().padLeft(
                  2,
                  '0',
                );
                final cardBg = theme.brightness == Brightness.dark
                    ? Colors.black
                    : Colors.white;

                final Color border;
                final Color fg;
                final Color timeFg;
                final IconData icon;
                final String statusLabel;

                if (isTimeOver) {
                  border = cs.outlineVariant.withValues(alpha: 0.65);
                  fg = cs.onSurfaceVariant.withValues(alpha: 0.65);
                  timeFg = cs.onSurfaceVariant.withValues(alpha: 0.65);
                  icon = Icons.history_toggle_off_rounded;
                  statusLabel = 'Time Over';
                } else if (isSelected) {
                  border = cs.primary;
                  fg = cs.primary;
                  timeFg = cs.primary;
                  icon = Icons.check_circle_rounded;
                  statusLabel = 'Selected';
                } else if (isAvail) {
                  border = AppPalette.success;
                  fg = AppPalette.success;
                  timeFg = cs.onSurface;
                  icon = Icons.circle;
                  statusLabel = 'Available';
                } else {
                  border = AppPalette.danger;
                  fg = AppPalette.danger;
                  timeFg = cs.onSurface;
                  icon = Icons.lock_outline_rounded;
                  statusLabel = cell.state == 'reserved'
                      ? 'Booked'
                      : formatApiLabel(cell.state);
                }

                return InkWell(
                  onTap: isAvail ? () => _toggleHourSlot(cell) : null,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: border,
                        width: isSelected ? 1.8 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$startStr:00 – $endStr:00',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: timeFg,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(icon, size: 11, color: fg),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                statusLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: fg,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildReadinessCard(
    ThemeData theme,
    MachineReadinessSummary readiness,
  ) {
    final isReady =
        readiness.state == 'READY' || readiness.state == 'READY_WITH_ADVISORY';
    final color = isReady ? AppPalette.success : AppPalette.danger;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.verified_user_outlined, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  'Readiness: ${formatApiLabel(readiness.state)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            if (readiness.blockerCodes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: readiness.blockerCodes
                    .map(
                      (b) => Chip(
                        backgroundColor: AppPalette.danger.withValues(
                          alpha: 0.10,
                        ),
                        side: BorderSide.none,
                        label: Text(
                          formatApiLabel(b),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppPalette.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(),
              ),
            ],
            if (readiness.advisoryCodes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Advisories: ${readiness.advisoryCodes.map(formatApiLabel).join(', ')}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppPalette.warning,
                ),
              ),
            ],
            if (readiness.configurationGapCodes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Config gaps: ${readiness.configurationGapCodes.map(formatApiLabel).join(', ')}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 6),
            Text(
              'Active Holds: ${readiness.activeHoldCount} • Critical Defects: ${readiness.openCriticalDefects} • Maintenance: ${_availability?.openMaintenanceEpisodes ?? 0}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestedSlotCard(ThemeData theme, RequestedSlotInfo slot) {
    final color = slot.available ? AppPalette.success : AppPalette.danger;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  slot.available
                      ? Icons.check_circle_outline_rounded
                      : Icons.cancel_outlined,
                  size: 18,
                  color: color,
                ),
                const SizedBox(width: 8),
                Text(
                  slot.available
                      ? 'Requested Slot Available'
                      : 'Requested Slot Unavailable',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            if (slot.from != null && slot.to != null) ...[
              const SizedBox(height: 4),
              Text(
                '${_df.format(slot.from!.toLocal())} → ${_df.format(slot.to!.toLocal())}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (slot.conflicts.isNotEmpty) ...[
              const SizedBox(height: 6),
              ...slot.conflicts.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    '• ${formatApiLabel(c.code)}${c.from != null ? ' (${_df.format(c.from!.toLocal())})' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppPalette.danger,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOccupancyCard(ThemeData theme, MachineAvailabilityDetail avail) {
    Widget row(String label, Map<String, dynamic>? data) {
      if (data == null) return const SizedBox.shrink();
      final summary = [
        if (data['code'] != null) data['code'].toString(),
        if (data['status'] != null) formatApiLabel(data['status'].toString()),
        if (data['zone'] != null) data['zone'].toString(),
      ].join(' • ');
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: Text(
                summary.isNotEmpty ? summary : 'Active',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Placement & Allocations',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            row('Placement', avail.placement),
            row('Current Allocation', avail.currentAllocation),
            row('Next Reservation', avail.nextReservation),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeCard(ThemeData theme) {
    return Card(
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.date_range_rounded),
        title: const Text('Schedule Window'),
        subtitle: Text(
          '${_dateOnlyFmt.format(_from)} → ${_dateOnlyFmt.format(_to)}',
        ),
        trailing: TextButton(
          onPressed: _pickDateRange,
          child: const Text('Change'),
        ),
      ),
    );
  }
}
