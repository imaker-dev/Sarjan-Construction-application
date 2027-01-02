import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/core/widgets/pinned_segment_header_delegate.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_form_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class OperatorRegisterScreen extends StatefulWidget {
  const OperatorRegisterScreen({super.key});

  @override
  State<OperatorRegisterScreen> createState() => _OperatorRegisterScreenState();
}

class _OperatorRegisterScreenState extends State<OperatorRegisterScreen> {
  final _repo = ServiceLocator.instance.get<MachineryOperatorRepository>();
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  bool _loading = true;
  String? _error;
  String? _selectedEligibility;
  bool _managedOnly = false;
  String _selectedKpiFilter = 'TOTAL';
  List<MachineryOperatorRecord> _items = const [];

  // Guard against out-of-order search/filter responses.
  int _requestSeq = 0;

  // Cached unfiltered counts so KPI cards stay steady while filtering.
  int _cachedTotal = 0;
  int _cachedActive = 0;
  int _cachedInactive = 0;
  int _cachedManaged = 0;
  bool _hasCachedCounts = false;

  @override
  void initState() {
    super.initState();
    _loadOperators();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOperators() async {
    final seq = ++_requestSeq;
    final query = _searchController.text.trim();
    final isUnfiltered =
        query.isEmpty && _selectedEligibility == null && !_managedOnly;

    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await _repo.listOperators(
      q: query,
      eligibility: _selectedEligibility,
      workerClass: _managedOnly ? 'MANAGED_WORKER' : null,
      limit: 50,
    );
    if (!mounted || seq != _requestSeq) return;

    res.fold(
      (failure) => setState(() {
        _loading = false;
        _error = failure.message;
      }),
      (page) => setState(() {
        _loading = false;
        _items = page.items;
        if (isUnfiltered || !_hasCachedCounts) {
          _cachedTotal = page.items.length;
          _cachedActive = page.items
              .where((o) => o.eligibility == OperatorEligibilityStatus.active)
              .length;
          _cachedInactive = page.items
              .where((o) => o.eligibility == OperatorEligibilityStatus.inactive)
              .length;
          _cachedManaged = page.items.where((o) => o.managedWorker).length;
          if (isUnfiltered) _hasCachedCounts = true;
        }
      }),
    );
  }

  void _onSearchChanged(String val) {
    _searchDebounce?.cancel();
    if (val.trim().isEmpty) {
      _loadOperators();
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _loadOperators();
    });
  }

  void _applyKpiFilter(String key) {
    if (_selectedKpiFilter == key) return;
    setState(() {
      _selectedKpiFilter = key;
      if (key == 'TOTAL') {
        _selectedEligibility = null;
        _managedOnly = false;
      } else if (key == 'ACTIVE') {
        _selectedEligibility = 'ACTIVE';
        _managedOnly = false;
      } else if (key == 'INACTIVE') {
        _selectedEligibility = 'INACTIVE';
        _managedOnly = false;
      } else if (key == 'MANAGED') {
        _selectedEligibility = null;
        _managedOnly = true;
      }
    });
    _loadOperators();
  }

  void _syncKpiFromChips() {
    if (_selectedEligibility == 'ACTIVE' && !_managedOnly) {
      _selectedKpiFilter = 'ACTIVE';
    } else if (_selectedEligibility == 'INACTIVE' && !_managedOnly) {
      _selectedKpiFilter = 'INACTIVE';
    } else if (_selectedEligibility == null && _managedOnly) {
      _selectedKpiFilter = 'MANAGED';
    } else if (_selectedEligibility == null && !_managedOnly) {
      _selectedKpiFilter = 'TOTAL';
    } else {
      _selectedKpiFilter = '';
    }
  }

