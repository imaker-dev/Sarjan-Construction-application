import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/core/widgets/operation_gate.dart';
import 'package:sarjan_construction/core/widgets/pinned_segment_header_delegate.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_bloc.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_event.dart';
import 'package:sarjan_construction/features/machinery/presentation/bloc/machinery_fleet_state.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/add_machinery_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_details_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_qr_scanner_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class MachineryRegisterScreen extends StatefulWidget {
  const MachineryRegisterScreen({super.key});

  @override
  State<MachineryRegisterScreen> createState() =>
      _MachineryRegisterScreenState();
}

class _MachineryRegisterScreenState extends State<MachineryRegisterScreen> {
  late final MachineryFleetBloc _bloc;
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _searchQuery = '';
  String _selectedKpiFilter = 'TOTAL';

  // Cached unfiltered counts so KPI strip remains stable while filtering.
  int _cachedTotal = 0;
  int _cachedRegistered = 0;
  int _cachedDraft = 0;
  int _cachedInReview = 0;
  bool _hasCachedCounts = false;

  @override
  void initState() {
    super.initState();
    _bloc = MachineryFleetBloc(
      repository: ServiceLocator.instance.get<MachineryOnboardingRepository>(),
    )..add(const LoadMachineryFleetRequested());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _bloc.close();
    super.dispose();
  }

  void _reload(MachineryFleetState state) {
    _bloc.add(
      LoadMachineryFleetRequested(
        siteId: state.selectedSiteId,
        status: state.selectedStatus,
        ownershipType: state.selectedOwnershipType,
        q: _searchQuery.isEmpty ? null : _searchQuery,
      ),
    );
  }

