import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_dashboard_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_dashboard_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/add_machinery_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/completion_review_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/fuel_storage_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_booking_inbox_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_details_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machine_qr_scanner_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_fuel_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_detail_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_form_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_register_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/operator_register_screen.dart';
import 'package:sarjan_construction/features/machinery/presentation/widgets/machinery_dashboard_drilldowns.dart';
import 'package:sarjan_construction/features/notifications/presentation/widgets/notification_bell_button.dart';

class MachineryDashboardScreen extends StatefulWidget {
  const MachineryDashboardScreen({super.key});

  @override
  State<MachineryDashboardScreen> createState() =>
      _MachineryDashboardScreenState();
}

class _MachineryDashboardScreenState extends State<MachineryDashboardScreen> {
  final _repo = ServiceLocator.instance.get<MachineryDashboardRepository>();

  // Filter / period state (window strictly bounded <= 93 days by API).
  String? _selectedSiteId;
  int _periodDays = 30;
  int _requestEpoch = 0;

  // Per-section live state & loading flags so every API renders progressively.
  MachineryDashboardFilters? _filters;
  MachineryDashboardOverview? _overview;
  MachineryFleetSummary? _fleet;
  MachineryFleetMachinePage? _fleetMachines;
  MachineryBookingsSummary? _bookings;
  MachineryOperatorsSummary? _operators;
  MachineryFuelSummary? _fuel;
  MachineryActionRequiredPage? _actionRequired;
  MachineryActivityPage? _activity;

  bool _overviewLoaded = false;
  bool _fleetLoaded = false;
  bool _fleetMachinesLoaded = false;
  bool _bookingsLoaded = false;
  bool _operatorsLoaded = false;
  bool _fuelLoaded = false;
  bool _actionsLoaded = false;
  bool _activityLoaded = false;

  String? _topError;
  Timer? _pollTimer;

  // Active drilldown status chip inside Fleet card.
  String? _activeFleetStatusFilter;