  Future<void> _openCreateOperator() async {
    final created = await Navigator.push<MachineryOperatorRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => const MachineryOperatorFormScreen(),
      ),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Operator ${created.displayName} registered'),
          backgroundColor: AppPalette.success,
        ),
      );
      await _loadOperators();
    }
  }

  String _humanize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  String _formatDate(String raw) {
    final datePart = raw.split('T').first;
    final parsed = DateTime.tryParse(datePart);
    if (parsed == null) return datePart;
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
    final day = parsed.day.toString().padLeft(2, '0');
    return '$day ${months[parsed.month - 1]} ${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              // Solid themed header
              Container(
                color: primary,
                padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Machinery Operators',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Eligibility, assignments & compliance',
                            style: TextStyle(
                              fontSize: 11.5,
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
                        onTap: _loading ? null : _loadOperators,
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
                  onRefresh: _loadOperators,
                  child: CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      // Curved primary backdrop + 4 tappable KPI cards
                      SliverToBoxAdapter(
                        child: Stack(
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
                              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                              child: Row(
                                children: [
                                  _buildKpiCard(
                                    theme: theme,
                                    isDark: isDark,
                                    label: 'Total',
                                    count: _cachedTotal,
                                    color: primary,
                                    icon: Icons.badge_outlined,
                                    isSelected: _selectedKpiFilter == 'TOTAL',
                                    onTap: () => _applyKpiFilter('TOTAL'),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildKpiCard(
                                    theme: theme,
                                    isDark: isDark,
                                    label: 'Active',
                                    count: _cachedActive,
                                    color: AppPalette.success,
                                    icon: Icons.verified_user_outlined,
                                    isSelected: _selectedKpiFilter == 'ACTIVE',
                                    onTap: () => _applyKpiFilter('ACTIVE'),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildKpiCard(
                                    theme: theme,
                                    isDark: isDark,
                                    label: 'Inactive',
                                    count: _cachedInactive,
                                    color: AppPalette.danger,
                                    icon: Icons.block_rounded,
                                    isSelected:
                                        _selectedKpiFilter == 'INACTIVE',
                                    onTap: () => _applyKpiFilter('INACTIVE'),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildKpiCard(
                                    theme: theme,
                                    isDark: isDark,
                                    label: 'Managed',
                                    count: _cachedManaged,
                                    color: AppPalette.info,
                                    icon: Icons.groups_outlined,
                                    isSelected: _selectedKpiFilter == 'MANAGED',
                                    onTap: () => _applyKpiFilter('MANAGED'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Sticky pinned search bar
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: PinnedSegmentHeaderDelegate(
                          height: 58,
                          backgroundColor: theme.scaffoldBackgroundColor,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isDark
                                    ? theme.cardColor
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: isDark ? 0.35 : 0.6),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isDark ? 0.2 : 0.04,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: TextField(
                                controller: _searchController,
                                textInputAction: TextInputAction.search,
                                onChanged: _onSearchChanged,
                                onSubmitted: (_) => _loadOperators(),
                                style: const TextStyle(fontSize: 13.5),
                                decoration: InputDecoration(
                                  hintText:
                                      'Search operator by name or code...',
                                  hintStyle: TextStyle(
                                    fontSize: 13,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    size: 20,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  suffixIcon: ValueListenableBuilder<
                                      TextEditingValue>(
                                    valueListenable: _searchController,
                                    builder: (_, value, __) {
                                      if (value.text.isEmpty) {
                                        return const SizedBox.shrink();
                                      }
                                      return IconButton(
                                        icon: const Icon(
                                          Icons.clear_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          _searchDebounce?.cancel();
                                          _searchController.clear();
                                          _loadOperators();
                                        },
                                      );
                                    },
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Compact horizontal filter pills
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 40,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
                            children: [
                              for (final entry in const [
                                (null, 'All'),
                                ('ACTIVE', 'Active'),
                                ('INACTIVE', 'Inactive'),
                              ])
                                _buildFilterPill(
                                  theme: theme,
                                  isDark: isDark,
                                  label: entry.$2,
                                  selected: _selectedEligibility == entry.$1 &&
                                      (entry.$1 != null || !_managedOnly),
                                  onTap: () {
                                    setState(() {
                                      _selectedEligibility = entry.$1;
                                      if (entry.$1 == null) {
                                        _managedOnly = false;
                                      }
                                      _syncKpiFromChips();
                                    });
                                    _loadOperators();
                                  },
                                ),
                              _buildFilterPill(
                                theme: theme,
                                isDark: isDark,
                                label: 'Managed Only',
                                selected: _managedOnly,
                                onTap: () {
                                  setState(() {
                                    _managedOnly = !_managedOnly;
                                    _syncKpiFromChips();
                                  });
                                  _loadOperators();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Content list
                      if (_loading && _items.isEmpty)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(14),
                            child: AppShimmerList(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: 6,
                              showAvatar: true,
                              lines: 2,
                            ),
                          ),
                        )
                      else if (_items.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: CommonEmptyState(
                                icon: Icons.badge_outlined,
                                title: 'No Operators Found',
                                message: _error ??
                                    'Tap + Add operator to register a machinery operator.',
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            14,
                            6,
                            14,
                            keyboardOpen ? 24 : 96,
                          ),
                          sliver: SliverList.separated(
                            itemCount: _items.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, idx) => _buildOperatorCard(
                              theme: theme,
                              isDark: isDark,
                              primary: primary,
                              op: _items[idx],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Full-width floating bottom action button (hidden when keyboard open)
          if (!keyboardOpen)
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: SafeArea(
                top: false,
                child: Material(
                  color: primary,
                  borderRadius: BorderRadius.circular(14),
                  elevation: 4,
                  shadowColor: primary.withValues(alpha: 0.35),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _openCreateOperator,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_add_alt_1_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Add operator',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required ThemeData theme,
    required bool isDark,
    required String label,
    required int count,
    required Color color,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final bgColor = isSelected
        ? Color.alphaBlend(
            color.withValues(alpha: isDark ? 0.24 : 0.12),
            theme.cardColor,
          )
        : theme.cardColor;
    return Expanded(
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? color
                    : theme.colorScheme.outlineVariant
                        .withValues(alpha: isDark ? 0.3 : 0.55),
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isSelected ? color : Colors.black).withValues(
                    alpha: isSelected ? 0.14 : (isDark ? 0.18 : 0.05),
                  ),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isSelected ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 14, color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? color : theme.colorScheme.onSurface,
                    height: 1.0,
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
                    color: isSelected
                        ? color
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill({
    required ThemeData theme,
    required bool isDark,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final primary = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected
            ? primary.withValues(alpha: isDark ? 0.24 : 0.12)
            : theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? primary
                    : theme.colorScheme.outlineVariant
                        .withValues(alpha: isDark ? 0.35 : 0.65),
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.8,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOperatorCard({
    required ThemeData theme,
    required bool isDark,
    required Color primary,
    required MachineryOperatorRecord op,
  }) {
    final isActive = op.eligibility == OperatorEligibilityStatus.active;
    final statusColor = isActive ? AppPalette.success : AppPalette.danger;
    final engagement = op.currentEngagement;
    final qualStatus = op.qualificationStatus?.trim();
    final isQualified = qualStatus?.toUpperCase() == 'QUALIFIED';
    final pendingCount = op.pendingCount ?? 0;
    final siteLabel = engagement?.siteName?.trim().isNotEmpty == true
        ? engagement!.siteName!.trim()
        : engagement?.siteCode?.trim();

    return Material(
      key: ValueKey(op.employeeId),
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => MachineryOperatorDetailScreen(
                employeeId: op.employeeId,
                initialOperator: op,
              ),
            ),
          );
          if (mounted) await _loadOperators();
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outlineVariant
                  .withValues(alpha: isDark ? 0.32 : 0.6),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MachineryImageThumbnail(
                    key: ValueKey('op_img_${op.employeeId}'),
                    imagePath: op.profilePhotoUrl ?? '',
                    width: 54,
                    height: 54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                op.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                op.eligibility.label.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9.8,
                                  fontWeight: FontWeight.w800,
                                  color: statusColor,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        if (op.employeeCode != null || op.designation != null)
                          Text(
                            [
                              if (op.employeeCode != null &&
                                  op.employeeCode!.isNotEmpty)
                                op.employeeCode!,
                              if (op.designation != null &&
                                  op.designation!.isNotEmpty)
                                op.designation!,
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        if (op.experienceStartDate != null &&
                            op.experienceStartDate!.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(
                                Icons.workspace_premium_outlined,
                                size: 13,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Exp. since ${_formatDate(op.experienceStartDate!)}',
                                style: TextStyle(
                                  fontSize: 11.2,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Wrap(
                spacing: 6,
                runSpacing: 5,
                children: [
                  if (qualStatus != null && qualStatus.isNotEmpty)
                    _metaChip(
                      theme: theme,
                      icon: isQualified
                          ? Icons.verified_rounded
                          : Icons.pending_outlined,
                      label: _humanize(qualStatus),
                      color: isQualified
                          ? AppPalette.success
                          : AppPalette.warning,
                    ),
                  if (pendingCount > 0)
                    _metaChip(
                      theme: theme,
                      icon: Icons.warning_amber_rounded,
                      label: '$pendingCount pending',
                      color: AppPalette.warning,
                    ),
                  _metaChip(
                    theme: theme,
                    icon: op.managedWorker
                        ? Icons.groups_outlined
                        : Icons.person_outline_rounded,
                    label: op.managedWorker ? 'Managed' : 'Standard',
                    color: op.managedWorker ? AppPalette.info : primary,
                  ),
                  if (op.sourceKind != null && op.sourceKind!.isNotEmpty)
                    _metaChip(
                      theme: theme,
                      icon: Icons.handshake_outlined,
                      label: OperatorSourceKind.fromApi(op.sourceKind).label,
                      color: Colors.teal,
                    ),
                  if (engagement?.contractorCode != null &&
                      engagement!.contractorCode!.isNotEmpty)
                    _metaChip(
                      theme: theme,
                      icon: Icons.apartment_rounded,
                      label: engagement.contractorCode!,
                      color: primary,
                    ),
                  if (op.suspendedSiteIds.isNotEmpty)
                    _metaChip(
                      theme: theme,
                      icon: Icons.block_rounded,
                      label: 'Suspended (${op.suspendedSiteIds.length})',
                      color: Colors.deepOrange,
                    ),
                ],
              ),
              const SizedBox(height: 9),
              Divider(
                height: 1,
                color: theme.colorScheme.outlineVariant
                    .withValues(alpha: isDark ? 0.25 : 0.45),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    siteLabel != null && siteLabel.isNotEmpty
                        ? Icons.location_on_outlined
                        : Icons.badge_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      siteLabel != null && siteLabel.isNotEmpty
                          ? siteLabel
                          : (op.workerClass != null &&
                                  op.workerClass!.isNotEmpty
                              ? _humanize(op.workerClass!)
                              : 'No active site assignment'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: isDark ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: primary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 12,
                          color: primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaChip({
    required ThemeData theme,
    required IconData icon,
    required String label,
    Color? color,
  }) {
    final fg = color ?? theme.colorScheme.onSurfaceVariant;
    final bg = (color ?? theme.colorScheme.primary).withValues(alpha: 0.09);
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
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
