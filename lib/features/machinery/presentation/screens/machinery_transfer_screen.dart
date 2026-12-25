import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class MachineryTransferScreen extends StatefulWidget {
  const MachineryTransferScreen({super.key});

  @override
  State<MachineryTransferScreen> createState() =>
      _MachineryTransferScreenState();
}

class _MachineryTransferScreenState extends State<MachineryTransferScreen> {
  final MachineryRepository _repo = MachineryRepository();
  String _selectedFilter = 'All';
  String _searchQuery = '';

  List<MachineryTransfer> get _filteredTransfers {
    return _repo.transfers.where((t) {
      if (_selectedFilter == 'In-Transit' && t.status != 'In-Transit') {
        return false;
      }
      if (_selectedFilter == 'Completed' && t.status != 'Completed') {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final match =
            t.transferNo.toLowerCase().contains(query) ||
            t.machineName.toLowerCase().contains(query) ||
            t.sourceSite.toLowerCase().contains(query) ||
            t.destinationSite.toLowerCase().contains(query) ||
            t.requestedBy.toLowerCase().contains(query);
        if (!match) return false;
      }
      return true;
    }).toList();
  }

  void _openArrivalConfirmationDialog(MachineryTransfer transfer) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final receivedByController = TextEditingController(
      text: MachineryStrings.erSandeepJoshiSiteEngineer,
    );
    final meterReadingController = TextEditingController(
      text: MachineryStrings.txt12450,
    );
    final remarksController = TextEditingController();
    String selectedCondition = 'Good';

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppPalette.success.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: AppPalette.success,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  MachineryStrings.confirmSiteArrival,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Transfer No: ${transfer.transferNo}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppPalette.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  transfer.machineName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white12 : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.pin_drop_rounded,
                        size: 16,
                        color: AppPalette.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Destination: ${transfer.destinationProject} - ${transfer.destinationSite}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  MachineryStrings.receivedConditionOnArrival,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: selectedCondition,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items:
                      ['Good', 'Minor Transit Scratch', 'Requires Inspection']
                          .map(
                            (val) => DropdownMenuItem(
                              value: val,
                              child: Text(val, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedCondition = val);
                    }
                  },
                ),
                const SizedBox(height: 12),
                AppTextField(
                  labelText: MachineryStrings.hourMeterOnArrivalHrs,
                  controller: meterReadingController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  hintText: MachineryStrings.eG12450,
                  prefixIcon: Icons.speed_rounded,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  labelText: MachineryStrings.receivedHandoverPerson,
                  controller: receivedByController,
                  hintText: MachineryStrings.nameOfSiteEngineerForeman,
                  prefixIcon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  labelText: MachineryStrings.handoverNotesPhysicalCheck,
                  controller: remarksController,
                  maxLines: 2,
                  hintText: MachineryStrings.verifyToolKitTiresAndSafeOffload,
                  prefixIcon: Icons.description_outlined,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text(MachineryStrings.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppPalette.success,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                _repo.confirmTransferArrival(transfer.id);
                setState(() {});
                Navigator.of(dialogCtx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppPalette.success,
                    content: Text(
                      'Arrival confirmed! ${transfer.machineName} is now active at ${transfer.destinationSite}.',
                    ),
                  ),
                );
              },
              child: const Text(MachineryStrings.confirmAndReceive),
            ),
          ],
        ),
      ),
    );
  }

  void _openCreateTransferSheet() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final availableMachines = _repo.machinery;
    if (availableMachines.isEmpty) return;

    MachineryAsset selectedMachine = availableMachines.first;
    final destProjectController = TextEditingController(
      text: MachineryStrings.sarjanHeightsHighriseTower,
    );
    final destSiteController = TextEditingController(
      text: MachineryStrings.southBasementPilingZone,
    );
    final reasonController = TextEditingController(
      text: MachineryStrings.txtRequiredForDeepReinforcementCagePositio,
    );
    final requestedByController = TextEditingController(
      text: MachineryStrings.erRajeshSharmaLeadEngineer,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.all(18),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppPalette.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_shipping_rounded,
                          color: AppPalette.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              MachineryStrings.interSiteTransferRequest,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              MachineryStrings.mach051Mach052MovementTicket,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    MachineryStrings.selectMachineToDispatch,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<MachineryAsset>(
                    isExpanded: true,
                    initialValue: selectedMachine,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: availableMachines
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(
                              '[${m.machineCode}] ${m.machineName}',
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setSheetState(() => selectedMachine = val);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? Colors.white12 : Colors.grey.shade300,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Current Origin: ${selectedMachine.currentProject} (${selectedMachine.currentSite})',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    labelText: MachineryStrings.destinationProjectLabel,
                    controller: destProjectController,
                    hintText: MachineryStrings.eGSarjanHeightsHighriseTower,
                    prefixIcon: Icons.apartment_rounded,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    labelText: MachineryStrings.destinationSiteLabel,
                    controller: destSiteController,
                    hintText: MachineryStrings.eGFoundationPitBay2,
                    prefixIcon: Icons.pin_drop_outlined,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    labelText: MachineryStrings.requestedBy,
                    controller: requestedByController,
                    hintText: MachineryStrings.nameAndDesignation,
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 10),
                  AppTextField(
                    labelText: MachineryStrings.transferReasonLabel,
                    controller: reasonController,
                    maxLines: 2,
                    hintText: MachineryStrings.specificOperationalRequirement,
                    prefixIcon: Icons.help_outline_rounded,
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppPalette.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text(
                        MachineryStrings.dispatchGenerateTransfer,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        final newTransfer = MachineryTransfer(
                          id: 'TRF-${DateTime.now().millisecondsSinceEpoch}',
                          transferNo:
                              'TRF-MACH-2025-${_repo.transfers.length + 10}',
                          machineId: selectedMachine.id,
                          machineName: selectedMachine.machineName,
                          sourceProject: selectedMachine.currentProject,
                          sourceSite: selectedMachine.currentSite,
                          destinationProject: destProjectController.text.trim(),
                          destinationSite: destSiteController.text.trim(),
                          requestedBy: requestedByController.text.trim(),
                          transferDate: DateTime.now(),
                          reason: reasonController.text.trim(),
                          status: 'In-Transit',
                        );
                        _repo.createTransfer(newTransfer);
                        setState(() {});
                        Navigator.of(sheetCtx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppPalette.primary,
                            content: Text(
                              'Transfer ${newTransfer.transferNo} initiated! Machine is now In-Transit.',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inTransitCount = _repo.transfers
        .where((t) => t.status == 'In-Transit')
        .length;
    final completedCount = _repo.transfers
        .where((t) => t.status == 'Completed')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              MachineryStrings.transferTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              MachineryStrings.transferSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateTransferSheet,
        backgroundColor: AppPalette.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text(MachineryStrings.btnTransferMachine),
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    title: MachineryStrings.inTransit,
                    value: '$inTransitCount',
                    color: Colors.amber.shade800,
                    icon: Icons.local_shipping_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    title: MachineryStrings.completed,
                    value: '$completedCount',
                    color: AppPalette.success,
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    title: MachineryStrings.totalMovements,
                    value: '${_repo.transfers.length}',
                    color: AppPalette.primary,
                    icon: Icons.alt_route_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            AppTextField(
              hintText: MachineryStrings.searchByMachineTransferNoOrSite,
              prefixIcon: Icons.search_rounded,
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
            ),

            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'In-Transit', 'Completed'].map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(filter),
                      onSelected: (_) =>
                          setState(() => _selectedFilter = filter),
                      selectedColor: AppPalette.primary.withValues(alpha: 0.18),
                      checkmarkColor: AppPalette.primary,
                      labelStyle: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? AppPalette.primary
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            AppSectionHeader(
              title: 'Movement Records (${_filteredTransfers.length})',
              trailing: Text(
                MachineryStrings.liveFleetTracker,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),

            const SizedBox(height: 10),

            if (_filteredTransfers.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.swap_horiz_rounded,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        MachineryStrings.noTransferRecordsFound,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._filteredTransfers.map((t) => _buildTransferCard(t)),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 18),
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 11,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTransferCard(MachineryTransfer transfer) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isInTransit = transfer.status == 'In-Transit';
    final statusColor = isInTransit
        ? Colors.amber.shade800
        : AppPalette.success;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isInTransit
              ? Colors.amber.withValues(alpha: 0.5)
              : (isDark ? Colors.white12 : Colors.grey.shade200),
          width: isInTransit ? 1.5 : 1.0,
        ),
      ),
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    transfer.transferNo,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppPalette.primary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isInTransit
                            ? Icons.local_shipping_outlined
                            : Icons.check_circle_outline_rounded,
                        size: 13,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        transfer.status,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              transfer.machineName,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.grey.shade200,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.radio_button_checked_rounded,
                        size: 14,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${transfer.sourceProject} (${transfer.sourceSite})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        height: 14,
                        width: 1.5,
                        color: Colors.grey.shade300,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.pin_drop_rounded,
                        size: 14,
                        color: AppPalette.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${transfer.destinationProject} (${transfer.destinationSite})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Text(
              '"${transfer.reason}"',
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 14,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Req by: ${transfer.requestedBy}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  dateFormat.format(transfer.transferDate),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),

            if (isInTransit) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPalette.success,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => _openArrivalConfirmationDialog(transfer),
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                  ),
                  label: const Text(MachineryStrings.btnConfirmArrival),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
