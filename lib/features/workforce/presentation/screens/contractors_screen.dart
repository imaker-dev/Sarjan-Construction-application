import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/pinned_segment_header_delegate.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/contractor_details_screen.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/create_contractor_screen.dart';

class ContractorsScreen extends StatefulWidget {
  const ContractorsScreen({super.key});

  @override
  State<ContractorsScreen> createState() => _ContractorsScreenState();
}

class _ContractorsScreenState extends State<ContractorsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _onlyIncomplete = false;
  String _statusFilter = 'All';
  String _typeFilter = 'All';
  String _sortBy = 'name_asc';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _load({int page = 1, bool loadMore = false}) {
    context.read<WorkforceBloc>().add(
          LoadContractorsApiEvent(
            status: _statusFilter,
            type: _typeFilter,
            q: _searchCtrl.text.trim(),
            onlyIncomplete: _onlyIncomplete ? true : null,
            page: page,
            loadMore: loadMore,
            sortBy: _sortBy,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    final access = context.select((AuthBloc b) => b.state.access);
    final canManage = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourContractorManage);

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: canManage
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: primary.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const CreateContractorScreen(),
                      ),
                    );
                    if (mounted) _load();
                  },
                  icon: const Icon(Icons.add_rounded, size: 22),
                  label: const Text('Add contractor'),
                ),
              ),
            )
          : null,
      body: Column(
        children: [
          Container(height: topPad, color: primary),
          Expanded(
            child: BlocBuilder<WorkforceBloc, WorkforceState>(
              builder: (context, state) {
                final totalCount = state.contractors.length;
                final activeCount = state.contractors
                    .where((c) => c.status.toUpperCase() == 'ACTIVE')
                    .length;
                final inactiveCount = (totalCount - activeCount)
                    .clamp(0, totalCount);
                final pendingCount = state.contractors
                    .where((c) => (c.onboardingPendingCount ?? 0) > 0)
                    .length;

                return RefreshIndicator(
                  onRefresh: () async => _load(),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.pixels >=
                              notification.metrics.maxScrollExtent - 180 &&
                          state.contractorHasNextPage &&
                          !state.isLoadingMoreContractors) {
                        _load(
                          page: state.contractorPage + 1,
                          loadMore: true,
                        );
                      }
                      return false;
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        // Scrollable primary header bar
                        SliverToBoxAdapter(
                          child: Container(
                            width: double.infinity,
                            color: primary,
                            padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                            child: Row(
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () =>
                                      Navigator.of(context).maybePop(),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: Colors.black
                                          .withValues(alpha: 0.16),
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
                                const Expanded(
                                  child: Text(
                                    'Contractors',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Sort',
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  initialValue: _sortBy,
                                  onSelected: (val) {
                                    setState(() => _sortBy = val);
                                    _load();
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'name_asc',
                                      child: Text('Sort: Name (A–Z)'),
                                    ),
                                    PopupMenuItem(
                                      value: 'name_desc',
                                      child: Text('Sort: Name (Z–A)'),
                                    ),
                                    PopupMenuItem(
                                      value: 'pending_desc',
                                      child: Text('Sort: Most Pending'),
                                    ),
                                  ],
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: Colors.black
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.sort_rounded,
                                      color: Colors.white,
                                      size: 19,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Curved primary backdrop straddling behind 4 KPI cards
                        SliverToBoxAdapter(
                          child: Stack(
                            children: [
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                height: 32,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(20),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 2, 14, 0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _ContractorKpiCard(
                                        icon: Icons.business_outlined,
                                        count: '$totalCount',
                                        label: 'Total',
                                        color: primary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _ContractorKpiCard(
                                        icon: Icons.check_rounded,
                                        count: '$activeCount',
                                        label: 'Active',
                                        color: AppPalette.success,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _ContractorKpiCard(
                                        icon: Icons.pause_circle_outline,
                                        count: '$inactiveCount',
                                        label: 'Inactive',
                                        color: AppPalette.danger,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _ContractorKpiCard(
                                        icon: Icons.pending_actions_outlined,
                                        count: '$pendingCount',
                                        label: 'Pending',
                                        color: AppPalette.warning,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SliverToBoxAdapter(child: SizedBox(height: 4)),

                        // Sticky rounded search bar
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: PinnedSegmentHeaderDelegate(
                            height: 54,
                            backgroundColor: theme.scaffoldBackgroundColor,
                            child: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(14, 6, 14, 6),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: theme.cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: theme.colorScheme.outlineVariant
                                        .withValues(alpha: isDark ? 0.45 : 0.6),
                                  ),
                                ),
                                child: TextField(
                                  controller: _searchCtrl,
                                  onChanged: (_) => _load(),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Search code, name, GST or contact',
                                    hintStyle: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.5),
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      size: 18,
                                    ),
                                    suffixIcon: _searchCtrl.text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(
                                              Icons.clear_rounded,
                                              size: 16,
                                            ),
                                            onPressed: () {
                                              _searchCtrl.clear();
                                              _load();
                                            },
                                          )
                                        : null,
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Horizontal pill filter chips
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
                            child: SizedBox(
                              height: 30,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  _pillChip(
                                    theme,
                                    isDark,
                                    label: 'Incomplete',
                                    selected: _onlyIncomplete,
                                    onTap: () {
                                      setState(
                                        () =>
                                            _onlyIncomplete = !_onlyIncomplete,
                                      );
                                      _load();
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  ...['All', 'ACTIVE', 'INACTIVE'].map((s) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: _pillChip(
                                        theme,
                                        isDark,
                                        label: s == 'All'
                                            ? 'All status'
                                            : _humanize(s),
                                        selected: _statusFilter == s,
                                        onTap: () {
                                          setState(() => _statusFilter = s);
                                          _load();
                                        },
                                      ),
                                    );
                                  }),
                                  ...['All', 'CONTRACTOR', 'SUBCONTRACTOR']
                                      .map((t) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: _pillChip(
                                        theme,
                                        isDark,
                                        label: t == 'All'
                                            ? 'All types'
                                            : _humanize(t),
                                        selected: _typeFilter == t,
                                        onTap: () {
                                          setState(() => _typeFilter = t);
                                          _load();
                                        },
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                        ),

                        if (state.isLoadingContractorDetail &&
                            state.contractors.isEmpty)
                          const SliverToBoxAdapter(
                            child: AppShimmerList(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: 6,
                              showAvatar: true,
                              lines: 2,
                            ),
                          )
                        else if (state.contractors.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Text(
                                  'No contractors found.',
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            sliver: SliverList.builder(
                              itemCount: state.contractors.length +
                                  (state.isLoadingMoreContractors ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == state.contractors.length) {
                                  return const Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                      ),
                                    ),
                                  );
                                }
                                final c = state.contractors[index];
                                final pending = c.onboardingPendingCount ?? 0;
                                final isActive =
                                    c.status.toUpperCase() == 'ACTIVE';
                                final statusColor = isActive
                                    ? AppPalette.success
                                    : AppPalette.danger;
                                final initials = _initials(c.name);
                                final contactParts = [
                                  if (c.contactName != null &&
                                      c.contactName!.trim().isNotEmpty)
                                    c.contactName!.trim(),
                                  if (c.contactPhone != null &&
                                      c.contactPhone!.trim().isNotEmpty)
                                    c.contactPhone!.trim(),
                                ].join(' • ');
                                final locationText = [
                                  if (c.city != null &&
                                      c.city!.trim().isNotEmpty)
                                    _humanize(c.city!),
                                  if (c.state != null &&
                                      c.state!.trim().isNotEmpty)
                                    c.state!.trim(),
                                ].join(', ');
                                final tradesText = c.tradeCategories
                                    .take(3)
                                    .map(_humanize)
                                    .join(', ');
                                final extraTrades =
                                    c.tradeCategories.length > 3
                                        ? ' +${c.tradeCategories.length - 3}'
                                        : '';

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: theme.cardColor,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: theme.colorScheme.outlineVariant
                                          .withValues(
                                        alpha: isDark ? 0.38 : 0.45,
                                      ),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: isDark ? 0.18 : 0.038,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                ContractorDetailsScreen(
                                              contractor: c,
                                            ),
                                          ),
                                        );
                                        if (mounted) _load();
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          11,
                                          10,
                                          11,
                                          10,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  width: 40,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: primary.withValues(
                                                      alpha: isDark
                                                          ? 0.22
                                                          : 0.11,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    initials,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: primary,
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
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              c.name,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color: theme
                                                                    .colorScheme
                                                                    .onSurface,
                                                              ),
                                                            ),
                                                          ),
                                                          if (pending > 0) ...[
                                                            const SizedBox(
                                                              width: 5,
                                                            ),
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal: 7,
                                                                vertical: 2,
                                                              ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: AppPalette
                                                                    .warning
                                                                    .withValues(
                                                                  alpha: isDark
                                                                      ? 0.24
                                                                      : 0.14,
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                  20,
                                                                ),
                                                              ),
                                                              child: Text(
                                                                '$pending pending',
                                                                style:
                                                                    const TextStyle(
                                                                  fontSize: 9.5,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color:
                                                                      AppPalette
                                                                          .warning,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                          const SizedBox(
                                                            width: 5,
                                                          ),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              horizontal: 7,
                                                              vertical: 2,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: statusColor
                                                                  .withValues(
                                                                alpha: isDark
                                                                    ? 0.24
                                                                    : 0.13,
                                                              ),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                20,
                                                              ),
                                                            ),
                                                            child: Text(
                                                              _humanize(
                                                                c.status,
                                                              ),
                                                              style: TextStyle(
                                                                fontSize: 9.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color:
                                                                    statusColor,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 1.5),
                                                      Text(
                                                        [
                                                          c.code,
                                                          _humanize(c.type),
                                                          if (contactParts
                                                              .isNotEmpty)
                                                            contactParts,
                                                        ].join(' • '),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          color: theme
                                                              .colorScheme
                                                              .onSurfaceVariant,
                                                        ),
                                                      ),
                                                      if (locationText
                                                              .isNotEmpty ||
                                                          tradesText
                                                              .isNotEmpty) ...[
                                                        const SizedBox(
                                                          height: 1,
                                                        ),
                                                        Text(
                                                          [
                                                            if (locationText
                                                                .isNotEmpty)
                                                              locationText,
                                                            if (tradesText
                                                                .isNotEmpty)
                                                              '$tradesText$extraTrades',
                                                          ].join(' • '),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontSize: 10.5,
                                                            color: theme
                                                                .colorScheme
                                                                .onSurfaceVariant,
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 7),
                                            Row(
                                              children: [
                                                _miniStatPill(
                                                  isDark,
                                                  '${c.activeWorkersCount} Workers',
                                                  primary,
                                                ),
                                                const SizedBox(width: 5),
                                                _miniStatPill(
                                                  isDark,
                                                  '${c.presentTodayCount} Present',
                                                  AppPalette.success,
                                                ),
                                                const SizedBox(width: 5),
                                                _miniStatPill(
                                                  isDark,
                                                  '${c.absentTodayCount} Absent',
                                                  c.absentTodayCount > 0
                                                      ? AppPalette.danger
                                                      : theme.colorScheme
                                                          .onSurfaceVariant,
                                                ),
                                                const Spacer(),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: primary.withValues(
                                                      alpha: isDark
                                                          ? 0.22
                                                          : 0.11,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      20,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'View →',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: primary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        const SliverToBoxAdapter(child: SizedBox(height: 92)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStatPill(bool isDark, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.11),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _pillChip(
    ThemeData theme,
    bool isDark, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant
                    .withValues(alpha: isDark ? 0.45 : 0.65),
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check_rounded, size: 13.5, color: Colors.white),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? Colors.white : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _humanize(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return cleaned;
    return cleaned
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'CT';
    if (parts.length == 1) return parts.first.substring(0, parts.first.length.clamp(0, 2)).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

class _ContractorKpiCard extends StatelessWidget {
  final IconData icon;
  final String count;
  final String label;
  final Color color;

  const _ContractorKpiCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.45 : 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.045),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.24 : 0.12),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, size: 13.5, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            count,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
