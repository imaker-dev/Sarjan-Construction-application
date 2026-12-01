import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/add_machinery_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_details_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class MachineryRegisterScreen extends StatefulWidget {
  const MachineryRegisterScreen({super.key});

  @override
  State<MachineryRegisterScreen> createState() =>
      _MachineryRegisterScreenState();
}

class _MachineryRegisterScreenState extends State<MachineryRegisterScreen> {
  final MachineryRepository _repo = MachineryRepository();
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  MachineryCategory? _selectedCategory;
  MachineryOwnership? _selectedOwnership;
  MachineryStatus? _selectedStatus;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {});
  }

  Color _statusColor(MachineryStatus status) {
    switch (status) {
      case MachineryStatus.available:
        return AppPalette.success;
      case MachineryStatus.running:
        return Colors.blue;
      case MachineryStatus.reserved:
        return Colors.amber.shade700;
      case MachineryStatus.underMaintenance:
        return Colors.orange;
      case MachineryStatus.breakdown:
        return AppPalette.danger;
      case MachineryStatus.idle:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final filtered = _repo.machinery.where((m) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final match = m.machineName.toLowerCase().contains(q) ||
            m.machineCode.toLowerCase().contains(q) ||
            m.brand.toLowerCase().contains(q) ||
            m.model.toLowerCase().contains(q) ||
            m.registrationNumber.toLowerCase().contains(q) ||
            m.currentSite.toLowerCase().contains(q);
        if (!match) return false;
      }
      if (_selectedCategory != null && m.category != _selectedCategory) {
        return false;
      }
      if (_selectedOwnership != null && m.ownership != _selectedOwnership) {
        return false;
      }
      if (_selectedStatus != null && m.status != _selectedStatus) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(MachineryStrings.registerTitle,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(MachineryStrings.registerSubtitle,
                style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: MachineryStrings.actionAddMachine,
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AddMachineryScreen(),
                    ),
                  )
                  .then((_) => _refresh());
            },
          ),
          IconButton(
            tooltip: MachineryStrings.refresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context)
              .push(
                MaterialPageRoute<void>(
                  builder: (_) => const AddMachineryScreen(),
                ),
              )
              .then((_) => _refresh());
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text(MachineryStrings.actionAddMachine),
      ),
      body: Column(
        children: [

          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: context.w(4), vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: MachineryStrings.searchMachinesHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: context.w(4)),
            child: Row(
              children: [

                _buildFilterChip<MachineryOwnership?>(
                  label: _selectedOwnership == null
                      ? 'Ownership: All'
                      : _selectedOwnership!.label,
                  isSelected: _selectedOwnership != null,
                  onTap: () {
                    setState(() {
                      if (_selectedOwnership == null) {
                        _selectedOwnership = MachineryOwnership.company;
                      } else if (_selectedOwnership ==
                          MachineryOwnership.company) {
                        _selectedOwnership = MachineryOwnership.rented;
                      } else {
                        _selectedOwnership = null;
                      }
                    });
                  },
                ),
                const SizedBox(width: 8),

                _buildFilterChip<MachineryStatus?>(
                  label: _selectedStatus == null
                      ? 'Status: All'
                      : _selectedStatus!.label,
                  isSelected: _selectedStatus != null,
                  onTap: () {
                    setState(() {
                      if (_selectedStatus == null) {
                        _selectedStatus = MachineryStatus.available;
                      } else if (_selectedStatus == MachineryStatus.available) {
                        _selectedStatus = MachineryStatus.running;
                      } else if (_selectedStatus == MachineryStatus.running) {
                        _selectedStatus = MachineryStatus.breakdown;
                      } else {
                        _selectedStatus = null;
                      }
                    });
                  },
                ),
                const SizedBox(width: 8),

                _buildFilterChip<MachineryCategory?>(
                  label: _selectedCategory == null
                      ? 'Category: All'
                      : _selectedCategory!.label,
                  isSelected: _selectedCategory != null,
                  onTap: () {
                    setState(() {
                      if (_selectedCategory == null) {
                        _selectedCategory = MachineryCategory.excavator;
                      } else if (_selectedCategory ==
                          MachineryCategory.excavator) {
                        _selectedCategory = MachineryCategory.jcbBackhoe;
                      } else if (_selectedCategory ==
                          MachineryCategory.jcbBackhoe) {
                        _selectedCategory = MachineryCategory.hydraCrane;
                      } else {
                        _selectedCategory = null;
                      }
                    });
                  },
                ),

                if (_selectedOwnership != null ||
                    _selectedStatus != null ||
                    _selectedCategory != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedOwnership = null;
                        _selectedStatus = null;
                        _selectedCategory = null;
                      });
                    },
                    child: const Text(MachineryStrings.reset, style: TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.w(4)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Showing ${filtered.length} of ${_repo.totalMachines} Machinery Units',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: filtered.isEmpty
                ? const CommonEmptyState(
                    icon: Icons.precision_manufacturing_outlined,
                    title: MachineryStrings.noMachineryFound,
                    message:
                        MachineryStrings.noMachineryMatchedYourActiveSearchOrFilter,
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(4),
                      vertical: 6,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final machine = filtered[index];
                      return _buildMachineCard(context, machine);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip<T>({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.15)
              : (isDark ? const Color(0xFF1E293B) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : (isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down,
                size: 14,
                color: isSelected
                    ? theme.colorScheme.primary
                    : Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildMachineCard(BuildContext context, MachineryAsset machine) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _statusColor(machine.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: machine.isBlockedForInspection
              ? AppPalette.danger.withValues(alpha: 0.5)
              : (isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2)),
          width: machine.isBlockedForInspection ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.of(context)
                .push(
                  MaterialPageRoute<void>(
                    builder: (_) => MachineDetailsScreen(machine: machine),
                  ),
                )
                .then((_) => _refresh());
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              machine.machineCode,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                                color: theme.colorScheme.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                machine.category.label,
                                style: const TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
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
                    Stack(
                      children: [
                        MachineryImageThumbnail(
                          imagePath: machine.imagePaths.isNotEmpty
                              ? machine.imagePaths.first
                              : machine.imageUrl,
                          width: 64,
                          height: 64,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        if (machine.imagePaths.length > 1)
                          Positioned(
                            right: 3,
                            bottom: 3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '+${machine.imagePaths.length - 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            machine.machineName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${machine.brand} • ${machine.model}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: machine.ownership ==
                                          MachineryOwnership.company
                                      ? Colors.blue.withValues(alpha: 0.1)
                                      : Colors.amber.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  machine.ownership.label,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: machine.ownership ==
                                            MachineryOwnership.company
                                        ? Colors.blue
                                        : Colors.amber.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 13, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${machine.currentSite} • ${machine.currentWorkLocation}',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                Row(
                  children: [
                    Icon(Icons.person_outline,
                        size: 13, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Operator: ${machine.currentOperator}',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Meter: ${machine.hourMeterReading} hrs',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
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
