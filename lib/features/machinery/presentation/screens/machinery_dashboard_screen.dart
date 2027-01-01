import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/add_machinery_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_inbox_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_details_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_qr_scanner_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_fuel_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_form_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_register_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/operator_register_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_image_widget.dart';
import 'package:sarjan_construction/features/notifications/presentation/widgets/notification_bell_button.dart';

class MachineryDashboardScreen extends StatefulWidget {
  const MachineryDashboardScreen({super.key});

  @override
  State<MachineryDashboardScreen> createState() =>
      _MachineryDashboardScreenState();
}

class _MachineryDashboardScreenState extends State<MachineryDashboardScreen> {
  final _onboardingRepo =
      ServiceLocator.instance.get<MachineryOnboardingRepository>();
  final _bookingRepo = ServiceLocator.instance.get<MachineryBookingRepository>();
  final _operatorRepo =
      ServiceLocator.instance.get<MachineryOperatorRepository>();

  bool _loading = true;
  String? _error;

  List<MachineRecord> _machines = const [];
  List<MachineryBookingRequestItem> _bookings = const [];
  List<MachineryOperatorRecord> _operators = const [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final machinesFuture = _onboardingRepo.listMachines(limit: 100);
    final deptsFuture = _onboardingRepo.listDepartments(category: 'MACHINERY');
    final operatorsFuture = _operatorRepo.listOperators(limit: 100);

    final deptsRes = await deptsFuture;
    String? machDeptId;
    deptsRes.fold(
      (_) {},
      (list) {
        if (list.isNotEmpty) machDeptId = list.first.id;
      },
    );

    final bookingsFuture = _bookingRepo.getInbox(
      departmentId: machDeptId,
      limit: 50,
    );

    final machinesRes = await machinesFuture;
    final bookingsRes = await bookingsFuture;
    final operatorsRes = await operatorsFuture;

    if (!mounted) return;

    String? err;
    List<MachineRecord> machines = const [];
    List<MachineryBookingRequestItem> bookings = const [];
    List<MachineryOperatorRecord> operators = const [];

    machinesRes.fold(
      (f) => err = f.message,
      (page) => machines = page.items,
    );
    bookingsRes.fold(
      (f) => err ??= f.message,
      (page) => bookings = page.items,
    );
    operatorsRes.fold(
      (f) => err ??= f.message,
      (page) => operators = page.items,
    );

    setState(() {
      _machines = machines;
      _bookings = bookings;
      _operators = operators;
      _error = machines.isEmpty && bookings.isEmpty && operators.isEmpty
          ? err
          : null;
      _loading = false;
    });
  }

