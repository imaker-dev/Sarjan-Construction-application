import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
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
    final access = context.select((AuthBloc b) => b.state.access);
    final canManage = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourContractorManage);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contractors'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort_rounded),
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
          ),
        ],
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const CreateContractorScreen(),
                  ),
                );
                if (mounted) _load();
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Contractor'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => _load(),
              decoration: InputDecoration(
                hintText: 'Search by code, name, GST, or contact...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          _load();
                        },
                      )
                    : null,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('Incomplete', style: TextStyle(fontSize: 11.5)),
                  selected: _onlyIncomplete,
                  onSelected: (v) {
                    setState(() => _onlyIncomplete = v);
                    _load();
                  },
                ),
                const SizedBox(width: 8),
                ...['All', 'ACTIVE', 'INACTIVE'].map((s) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        s == 'All' ? 'All Status' : s,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: _statusFilter == s,
                      onSelected: (_) {
                        setState(() => _statusFilter = s);
                        _load();
                      },
                    ),
                  );
                }),
                ...['All', 'CONTRACTOR', 'SUBCONTRACTOR'].map((t) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        t == 'All' ? 'All Types' : t,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: _typeFilter == t,
                      onSelected: (_) {
                        setState(() => _typeFilter = t);
                        _load();
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: BlocBuilder<WorkforceBloc, WorkforceState>(
              builder: (context, state) {
                if (state.isLoadingContractorDetail &&
                    state.contractors.isEmpty) {
                  return const AppShimmerList(itemCount: 6, showAvatar: true, lines: 2);
                }
                if (state.contractors.isEmpty) {
                  return const Center(child: Text('No contractors found.'));
                }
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
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                      itemCount: state.contractors.length +
                          (state.isLoadingMoreContractors ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        if (index == state.contractors.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            ),
                          );
                        }

                      final c = state.contractors[index];
                      final pending = c.onboardingPendingCount ?? 0;
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: theme.colorScheme.outline
                                .withValues(alpha: 0.16),
                          ),
                        ),
                        child: ListTile(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => ContractorDetailsScreen(
                                  contractor: c,
                                ),
                              ),
                            );
                            if (mounted) _load();
                          },
                          title: Text(
                            c.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('${c.code} • ${c.type} • ${c.status}'),
                          trailing: pending > 0
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.warning
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$pending Pending',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppPalette.warning,
                                    ),
                                  ),
                                )
                              : const Icon(Icons.chevron_right_rounded),
                        ),
                      );
                    },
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
}