  void _onSearchChanged(MachineryFleetState state, String val) {
    final trimmed = val.trim();
    _searchQuery = trimmed;
    _searchDebounce?.cancel();
    if (trimmed.isEmpty) {
      _bloc.add(
        LoadMachineryFleetRequested(
          siteId: state.selectedSiteId,
          status: state.selectedStatus,
          ownershipType: state.selectedOwnershipType,
        ),
      );
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _bloc.add(
        LoadMachineryFleetRequested(
          siteId: state.selectedSiteId,
          status: state.selectedStatus,
          ownershipType: state.selectedOwnershipType,
          q: trimmed,
        ),
      );
    });
  }

  Color _statusColor(MachineStatus status) {
    switch (status) {
      case MachineStatus.registered:
        return AppPalette.success;
      case MachineStatus.submitted:
      case MachineStatus.underReview:
        return AppPalette.info;
      case MachineStatus.returned:
        return AppPalette.warning;
      case MachineStatus.cancelled:
        return AppPalette.danger;
      case MachineStatus.draft:
        return Colors.blueGrey;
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

  Widget _headerIconBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: Colors.white, size: 19),
        ),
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

  Widget _metaChip({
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
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 3.5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final topPad = MediaQuery.paddingOf(context).top;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return BlocProvider.value(
      value: _bloc,
      child: BlocBuilder<MachineryFleetBloc, MachineryFleetState>(
        builder: (context, state) {
          final isUnfiltered = state.selectedStatus == null &&
              state.selectedOwnershipType == null &&
              _searchQuery.isEmpty;
          if (!state.isLoading && isUnfiltered) {
            _cachedTotal = state.machines.length;
            _cachedRegistered = state.machines
                .where((m) => m.status == MachineStatus.registered)
                .length;
            _cachedDraft = state.machines
                .where((m) => m.status == MachineStatus.draft)
                .length;
            _cachedInReview = state.machines
                .where(
                  (m) =>
                      m.status == MachineStatus.submitted ||
                      m.status == MachineStatus.underReview ||
                      m.status == MachineStatus.returned,
                )
                .length;
            _hasCachedCounts = true;
          }

          final totalCount =
              _hasCachedCounts ? _cachedTotal : state.machines.length;
          final registeredCount = _hasCachedCounts
              ? _cachedRegistered
              : state.machines
                  .where((m) => m.status == MachineStatus.registered)
                  .length;
          final draftCount = _hasCachedCounts
              ? _cachedDraft
              : state.machines
                  .where((m) => m.status == MachineStatus.draft)
                  .length;
          final inReviewCount = _hasCachedCounts
              ? _cachedInReview
              : state.machines
                  .where(
                    (m) =>
                        m.status == MachineStatus.submitted ||
                        m.status == MachineStatus.underReview ||
                        m.status == MachineStatus.returned,
                  )
                  .length;

          final filtered = state.machines.where((m) {
            if (_selectedKpiFilter == 'REGISTERED' &&
                m.status != MachineStatus.registered) {
              return false;
            }
            if (_selectedKpiFilter == 'DRAFT' &&
                m.status != MachineStatus.draft) {
              return false;
            }
            if (_selectedKpiFilter == 'REVIEW' &&
                m.status != MachineStatus.submitted &&
                m.status != MachineStatus.underReview &&
                m.status != MachineStatus.returned) {
              return false;
            }
            if (_searchQuery.isEmpty) return true;
            final q = _searchQuery.toLowerCase();
            return m.name.toLowerCase().contains(q) ||
                m.code.toLowerCase().contains(q) ||
                m.manufacturer.toLowerCase().contains(q) ||
                m.model.toLowerCase().contains(q) ||
                m.serialNumber.toLowerCase().contains(q) ||
                (m.categoryName ?? '').toLowerCase().contains(q);
          }).toList();

          return Scaffold(
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
            floatingActionButton: keyboardOpen
                ? null
                : OperationGate(
                    operation: OperationKeys.machineryAssetRegister,
                    permission: PermissionKeys.machineryMachineCreate,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: primary.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AddMachineryScreen(),
                              ),
                            );
                            if (mounted) _reload(state);
                          },
                          icon: const Icon(Icons.add_rounded, size: 21),
                          label: const Text('Add machine'),
                        ),
                      ),
                    ),
                  ),
            body: Column(
              children: [
                Container(height: topPad, color: primary),
                Expanded(
                  child: RefreshIndicator(
                    color: primary,
                    onRefresh: () async {
                      _reload(state);
                      await _bloc.stream
                          .firstWhere((s) => !s.isLoading)
                          .timeout(
                            const Duration(seconds: 12),
                            onTimeout: () => _bloc.state,
                          );
                    },
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification is ScrollUpdateNotification &&
                            notification.metrics.axis == Axis.vertical &&
                            (notification.scrollDelta ?? 0) > 0 &&
                            notification.metrics.maxScrollExtent > 0 &&
                            notification.metrics.pixels >=
                                notification.metrics.maxScrollExtent - 160 &&
                            state.nextCursor != null &&
                            state.nextCursor!.isNotEmpty &&
                            !state.isLoadingMore &&
                            !state.isLoading) {
                          _bloc.add(const LoadMoreMachineryFleetRequested());
                        }
                        return false;
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          // Themed header
                          SliverToBoxAdapter(
                            child: Container(
                              width: double.infinity,
                              color: primary,
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Machinery Fleet',
                                          style: TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            height: 1.15,
                                          ),
                                        ),
                                        Text(
                                          'Site Equipment & Onboarding',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  OperationGate(
                                    operation: OperationKeys.machineryQrScan,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: _headerIconBtn(
                                        icon: Icons.qr_code_scanner_rounded,
                                        tooltip: 'Scan Machine QR',
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  const MachineQrScannerScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  _headerIconBtn(
                                    icon: Icons.refresh_rounded,
                                    tooltip: 'Refresh',
                                    onTap: () => _reload(state),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Curved backdrop + 4 tappable KPI cards
                          SliverToBoxAdapter(
                            child: Stack(
                              children: [
                                Container(
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(22),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 2, 12, 0),
                                  child: Row(
                                    children: [
                                      _buildKpiCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Total',
                                        count: totalCount,
                                        color: primary,
                                        icon: Icons
                                            .precision_manufacturing_rounded,
                                        isSelected:
                                            _selectedKpiFilter == 'TOTAL',
                                        onTap: () => setState(
                                          () => _selectedKpiFilter = 'TOTAL',
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      _buildKpiCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Registered',
                                        count: registeredCount,
                                        color: AppPalette.success,
                                        icon: Icons.verified_rounded,
                                        isSelected:
                                            _selectedKpiFilter == 'REGISTERED',
                                        onTap: () => setState(
                                          () => _selectedKpiFilter =
                                              _selectedKpiFilter == 'REGISTERED'
                                                  ? 'TOTAL'
                                                  : 'REGISTERED',
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      _buildKpiCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Draft',
                                        count: draftCount,
                                        color: Colors.blueGrey,
                                        icon: Icons.edit_note_rounded,
                                        isSelected:
                                            _selectedKpiFilter == 'DRAFT',
                                        onTap: () => setState(
                                          () => _selectedKpiFilter =
                                              _selectedKpiFilter == 'DRAFT'
                                                  ? 'TOTAL'
                                                  : 'DRAFT',
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      _buildKpiCard(
                                        theme: theme,
                                        isDark: isDark,
                                        label: 'Review',
                                        count: inReviewCount,
                                        color: AppPalette.warning,
                                        icon: Icons.hourglass_top_rounded,
                                        isSelected:
                                            _selectedKpiFilter == 'REVIEW',
                                        onTap: () => setState(
                                          () => _selectedKpiFilter =
                                              _selectedKpiFilter == 'REVIEW'
                                                  ? 'TOTAL'
                                                  : 'REVIEW',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Sticky search bar
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: PinnedSegmentHeaderDelegate(
                              height: 64,
                              backgroundColor: theme.scaffoldBackgroundColor,
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 10, 14, 6),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: theme.cardColor,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: theme.colorScheme.outlineVariant
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                  child: ValueListenableBuilder<
                                      TextEditingValue>(
                                    valueListenable: _searchController,
                                    builder: (context, value, _) {
                                      return TextField(
                                        controller: _searchController,
                                        textInputAction: TextInputAction.search,
                                        onChanged: (val) =>
                                            _onSearchChanged(state, val),
                                        onSubmitted: (val) {
                                          _searchDebounce?.cancel();
                                          final trimmed = val.trim();
                                          if (trimmed.isNotEmpty) {
                                            _bloc.add(
                                              SearchMachinesLookupRequested(
                                                q: trimmed,
                                              ),
                                            );
                                          } else {
                                            _reload(state);
                                          }
                                        },
                                        decoration: InputDecoration(
                                          hintText:
                                              'Search name, code (MCH-00001), model...',
                                          hintStyle: TextStyle(
                                            fontSize: 12.5,
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.5),
                                          ),
                                          prefixIcon: const Icon(
                                            Icons.search_rounded,
                                            size: 20,
                                          ),
                                          suffixIcon: value.text.isNotEmpty
                                              ? IconButton(
                                                  icon: const Icon(
                                                    Icons.clear_rounded,
                                                    size: 18,
                                                  ),
                                                  onPressed: () {
                                                    _searchDebounce?.cancel();
                                                    _searchController.clear();
                                                    setState(
                                                      () => _searchQuery = '',
                                                    );
                                                    _reload(state);
                                                  },
                                                )
                                              : null,
                                          border: InputBorder.none,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Filter chips
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: 36,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                children: [
                                  if (state.sites.isNotEmpty) ...[
                                    _buildSiteDropdown(context, state),
                                    const SizedBox(width: 7),
                                  ],
                                  ...MachineOwnershipType.values
                                      .map((ownership) {
                                    final selected =
                                        state.selectedOwnershipType ==
                                            ownership.apiValue;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 7),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(18),
                                        onTap: () {
                                          _bloc.add(
                                            LoadMachineryFleetRequested(
                                              siteId: state.selectedSiteId,
                                              status: state.selectedStatus,
                                              ownershipType: selected
                                                  ? null
                                                  : ownership.apiValue,
                                              q: _searchQuery.isEmpty
                                                  ? null
                                                  : _searchQuery,
                                            ),
                                          );
                                        },
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 160),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          decoration: BoxDecoration(
                                            color: selected
                                                ? primary
                                                : theme.cardColor,
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            border: Border.all(
                                              color: selected
                                                  ? primary
                                                  : theme
                                                      .colorScheme.outlineVariant
                                                      .withValues(alpha: 0.65),
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            ownership.label,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: selected
                                                  ? FontWeight.w700
                                                  : FontWeight.w600,
                                              color: selected
                                                  ? Colors.white
                                                  : theme.colorScheme.onSurface,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                  if (state.selectedSiteId != null ||
                                      state.selectedStatus != null ||
                                      state.selectedOwnershipType != null ||
                                      _selectedKpiFilter != 'TOTAL' ||
                                      _searchQuery.isNotEmpty)
                                    TextButton(
                                      onPressed: () {
                                        _searchDebounce?.cancel();
                                        _searchController.clear();
                                        setState(() {
                                          _searchQuery = '';
                                          _selectedKpiFilter = 'TOTAL';
                                        });
                                        _bloc.add(
                                          const LoadMachineryFleetRequested(),
                                        );
                                      },
                                      child: const Text(
                                        'Reset',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 10)),
                          // Content
                          if (state.isLoading && filtered.isEmpty)
                            const SliverToBoxAdapter(
                              child: AppShimmerList(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: 6,
                                showAvatar: true,
                                lines: 2,
                              ),
                            )
                          else if (state.errorMessage != null &&
                              filtered.isEmpty)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: CommonEmptyState(
                                icon: Icons.error_outline_rounded,
                                title: 'Unable to Load Fleet',
                                message: state.errorMessage!,
                              ),
                            )
                          else if (filtered.isEmpty)
                            const SliverFillRemaining(
                              hasScrollBody: false,
                              child: CommonEmptyState(
                                icon: Icons.precision_manufacturing_outlined,
                                title: 'No Machines Found',
                                message:
                                    'No machines match your current site or status filter.',
                              ),
                            )
                          else
                            SliverPadding(
                              padding:
                                  const EdgeInsets.fromLTRB(14, 0, 14, 80),
                              sliver: SliverList.builder(
                                itemCount: filtered.length +
                                    (state.nextCursor != null ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index >= filtered.length) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Center(
                                        child: state.isLoadingMore
                                            ? const CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                              )
                                            : OutlinedButton(
                                                onPressed: () => _bloc.add(
                                                  const LoadMoreMachineryFleetRequested(),
                                                ),
                                                child: const Text('Load More'),
                                              ),
                                      ),
                                    );
                                  }
                                  return _buildMachineCard(
                                    context,
                                    filtered[index],
                                    state,
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSiteDropdown(BuildContext context, MachineryFleetState state) {
    final theme = Theme.of(context);
    final selectedSite = state.selectedSiteId == null
        ? null
        : state.sites.where((s) => s.id == state.selectedSiteId).firstOrNull;
    final label = selectedSite?.name ?? 'All Sites';
    final isFiltered = selectedSite != null;
    final primary = theme.colorScheme.primary;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () async {
        final chosen = await AppBottomSheet.showOptions<String>(
          context,
          title: 'Filter by Site',
          subtitle: 'Select a site to filter machines',
          icon: Icons.location_on_outlined,
          options: [
            AppBottomSheetOption<String>(
              value: '__ALL__',
              label: 'All Sites',
              icon: Icons.public_rounded,
              isSelected: state.selectedSiteId == null,
            ),
            ...state.sites.map(
              (s) => AppBottomSheetOption<String>(
                value: s.id,
                label: s.name,
                subtitle: s.code,
                icon: Icons.location_city_rounded,
                isSelected: state.selectedSiteId == s.id,
              ),
            ),
          ],
        );
        if (chosen == null || !mounted) return;
        _bloc.add(
          LoadMachineryFleetRequested(
            siteId: chosen == '__ALL__' ? null : chosen,
            status: state.selectedStatus,
            ownershipType: state.selectedOwnershipType,
            q: _searchQuery.isEmpty ? null : _searchQuery,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: isFiltered ? primary.withValues(alpha: 0.1) : theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isFiltered
                ? primary.withValues(alpha: 0.45)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 14,
              color: isFiltered ? primary : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isFiltered ? FontWeight.w700 : FontWeight.w600,
                  color: isFiltered ? primary : theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 15,
              color: isFiltered ? primary : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMachineCard(
    BuildContext context,
    MachineRecord machine,
    MachineryFleetState state,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final statusColor = _statusColor(machine.status);

    final makeModelYear = [
      if (machine.manufacturer.trim().isNotEmpty) machine.manufacturer.trim(),
      if (machine.model.trim().isNotEmpty) machine.model.trim(),
      if (machine.manufacturingYear != null) '${machine.manufacturingYear}',
    ].join(' • ');

    final capacityLabel = (machine.capacityValue != null &&
            machine.capacityValue!.trim().isNotEmpty)
        ? '${machine.capacityValue!.trim()}${machine.capacityUnit != null && machine.capacityUnit!.trim().isNotEmpty ? ' ${machine.capacityUnit!.trim()}' : ''}'
        : null;

    final energyLabel = _humanize(machine.energyType.apiValue);
    final conditionLabel = machine.initialCondition != null
        ? _humanize(machine.initialCondition!.apiValue)
        : null;

    return Container(
      key: ValueKey(machine.id),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: isDark ? 0.35 : 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
            blurRadius: 9,
            offset: const Offset(0, 2.5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MachineDetailsScreen(
                  machineId: machine.id,
                  initialRecord: machine,
                ),
              ),
            );
            if (mounted) _reload(state);
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: photo + name/code/category/make + status pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MachineryImageThumbnail(
                      key: ValueKey(machine.id),
                      imagePath: machine.primaryPhotoUrl ?? '',
                      width: 56,
                      height: 56,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  machine.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.8,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(
                                    alpha: isDark ? 0.24 : 0.13,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: statusColor.withValues(
                                      alpha: isDark ? 0.45 : 0.30,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 5.5,
                                      height: 5.5,
                                      decoration: BoxDecoration(
                                        color: statusColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      machine.status.label,
                                      style: TextStyle(
                                        fontSize: 9.8,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2.5),
                          Text(
                            [
                              machine.code,
                              if (machine.categoryName != null &&
                                  machine.categoryName!.trim().isNotEmpty)
                                machine.categoryName!.trim(),
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                          if (makeModelYear.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              makeModelYear,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                // Metadata chips row
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    if (machine.registerState != null)
                      _metaChip(
                        theme: theme,
                        icon: machine.registerState ==
                                MachineRegisterState.activeEntry
                            ? Icons.verified_outlined
                            : Icons.block_outlined,
                        label: machine.registerState!.label,
                        color: machine.registerState ==
                                MachineRegisterState.activeEntry
                            ? AppPalette.success
                            : AppPalette.danger,
                      ),
                    _metaChip(
                      theme: theme,
                      icon: Icons.business_outlined,
                      label: machine.ownershipType.label,
                      color: primary,
                    ),
                    if (energyLabel.isNotEmpty)
                      _metaChip(
                        theme: theme,
                        icon: Icons.local_gas_station_outlined,
                        label: energyLabel,
                      ),
                    if (capacityLabel != null)
                      _metaChip(
                        theme: theme,
                        icon: Icons.straighten_rounded,
                        label: capacityLabel,
                      ),
                    if (conditionLabel != null)
                      _metaChip(
                        theme: theme,
                        icon: Icons.check_circle_outline_rounded,
                        label: conditionLabel,
                        color: conditionLabel == 'New' ||
                                conditionLabel == 'Good'
                            ? AppPalette.success
                            : AppPalette.warning,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(
                  height: 1,
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.25 : 0.45),
                ),
                const SizedBox(height: 7),
                // Bottom row: site + View pill
                Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 13.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        machine.siteName ?? machine.siteId,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: isDark ? 0.22 : 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 12.5,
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
      ),
    );
  }
}
