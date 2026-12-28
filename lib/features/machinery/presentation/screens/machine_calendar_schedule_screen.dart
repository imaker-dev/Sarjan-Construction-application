import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class MachineCalendarScheduleScreen extends StatefulWidget {
  const MachineCalendarScheduleScreen({super.key});

  @override
  State<MachineCalendarScheduleScreen> createState() =>
      _MachineCalendarScheduleScreenState();
}

class _MachineCalendarScheduleScreenState
    extends State<MachineCalendarScheduleScreen> {
  final MachineryRepository _repo = MachineryRepository();
  DateTime _selectedDate = DateTime.now();
  String _activeTab = 'All';

  void _openCheckAvailabilityModal() {
    MachineryCategory selectedCategory = MachineryCategory.excavator;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final theme = Theme.of(ctx);
          final isDark = theme.brightness == Brightness.dark;

          final candidateMachines = _repo.machinery
              .where(
                (m) =>
                    m.category == selectedCategory &&
                    (m.status == MachineryStatus.available ||
                        m.status == MachineryStatus.running ||
                        m.status == MachineryStatus.reserved),
              )
              .toList();

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.75,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const AppSectionHeader(
                  title: MachineryStrings.checkFleetAvailability,
                  badge: MachineryStrings.mach024,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<MachineryCategory>(
                  isExpanded: true,
                  initialValue: selectedCategory,
                  decoration: InputDecoration(
                    labelText: MachineryStrings.machineryCategory,
                    prefixIcon: const Icon(
                      Icons.precision_manufacturing_outlined,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: MachineryCategory.values.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Text(
                        c.label,
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setSheetState(() => selectedCategory = val);
                    }
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  '${candidateMachines.length} Units Matching ${selectedCategory.label}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: candidateMachines.isEmpty
                      ? const CommonEmptyState(
                          icon: Icons.search_off_rounded,
                          title: MachineryStrings.noMatchingMachines,
                          message: MachineryStrings
                              .allUnitsInThisCategoryAreEitherDownOrNotRe,
                        )
                      : ListView.builder(
                          itemCount: candidateMachines.length,
                          itemBuilder: (ctx, idx) {
                            final m = candidateMachines[idx];
                            final isAvail =
                                m.status == MachineryStatus.available;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1E293B)
                                    : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isAvail
                                      ? AppPalette.success.withValues(
                                          alpha: 0.4,
                                        )
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isAvail
                                        ? Icons.check_circle
                                        : Icons.access_time_filled,
                                    color: isAvail
                                        ? AppPalette.success
                                        : Colors.blue,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${m.machineCode} - ${m.machineName}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${m.currentProject} • ${m.currentSite}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey.shade600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          (isAvail
                                                  ? AppPalette.success
                                                  : Colors.blue)
                                              .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      m.status.label,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: isAvail
                                            ? AppPalette.success
                                            : Colors.blue,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final allocations = _repo.allocations;
    final availableUnits = _repo.machinery
        .where((m) => m.status == MachineryStatus.available)
        .toList();
    final runningUnits = _repo.machinery
        .where((m) => m.status == MachineryStatus.running)
        .toList();
    final maintenanceUnits = _repo.machinery
        .where(
          (m) =>
              m.status == MachineryStatus.underMaintenance ||
              m.status == MachineryStatus.breakdown,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.calendarTitle,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.calendarSubtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: MachineryStrings.btnCheckAvailability,
            icon: const Icon(Icons.manage_search_rounded),
            onPressed: _openCheckAvailabilityModal,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
            ),
            child: SizedBox(
              height: 68,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: context.w(3)),
                itemCount: 14,
                itemBuilder: (context, index) {
                  final day = DateTime.now().add(Duration(days: index));
                  final isSelected = DateUtils.isSameDay(day, _selectedDate);

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDate = day),
                    child: Container(
                      width: 52,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : (isDark ? const Color(0xFF0F172A) : Colors.white),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : (isDark
                                    ? Colors.white12
                                    : Colors.grey.shade300),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('E').format(day).toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white70
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            DateFormat('d').format(day),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.w(4),
              vertical: 8,
            ),
            child: Row(
              children: [
                _buildSmallKpi(
                  label: MachineryStrings.kpiAvailable,
                  count: '${availableUnits.length}',
                  color: AppPalette.success,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildSmallKpi(
                  label: MachineryStrings.running,
                  count: '${runningUnits.length}',
                  color: Colors.blue,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildSmallKpi(
                  label: MachineryStrings.navMaintenance,
                  count: '${maintenanceUnits.length}',
                  color: Colors.orange,
                  isDark: isDark,
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.w(4)),
            child: Row(
              children: [
                _buildTabButton('All', MachineryStrings.allItems, isDark),
                const SizedBox(width: 8),
                _buildTabButton(
                  'Schedule',
                  'Allocations (${allocations.length})',
                  isDark,
                ),
                const SizedBox(width: 8),
                _buildTabButton(
                  'Available',
                  'Available (${availableUnits.length})',
                  isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: _buildListContent(
              context,
              allocations,
              availableUnits,
              isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallKpi({
    required String label,
    required String count,
    required Color color,
    required bool isDark,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String key, String label, bool isDark) {
    final theme = Theme.of(context);
    final isSelected = _activeTab == key;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _activeTab = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.15)
                : (isDark ? const Color(0xFF1E293B) : Colors.white),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : (isDark ? Colors.white12 : Colors.grey.shade300),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListContent(
    BuildContext context,
    List<MachineAllocation> allocations,
    List<MachineryAsset> availableUnits,
    bool isDark,
  ) {
    final theme = Theme.of(context);

    if (_activeTab == 'Available') {
      if (availableUnits.isEmpty) {
        return const CommonEmptyState(
          icon: Icons.precision_manufacturing_outlined,
          title: MachineryStrings.noAvailableUnits,
          message: MachineryStrings.allEquipmentIsCurrentlyRunningOrInMaintena,
        );
      }
      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 6),
        itemCount: availableUnits.length,
        itemBuilder: (context, index) {
          final m = availableUnits[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.grey.shade200,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppPalette.success,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${m.machineCode} • ${m.machineName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Yard: ${m.currentSite} • ${m.currentWorkLocation}',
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    MachineryStrings.kpiAvailable,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppPalette.success,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    if (allocations.isEmpty) {
      return const CommonEmptyState(
        icon: Icons.calendar_today_outlined,
        title: MachineryStrings.noAllocationsScheduled,
        message: MachineryStrings.noMachineAllocationsAreScheduledForThisDay,
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 6),
      itemCount: allocations.length,
      itemBuilder: (context, index) {
        final a = allocations[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.grey.shade200,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        a.allocationNo,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          color: theme.colorScheme.primary,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 11,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${a.startTime} - ${a.endTime}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Text(
                  a.machineName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${a.site} • ${a.workLocation}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 13,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Operator: ${a.operatorName}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: a.arrivalConfirmed
                            ? AppPalette.success.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        a.arrivalConfirmed
                            ? MachineryStrings.txtOnSite
                            : MachineryStrings.txtInTransit,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: a.arrivalConfirmed
                              ? AppPalette.success
                              : Colors.orange,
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
    );
  }
}
