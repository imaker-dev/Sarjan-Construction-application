import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/create_machine_request_screen.dart';

class MachineBookingInboxScreen extends StatefulWidget {
  const MachineBookingInboxScreen({super.key});

  @override
  State<MachineBookingInboxScreen> createState() =>
      _MachineBookingInboxScreenState();
}

class _MachineBookingInboxScreenState extends State<MachineBookingInboxScreen> {
  final MachineryRepository _repo = MachineryRepository();
  String _selectedFilter = 'Pending';

  void _refresh() {
    setState(() {});
  }

  void _openAllocationDialog(MachineBookingRequest req) {
    final candidateMachines = _repo.machinery
        .where(
          (m) =>
              m.category == req.machineCategory &&
              (m.status == MachineryStatus.available ||
                  m.status == MachineryStatus.reserved),
        )
        .toList();

    MachineryAsset? selectedMachine = candidateMachines.isNotEmpty
        ? candidateMachines.first
        : (_repo.machinery.isNotEmpty ? _repo.machinery.first : null);

    OperatorProfile? selectedOperator = _repo.operators.isNotEmpty
        ? _repo.operators.first
        : null;

    final supervisorController = TextEditingController(
      text: MachineryStrings.pankajDesaiMachinerySupervisor,
    );
    final locationController = TextEditingController(text: req.workLocation);

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text('Allocate Machine (${req.requestNo})'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Category: ${req.machineCategory.label} • Req Duration: ${req.expectedDurationHours} hrs',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    MachineryStrings.selectMachineAssetRequired,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<MachineryAsset>(
                    isExpanded: true,
                    initialValue: selectedMachine,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: _repo.machinery.map((m) {
                      return DropdownMenuItem(
                        value: m,
                        child: Text(
                          '${m.machineCode} - ${m.machineName} (${m.status.label})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setDialogState(() => selectedMachine = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    MachineryStrings.assignOperatorRequired,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<OperatorProfile>(
                    isExpanded: true,
                    initialValue: selectedOperator,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: _repo.operators.map((o) {
                      return DropdownMenuItem(
                        value: o,
                        child: Text(
                          '${o.operatorCode} - ${o.name} (${o.experienceYears} yrs exp)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setDialogState(() => selectedOperator = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: locationController,
                    decoration: InputDecoration(
                      labelText: MachineryStrings.confirmedWorkLocation,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text(MachineryStrings.cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  if (selectedMachine == null || selectedOperator == null) {
                    return;
                  }
                  final allocation = MachineAllocation(
                    id: 'ALC-${DateTime.now().millisecondsSinceEpoch % 10000}',
                    allocationNo:
                        'ALC-MACH-${DateTime.now().millisecondsSinceEpoch % 1000}',
                    requestId: req.id,
                    machineId: selectedMachine!.id,
                    machineName: selectedMachine!.machineName,
                    operatorName: selectedOperator!.name,
                    operatorPhone: selectedOperator!.mobileNumber,
                    supervisorName: supervisorController.text.trim(),
                    site: req.site,
                    workLocation: locationController.text.trim().isEmpty
                        ? req.workLocation
                        : locationController.text.trim(),
                    allocationDate: req.requiredDate,
                    startTime: req.startTime,
                    endTime: req.endTime,
                  );

                  _repo.allocateMachine(
                    allocation: allocation,
                    requestId: req.id,
                  );

                  Navigator.of(ctx).pop();
                  _refresh();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Allocated: ${selectedMachine!.machineCode} assigned to ${req.requestNo}!',
                      ),
                      backgroundColor: AppPalette.success,
                    ),
                  );
                },
                child: const Text(MachineryStrings.confirmAllocation),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openRejectDialog(MachineBookingRequest req) {
    final reasonController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reject Request (${req.requestNo})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              MachineryStrings.pleaseProvideAMandatoryReasonForRejectin,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: MachineryStrings.rejectionReason,
                hintText:
                    MachineryStrings.eGNoAvailableExcavatorsScheduledForMainten,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(MachineryStrings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppPalette.danger),
            onPressed: () {
              if (reasonController.text.trim().isEmpty) return;
              _repo.updateRequestStatus(
                req.id,
                BookingRequestStatus.rejected,
                reason: reasonController.text.trim(),
              );
              Navigator.of(ctx).pop();
              _refresh();
            },
            child: const Text(MachineryStrings.confirmReject),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final all = _repo.bookingRequests;
    final filtered = all.where((r) {
      if (_selectedFilter == 'Pending') {
        return r.status == BookingRequestStatus.pendingReview ||
            r.status == BookingRequestStatus.submitted;
      } else if (_selectedFilter == 'Allocated') {
        return r.status == BookingRequestStatus.allocated ||
            r.status == BookingRequestStatus.inProgress ||
            r.status == BookingRequestStatus.accepted;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.bookingInboxTitle,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.bookingInboxSubtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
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
                  builder: (_) => const CreateMachineRequestScreen(),
                ),
              )
              .then((_) => _refresh());
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text(MachineryStrings.newRequest),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.w(4),
              vertical: 8,
            ),
            child: Row(
              children: [
                _buildSegmentButton(
                  MachineryStrings.pending,
                  'Pending (${_repo.pendingRequestsCount})',
                  isDark,
                ),
                const SizedBox(width: 8),
                _buildSegmentButton(
                  MachineryStrings.tabAllocated,
                  MachineryStrings.allocatedRunning,
                  isDark,
                ),
                const SizedBox(width: 8),
                _buildSegmentButton(
                  'All',
                  'All Requests (${all.length})',
                  isDark,
                ),
              ],
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? const CommonEmptyState(
                    icon: Icons.inbox_outlined,
                    title: MachineryStrings.noBookingRequests,
                    message: MachineryStrings
                        .thereAreCurrentlyNoMachineBookingRequestsI,
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w(4),
                      vertical: 6,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final req = filtered[index];
                      return _buildRequestCard(context, req);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton(String key, String label, bool isDark) {
    final theme = Theme.of(context);
    final isSelected = _selectedFilter == key;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _selectedFilter = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.15)
                : (isDark ? const Color(0xFF1E293B) : Colors.white),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : (isDark
                        ? Colors.white12
                        : Colors.grey.withValues(alpha: 0.2)),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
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

  Widget _buildRequestCard(BuildContext context, MachineBookingRequest req) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPending =
        req.status == BookingRequestStatus.pendingReview ||
        req.status == BookingRequestStatus.submitted;

    Color priorityColor;
    switch (req.priority) {
      case BookingPriority.normal:
        priorityColor = Colors.teal;
        break;
      case BookingPriority.high:
        priorityColor = Colors.orange;
        break;
      case BookingPriority.urgent:
        priorityColor = AppPalette.danger;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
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
                          req.requestNo,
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: priorityColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          req.priority.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: priorityColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isPending
                        ? Colors.orange.withValues(alpha: 0.15)
                        : AppPalette.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    req.status.label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: isPending ? Colors.orange : AppPalette.success,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Text(
              'Required: ${req.machineCategory.label}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),

            Text(
              req.workDescription,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),

            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 13,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd MMM yyyy').format(req.requiredDate),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.access_time_rounded,
                  size: 13,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  '${req.startTime} - ${req.endTime} (${req.expectedDurationHours} hrs)',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 4),

            Row(
              children: [
                Icon(
                  Icons.place_outlined,
                  size: 13,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${req.site} • ${req.workLocation}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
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
                    'Requested By: ${req.requestedBy}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            if (isPending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _openRejectDialog(req),
                      child: const Text(
                        MachineryStrings.btnRejectDiesel,
                        style: TextStyle(color: AppPalette.danger),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(
                        Icons.assignment_turned_in_rounded,
                        size: 16,
                      ),
                      label: const Text(MachineryStrings.btnAllocate),
                      onPressed: () => _openAllocationDialog(req),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
