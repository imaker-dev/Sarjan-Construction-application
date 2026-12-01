import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/daily_inspection_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/report_breakdown_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';

class MachineDetailsScreen extends StatefulWidget {
  final MachineryAsset machine;

  const MachineDetailsScreen({super.key, required this.machine});

  @override
  State<MachineDetailsScreen> createState() => _MachineDetailsScreenState();
}

class _MachineDetailsScreenState extends State<MachineDetailsScreen> {
  final MachineryRepository _repo = MachineryRepository();
  late MachineryAsset _machine;

  @override
  void initState() {
    super.initState();
    _machine = widget.machine;
  }

  void _refresh() {
    final updated = _repo.machinery.firstWhere(
      (m) => m.id == _machine.id,
      orElse: () => _machine,
    );
    setState(() {
      _machine = updated;
    });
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
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _statusColor(_machine.status);
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final allImages = _machine.imagePaths.isNotEmpty
        ? _machine.imagePaths
        : (_machine.imageUrl.isNotEmpty ? [_machine.imageUrl] : <String>[]);

    final historyOps = _repo.operations
        .where((o) => o.machineId == _machine.id)
        .toList();
    final historyBreakdowns = _repo.breakdowns
        .where((b) => b.machineId == _machine.id)
        .toList();
    final historyInspections = _repo.inspections
        .where((i) => i.machineId == _machine.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              _machine.machineCode,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
                fontSize: 16,
              ),
            ),
            Text(
              MachineryStrings.mach008MachineTechnicalCard,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                fontSize: 10,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 12),
        children: [

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    allImages.isNotEmpty
                        ? GestureDetector(
                            onTap: () => showFullScreenImageGallery(
                              context,
                              allImages,
                              initialIndex: 0,
                            ),
                            child: MachineryImageThumbnail(
                              imagePath: allImages.first,
                              width: 56,
                              height: 56,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.precision_manufacturing_rounded,
                              color: theme.colorScheme.primary,
                              size: 32,
                            ),
                          ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _machine.status.label,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.grey.shade800
                                      : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _machine.ownership.label,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _machine.machineName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_machine.brand} • ${_machine.model}',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_machine.isBlockedForInspection) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppPalette.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppPalette.danger.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.block_rounded,
                            color: AppPalette.danger, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'BLOCKED FOR OPERATION: ${_machine.blockReason}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppPalette.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (allImages.isNotEmpty) ...[
            AppSectionHeader(
              title: MachineryStrings.machinePhotosGalleryTitle,
              badge: '${allImages.length}',
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: allImages.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => showFullScreenImageGallery(
                    context,
                    allImages,
                    initialIndex: index,
                  ),
                  child: Stack(
                    children: [
                      MachineryImageThumbnail(
                        imagePath: allImages[index],
                        width: 92,
                        height: 92,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      if (index == 0)
                        Positioned(
                          left: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              MachineryStrings.coverPhotoBadge,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          const AppSectionHeader(
            title: MachineryStrings.currentOperationalStatus,
            badge: MachineryStrings.siteAllocation,
          ),
          const SizedBox(height: 8),
          _buildInfoCard(
            context,
            children: [
              _buildInfoRow(MachineryStrings.project1, _machine.currentProject),
              _buildInfoRow(MachineryStrings.currentSiteLabel, _machine.currentSite),
              _buildInfoRow(MachineryStrings.workZone, _machine.currentWorkLocation),
              _buildInfoRow(MachineryStrings.currentOperatorLabel, _machine.currentOperator),
              _buildInfoRow(
                  'Hour-Meter Reading', '${_machine.hourMeterReading} hrs',
                  isBold: true),
              if (_machine.odometerReading > 0)
                _buildInfoRow(
                    'Odometer Reading', '${_machine.odometerReading} km'),
              _buildInfoRow(MachineryStrings.fuelTankCapacity,
                  '${_machine.fuelTankCapacityLiters} Liters'),
              _buildInfoRow(MachineryStrings.currentFuelLevelLabel,
                  '${_machine.currentFuelLevelPercent}% (${(_machine.fuelTankCapacityLiters * _machine.currentFuelLevelPercent / 100).toStringAsFixed(1)} L)'),
              _buildInfoRow(MachineryStrings.machineCondition, _machine.condition.label),
            ],
          ),

          const SizedBox(height: 16),

          const AppSectionHeader(
            title: MachineryStrings.technicalRegistrationData,
            badge: MachineryStrings.identity,
          ),
          const SizedBox(height: 8),
          _buildInfoCard(
            context,
            children: [
              _buildInfoRow(MachineryStrings.machineCodeLabel, _machine.machineCode, isBold: true),
              _buildInfoRow(MachineryStrings.categoryLabel, _machine.category.label),
              _buildInfoRow(MachineryStrings.brandMake1, _machine.brand),
              _buildInfoRow(MachineryStrings.modelSpecification, _machine.model),
              _buildInfoRow(MachineryStrings.serialNoLabel, _machine.serialNumber),
              _buildInfoRow(MachineryStrings.registrationNoLabel, _machine.registrationNumber,
                  isBold: true),
            ],
          ),

          if (_machine.ownership == MachineryOwnership.rented &&
              _machine.rentedDetails != null) ...[
            const SizedBox(height: 16),
            const AppSectionHeader(
              title: MachineryStrings.rentedAgreementVendor,
              badge: MachineryStrings.mach012,
            ),
            const SizedBox(height: 8),
            _buildInfoCard(
              context,
              children: [
                _buildInfoRow(MachineryStrings.vendorName, _machine.rentedDetails!.vendorName),
                _buildInfoRow(
                    'Vendor Contact', _machine.rentedDetails!.vendorContact),
                _buildInfoRow(
                    'Agreement Number', _machine.rentedDetails!.agreementNo),
                _buildInfoRow(
                    'Rental Rate', '₹${_machine.rentedDetails!.rentalRate} / month',
                    isBold: true),
                _buildInfoRow(MachineryStrings.startDate,
                    DateFormat('dd MMM yyyy').format(_machine.rentedDetails!.startDate)),
                _buildInfoRow(MachineryStrings.agreementExpiry,
                    DateFormat('dd MMM yyyy').format(_machine.rentedDetails!.endDate)),
                _buildInfoRow(MachineryStrings.minBillingHours,
                    '${_machine.rentedDetails!.minBillingHours} hrs/month'),
              ],
            ),
          ],

          const SizedBox(height: 16),

          const AppSectionHeader(
            title: MachineryStrings.recentOperationsAudits,
            badge: MachineryStrings.history,
          ),
          const SizedBox(height: 8),
          if (historyOps.isEmpty &&
              historyBreakdowns.isEmpty &&
              historyInspections.isEmpty)
            const CommonEmptyState(
              icon: Icons.history_rounded,
              title: MachineryStrings.noRecentHistory,
              message: MachineryStrings.operationalLogsWillAppearHereOnceStarted,
            )
          else ...[
            ...historyInspections.map((insp) => _buildHistoryTile(
                  icon: Icons.checklist_rounded,
                  color: AppPalette.success,
                  title: 'Daily Pre-Op Inspection (${insp.result.label})',
                  subtitle:
                      'Inspected by ${insp.inspectorName} • Meter: ${insp.hourMeter} hrs',
                  date: dateFormat.format(insp.inspectionDateTime),
                )),
            ...historyOps.map((op) => _buildHistoryTile(
                  icon: Icons.play_circle_fill,
                  color: Colors.blue,
                  title: op.isClosed
                      ? 'Operation Closed (${op.netRunningHours} hrs logged)'
                      : 'Active Operation in Progress',
                  subtitle:
                      'Operator: ${op.operatorName} • ${op.workDescription}',
                  date: dateFormat.format(op.startDateTime),
                )),
            ...historyBreakdowns.map((bd) => _buildHistoryTile(
                  icon: Icons.warning_rounded,
                  color: AppPalette.danger,
                  title: 'Breakdown Ticket #${bd.ticketNo}',
                  subtitle: '${bd.category.label} - ${bd.problemDescription}',
                  date: dateFormat.format(bd.breakdownDateTime),
                )),
          ],

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: MachineryStrings.logInspection,
                  icon: Icons.checklist_rounded,
                  isOutlined: true,
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (_) => DailyInspectionScreen(
                              preselectedMachine: _machine,
                            ),
                          ),
                        )
                        .then((_) => _refresh());
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: MachineryStrings.reportBreakdown,
                  icon: Icons.car_crash_rounded,
                  color: AppPalette.danger,
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReportBreakdownScreen(
                              preselectedMachine: _machine,
                            ),
                          ),
                        )
                        .then((_) => _refresh());
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context,
      {required List<Widget> children}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String date,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