  Future<void> _openAndRefresh(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (mounted) await _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    AuthUser? currentUser;
    try {
      currentUser = context.watch<AuthBloc>().state.user;
    } catch (_) {
      currentUser = null;
    }

    final totalMachines = _machines.length;
    final registeredCount =
        _machines.where((m) => m.status == MachineStatus.registered).length;
    final pendingOnboarding = _machines
        .where(
          (m) =>
              m.status == MachineStatus.draft ||
              m.status == MachineStatus.submitted ||
              m.status == MachineStatus.underReview ||
              m.status == MachineStatus.returned,
        )
        .length;

    final companyOwned = _machines
        .where((m) => m.ownershipType == MachineOwnershipType.companyOwned)
        .length;
    final rented = _machines
        .where((m) => m.ownershipType == MachineOwnershipType.rented)
        .length;
    final clientProvided = _machines
        .where((m) => m.ownershipType == MachineOwnershipType.clientProvided)
        .length;
    final subProvided = _machines
        .where(
          (m) => m.ownershipType == MachineOwnershipType.subcontractorProvided,
        )
        .length;

    final pendingBookings = _bookings
        .where(
          (b) =>
              b.status == MachineryRequestStatus.submitted ||
              b.status == MachineryRequestStatus.underReview ||
              b.status == MachineryRequestStatus.clarificationRequired,
        )
        .length;
    final acceptedBookings = _bookings
        .where((b) => b.status == MachineryRequestStatus.accepted)
        .length;

    final activeOperators = _operators
        .where((o) => o.eligibility == OperatorEligibilityStatus.active)
        .length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => MainNavScreen.openUserDrawer(context),
          icon: CircleAvatar(
            radius: 16,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              (currentUser?.name.isNotEmpty ?? false)
                  ? currentUser!.name[0].toUpperCase()
                  : 'M',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        title: GestureDetector(
          onTap: () => MainNavScreen.openUserDrawer(context),
          child: Column(
            children: [
              Text(
                'Dashboard',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Machinery • Bookings • Operators',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        centerTitle: true,
        actions: [
          const NotificationBellButton(),
          IconButton(
            tooltip: 'Scan QR Card',
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => _openAndRefresh(const MachineQrScannerScreen()),
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _loadDashboard,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 12),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppPalette.danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppPalette.danger.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppPalette.danger,
                  ),
                ),
              ),
            _buildHeroSummaryCard(
              isDark: isDark,
              totalMachines: totalMachines,
              registeredCount: registeredCount,
              pendingBookings: pendingBookings,
              activeOperators: activeOperators,
            ),
            const SizedBox(height: 16),
            const AppSectionHeader(title: 'Quick Actions', badge: 'Live'),
            const SizedBox(height: 8),
            _buildQuickActionsGrid(context, isDark),
            const SizedBox(height: 18),
            const AppSectionHeader(title: 'Fleet Summary', badge: 'Ownership'),
            const SizedBox(height: 8),
            _buildOwnershipSummary(
              isDark: isDark,
              companyOwned: companyOwned,
              rented: rented,
              clientProvided: clientProvided,
              subProvided: subProvided,
              pendingOnboarding: pendingOnboarding,
              acceptedBookings: acceptedBookings,
            ),
            const SizedBox(height: 18),
            AppSectionHeader(
              title: 'Recent Bookings',
              badge: '${_bookings.length}',
            ),
            const SizedBox(height: 8),
            if (_bookings.isEmpty)
              _buildEmptyCard(
                isDark: isDark,
                icon: Icons.move_to_inbox_outlined,
                message: _loading
                    ? 'Loading booking requests...'
                    : 'No booking requests yet.',
              )
            else ...[
              ..._bookings.take(3).map((b) => _buildBookingTile(b, isDark)),
              if (_bookings.length > 3)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () =>
                        _openAndRefresh(const MachineBookingInboxScreen()),
                    icon: const Text(
                      'See More',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    label: const Icon(Icons.arrow_forward_rounded, size: 16),
                  ),
                ),
            ],
            const SizedBox(height: 18),
            AppSectionHeader(
              title: 'Recent Machines',
              badge: '${_machines.length}',
            ),
            const SizedBox(height: 8),
            if (_machines.isEmpty)
              _buildEmptyCard(
                isDark: isDark,
                icon: Icons.precision_manufacturing_outlined,
                message: _loading
                    ? 'Loading machines...'
                    : 'No machines registered yet.',
              )
            else ...[
              ..._machines.take(3).map((m) => _buildMachineTile(m, isDark)),
              if (_machines.length > 3)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () =>
                        _openAndRefresh(const MachineryRegisterScreen()),
                    icon: const Text(
                      'See More',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    label: const Icon(Icons.arrow_forward_rounded, size: 16),
                  ),
                ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSummaryCard({
    required bool isDark,
    required int totalMachines,
    required int registeredCount,
    required int pendingBookings,
    required int activeOperators,
  }) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final darkStart = Color.lerp(primary, theme.colorScheme.onSurface, 0.28) ?? primary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [theme.cardColor, theme.scaffoldBackgroundColor]
              : [darkStart, primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.precision_manufacturing_rounded,
                  color: Colors.amber,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fleet Overview',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Live operational status',
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _heroStat('Total Fleet', '$totalMachines', Colors.white),
              _heroStat('Registered', '$registeredCount', Colors.greenAccent),
              _heroStat('Pending Req.', '$pendingBookings', Colors.amberAccent),
              _heroStat('Operators', '$activeOperators', Colors.lightBlueAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 10.5),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context, bool isDark) {
    final actions = <_DashAction>[
      _DashAction(
        label: 'Add Machine',
        subtitle: 'Onboard asset',
        icon: Icons.add_box_outlined,
        color: const Color(0xFF2563EB),
        onTap: () => _openAndRefresh(const AddMachineryScreen()),
      ),
      _DashAction(
        label: 'Fleet Register',
        subtitle: 'Search & view',
        icon: Icons.commute_rounded,
        color: const Color(0xFF0D9488),
        onTap: () => _openAndRefresh(const MachineryRegisterScreen()),
      ),
      _DashAction(
        label: 'Bookings',
        subtitle: 'Review inbox',
        icon: Icons.move_to_inbox_rounded,
        color: const Color(0xFF059669),
        onTap: () => _openAndRefresh(const MachineBookingInboxScreen()),
      ),
      _DashAction(
        label: 'Operators',
        subtitle: 'Manage staff',
        icon: Icons.badge_outlined,
        color: const Color(0xFF0284C7),
        onTap: () => _openAndRefresh(const OperatorRegisterScreen()),
      ),
      _DashAction(
        label: 'Add Operator',
        subtitle: 'New profile',
        icon: Icons.person_add_alt_1_outlined,
        color: const Color(0xFF7C3AED),
        onTap: () => _openAndRefresh(const MachineryOperatorFormScreen()),
      ),
      _DashAction(
        label: 'Scan QR Card',
        subtitle: 'Lookup machine',
        icon: Icons.qr_code_scanner_rounded,
        color: const Color(0xFFEA580C),
        onTap: () => _openAndRefresh(const MachineQrScannerScreen()),
      ),
      _DashAction(
        label: 'Fuel & Tanks',
        subtitle: 'Direct issue',
        icon: Icons.local_gas_station_rounded,
        color: const Color(0xFFD97706),
        onTap: () => _openAndRefresh(const MachineryFuelScreen()),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.98,
      ),
      itemBuilder: (_, index) {
        final item = actions[index];
        return Material(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: item.onTap,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.grey.shade200,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(item.icon, color: item.color, size: 21),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOwnershipSummary({
    required bool isDark,
    required int companyOwned,
    required int rented,
    required int clientProvided,
    required int subProvided,
    required int pendingOnboarding,
    required int acceptedBookings,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _summaryChip('Company Owned', companyOwned, Colors.blue),
              const SizedBox(width: 8),
              _summaryChip('Rented', rented, Colors.teal),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _summaryChip('Client Provided', clientProvided, Colors.indigo),
              const SizedBox(width: 8),
              _summaryChip('Subcontractor', subProvided, Colors.deepPurple),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _summaryChip(
                'Pending Onboarding',
                pendingOnboarding,
                Colors.orange,
              ),
              const SizedBox(width: 8),
              _summaryChip(
                'Accepted Bookings',
                acceptedBookings,
                AppPalette.success,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingTile(MachineryBookingRequestItem req, bool isDark) {
    final statusColor = switch (req.status) {
      MachineryRequestStatus.accepted => AppPalette.success,
      MachineryRequestStatus.submitted => Colors.blue,
      MachineryRequestStatus.underReview => Colors.indigo,
      MachineryRequestStatus.clarificationRequired => Colors.deepOrange,
      MachineryRequestStatus.onHold => Colors.orange,
      MachineryRequestStatus.rejected ||
      MachineryRequestStatus.cancelled => AppPalette.danger,
      _ => Colors.blueGrey,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        dense: true,
        onTap: () => _openAndRefresh(
          MachineBookingDetailScreen(requestId: req.id, initialItem: req),
        ),
        leading: MachineryImageThumbnail(
          imagePath: req.machine?.primaryPhotoUrl ?? '',
          width: 42,
          height: 42,
          borderRadius: BorderRadius.circular(8),
        ),
        title: Text(
          '${req.code} • ${req.workTitle}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            if (req.machineName != null && req.machineName!.isNotEmpty)
              req.machineName!,
            if (req.requestingDepartmentName != null &&
                req.requestingDepartmentName!.isNotEmpty)
              req.requestingDepartmentName!,
          ].join(' • '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            req.status.label,
            style: TextStyle(
              color: statusColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMachineTile(MachineRecord machine, bool isDark) {
    final statusColor = machine.status == MachineStatus.registered
        ? AppPalette.success
        : machine.status == MachineStatus.cancelled
            ? AppPalette.danger
            : Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        dense: true,
        onTap: () => _openAndRefresh(
          MachineDetailsScreen(machineId: machine.id, initialRecord: machine),
        ),
        leading: MachineryImageThumbnail(
          imagePath: machine.primaryPhotoUrl ?? '',
          width: 42,
          height: 42,
          borderRadius: BorderRadius.circular(8),
        ),
        title: Text(
          machine.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${machine.code} • ${machine.ownershipType.label}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            machine.status.label,
            style: TextStyle(
              color: statusColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCard({
    required bool isDark,
    required IconData icon,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          const SizedBox(width: 10),
          Text(
            message,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _DashAction {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DashAction({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
