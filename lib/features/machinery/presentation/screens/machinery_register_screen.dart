import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/core/widgets/operation_gate.dart';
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
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _bloc = MachineryFleetBloc(
      repository: ServiceLocator.instance.get<MachineryOnboardingRepository>(),
    )..add(const LoadMachineryFleetRequested());
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      final state = _bloc.state;
      if (state.nextCursor != null &&
          state.nextCursor!.isNotEmpty &&
          !state.isLoadingMore &&
          !state.isLoading) {
        _bloc.add(const LoadMoreMachineryFleetRequested());
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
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

  Color _statusColor(MachineStatus status) {
    switch (status) {
      case MachineStatus.registered:
        return AppPalette.success;
      case MachineStatus.submitted:
      case MachineStatus.underReview:
        return Colors.blue;
      case MachineStatus.returned:
        return Colors.orange;
      case MachineStatus.cancelled:
        return AppPalette.danger;
      case MachineStatus.draft:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocBuilder<MachineryFleetBloc, MachineryFleetState>(
        builder: (context, state) {
          final filtered = state.machines.where((m) {
            if (_searchQuery.isEmpty) return true;
            final q = _searchQuery.toLowerCase();
            return m.name.toLowerCase().contains(q) ||
                m.code.toLowerCase().contains(q) ||
                m.manufacturer.toLowerCase().contains(q) ||
                m.model.toLowerCase().contains(q) ||
                m.serialNumber.toLowerCase().contains(q);
          }).toList();

          return Scaffold(
            appBar: AppBar(
              title: const Column(
                children: [
                  Text(
                    'Machinery Fleet',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    'Site Equipment & Onboarding',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
              centerTitle: true,
              actions: [
                OperationGate(
                  operation: OperationKeys.machineryQrScan,
                  child: IconButton(
                    tooltip: 'Scan Machine QR',
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MachineQrScannerScreen(),
                        ),
                      );
                    },
                  ),
                ),
                OperationGate(
                  operation: OperationKeys.machineryAssetRegister,
                  permission: PermissionKeys.machineryMachineCreate,
                  child: IconButton(
                    tooltip: 'Register Machine',
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AddMachineryScreen(),
                        ),
                      );
                      if (mounted) _reload(state);
                    },
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () => _reload(state),
                ),
              ],
            ),
            floatingActionButton: OperationGate(
              operation: OperationKeys.machineryAssetRegister,
              permission: PermissionKeys.machineryMachineCreate,
              child: FloatingActionButton.extended(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AddMachineryScreen(),
                    ),
                  );
                  if (mounted) _reload(state);
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Machine'),
              ),
            ),
            body: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w(4),
                    vertical: 8,
                  ),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search or enter code (e.g. MCH-00001)',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                                _reload(state);
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (val) {
                      final trimmed = val.trim();
                      setState(() => _searchQuery = trimmed);
                      _searchDebounce?.cancel();
                      _searchDebounce = Timer(
                        const Duration(milliseconds: 350),
                        () {
                          _bloc.add(
                            LoadMachineryFleetRequested(
                              siteId: state.selectedSiteId,
                              status: state.selectedStatus,
                              ownershipType: state.selectedOwnershipType,
                              q: trimmed.isEmpty ? null : trimmed,
                            ),
                          );
                        },
                      );
                    },
                    onSubmitted: (val) {
                      _searchDebounce?.cancel();
                      final trimmed = val.trim();
                      if (trimmed.isNotEmpty) {
                        _bloc.add(SearchMachinesLookupRequested(q: trimmed));
                      } else {
                        _reload(state);
                      }
                    },
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: context.w(4)),
                  child: Row(
                    children: [
                      if (state.sites.isNotEmpty) ...[
                        _buildSiteDropdown(context, state),
                        const SizedBox(width: 8),
                      ],
                      ...MachineStatus.values.map((status) {
                        final selected =
                            state.selectedStatus == status.apiValue;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(
                              status.label,
                              style: const TextStyle(fontSize: 11),
                            ),
                            selected: selected,
                            onSelected: (_) {
                              _bloc.add(
                                LoadMachineryFleetRequested(
                                  siteId: state.selectedSiteId,
                                  status: selected ? null : status.apiValue,
                                  ownershipType: state.selectedOwnershipType,
                                  q: _searchQuery.isEmpty ? null : _searchQuery,
                                ),
                              );
                            },
                          ),
                        );
                      }),
                      ...MachineOwnershipType.values.map((ownership) {
                        final selected =
                            state.selectedOwnershipType == ownership.apiValue;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(
                              ownership.label,
                              style: const TextStyle(fontSize: 11),
                            ),
                            selected: selected,
                            onSelected: (_) {
                              _bloc.add(
                                LoadMachineryFleetRequested(
                                  siteId: state.selectedSiteId,
                                  status: state.selectedStatus,
                                  ownershipType: selected
                                      ? null
                                      : ownership.apiValue,
                                  q: _searchQuery.isEmpty ? null : _searchQuery,
                                ),
                              );
                            },
                          ),
                        );
                      }),
                      if (state.selectedSiteId != null ||
                          state.selectedStatus != null ||
                          state.selectedOwnershipType != null ||
                          _searchQuery.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                            _bloc.add(const LoadMachineryFleetRequested());
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: state.isLoading && filtered.isEmpty
                      ? const AppShimmerList(itemCount: 6, showAvatar: true, lines: 2)
                      : state.errorMessage != null && filtered.isEmpty
                      ? CommonEmptyState(
                          icon: Icons.error_outline_rounded,
                          title: 'Unable to Load Fleet',
                          message: state.errorMessage!,
                        )
                      : filtered.isEmpty
                      ? const CommonEmptyState(
                          icon: Icons.precision_manufacturing_outlined,
                          title: 'No Machines Found',
                          message:
                              'No machines match your current site or status filter.',
                        )
                      : RefreshIndicator(
                          onRefresh: () async => _reload(state),
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: EdgeInsets.symmetric(
                              horizontal: context.w(4),
                              vertical: 6,
                            ),
                            itemCount:
                                filtered.length +
                                (state.nextCursor != null ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index >= filtered.length) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Center(
                                    child: state.isLoadingMore
                                        ? const CircularProgressIndicator()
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
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSiteDropdown(BuildContext context, MachineryFleetState state) {
    final selectedSite = state.selectedSiteId == null
        ? null
        : state.sites
            .where((s) => s.id == state.selectedSiteId)
            .firstOrNull;
    final label = selectedSite?.name ?? 'All Sites';
    final isFiltered = selectedSite != null;
    final primary = Theme.of(context).colorScheme.primary;

    return ActionChip(
      avatar: Icon(
        Icons.location_on_outlined,
        size: 16,
        color: isFiltered ? primary : Colors.grey.shade600,
      ),
      label: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 140),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isFiltered ? FontWeight.w700 : FontWeight.w500,
                  color: isFiltered ? primary : null,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: isFiltered ? primary : Colors.grey.shade600,
            ),
          ],
        ),
      ),
      backgroundColor: isFiltered ? primary.withValues(alpha: 0.1) : null,
      side: isFiltered ? BorderSide(color: primary.withValues(alpha: 0.4)) : null,
      onPressed: () async {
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
    );
  }

  Widget _buildMachineCard(
    BuildContext context,
    MachineRecord machine,
    MachineryFleetState state,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _statusColor(machine.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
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
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        machine.code,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        machine.status.label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MachineryImageThumbnail(
                      imagePath: machine.primaryPhotoUrl ?? '',
                      width: 60,
                      height: 60,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            machine.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${machine.manufacturer} • ${machine.model}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.65,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${machine.ownershipType.label} • ${machine.siteName ?? machine.siteId}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