  MachineryDashboardQuery _buildQuery({int? limit}) {
    final to = DateTime.now().toUtc();
    final clampedDays = _periodDays.clamp(1, 92);
    final from = to.subtract(Duration(days: clampedDays));
    return MachineryDashboardQuery(
      siteId: _selectedSiteId,
      from: from,
      to: to,
      dueWithinDays: 30,
      limit: limit,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadAllSections();
    // Bounded 60s silent poll for /fuel per API spec.
    _pollTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (!mounted) return;
      _pollFuel();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _pollFuel() async {
    final epoch = _requestEpoch;
    final query = _buildQuery();
    final fuelRes = await _repo.getFuel(query: query);
    if (!mounted || epoch != _requestEpoch) return;
    fuelRes.fold((_) {}, (data) {
      setState(() {
        _fuel = data;
        _fuelLoaded = true;
      });
    });
  }

  Future<void> _loadAllSections({bool keepExisting = false}) async {
    final epoch = ++_requestEpoch;
    final baseQuery = _buildQuery();

    if (!keepExisting) {
      setState(() {
        _topError = null;
        _overviewLoaded = false;
        _fleetLoaded = false;
        _fleetMachinesLoaded = false;
        _bookingsLoaded = false;
        _operatorsLoaded = false;
        _fuelLoaded = false;
        _actionsLoaded = false;
        _activityLoaded = false;
      });
    } else {
      setState(() => _topError = null);
    }

    // Fire ALL 10 dashboard endpoints independently so every section updates
    // immediately as its own response arrives.
    unawaited(
      _repo.getFilters(query: baseQuery).then((res) {
        if (!mounted || epoch != _requestEpoch) return;
        res.fold((_) {}, (data) => setState(() => _filters = data));
      }),
    );

    final overviewFuture = _repo.getOverview(query: baseQuery).then((res) {
      if (!mounted || epoch != _requestEpoch) return;
      res.fold(
        (f) => setState(() {
          _overviewLoaded = true;
          _topError ??= f.message;
        }),
        (data) => setState(() {
          _overview = data;
          _overviewLoaded = true;
        }),
      );
    });

    final actionsFuture = _repo
        .getActionRequired(query: baseQuery.copyWith(limit: 10))
        .then((res) {
      if (!mounted || epoch != _requestEpoch) return;
      res.fold(
        (_) => setState(() => _actionsLoaded = true),
        (data) => setState(() {
          _actionRequired = data;
          _actionsLoaded = true;
        }),
      );
    });

    final fleetFuture = _repo.getFleet(query: baseQuery).then((res) {
      if (!mounted || epoch != _requestEpoch) return;
      res.fold(
        (_) => setState(() => _fleetLoaded = true),
        (data) => setState(() {
          _fleet = data;
          _fleetLoaded = true;
        }),
      );
    });

    final fleetMachinesFuture = _repo
        .getFleetMachines(
          query: baseQuery.copyWith(
            availabilityNow: _activeFleetStatusFilter,
            limit: 5,
          ),
        )
        .then((res) {
      if (!mounted || epoch != _requestEpoch) return;
      res.fold(
        (_) => setState(() => _fleetMachinesLoaded = true),
        (data) => setState(() {
          _fleetMachines = data;
          _fleetMachinesLoaded = true;
        }),
      );
    });

    final bookingsFuture = _repo.getBookings(query: baseQuery).then((res) {
      if (!mounted || epoch != _requestEpoch) return;
      res.fold(
        (_) => setState(() => _bookingsLoaded = true),
        (data) => setState(() {
          _bookings = data;
          _bookingsLoaded = true;
        }),
      );
    });

    final operatorsFuture = _repo
        .getOperators(query: baseQuery.copyWith(limit: 5))
        .then((res) {
      if (!mounted || epoch != _requestEpoch) return;
      res.fold(
        (_) => setState(() => _operatorsLoaded = true),
        (data) => setState(() {
          _operators = data;
          _operatorsLoaded = true;
        }),
      );
    });

    final fuelFuture = _repo.getFuel(query: baseQuery).then((res) {
      if (!mounted || epoch != _requestEpoch) return;
      res.fold(
        (_) => setState(() => _fuelLoaded = true),
        (data) => setState(() {
          _fuel = data;
          _fuelLoaded = true;
        }),
      );
    });

    final activityFuture = _repo
        .getActivity(query: baseQuery.copyWith(limit: 6))
        .then((res) {
      if (!mounted || epoch != _requestEpoch) return;
      res.fold(
        (_) => setState(() => _activityLoaded = true),
        (data) => setState(() {
          _activity = data;
          _activityLoaded = true;
        }),
      );
    });

    await Future.wait([
      overviewFuture,
      actionsFuture,
      fleetFuture,
      fleetMachinesFuture,
      bookingsFuture,
      operatorsFuture,
      fuelFuture,
      activityFuture,
    ]);
  }

  Future<void> _reloadPeriodSections() async {
    final epoch = _requestEpoch;
    final q = _buildQuery();
    setState(() {
      _bookingsLoaded = false;
      _operatorsLoaded = false;
      _fuelLoaded = false;
    });
    await Future.wait([
      _repo.getBookings(query: q).then((res) {
        if (!mounted || epoch != _requestEpoch) return;
        res.fold(
          (_) => setState(() => _bookingsLoaded = true),
          (d) => setState(() {
            _bookings = d;
            _bookingsLoaded = true;
          }),
        );
      }),
      _repo.getOperators(query: q.copyWith(limit: 5)).then((res) {
        if (!mounted || epoch != _requestEpoch) return;
        res.fold(
          (_) => setState(() => _operatorsLoaded = true),
          (d) => setState(() {
            _operators = d;
            _operatorsLoaded = true;
          }),
        );
      }),
      _repo.getFuel(query: q).then((res) {
        if (!mounted || epoch != _requestEpoch) return;
        res.fold(
          (_) => setState(() => _fuelLoaded = true),
          (d) => setState(() {
            _fuel = d;
            _fuelLoaded = true;
          }),
        );
      }),
    ]);
  }

  Future<void> _filterFleetMachinesByStatus(String? status) async {
    final next = _activeFleetStatusFilter == status ? null : status;
    setState(() {
      _activeFleetStatusFilter = next;
      _fleetMachinesLoaded = false;
    });
    final res = await _repo.getFleetMachines(
      query: _buildQuery(limit: 5).copyWith(
        availabilityNow: next,
        clearAvailabilityNow: next == null,
      ),
    );
    if (!mounted) return;
    res.fold(
      (_) => setState(() => _fleetMachinesLoaded = true),
      (page) => setState(() {
        _fleetMachines = page;
        _fleetMachinesLoaded = true;
      }),
    );
  }

  void _openTabOrPush(int tabIndex, Widget fallback) {
    if (MainNavScreen.openMachineryTab(context, tabIndex)) return;
    _openAndRefresh(fallback);
  }

  Future<void> _openAndRefresh(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (mounted) await _loadAllSections(keepExisting: true);
  }

  void _openSitePicker() {
    final sites = _filters?.sites ?? const [];
    if (sites.isEmpty) return;
    AppBottomSheet.show<void>(
      context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Select Site',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(ctx).height * 0.5,
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      _siteOptionTile(
                        ctx,
                        title: 'All Covered Sites',
                        subtitle:
                            '${_overview?.coverage.siteCount ?? sites.length} authorized site(s)',
                        isSelected: _selectedSiteId == null,
                        onTap: () {
                          AppBottomSheet.pop<void>(ctx);
                          setState(() => _selectedSiteId = null);
                          _loadAllSections();
                        },
                      ),
                      const SizedBox(height: 8),
                      for (final site in sites) ...[
                        _siteOptionTile(
                          ctx,
                          title: site.name.isNotEmpty ? site.name : site.code,
                          subtitle: site.code.isNotEmpty
                              ? (site.projectName?.isNotEmpty == true
                                  ? '${site.code} • ${site.projectName}'
                                  : site.code)
                              : null,
                          isSelected: _selectedSiteId == site.id,
                          onTap: () {
                            AppBottomSheet.pop<void>(ctx);
                            setState(() => _selectedSiteId = site.id);
                            _loadAllSections();
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _siteOptionTile(
    BuildContext ctx, {
    required String title,
    String? subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(ctx);
    return Material(
      color: isSelected
          ? theme.colorScheme.primary.withValues(alpha: 0.1)
          : theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        leading: Icon(
          Icons.location_on_rounded,
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
        subtitle: subtitle != null
            ? Text(subtitle, style: const TextStyle(fontSize: 11.5))
            : null,
        trailing: isSelected
            ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
            : null,
        onTap: onTap,
      ),
    );
  }

  String _greetingForHour(int hour) {
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user =
        context.select((AuthBloc b) => b.state.user) ?? const AuthUser.empty();

    final sites = _filters?.sites ?? const [];
    final selectedSite = _selectedSiteId == null
        ? null
        : sites.where((s) => s.id == _selectedSiteId).firstOrNull;
    final cards = _overview?.cards ?? const MachineryOverviewCards();
    final isClosedOut = _overview?.coverage.closedOut ?? false;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: theme.colorScheme.primary,
          onRefresh: () => _loadAllSections(keepExisting: true),
          child: CustomScrollView(
            slivers: [
              // 1. Header + Hero Greeting Banner (exact Safety Dashboard style)
              SliverToBoxAdapter(
                child: _buildHeaderAndHero(
                  theme: theme,
                  isDark: isDark,
                  user: user,
                  sites: sites,
                  selectedSite: selectedSite,
                ),
              ),

              if (_topError != null)
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppPalette.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppPalette.danger.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 16,
                          color: AppPalette.danger,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _topError!,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppPalette.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (isClosedOut)
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppPalette.warning.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppPalette.warning.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Text(
                      'Selected site is outside your effective dashboard coverage.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppPalette.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // 2. 4-Card Live KPI Strip
              SliverToBoxAdapter(
                child: _buildLiveKpiStrip(theme, isDark, cards),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 14)),

              // 3. 2-Column Action Required + Today at Fleet (Safety Dashboard mirror)
              SliverToBoxAdapter(
                child: _buildActionAndTodayRow(theme, isDark, cards),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // 4. Quick Actions (4-column grid matching Safety Dashboard)
              SliverToBoxAdapter(
                child: _buildQuickActionsSection(theme, isDark),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // 5. Themed Skyline Banner
              const SliverToBoxAdapter(child: _MachineryFirstBanner()),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // 6. Fleet Status, Readiness & Drilldown (/fleet + /fleet/machines)
              SliverToBoxAdapter(
                child: _buildFleetSection(theme, isDark),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 14)),

              // 7. Period Switcher for Bookings / Operators / Fuel
              SliverToBoxAdapter(
                child: _buildPeriodSelectorBar(theme, isDark),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              // 8. Bookings & Hours (/bookings)
              SliverToBoxAdapter(
                child: _buildBookingsSection(theme, isDark),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 14)),

              // 9. Operators (/operators)
              SliverToBoxAdapter(
                child: _buildOperatorsSection(theme, isDark),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 14)),

              // 11. Fuel, Flows, In-Transit & Consumption (/fuel)
              SliverToBoxAdapter(
                child: _buildFuelSection(theme, isDark),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 14)),

              // 12. Recent Activity Feed (/activity)
              SliverToBoxAdapter(
                child: _buildActivitySection(theme, isDark),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // 13. Separate Screen Tiles (Safety Dashboard footer mirror)
              SliverToBoxAdapter(
                child: _buildOperationsFooter(theme, isDark),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Header & Hero Banner
  // ---------------------------------------------------------------------------
  Widget _buildHeaderAndHero({
    required ThemeData theme,
    required bool isDark,
    required AuthUser user,
    required List<MachineryFilterOption> sites,
    required MachineryFilterOption? selectedSite,
  }) {
    final primary = theme.colorScheme.primary;
    final secondary = theme.colorScheme.secondary;
    final now = DateTime.now();
    final greeting = _greetingForHour(now.hour);
    final dateFormatted = DateFormat('EEE, d MMM').format(now);
    final heroBase = isDark
        ? theme.cardColor
        : Color.lerp(theme.cardColor, primary, 0.06)!;

    final siteTitle = selectedSite != null
        ? (selectedSite.code.isNotEmpty
            ? selectedSite.code
            : selectedSite.name)
        : (_overview?.coverage.allSites == true
            ? 'All Sites'
            : (sites.isNotEmpty
                ? 'All Covered Sites (${sites.length})'
                : 'Covered Sites'));
    final siteSubtitle = selectedSite != null
        ? '${selectedSite.name} • $dateFormatted'
        : dateFormatted;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                tooltip: 'Open menu',
                onPressed: () => MainNavScreen.openUserDrawer(context),
                icon: Icon(
                  Icons.menu_rounded,
                  color: theme.colorScheme.onSurface,
                  size: 25,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.precision_manufacturing_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () => MainNavScreen.openUserDrawer(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Machinery Department',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        'Fleet • Bookings • Fuel Operations',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.qr_code_scanner_rounded,
                  color: primary,
                  size: 23,
                ),
                tooltip: 'Scan Machine QR',
                onPressed: () =>
                    _openAndRefresh(const MachineQrScannerScreen()),
              ),
              const NotificationBellButton(),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 154),
            decoration: BoxDecoration(
              color: heroBase,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: primary.withValues(alpha: isDark ? 0.22 : 0.14),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.26 : 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
                children: [
                  Positioned(
                    top: 12,
                    right: 14,
                    bottom: 24,
                    width: 110,
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _FleetSkylinePainter(
                          color: primary.withValues(
                            alpha: isDark ? 0.34 : 0.22,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            heroBase,
                            heroBase.withValues(alpha: isDark ? 0.94 : 0.96),
                            heroBase.withValues(alpha: isDark ? 0.58 : 0.35),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.36, 0.58, 0.80],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _HeroWavePainter(
                        primary: primary,
                        secondary: secondary,
                        isDark: isDark,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 144, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$greeting 👋',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.name.isNotEmpty ? user.name : 'Welcome',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: isDark
                                ? Colors.white
                                : (Color.lerp(
                                        primary,
                                        theme.colorScheme.onSurface,
                                        0.55,
                                      ) ??
                                    theme.colorScheme.onSurface),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: sites.isNotEmpty ? _openSitePicker : null,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? theme.colorScheme.surfaceContainerHighest
                                      .withValues(alpha: 0.88)
                                  : Colors.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: primary.withValues(
                                  alpha: isDark ? 0.30 : 0.16,
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: isDark ? 0.2 : 0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 15,
                                  color: primary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        siteTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        siteSubtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (sites.isNotEmpty) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 16,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ],
                              ],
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
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Live 4-Card KPI Strip (from GET /overview)
  // ---------------------------------------------------------------------------
  Widget _buildLiveKpiStrip(
    ThemeData theme,
    bool isDark,
    MachineryOverviewCards cards,
  ) {
    Widget card({
      required IconData icon,
      required Color color,
      required int value,
      required String label,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.fromLTRB(9, 9, 9, 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withValues(alpha: isDark ? 0.28 : 0.18),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: isDark ? 0.25 : 0.15),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, size: 15, color: color),
                    ),
                    if (_overviewLoaded)
                      Text(
                        '$value',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: color,
                          height: 1.0,
                        ),
                      )
                    else
                      const AppShimmer(
                        child: AppShimmerBox(
                          width: 24,
                          height: 16,
                          borderRadius: BorderRadius.all(Radius.circular(6)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          card(
            icon: Icons.precision_manufacturing_rounded,
            color: AppPalette.info,
            value: cards.machinesTotal,
            label: 'Total Fleet',
            onTap: () => _openTabOrPush(1, const MachineryRegisterScreen()),
          ),
          const SizedBox(width: 7),
          card(
            icon: Icons.check_circle_rounded,
            color: AppPalette.success,
            value: cards.availableNow,
            label: 'Available',
            onTap: () => _openAndRefresh(
              MachineryFleetDrilldownScreen(
                repo: _repo,
                baseQuery: _buildQuery(),
                initialAvailability: 'AVAILABLE',
              ),
            ),
          ),
          const SizedBox(width: 7),
          card(
            icon: Icons.engineering_rounded,
            color: AppPalette.warning,
            value: cards.inUseNow,
            label: 'In Use',
            onTap: () => _openAndRefresh(
              MachineryFleetDrilldownScreen(
                repo: _repo,
                baseQuery: _buildQuery(),
                initialAvailability: 'IN_USE',
              ),
            ),
          ),
          const SizedBox(width: 7),
          card(
            icon: Icons.event_available_rounded,
            color: theme.colorScheme.primary,
            value: cards.reservedNow,
            label: 'Reserved',
            onTap: () => _openAndRefresh(
              MachineryFleetDrilldownScreen(
                repo: _repo,
                baseQuery: _buildQuery(),
                initialAvailability: 'RESERVED',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. 2-Column Action Required + Today at Fleet
  // ---------------------------------------------------------------------------
  Widget _buildActionAndTodayRow(
    ThemeData theme,
    bool isDark,
    MachineryOverviewCards cards,
  ) {
    final borderColor = theme.colorScheme.outlineVariant
        .withValues(alpha: isDark ? 0.45 : 0.65);
    final actions = (_actionRequired?.items ?? const []).take(3).toList();

    Widget todayRow({
      required IconData icon,
      required Color color,
      required String label,
      required bool loaded,
      required VoidCallback onTap,
    }) {
      if (!loaded) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 5),
          child: AppShimmer(
            child: Row(
              children: [
                AppShimmerBox(
                  width: 24,
                  height: 24,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                SizedBox(width: 7),
                Expanded(child: AppShimmerBox(height: 10)),
              ],
            ),
          ),
        );
      }
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      );
    }

    final fuelRestricted = _fuelLoaded && _fuel != null && !_fuel!.available;
    final lowFuelCount = _fuel?.stockLowCount ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left: Ranked Action Required queue
            Expanded(
              flex: 14,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.priority_high_rounded,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Action Required',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _openAndRefresh(
                            MachineryActionRequiredScreen(
                              repo: _repo,
                              baseQuery: _buildQuery(),
                              initialItems: _actionRequired?.items ?? const [],
                              initialCursor: _actionRequired?.nextCursor,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(6),
                          child: Text(
                            'View All',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (!_actionsLoaded)
                      const AppShimmer(
                        child: Column(
                          children: [
                            _ActivityShimmerRow(),
                            _ActivityShimmerRow(),
                            _ActivityShimmerRow(),
                          ],
                        ),
                      )
                    else if (actions.isEmpty)
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              'No urgent actions',
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      for (final act in actions)
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => openMachineryActionTarget(
                            context,
                            act,
                            onReturned: () =>
                                _loadAllSections(keepExisting: true),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: machinerySeverityColor(act.severity),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: machinerySeverityColor(act.severity)
                                        .withValues(alpha: isDark ? 0.2 : 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    machineryActionIcon(act.kind),
                                    size: 14,
                                    color: machinerySeverityColor(act.severity),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        act.label.isNotEmpty
                                            ? act.label
                                            : humanizeMachineryKey(act.kind),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        act.dueAt != null &&
                                                act.dueAt!.isNotEmpty
                                            ? 'Due ${formatMachineryDateTime(act.dueAt)}'
                                            : humanizeMachineryKey(act.kind),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Right: Live Snapshot ("Today at Fleet")
            Expanded(
              flex: 10,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.track_changes_rounded,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Today at Fleet',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    todayRow(
                      icon: Icons.move_to_inbox_rounded,
                      color: cards.pendingRequestReviews > 0
                          ? AppPalette.warning
                          : AppPalette.success,
                      label: '${cards.pendingRequestReviews} Req. Review',
                      loaded: _overviewLoaded,
                      onTap: () =>
                          _openTabOrPush(2, const MachineBookingInboxScreen()),
                    ),
                    todayRow(
                      icon: cards.lateReturns > 0
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_rounded,
                      color: cards.lateReturns > 0
                          ? AppPalette.danger
                          : AppPalette.success,
                      label: '${cards.lateReturns} Late Return',
                      loaded: _overviewLoaded,
                      onTap: () => _openAndRefresh(
                        MachineryFleetDrilldownScreen(
                          repo: _repo,
                          baseQuery: _buildQuery(),
                          initialFlag: 'LATE_RETURN',
                        ),
                      ),
                    ),
                    todayRow(
                      icon: Icons.shield_outlined,
                      color: cards.safetyHolds > 0
                          ? AppPalette.danger
                          : AppPalette.success,
                      label: '${cards.safetyHolds} Safety Hold',
                      loaded: _overviewLoaded,
                      onTap: () => _openAndRefresh(
                        MachineryFleetDrilldownScreen(
                          repo: _repo,
                          baseQuery: _buildQuery(),
                          initialFlag: 'SAFETY_HOLD',
                        ),
                      ),
                    ),
                    todayRow(
                      icon: Icons.engineering_rounded,
                      color: AppPalette.info,
                      label: '${cards.activeJobs} Active Jobs',
                      loaded: _overviewLoaded,
                      onTap: () =>
                          _openTabOrPush(2, const MachineBookingInboxScreen()),
                    ),
                    todayRow(
                      icon: Icons.local_gas_station_rounded,
                      color: fuelRestricted
                          ? Colors.blueGrey
                          : (lowFuelCount > 0
                              ? AppPalette.warning
                              : AppPalette.success),
                      label: fuelRestricted
                          ? 'Fuel Restricted'
                          : '$lowFuelCount Low Fuel',
                      loaded: _fuelLoaded,
                      onTap: () =>
                          _openTabOrPush(4, const MachineryFuelScreen()),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Quick Actions (4-column grid matching Safety Dashboard)
  // ---------------------------------------------------------------------------
  Widget _buildQuickActionsSection(ThemeData theme, bool isDark) {
    final actions = <_DashAction>[
      _DashAction(
        title: 'Add Machine',
        icon: Icons.add_box_rounded,
        color: const Color(0xFF2563EB),
        onTap: () => _openAndRefresh(const AddMachineryScreen()),
      ),
      _DashAction(
        title: 'Fleet Register',
        icon: Icons.precision_manufacturing_rounded,
        color: const Color(0xFF0D9488),
        onTap: () => _openTabOrPush(1, const MachineryRegisterScreen()),
      ),
      _DashAction(
        title: 'Bookings',
        icon: Icons.move_to_inbox_rounded,
        color: AppPalette.success,
        onTap: () => _openTabOrPush(2, const MachineBookingInboxScreen()),
      ),
      _DashAction(
        title: 'Operators',
        icon: Icons.badge_rounded,
        color: const Color(0xFF0284C7),
        onTap: () => _openTabOrPush(3, const OperatorRegisterScreen()),
      ),
      _DashAction(
        title: 'Add Operator',
        icon: Icons.person_add_alt_1_rounded,
        color: Colors.deepOrange,
        onTap: () => _openAndRefresh(
          MachineryOperatorFormScreen(initialSiteId: _selectedSiteId),
        ),
      ),
      _DashAction(
        title: 'Fuel & Tanks',
        icon: Icons.local_gas_station_rounded,
        color: const Color(0xFFD97706),
        onTap: () => _openTabOrPush(4, const MachineryFuelScreen()),
      ),
      _DashAction(
        title: 'Scan QR',
        icon: Icons.qr_code_scanner_rounded,
        color: const Color(0xFF7C3AED),
        onTap: () => _openAndRefresh(const MachineQrScannerScreen()),
      ),
      _DashAction(
        title: 'Activity',
        icon: Icons.timeline_rounded,
        color: const Color(0xFF4F46E5),
        onTap: () => _openAndRefresh(
          MachineryActivityScreen(
            repo: _repo,
            baseQuery: _buildQuery(),
            initialItems: _activity?.items ?? const [],
            initialCursor: _activity?.nextCursor,
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(
                Icons.bolt_rounded,
                size: 19,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.06,
            ),
            itemBuilder: (_, index) {
              final item = actions[index];
              return InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: isDark ? 0.16 : 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: item.color.withValues(alpha: isDark ? 0.28 : 0.18),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, size: 22, color: item.color),
                      const SizedBox(height: 5),
                      Text(
                        item.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          height: 1.12,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 6. Fleet Status & Drilldown (GET /fleet + GET /fleet/machines)
  // ---------------------------------------------------------------------------
  Widget _buildFleetSection(ThemeData theme, bool isDark) {
    final fleet = _fleet;
    final machines = _fleetMachines?.items ?? const [];

    return _sectionCard(
      theme: theme,
      isDark: isDark,
      icon: Icons.precision_manufacturing_rounded,
      title: 'Fleet Status & Readiness',
      badge: fleet != null ? 'LIVE • ${fleet.total}' : 'LIVE',
      trailingLabel: 'View All',
      onTrailingTap: () {
        if (_activeFleetStatusFilter == null) {
          _openTabOrPush(1, const MachineryRegisterScreen());
          return;
        }
        _openAndRefresh(
          MachineryFleetDrilldownScreen(
            repo: _repo,
            baseQuery: _buildQuery(),
            initialAvailability: _activeFleetStatusFilter,
          ),
        );
      },
      child: !_fleetLoaded
          ? _shimmerRows(3)
          : fleet == null
              ? _emptyText('Fleet status unavailable.', theme)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Readiness row
                    Row(
                      children: [
                        _miniStat(
                          'Ready',
                          '${fleet.readiness.ready}',
                          AppPalette.success,
                        ),
                        const SizedBox(width: 6),
                        _miniStat(
                          'Advisory',
                          '${fleet.readiness.readyWithAdvisory}',
                          AppPalette.info,
                        ),
                        const SizedBox(width: 6),
                        _miniStat(
                          'Not Ready',
                          '${fleet.readiness.notReady}',
                          AppPalette.danger,
                        ),
                        const SizedBox(width: 6),
                        _miniStat(
                          'Unknown',
                          '${fleet.readiness.unknownConfiguration}',
                          AppPalette.warning,
                        ),
                      ],
                    ),
                    // Exclusive primary status chips (tappable drilldown filter!)
                    if (fleet.byPrimaryStatus.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Primary Status (exclusive — tap to filter)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: fleet.byPrimaryStatus.entries
                            .where((e) => e.value > 0)
                            .map((e) {
                          final selected = _activeFleetStatusFilter == e.key;
                          final color = machineryStatusColor(e.key);
                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _filterFleetMachinesByStatus(e.key),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? color
                                    : color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: color.withValues(
                                    alpha: selected ? 1.0 : 0.35,
                                  ),
                                ),
                              ),
                              child: Text(
                                '${humanizeMachineryKey(e.key)}: ${e.value}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: selected ? Colors.white : color,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    // Overlapping flags (kept visually separate per API contract!)
                    if (fleet.byFlag.values.any((v) => v > 0)) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Active Flags (may overlap)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: fleet.byFlag.entries
                            .where((e) => e.value > 0)
                            .map((e) {
                          final color = machineryStatusColor(e.key);
                          return InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => _openAndRefresh(
                              MachineryFleetDrilldownScreen(
                                repo: _repo,
                                baseQuery: _buildQuery(),
                                initialFlag: e.key,
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: isDark ? 0.5 : 0.7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${humanizeMachineryKey(e.key)} · ${e.value}',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 10),
                    if (!_fleetMachinesLoaded)
                      _shimmerRows(2)
                    else if (machines.isEmpty)
                      _emptyText(
                        _activeFleetStatusFilter != null
                            ? 'No machines in ${humanizeMachineryKey(_activeFleetStatusFilter!)}.'
                            : 'No machines in scope.',
                        theme,
                      )
                    else
                      ...machines.map((m) {
                        final color = machineryStatusColor(m.availabilityNow);
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _openAndRefresh(
                            MachineDetailsScreen(machineId: m.machineId),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.precision_manufacturing_outlined,
                                    size: 16,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.name.isNotEmpty ? m.name : m.code,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        [
                                          m.code,
                                          if (m.custodyCode != null)
                                            m.custodyCode!,
                                          if (m.activeHoldCount > 0)
                                            '${m.activeHoldCount} hold',
                                          if (m.openCriticalDefects > 0)
                                            '${m.openCriticalDefects} crit',
                                        ].join(' • '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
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
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    humanizeMachineryKey(m.availabilityNow),
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. Period Switcher (<= 93 days for /bookings, /operators, /fuel)
  // ---------------------------------------------------------------------------
  Widget _buildPeriodSelectorBar(ThemeData theme, bool isDark) {
    const options = [7, 30, 90];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Period Metrics',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          for (final d in options) ...[
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _periodDays == d
                  ? null
                  : () {
                      setState(() => _periodDays = d);
                      _reloadPeriodSections();
                    },
              child: Container(
                margin: const EdgeInsets.only(left: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _periodDays == d
                      ? theme.colorScheme.primary
                      : theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _periodDays == d
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  '${d}D',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: _periodDays == d
                        ? Colors.white
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 8. Bookings & Hours (GET /bookings?from=&to=)
  // ---------------------------------------------------------------------------
  Widget _buildBookingsSection(ThemeData theme, bool isDark) {
    final b = _bookings;
    return _sectionCard(
      theme: theme,
      isDark: isDark,
      icon: Icons.move_to_inbox_rounded,
      title: 'Bookings & Hours',
      badge: '${_periodDays}D • POSTED',
      trailingLabel: 'Inbox',
      onTrailingTap: () => _openTabOrPush(2, const MachineBookingInboxScreen()),
      child: !_bookingsLoaded
          ? _shimmerRows(3)
          : b == null
              ? _emptyText('Booking metrics unavailable.', theme)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _miniStat(
                          'Submitted',
                          '${b.submittedInPeriod}',
                          AppPalette.info,
                        ),
                        const SizedBox(width: 6),
                        _miniStat(
                          'Accepted',
                          '${b.decidedAccepted}',
                          AppPalette.success,
                        ),
                        const SizedBox(width: 6),
                        _miniStat(
                          'Pending Q',
                          '${b.queuePendingReview}',
                          AppPalette.warning,
                        ),
                        const SizedBox(width: 6),
                        _miniStat(
                          'Overdue',
                          '${b.overdueCustody}',
                          AppPalette.danger,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _pillTag(
                          'Upcoming: ${b.upcomingReserved}',
                          AppPalette.info,
                        ),
                        _pillTag(
                          'Active Jobs: ${b.activeJobs}',
                          AppPalette.success,
                        ),
                        _pillTag(
                          'On Hold: ${b.queueOnHold}',
                          AppPalette.warning,
                        ),
                        _pillTag(
                          'Pre-work Missing: ${b.missingPreWorkReports}',
                          b.missingPreWorkReports > 0
                              ? AppPalette.danger
                              : Colors.blueGrey,
                        ),
                        _pillTag(
                          'Awaiting Review: ${b.awaitingRequesterReview}',
                          AppPalette.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Booked ≠ Recorded ≠ Engine hours (always separate per spec)
                    Row(
                      children: [
                        _miniStat(
                          'Booked',
                          formatMinutesAsHours(b.bookedMinutes),
                          AppPalette.info,
                        ),
                        const SizedBox(width: 6),
                        _miniStat(
                          'Recorded',
                          formatMinutesAsHours(b.recordedWorkMinutes),
                          AppPalette.success,
                        ),
                        const SizedBox(width: 6),
                        _miniStat(
                          'Provisional',
                          formatMinutesAsHours(b.provisionalWorkMinutes),
                          AppPalette.warning,
                        ),
                        const SizedBox(width: 6),
                        _miniStat(
                          'Engine hrs',
                          b.engineHours > 0
                              ? b.engineHours.toStringAsFixed(1)
                              : '0',
                          const Color(0xFF7C3AED),
                        ),
                      ],
                    ),
                    if (!b.utilizationAvailable) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: isDark ? 0.35 : 0.6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Utilization unavailable: ${humanizeMachineryKey(b.utilizationReason ?? 'NOT_CONFIGURED')}',
                          style: TextStyle(
                            fontSize: 10,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                    if (b.recentCompleted.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Recent Completed (${b.recentCompleted.length})',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...b.recentCompleted.take(3).map(
                        (rc) => InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            if (rc.allocationId.isNotEmpty) {
                              _openAndRefresh(
                                CompletionReviewScreen(
                                  allocationId: rc.allocationId,
                                  siteId: _selectedSiteId ?? '',
                                  allowDisputeResolve: true,
                                ),
                              );
                            } else if (rc.machineId != null &&
                                rc.machineId!.isNotEmpty) {
                              _openAndRefresh(
                                MachineDetailsScreen(machineId: rc.machineId!),
                              );
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 14,
                                  color: AppPalette.success,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    rc.code,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  formatMachineryDateTime(rc.actualReleaseAt),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 15,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }

  // ---------------------------------------------------------------------------
  // 9. Operators (GET /operators?from=&to=)
  // ---------------------------------------------------------------------------
  Widget _buildOperatorsSection(ThemeData theme, bool isDark) {
    final op = _operators;
    return _sectionCard(
      theme: theme,
      isDark: isDark,
      icon: Icons.badge_rounded,
      title: 'Operators',
      badge: op != null && !op.available ? 'Restricted' : '${_periodDays}D',
      trailingLabel: op != null && op.available ? 'View All' : null,
      onTrailingTap: op != null && op.available
          ? () => _openTabOrPush(3, const OperatorRegisterScreen())
          : null,
      child: !_operatorsLoaded
          ? _shimmerRows(2)
          : op == null
              ? _emptyText('Operator metrics unavailable.', theme)
              : !op.available
                  ? _restrictedBanner(
                      theme,
                      'Operator metrics restricted (${humanizeMachineryKey(op.reason ?? 'OPERATOR_VIEW_NOT_EFFECTIVE')})',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _miniStat(
                              'In Scope',
                              '${op.operatorsInScope}',
                              AppPalette.info,
                            ),
                            const SizedBox(width: 6),
                            _miniStat(
                              'Eligible',
                              '${op.eligible}',
                              AppPalette.success,
                            ),
                            const SizedBox(width: 6),
                            _miniStat(
                              'Working',
                              '${op.workingInPeriod}',
                              const Color(0xFF0D9488),
                            ),
                            const SizedBox(width: 6),
                            _miniStat(
                              'Suspended',
                              '${op.siteSuspended}',
                              op.siteSuspended > 0
                                  ? AppPalette.danger
                                  : Colors.blueGrey,
                            ),
                          ],
                        ),
                        if (op.competencyPendingReview > 0 ||
                            op.competencyExpiringSoon > 0) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _pillTag(
                                'Competency Pending: ${op.competencyPendingReview}',
                                AppPalette.warning,
                              ),
                              _pillTag(
                                'Expiring Soon: ${op.competencyExpiringSoon}',
                                AppPalette.danger,
                              ),
                            ],
                          ),
                        ],
                        if (op.items.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ...op.items.take(3).map(
                            (item) => InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => _openAndRefresh(
                                MachineryOperatorDetailScreen(
                                  employeeId: item.employeeId,
                                ),
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor: theme.colorScheme.primary
                                          .withValues(alpha: 0.14),
                                      child: Text(
                                        item.displayName.isNotEmpty
                                            ? item.displayName[0].toUpperCase()
                                            : 'O',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.displayName.isNotEmpty
                                                ? item.displayName
                                                : item.employeeCode,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${formatMinutesAsHours(item.recordedWorkMinutes)} worked • ${item.allocationCount} alloc',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
    );
  }

  // ---------------------------------------------------------------------------
  // 11. Fuel, Flows, In-Transit & Consumption (GET /fuel?from=&to=)
  // ---------------------------------------------------------------------------
  Widget _buildFuelSection(ThemeData theme, bool isDark) {
    final fuel = _fuel;
    return _sectionCard(
      theme: theme,
      isDark: isDark,
      icon: Icons.local_gas_station_rounded,
      title: 'Fuel & Tanks',
      badge: fuel != null && !fuel.available
          ? 'Restricted'
          : '${_periodDays}D • POSTED',
      trailingLabel: fuel != null && fuel.available ? 'Manage' : null,
      onTrailingTap: fuel != null && fuel.available
          ? () => _openTabOrPush(4, const MachineryFuelScreen())
          : null,
      child: !_fuelLoaded
          ? _shimmerRows(3)
          : fuel == null
              ? _emptyText('Fuel metrics unavailable.', theme)
              : !fuel.available
                  ? _restrictedBanner(
                      theme,
                      'Fuel ledger restricted (${humanizeMachineryKey(fuel.reason ?? 'FUEL_LEDGER_VIEW_NOT_EFFECTIVE')})',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _miniStat(
                              'Stock',
                              formatLitres(fuel.stockPostedLitres),
                              AppPalette.info,
                            ),
                            const SizedBox(width: 6),
                            _miniStat(
                              'Low Tanks',
                              '${fuel.stockLowCount}',
                              fuel.stockLowCount > 0
                                  ? AppPalette.danger
                                  : AppPalette.success,
                            ),
                            const SizedBox(width: 6),
                            _miniStat(
                              'In Transit',
                              formatLitres(fuel.inTransitLitres),
                              AppPalette.warning,
                            ),
                            const SizedBox(width: 6),
                            _miniStat(
                              'Avg L/hr',
                              fuel.litresPerHour != null
                                  ? fuel.litresPerHour!.toStringAsFixed(2)
                                  : '—',
                              const Color(0xFF0D9488),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Ledger identity row: Opening + Inflows - Outflows = Closing
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: isDark ? 0.35 : 0.55),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _flowChip('Open', fuel.openingLitres, theme),
                              _flowChip(
                                '+In',
                                fuel.inflowsLitres,
                                theme,
                                color: AppPalette.success,
                              ),
                              _flowChip(
                                '−Out',
                                fuel.outflowsLitres,
                                theme,
                                color: AppPalette.danger,
                              ),
                              _flowChip(
                                '=Close',
                                fuel.closingLitres,
                                theme,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _pillTag(
                              'Pending Req: ${fuel.requestsPendingApproval}',
                              AppPalette.warning,
                            ),
                            _pillTag(
                              'Unack. Issues: ${fuel.issuesUnacknowledged}',
                              fuel.issuesUnacknowledged > 0
                                  ? AppPalette.danger
                                  : Colors.blueGrey,
                            ),
                            _pillTag(
                              'Recon. Open: ${fuel.reconciliationOpenCases}',
                              fuel.reconciliationOpenCases > 0
                                  ? AppPalette.warning
                                  : AppPalette.success,
                            ),
                            _pillTag(
                              'Cycles: ${fuel.consumptionCycles}',
                              AppPalette.info,
                            ),
                          ],
                        ),
                        if (fuel.storages.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ...fuel.storages.take(3).map((st) {
                            final stColor = st.isLow
                                ? AppPalette.danger
                                : (!st.initialized
                                    ? AppPalette.warning
                                    : AppPalette.success);
                            return InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: st.id.isEmpty
                                  ? null
                                  : () => _openAndRefresh(
                                        FuelStorageDetailScreen(
                                          storage: FuelStorage(
                                            id: st.id,
                                            code: st.code,
                                            name: st.name,
                                            siteId:
                                                st.siteId ?? _selectedSiteId ?? '',
                                            postedBalanceLitres:
                                                st.postedBalanceLitres,
                                            lowStockThresholdLitres:
                                                st.lowStockThresholdLitres > 0
                                                    ? st.lowStockThresholdLitres
                                                    : null,
                                          ),
                                        ),
                                      ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.oil_barrel_outlined,
                                      size: 16,
                                      color: stColor,
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        '${st.code} • ${st.name}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatLitres(st.postedBalanceLitres),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: stColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 15,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
    );
  }

  // ---------------------------------------------------------------------------
  // 12. Recent Activity Feed (GET /activity)
  // ---------------------------------------------------------------------------
  Widget _buildActivitySection(ThemeData theme, bool isDark) {
    final items = _activity?.items ?? const [];
    return _sectionCard(
      theme: theme,
      isDark: isDark,
      icon: Icons.timeline_rounded,
      title: 'Recent Activity',
      badge: items.isNotEmpty ? '${items.length}' : 'LIVE',
      trailingLabel: 'View All',
      onTrailingTap: () => _openAndRefresh(
        MachineryActivityScreen(
          repo: _repo,
          baseQuery: _buildQuery(),
          initialItems: items,
          initialCursor: _activity?.nextCursor,
        ),
      ),
      child: !_activityLoaded
          ? _shimmerRows(3)
          : items.isEmpty
              ? _emptyText('No recent machinery events.', theme)
              : Column(
                  children: items.take(4).map((item) {
                    final color = item.kind.toUpperCase().contains('FUEL')
                        ? AppPalette.info
                        : item.kind.toUpperCase().contains('ALLOCATION')
                            ? AppPalette.warning
                            : theme.colorScheme.primary;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => openMachineryActivityTarget(
                        context,
                        item,
                        onReturned: () => _loadAllSections(keepExisting: true),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.label.isNotEmpty
                                        ? item.label
                                        : humanizeMachineryKey(item.action),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${humanizeMachineryKey(item.kind)} • ${formatMachineryDateTime(item.occurredAt)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
    );
  }

  // ---------------------------------------------------------------------------
  // 13. Footer Separate Screen Tiles (Safety Dashboard mirror)
  // ---------------------------------------------------------------------------
  Widget _buildOperationsFooter(ThemeData theme, bool isDark) {
    final actionCount = _actionRequired?.items.length ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Machinery Operations & Queues',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _footerTile(
            theme: theme,
            isDark: isDark,
            title: 'Action Required Queue',
            subtitle: _actionsLoaded
                ? '$actionCount ranked items across covered sites'
                : 'Loading action queue...',
            badgeText: _actionsLoaded ? '$actionCount Open' : '...',
            badgeColor: actionCount > 0
                ? AppPalette.danger
                : theme.colorScheme.primary,
            icon: Icons.priority_high_rounded,
            onTap: () => _openAndRefresh(
              MachineryActionRequiredScreen(
                repo: _repo,
                baseQuery: _buildQuery(),
                initialItems: _actionRequired?.items ?? const [],
                initialCursor: _actionRequired?.nextCursor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _footerTile(
            theme: theme,
            isDark: isDark,
            title: 'Full Activity Timeline',
            subtitle: 'Machine, allocation & fuel event stream',
            badgeText: _activityLoaded ? 'Live' : '...',
            badgeColor: theme.colorScheme.primary,
            icon: Icons.timeline_rounded,
            onTap: () => _openAndRefresh(
              MachineryActivityScreen(
                repo: _repo,
                baseQuery: _buildQuery(),
                initialItems: _activity?.items ?? const [],
                initialCursor: _activity?.nextCursor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared Compact Builders
  // ---------------------------------------------------------------------------
  Widget _sectionCard({
    required ThemeData theme,
    required bool isDark,
    required IconData icon,
    required String title,
    required String badge,
    String? trailingLabel,
    VoidCallback? onTrailingTap,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outlineVariant
                .withValues(alpha: isDark ? 0.45 : 0.65),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                if (trailingLabel != null && onTrailingTap != null) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onTrailingTap,
                    borderRadius: BorderRadius.circular(6),
                    child: Text(
                      trailingLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.22)),
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.2,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _flowChip(
    String label,
    double litres,
    ThemeData theme, {
    Color? color,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          formatLitres(litres),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: color ?? theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _restrictedBanner(ThemeData theme, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blueGrey.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            size: 16,
            color: Colors.blueGrey,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyText(String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _shimmerRows(int count) {
    return AppShimmer(
      child: Column(
        children: List.generate(
          count,
          (_) => const _ActivityShimmerRow(),
        ),
      ),
    );
  }

  Widget _footerTile({
    required ThemeData theme,
    required bool isDark,
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeColor,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: badgeColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: badgeColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: badgeColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashAction {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DashAction({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class _ActivityShimmerRow extends StatelessWidget {
  const _ActivityShimmerRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          AppShimmerBox.circle(size: 7),
          SizedBox(width: 6),
          AppShimmerBox(
            width: 26,
            height: 26,
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmerBox(height: 10),
                SizedBox(height: 4),
                AppShimmerBox(width: 72, height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MachineryFirstBanner extends StatelessWidget {
  const _MachineryFirstBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final secondary = theme.colorScheme.secondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              primary.withValues(alpha: isDark ? 0.22 : 0.12),
              secondary.withValues(alpha: isDark ? 0.12 : 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: primary.withValues(alpha: isDark ? 0.28 : 0.18),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _FleetSkylinePainter(
                    color: primary.withValues(alpha: isDark ? 0.30 : 0.26),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 14, right: 86),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.precision_manufacturing_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ready Fleet First',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Inspect Daily  •  Track Fuel  •  Honor Holds',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FleetSkylinePainter extends CustomPainter {
  final Color color;

  const _FleetSkylinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = color;

    final hill = Path()
      ..moveTo(w * 0.56, h)
      ..quadraticBezierTo(w * 0.72, h * 0.58, w * 0.88, h * 0.72)
      ..quadraticBezierTo(w * 0.95, h * 0.78, w, h * 0.65)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(hill, paint);

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.82, h * 0.72),
      Offset(w * 0.82, h * 0.16),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.74, h * 0.22),
      Offset(w * 0.93, h * 0.20),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.82, h * 0.16),
      Offset(w * 0.90, h * 0.20),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.89, h * 0.205),
      Offset(w * 0.89, h * 0.42),
      linePaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(w * 0.88, h * 0.46, w * 0.05, h * 0.54),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.935, h * 0.56, w * 0.045, h * 0.44),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FleetSkylinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _HeroWavePainter extends CustomPainter {
  final Color primary;
  final Color secondary;
  final bool isDark;

  const _HeroWavePainter({
    required this.primary,
    required this.secondary,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final backPath = Path()
      ..moveTo(0, h * 0.68)
      ..quadraticBezierTo(w * 0.28, h * 1.02, w * 0.60, h * 0.78)
      ..quadraticBezierTo(w * 0.80, h * 0.68, w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backPath,
      Paint()..color = secondary.withValues(alpha: isDark ? 0.55 : 0.86),
    );

    final frontPath = Path()
      ..moveTo(0, h * 0.79)
      ..quadraticBezierTo(w * 0.25, h * 1.06, w * 0.58, h * 0.86)
      ..quadraticBezierTo(w * 0.80, h * 0.74, w, h * 0.80)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontPath,
      Paint()..color = primary.withValues(alpha: isDark ? 0.92 : 0.98),
    );

    final cornerPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.26, 0)
      ..quadraticBezierTo(w * 0.12, h * 0.18, 0, h * 0.30)
      ..close();
    canvas.drawPath(
      cornerPath,
      Paint()..color = secondary.withValues(alpha: isDark ? 0.14 : 0.16),
    );
  }

  @override
  bool shouldRepaint(covariant _HeroWavePainter oldDelegate) {
    return oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary ||
        oldDelegate.isDark != isDark;
  }
}
