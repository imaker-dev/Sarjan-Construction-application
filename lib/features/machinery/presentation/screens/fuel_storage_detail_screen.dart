import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_date_formatter.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_fuel_repository.dart';

class FuelStorageDetailScreen extends StatefulWidget {
  final FuelStorage storage;
  final List<MachineRecord> machines;

  const FuelStorageDetailScreen({
    super.key,
    required this.storage,
    this.machines = const [],
  });

  @override
  State<FuelStorageDetailScreen> createState() =>
      _FuelStorageDetailScreenState();
}

class _FuelStorageDetailScreenState extends State<FuelStorageDetailScreen> {
  final _repo = ServiceLocator.instance.get<MachineryFuelRepository>();

  late DateTime _fromDate;
  late DateTime _toDate;
  String _selectedRangePreset = '30D';
  String _selectedTypeFilter = 'ALL';
  bool _filterLedgerByRange = true;

  bool _loadingSummary = true;
  String? _summaryError;
  FuelStorageSummary? _summary;

  bool _loadingLedger = true;
  bool _loadingMoreLedger = false;
  String? _ledgerError;
  List<FuelLedgerEntry> _entries = const [];
  String? _nextCursor;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Default to last 30 days so recent prior-month movements show immediately.
    _fromDate = today.subtract(const Duration(days: 29));
    _toDate = today;
    _loadAll();
  }

  String _toApiDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _shortDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  String _humanize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '-';
    return trimmed
        .toLowerCase()
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String _fmtLitres(num val) {
    if (val == val.roundToDouble()) return '${val.toInt()}';
    return val.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String? _resolveMachineLabel(String? machineId) {
    if (machineId == null || machineId.isEmpty) return null;
    final m = widget.machines.where((x) => x.id == machineId).firstOrNull;
    if (m == null) return null;
    return '${m.code} • ${m.name}';
  }

  Future<void> _loadAll() async {
    await Future.wait([
      _loadSummary(),
      _loadLedger(reset: true),
    ]);
  }

  Future<void> _loadSummary() async {
    setState(() {
      _loadingSummary = true;
      _summaryError = null;
    });
    final res = await _repo.getStorageSummary(
      widget.storage.id,
      from: _toApiDate(_fromDate),
      to: _toApiDate(_toDate),
    );
    if (!mounted) return;
    res.fold(
      (failure) => setState(() {
        _loadingSummary = false;
        _summaryError = failure.message;
      }),
      (summary) => setState(() {
        _loadingSummary = false;
        _summary = summary;
      }),
    );
  }

  Future<void> _loadLedger({bool reset = false}) async {
    if (reset) {
      setState(() {
        _loadingLedger = true;
        _ledgerError = null;
        _nextCursor = null;
      });
    } else {
      if (_nextCursor == null || _loadingMoreLedger) return;
      setState(() => _loadingMoreLedger = true);
    }

    final res = await _repo.getStorageLedger(
      widget.storage.id,
      limit: 200,
      cursor: reset ? null : _nextCursor,
    );
    if (!mounted) return;
    res.fold(
      (failure) => setState(() {
        _loadingLedger = false;
        _loadingMoreLedger = false;
        _ledgerError = failure.message;
      }),
      (page) => setState(() {
        _loadingLedger = false;
        _loadingMoreLedger = false;
        if (reset) {
          _entries = page.items;
        } else {
          final seen = _entries.map((e) => e.id).toSet();
          _entries = [
            ..._entries,
            ...page.items.where((e) => !seen.contains(e.id)),
          ];
        }
        _nextCursor = page.nextCursor;
      }),
    );
  }

  bool _isInSelectedRange(FuelLedgerEntry entry) {
    final raw = entry.occurredAt ?? entry.postedAt ?? entry.createdAt;
    if (raw == null || raw.isEmpty) return true;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return true;
    final local = parsed.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    final start = DateTime(_fromDate.year, _fromDate.month, _fromDate.day);
    final end = DateTime(_toDate.year, _toDate.month, _toDate.day);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  void _applyPreset(String preset) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    setState(() {
      _selectedRangePreset = preset;
      _filterLedgerByRange = true;
      _selectedTypeFilter = 'ALL';
      if (preset == 'MONTH') {
        _fromDate = DateTime(now.year, now.month, 1);
        _toDate = today;
      } else if (preset == '30D') {
        _fromDate = today.subtract(const Duration(days: 29));
        _toDate = today;
      } else if (preset == '90D') {
        _fromDate = today.subtract(const Duration(days: 89));
        _toDate = today;
      }
    });
    _loadSummary();
  }

  Future<void> _pickCustomRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: DateTimeRange(start: _fromDate, end: _toDate),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedRangePreset = 'CUSTOM';
      _filterLedgerByRange = true;
      _selectedTypeFilter = 'ALL';
      _fromDate = picked.start;
      _toDate = picked.end;
    });
    await _loadSummary();
  }

  Future<void> _openEntryDetail(FuelLedgerEntry entry) async {
    final machineLabel = _resolveMachineLabel(entry.machineId);
    await AppBottomSheet.showContent<void>(
      context,
      title: _humanize(entry.entryType),
      subtitle: entry.entryCode?.isNotEmpty == true
          ? entry.entryCode
          : AppDateFormatter.formatDateTimeFromIso(
              entry.occurredAt ?? entry.postedAt ?? entry.createdAt,
            ),
      icon: entry.isInflow
          ? Icons.south_west_rounded
          : Icons.north_east_rounded,
      builder: (_) => _LedgerEntryDetailSheet(
        repo: _repo,
        entry: entry,
        machineLabel: machineLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    final s = widget.storage;
    final cap = s.measuredCapacityLitres;
    final fillRatio = (cap != null && cap > 0)
        ? (s.postedBalanceLitres / cap).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final accentColor = !s.isInitialized
        ? AppPalette.warning
        : (s.isLowStock ? AppPalette.danger : AppPalette.success);

    final rangeEntries = _filterLedgerByRange
        ? _entries.where(_isInSelectedRange).toList()
        : _entries;

    final types = <String>{
      for (final e in rangeEntries)
        if (e.entryType.trim().isNotEmpty) e.entryType.trim().toUpperCase(),
    }.toList()
      ..sort();

    final effectiveTypeFilter =
        _selectedTypeFilter == 'ALL' || types.contains(_selectedTypeFilter)
            ? _selectedTypeFilter
            : 'ALL';

    final filteredEntries = effectiveTypeFilter == 'ALL'
        ? rangeEntries
        : rangeEntries
            .where((e) => e.entryType.toUpperCase() == effectiveTypeFilter)
            .toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          // Solid themed header
          Container(
            color: primary,
            padding: EdgeInsets.fromLTRB(12, topPad + 8, 12, 10),
            child: Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(11),
                  onTap: () => Navigator.of(context).pop(),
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
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                      Text(
                        '${s.code} • ${s.measurementMethod.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.2,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Tooltip(
                  message: 'Refresh',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(11),
                    onTap: (_loadingSummary || _loadingLedger)
                        ? null
                        : _loadAll,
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
                ),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadAll,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  // Overlapping tank balance hero card
                  Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 36,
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
                        padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: _cardDecoration(theme, isDark),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color:
                                          accentColor.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      Icons.propane_tank_rounded,
                                      color: accentColor,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${_fmtLitres(s.postedBalanceLitres)} L'
                                          '${cap != null ? ' / ${_fmtLitres(cap)} L' : ''}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          s.locationText?.isNotEmpty == true
                                              ? s.locationText!
                                              : 'Current Posted Balance',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.2,
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          accentColor.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      s.isInitialized
                                          ? (s.isLowStock
                                              ? 'Low Stock'
                                              : 'Ready')
                                          : 'Setup',
                                      style: TextStyle(
                                        color: accentColor,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (cap != null && cap > 0) ...[
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: LinearProgressIndicator(
                                    value: fillRatio,
                                    minHeight: 6,
                                    backgroundColor: isDark
                                        ? Colors.white12
                                        : Colors.grey.withValues(alpha: 0.16),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      accentColor,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  if (s.lowStockThresholdLitres != null)
                                    _miniChip(
                                      theme,
                                      Icons.warning_amber_rounded,
                                      'Low threshold: ${_fmtLitres(s.lowStockThresholdLitres!)} L',
                                    ),
                                  if (s.lowStockRecoveryLitres != null)
                                    _miniChip(
                                      theme,
                                      Icons.restore_rounded,
                                      'Recovery: ${_fmtLitres(s.lowStockRecoveryLitres!)} L',
                                    ),
                                  if (s.initializedAt?.isNotEmpty == true)
                                    _miniChip(
                                      theme,
                                      Icons.event_available_outlined,
                                      'Init: ${AppDateFormatter.formatDateTimeFromIso(s.initializedAt)}',
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Summary date range controls
                        Row(
                          children: [
                            const Text(
                              'Period Summary',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              borderRadius: BorderRadius.circular(9),
                              onTap: _pickCustomRange,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.date_range_rounded,
                                      size: 13.5,
                                      color: primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_shortDate(_fromDate)} – ${_shortDate(_toDate)}',
                                      style: TextStyle(
                                        fontSize: 10.6,
                                        fontWeight: FontWeight.w700,
                                        color: primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            for (final p in const [
                              ('30D', 'Last 30d'),
                              ('MONTH', 'This Month'),
                              ('90D', 'Last 90d'),
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: _pill(
                                  theme: theme,
                                  label: p.$2,
                                  selected: _selectedRangePreset == p.$1,
                                  onTap: () => _applyPreset(p.$1),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 9),

                        // Period Summary Card
                        if (_loadingSummary)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: _cardDecoration(theme, isDark),
                            child: const Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          )
                        else if (_summaryError != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: _cardDecoration(theme, isDark),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: AppPalette.danger,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _summaryError!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppPalette.danger,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _loadSummary,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        else if (_summary != null) ...[
                          Row(
                            children: [
                              _summaryKpi(
                                theme,
                                isDark,
                                'Opening',
                                '${_fmtLitres(_summary!.openingBalanceLitres)} L',
                                primary,
                              ),
                              const SizedBox(width: 7),
                              _summaryKpi(
                                theme,
                                isDark,
                                'Closing',
                                '${_fmtLitres(_summary!.closingBalanceLitres)} L',
                                AppPalette.info,
                              ),
                              const SizedBox(width: 7),
                              _summaryKpi(
                                theme,
                                isDark,
                                'Total In',
                                '+${_fmtLitres(_summary!.totalInLitres)} L',
                                AppPalette.success,
                              ),
                              const SizedBox(width: 7),
                              _summaryKpi(
                                theme,
                                isDark,
                                'Total Out',
                                '-${_fmtLitres(_summary!.totalOutLitres)} L',
                                AppPalette.danger,
                              ),
                            ],
                          ),
                          if (_summary!.byType.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: _cardDecoration(theme, isDark),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Breakdown by Movement Type',
                                    style: TextStyle(
                                      fontSize: 11.2,
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  for (var i = 0;
                                      i < _summary!.byType.length;
                                      i++) ...[
                                    if (i > 0)
                                      Divider(
                                        height: 10,
                                        color: theme.colorScheme.outlineVariant
                                            .withValues(
                                          alpha: isDark ? 0.25 : 0.45,
                                        ),
                                      ),
                                    Builder(
                                      builder: (_) {
                                        final row = _summary!.byType[i];
                                        final typeKey =
                                            row.type.trim().toUpperCase();
                                        final isActive =
                                            effectiveTypeFilter == typeKey;
                                        return InkWell(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          onTap: () {
                                            setState(() {
                                              _filterLedgerByRange = true;
                                              _selectedTypeFilter = isActive
                                                  ? 'ALL'
                                                  : typeKey;
                                            });
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isActive
                                                  ? primary.withValues(
                                                      alpha: 0.1,
                                                    )
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    _humanize(row.type),
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: isActive
                                                          ? FontWeight.w700
                                                          : FontWeight.w600,
                                                      color: isActive
                                                          ? primary
                                                          : theme.colorScheme
                                                              .onSurface,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 1.5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: primary.withValues(
                                                      alpha: 0.1,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      6,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    '${row.count}',
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: primary,
                                                    ),
                                                  ),
                                                ),
                                                if (row.totalIn > 0) ...[
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '+${_fmtLitres(row.totalIn)} L',
                                                    style: const TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppPalette.success,
                                                    ),
                                                  ),
                                                ],
                                                if (row.totalOut > 0) ...[
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '-${_fmtLitres(row.totalOut)} L',
                                                    style: const TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppPalette.danger,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ] else ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: _cardDecoration(theme, isDark),
                              child: Text(
                                'No stock movements in this date range.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ],

                        const SizedBox(height: 16),

                        // Ledger section header
                        Row(
                          children: [
                            const Text(
                              'Fuel Ledger',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${filteredEntries.length}',
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Spacer(),
                            if (_entries.isNotEmpty)
                              _pill(
                                theme: theme,
                                label: _filterLedgerByRange
                                    ? 'In Range'
                                    : 'All Dates',
                                selected: !_filterLedgerByRange,
                                onTap: () => setState(
                                  () => _filterLedgerByRange =
                                      !_filterLedgerByRange,
                                ),
                              ),
                          ],
                        ),
                        if (types.length > 1) ...[
                          const SizedBox(height: 7),
                          SizedBox(
                            height: 30,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: _pill(
                                    theme: theme,
                                    label: 'All',
                                    selected: effectiveTypeFilter == 'ALL',
                                    onTap: () => setState(
                                      () => _selectedTypeFilter = 'ALL',
                                    ),
                                  ),
                                ),
                                for (final t in types)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: _pill(
                                      theme: theme,
                                      label: _humanize(t),
                                      selected: effectiveTypeFilter == t,
                                      onTap: () => setState(
                                        () => _selectedTypeFilter = t,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),

                        if (_loadingLedger && _entries.isEmpty)
                          const AppShimmerList(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: 5,
                            showAvatar: false,
                            lines: 2,
                          )
                        else if (_ledgerError != null && _entries.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: _cardDecoration(theme, isDark),
                            child: Column(
                              children: [
                                Text(
                                  _ledgerError!,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppPalette.danger,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextButton(
                                  onPressed: () => _loadLedger(reset: true),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        else if (filteredEntries.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 28,
                              horizontal: 16,
                            ),
                            decoration: _cardDecoration(theme, isDark),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 36,
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.6),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _entries.isEmpty
                                      ? 'No Ledger Entries'
                                      : 'No Matching Entries',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _entries.isEmpty
                                      ? 'No stock movements recorded for this tank yet.'
                                      : 'No entries match the selected date range or movement type.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (_entries.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => setState(() {
                                      _filterLedgerByRange = false;
                                      _selectedTypeFilter = 'ALL';
                                    }),
                                    child: const Text('Show All Entries'),
                                  ),
                                ],
                              ],
                            ),
                          )
                        else ...[
                          for (final entry in filteredEntries)
                            _buildLedgerCard(theme, isDark, entry),
                          if (_nextCursor != null) ...[
                            const SizedBox(height: 6),
                            OutlinedButton(
                              onPressed: _loadingMoreLedger
                                  ? null
                                  : () => _loadLedger(reset: false),
                              child: _loadingMoreLedger
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Load more entries'),
                            ),
                          ],
                        ],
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

  Widget _buildLedgerCard(
    ThemeData theme,
    bool isDark,
    FuelLedgerEntry entry,
  ) {
    final inflow = entry.isInflow;
    final accent = inflow ? AppPalette.success : AppPalette.danger;
    final timestamp = entry.occurredAt ?? entry.postedAt ?? entry.createdAt;
    final machineLabel = _resolveMachineLabel(entry.machineId);
    final slipNo = entry.metaJson['slipVoucherNumber']?.toString();
    final pumpRef = entry.metaJson['pumpReference']?.toString();
    final method = entry.metaJson['measurementMethod']?.toString();
    final isOpening = entry.metaJson['openingCount'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: _cardDecoration(theme, isDark),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openEntryDetail(entry),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      inflow
                          ? Icons.south_west_rounded
                          : Icons.north_east_rounded,
                      color: accent,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _humanize(entry.entryType),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              '${inflow ? '+' : '-'}${_fmtLitres(entry.displayQuantity)} L',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1.5),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                [
                                  if (entry.entryCode?.isNotEmpty == true)
                                    entry.entryCode!,
                                  if (entry.postingSeq != null)
                                    '#${entry.postingSeq}',
                                  if (timestamp != null && timestamp.isNotEmpty)
                                    AppDateFormatter.formatDateTimeFromIso(
                                      timestamp,
                                    ),
                                ].join(' • '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.6,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (entry.balanceAfterLitres != null)
                              Text(
                                'Bal: ${_fmtLitres(entry.balanceAfterLitres!)} L',
                                style: TextStyle(
                                  fontSize: 10.8,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              if ((entry.reason?.isNotEmpty == true) ||
                  machineLabel != null ||
                  (slipNo != null && slipNo.isNotEmpty) ||
                  (pumpRef != null && pumpRef.isNotEmpty) ||
                  (method != null && method.isNotEmpty) ||
                  isOpening ||
                  entry.evidenceDocumentIds.isNotEmpty ||
                  entry.isReversed) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: [
                    if (entry.isReversed)
                      _miniChip(
                        theme,
                        Icons.undo_rounded,
                        'Reversed',
                        color: AppPalette.danger,
                      ),
                    if (isOpening)
                      _miniChip(
                        theme,
                        Icons.flag_outlined,
                        'Opening Count',
                        color: AppPalette.info,
                      ),
                    if (machineLabel != null)
                      _miniChip(
                        theme,
                        Icons.precision_manufacturing_outlined,
                        machineLabel,
                      ),
                    if (slipNo != null && slipNo.isNotEmpty)
                      _miniChip(
                        theme,
                        Icons.receipt_outlined,
                        'Slip: $slipNo',
                      ),
                    if (pumpRef != null && pumpRef.isNotEmpty)
                      _miniChip(
                        theme,
                        Icons.local_gas_station_outlined,
                        pumpRef,
                      ),
                    if (method != null && method.isNotEmpty)
                      _miniChip(
                        theme,
                        Icons.straighten_rounded,
                        _humanize(method),
                      ),
                    if (entry.evidenceDocumentIds.isNotEmpty)
                      _miniChip(
                        theme,
                        Icons.attach_file_rounded,
                        '${entry.evidenceDocumentIds.length} ${entry.evidenceDocumentIds.length == 1 ? 'file' : 'files'}',
                        color: theme.colorScheme.primary,
                      ),
                    if (entry.reason?.isNotEmpty == true)
                      _miniChip(
                        theme,
                        Icons.notes_rounded,
                        entry.reason!,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniChip(
    ThemeData theme,
    IconData icon,
    String label, {
    Color? color,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    final fg = color ?? theme.colorScheme.onSurfaceVariant;
    final bg = color != null
        ? color.withValues(alpha: 0.11)
        : (isDark
            ? Colors.white.withValues(alpha: 0.06)
            : theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.55));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.2,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryKpi(
    ThemeData theme,
    bool isDark,
    String label,
    String value,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: _cardDecoration(theme, isDark),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.8,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill({
    required ThemeData theme,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: selected
          ? primary.withValues(alpha: isDark ? 0.25 : 0.12)
          : theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? primary
                  : theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.35 : 0.6),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.2,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? primary : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration(ThemeData theme, bool isDark) {
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: theme.colorScheme.outlineVariant
            .withValues(alpha: isDark ? 0.32 : 0.6),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.035),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
}

class _LedgerEntryDetailSheet extends StatelessWidget {
  final MachineryFuelRepository repo;
  final FuelLedgerEntry entry;
  final String? machineLabel;

  const _LedgerEntryDetailSheet({
    required this.repo,
    required this.entry,
    this.machineLabel,
  });

  String _humanize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '-';
    return trimmed
        .toLowerCase()
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  String _fmtLitres(num val) {
    if (val == val.roundToDouble()) return '${val.toInt()}';
    return val.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder(
      future: repo.getLedgerEntry(entry.id),
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final res = snapshot.data;
        if (res == null) {
          return const Text('Unable to load ledger entry details.');
        }
        return res.fold(
          (failure) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              failure.message,
              style: const TextStyle(color: AppPalette.danger),
            ),
          ),
          (detail) {
            final inflow = detail.isInflow;
            final accent = inflow ? AppPalette.success : AppPalette.danger;
            final rows = <(String, String)>[
              if (detail.entryCode?.isNotEmpty == true)
                ('Entry Code', detail.entryCode!),
              ('Entry Type', _humanize(detail.entryType)),
              ('Direction', inflow ? 'Inflow (+)' : 'Outflow (-)'),
              if (detail.quantityInLitres > 0)
                ('Quantity In', '+${_fmtLitres(detail.quantityInLitres)} L'),
              if (detail.quantityOutLitres > 0)
                ('Quantity Out', '-${_fmtLitres(detail.quantityOutLitres)} L'),
              if (detail.balanceBeforeLitres != null)
                (
                  'Balance Before',
                  '${_fmtLitres(detail.balanceBeforeLitres!)} L',
                ),
              if (detail.balanceAfterLitres != null)
                (
                  'Balance After',
                  '${_fmtLitres(detail.balanceAfterLitres!)} L',
                ),
              if (detail.postingSeq != null)
                ('Posting Sequence', '#${detail.postingSeq}'),
              if (detail.ledgerVersion != null)
                ('Ledger Version', 'v${detail.ledgerVersion}'),
              if (detail.occurredAt?.isNotEmpty == true)
                (
                  'Effective At',
                  AppDateFormatter.formatDateTimeFromIso(detail.occurredAt),
                ),
              if (detail.postedAt?.isNotEmpty == true)
                (
                  'Posted At',
                  AppDateFormatter.formatDateTimeFromIso(detail.postedAt),
                ),
              if (machineLabel != null) ('Machine', machineLabel!),
              if (detail.metaJson['pumpReference']?.toString().isNotEmpty ==
                  true)
                ('Pump Reference', detail.metaJson['pumpReference'].toString()),
              if (detail.metaJson['slipVoucherNumber']?.toString().isNotEmpty ==
                  true)
                (
                  'Slip / Voucher No.',
                  detail.metaJson['slipVoucherNumber'].toString(),
                ),
              if (detail.metaJson['measurementMethod']?.toString().isNotEmpty ==
                  true)
                (
                  'Measurement Method',
                  _humanize(detail.metaJson['measurementMethod'].toString()),
                ),
              if (detail.metaJson['openingCount'] == true)
                ('Opening Count', 'Yes'),
              if (detail.evidenceDocumentIds.isNotEmpty)
                (
                  'Evidence Attachments',
                  '${detail.evidenceDocumentIds.length} ${detail.evidenceDocumentIds.length == 1 ? 'file' : 'files'}',
                ),
              if (detail.reason?.isNotEmpty == true)
                ('Reason', detail.reason!),
              if (detail.note?.isNotEmpty == true) ('Note', detail.note!),
              if (detail.actorName?.isNotEmpty == true)
                (
                  'Recorded By',
                  detail.actorCode?.isNotEmpty == true
                      ? '${detail.actorName} (${detail.actorCode})'
                      : detail.actorName!,
                ),
              if (detail.isReversed) ('Status', 'Reversed'),
              if (detail.reversalOfEntryId?.isNotEmpty == true)
                ('Reversal Entry', 'Yes'),
            ];

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        inflow
                            ? Icons.south_west_rounded
                            : Icons.north_east_rounded,
                        color: accent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${inflow ? '+' : '-'}${_fmtLitres(detail.displayQuantity)} L',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                      if (detail.balanceAfterLitres != null)
                        Text(
                          'Bal: ${_fmtLitres(detail.balanceAfterLitres!)} L',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 132,
                          child: Text(
                            r.$1,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            r.$2,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
