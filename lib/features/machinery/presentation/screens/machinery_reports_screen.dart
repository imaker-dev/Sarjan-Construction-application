import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/machinery/data/repositories/machinery_repository_impl.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class MachineryReportsScreen extends StatefulWidget {
  const MachineryReportsScreen({super.key});

  @override
  State<MachineryReportsScreen> createState() => _MachineryReportsScreenState();
}

class _MachineryReportsScreenState extends State<MachineryReportsScreen>
    with SingleTickerProviderStateMixin {
  final MachineryRepository _repo = MachineryRepository();
  late TabController _tabController;
  String _selectedPeriod = 'This Month';
  String _selectedProject = 'All Projects';

  final List<String> _periods = [
    'Today',
    'This Week',
    'This Month',
    'This Quarter',
    'Year-to-Date',
  ];

  final List<String> _projects = [
    'All Projects',
    'Sarjan Heights Highrise Tower',
    'Sarjan Enclave Commercial Hub',
    'Sarjan Industrial Logistics Park',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _triggerExport(String format) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              format == 'PDF'
                  ? Icons.picture_as_pdf_rounded
                  : Icons.table_chart_rounded,
              color: format == 'PDF' ? AppPalette.danger : AppPalette.success,
            ),
            const SizedBox(width: 10),
            Text('Export Report ($format)'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Generating comprehensive ${_tabNames[_tabController.index]} report for $_selectedPeriod.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            Text(
              'Filter Scope: $_selectedProject',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(MachineryStrings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppPalette.success,
                  content: Text(
                    'Machinery_${_tabNames[_tabController.index]}_$_selectedPeriod.$format generated successfully! Ready for download.',
                  ),
                ),
              );
            },
            child: const Text(MachineryStrings.btnDownloadReport),
          ),
        ],
      ),
    );
  }

  static const List<String> _tabNames = [
    'Fleet Utilization',
    'Fuel Analytics',
    'Maintenance & Breakdown',
    'Rented Expenditure',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              MachineryStrings.reportsTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              MachineryStrings.reportsSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: MachineryStrings.btnExportReport,
            onSelected: (val) => _triggerExport(val),
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'PDF',
                child: Row(
                  children: [
                    Icon(
                      Icons.picture_as_pdf_rounded,
                      color: AppPalette.danger,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(MachineryStrings.exportPdf),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'XLSX',
                child: Row(
                  children: [
                    Icon(
                      Icons.table_view_rounded,
                      color: AppPalette.success,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(MachineryStrings.exportExcel),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'CSV',
                child: Row(
                  children: [
                    Icon(
                      Icons.code_rounded,
                      color: AppPalette.primary,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(MachineryStrings.exportCsv),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppPalette.primary,
          labelColor: AppPalette.primary,
          unselectedLabelColor: theme.colorScheme.onSurface.withValues(
            alpha: 0.6,
          ),
          tabs: const [
            Tab(
              icon: Icon(Icons.speed_rounded, size: 20),
              text: MachineryStrings.tabUtilization,
            ),
            Tab(
              icon: Icon(Icons.local_gas_station_rounded, size: 20),
              text: MachineryStrings.tabFuel,
            ),
            Tab(
              icon: Icon(Icons.build_circle_outlined, size: 20),
              text: MachineryStrings.tabMaintenanceBreakdown,
            ),
            Tab(
              icon: Icon(Icons.currency_rupee_rounded, size: 20),
              text: MachineryStrings.tabRented,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedPeriod,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: _periods
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Text(
                              p,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedPeriod = val);
                    },
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedProject,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: _projects
                        .map(
                          (proj) => DropdownMenuItem(
                            value: proj,
                            child: Text(
                              proj,
                              style: theme.textTheme.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedProject = val);
                    },
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildUtilizationReportTab(),
                _buildFuelReportTab(),
                _buildMaintenanceReportTab(),
                _buildRentedExpenditureTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUtilizationReportTab() {
    final theme = Theme.of(context);
    final machines = _repo.machinery;
    final totalRunning = machines
        .where((m) => m.status == MachineryStatus.running)
        .length;
    final totalIdle = machines
        .where((m) => m.status == MachineryStatus.idle)
        .length;
    final totalAvailable = machines
        .where((m) => m.status == MachineryStatus.available)
        .length;
    final totalBreakdown = machines
        .where((m) => m.status == MachineryStatus.breakdown)
        .length;

    final overallUtilization = machines.isEmpty
        ? 0.0
        : ((totalRunning + (totalAvailable * 0.4)) / machines.length) * 100;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryHeaderCard(
          title: MachineryStrings.fleetOperatingEfficiency,
          mainMetric: '${overallUtilization.toStringAsFixed(1)}%',
          subtitle:
              'Average daily utilization across ${machines.length} active machines',
          color: AppPalette.primary,
          icon: Icons.trending_up_rounded,
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.running,
                value: '$totalRunning',
                subtitle: MachineryStrings.activeNow,
                color: AppPalette.success,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.kpiAvailable,
                value: '$totalAvailable',
                subtitle: MachineryStrings.standby,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.idleFleet,
                value: '$totalIdle',
                subtitle: MachineryStrings.noAllocation,
                color: Colors.amber.shade800,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.actionBreakdown,
                value: '$totalBreakdown',
                subtitle: MachineryStrings.offline,
                color: AppPalette.danger,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        const AppSectionHeader(
          title: MachineryStrings.categoryWiseOperatingHours,
          trailing: Text(MachineryStrings.cumulative),
        ),

        const SizedBox(height: 10),

        _buildProgressBarRow(
          label: MachineryStrings.hydraulicExcavators2Units,
          value: '48.5 hrs',
          percent: 0.88,
          color: AppPalette.primary,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.backhoeLoaders1Unit,
          value: '36.2 hrs',
          percent: 0.72,
          color: Colors.indigo,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.mobileHydraCranes1Unit,
          value: '22.0 hrs',
          percent: 0.55,
          color: Colors.teal,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.transitMixers1Unit,
          value: '31.4 hrs',
          percent: 0.68,
          color: Colors.orange.shade800,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.silentDgGensets1Unit,
          value: '42.0 hrs',
          percent: 0.84,
          color: Colors.green.shade700,
        ),

        const SizedBox(height: 20),

        const AppSectionHeader(
          title: MachineryStrings.idleMachineOptimizationMach055,
          badge: MachineryStrings.recommendation,
        ),
        const SizedBox(height: 8),

        Card(
          elevation: 0,
          color: Colors.amber.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.amber.withValues(alpha: 0.3)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  color: Colors.amber.shade900,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        MachineryStrings.reallocationOpportunity,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        MachineryStrings
                            .cat120GcMotorGraderIsIdleAtCentralDepotS,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildFuelReportTab() {
    final vouchers = _repo.dieselVouchers;
    final totalLiters = vouchers.fold<double>(
      0.0,
      (acc, v) => acc + v.issuedQuantityLiters,
    );
    const avgBurnRate = 14.8;
    const dieselPriceEstimate = 92.5;
    final totalFuelCost = totalLiters * dieselPriceEstimate;
    final currencyFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryHeaderCard(
          title: MachineryStrings.totalDieselIssued,
          mainMetric: '${totalLiters.toStringAsFixed(0)} Liters',
          subtitle:
              'Estimated fuel expense: ${currencyFormat.format(totalFuelCost)} (@ ₹92.5/L)',
          color: Colors.amber.shade800,
          icon: Icons.local_gas_station_rounded,
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.fuelBurnRate,
                value: '$avgBurnRate L/hr',
                subtitle: MachineryStrings.fleetAverage,
                color: AppPalette.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.vouchersIssued,
                value: '${vouchers.length}',
                subtitle: MachineryStrings.verifiedSlips,
                color: AppPalette.success,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        const AppSectionHeader(
          title: MachineryStrings.equipmentFuelIntensityIndex,
          trailing: Text(MachineryStrings.consumptionRate),
        ),
        const SizedBox(height: 10),

        _buildProgressBarRow(
          label: MachineryStrings.tataHitachiEx200LcExcavator,
          value: '18.5 L/hr',
          percent: 0.92,
          color: Colors.amber.shade900,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.cumminsSilentDgGenset125Kva,
          value: '16.0 L/hr',
          percent: 0.80,
          color: Colors.orange.shade800,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.ashokLeyland2820TransitMixer,
          value: '14.2 L/hr',
          percent: 0.71,
          color: AppPalette.primary,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.jcb3dxSuperBackhoeLoader,
          value: '8.5 L/hr',
          percent: 0.45,
          color: AppPalette.success,
        ),

        const SizedBox(height: 20),

        const AppSectionHeader(
          title: MachineryStrings.recentDieselVouchersAuditLog,
        ),
        const SizedBox(height: 8),

        ...vouchers.map((v) => _buildVoucherListTile(v)),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildMaintenanceReportTab() {
    final jobs = _repo.maintenanceJobs;
    final breakdowns = _repo.breakdowns;
    final totalJobs = jobs.length;
    final completedJobs = jobs
        .where((j) => j.status == MaintenanceStatus.completed)
        .length;
    final resolvedBreakdowns = breakdowns.where((b) => b.isResolved).length;

    final totalActualCost = jobs.fold<double>(
      0.0,
      (acc, j) => acc + j.actualCost,
    );

    final currencyFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryHeaderCard(
          title: MachineryStrings.maintenanceExpenditure,
          mainMetric: currencyFormat.format(totalActualCost),
          subtitle:
              '$completedJobs of $totalJobs work orders completed successfully',
          color: Colors.indigo,
          icon: Icons.engineering_rounded,
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.breakdownTickets,
                value: '${breakdowns.length}',
                subtitle: '$resolvedBreakdowns resolved',
                color: AppPalette.danger,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.scheduledJobs,
                value: '$totalJobs',
                subtitle: MachineryStrings.preventivePm,
                color: AppPalette.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.mttr,
                value: '4.2 hrs',
                subtitle: MachineryStrings.meanRepairTime,
                color: AppPalette.success,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        const AppSectionHeader(
          title: MachineryStrings.breakdownRootCauseDistribution,
        ),
        const SizedBox(height: 10),

        _buildProgressBarRow(
          label: MachineryStrings.hydraulicSystemHoses,
          value: '45%',
          percent: 0.45,
          color: AppPalette.danger,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.electricalAlternator,
          value: '25%',
          percent: 0.25,
          color: Colors.amber.shade800,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.engineOverheatingCoolant,
          value: '18%',
          percent: 0.18,
          color: Colors.orange.shade800,
        ),
        _buildProgressBarRow(
          label: MachineryStrings.pneumaticBrakingSystems,
          value: '12%',
          percent: 0.12,
          color: Colors.teal,
        ),

        const SizedBox(height: 20),

        const AppSectionHeader(title: MachineryStrings.topReplacedSpareParts),
        const SizedBox(height: 8),

        _buildPartTile(
          MachineryStrings.mainHydraulicReturnFilter10Micron,
          MachineryStrings.qty6,
          '₹18,400',
        ),
        _buildPartTile(
          MachineryStrings.alternatorDriveVBeltSet,
          MachineryStrings.qty4,
          '₹5,200',
        ),
        _buildPartTile(
          MachineryStrings.excavatorHeavyDutyBucketTeethPins,
          MachineryStrings.qty12,
          '₹9,600',
        ),
        _buildPartTile(
          MachineryStrings.txt15w40Ci4EngineOil210lDrum,
          MachineryStrings.qty2,
          '₹72,000',
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildRentedExpenditureTab() {
    final rentedMachines = _repo.machinery
        .where((m) => m.ownership == MachineryOwnership.rented)
        .toList();

    double totalMonthlyRental = 0.0;
    for (final m in rentedMachines) {
      if (m.rentedDetails != null) {
        final rate = m.rentedDetails!.rentalRate;
        if (m.rentedDetails!.rateType == 'Monthly') {
          totalMonthlyRental += rate;
        } else if (m.rentedDetails!.rateType == 'Hourly') {
          totalMonthlyRental += rate * 200;
        }
      }
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryHeaderCard(
          title: MachineryStrings.monthlyRentalOutflow,
          mainMetric: currencyFormat.format(totalMonthlyRental),
          subtitle:
              'Committed to ${rentedMachines.length} external rented assets',
          color: Colors.teal.shade800,
          icon: Icons.currency_rupee_rounded,
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.tabRented,
                value: '${rentedMachines.length} Units',
                subtitle: MachineryStrings.activeLeases,
                color: AppPalette.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                title: MachineryStrings.offHiredSavings,
                value: '₹84,000',
                subtitle: MachineryStrings.earlyReturns,
                color: AppPalette.success,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        const AppSectionHeader(
          title: MachineryStrings.activeVendorRentalAgreements,
        ),
        const SizedBox(height: 8),

        ...rentedMachines.map((m) {
          final r = m.rentedDetails;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300),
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
                          r?.vendorName ?? 'Vendor Unspecified',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppPalette.primary,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${currencyFormat.format(r?.rentalRate ?? 0)} / ${r?.rateType}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppPalette.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    m.machineName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Agreement: ${r?.agreementNo ?? "N/A"} • Ends: ${r?.endDate != null ? DateFormat("dd MMM yyyy").format(r!.endDate) : "Ongoing"}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildSummaryHeaderCard({
    required String title,
    required String mainMetric,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mainMetric,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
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
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 11,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBarRow({
    required String label,
    required String value,
    required double percent,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 7,
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoucherListTile(DieselIssueVoucher v) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd MMM, hh:mm a');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.local_gas_station_rounded,
            color: Colors.amber.shade900,
            size: 18,
          ),
        ),
        title: Text(
          '${v.issuedQuantityLiters} L Issued • ${v.machineName}',
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          'Slip: ${v.slipReceiptNo} • By: ${v.issuedBy} • ${dateFormat.format(v.issueDateTime)}',
          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildPartTile(String partName, String qty, String cost) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: const Icon(
          Icons.settings_suggest_rounded,
          color: AppPalette.primary,
          size: 20,
        ),
        title: Text(
          partName,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              cost,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppPalette.primary,
              ),
            ),
            Text(
              qty,
              style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}
