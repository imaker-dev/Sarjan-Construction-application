import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/widgets/pinned_segment_header_delegate.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/realtime_notification_listener.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart'
    as mach_booking;
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/completion_review_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery_inspection/domain/repositories/machinery_inspection_repository.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_booking_bloc.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_booking_event.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/bloc/machinery_booking_state.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machine_availability_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_booking_form_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/screens/machinery_request_detail_screen.dart';
import 'package:sarjan_construction/features/machinery_inspection/presentation/widgets/machine_photo_thumb.dart';

class MachineryAvailabilityHomeScreen extends StatefulWidget {
  final int initialTab;

  const MachineryAvailabilityHomeScreen({super.key, this.initialTab = 0});

  @override
  State<MachineryAvailabilityHomeScreen> createState() =>
      _MachineryAvailabilityHomeScreenState();
}

class _MachineryAvailabilityHomeScreenState
    extends State<MachineryAvailabilityHomeScreen>
    with SingleTickerProviderStateMixin {
  late final MachineryBookingBloc _bookingBloc;
  late final TabController _tabController;
  final _repo = ServiceLocator.instance.get<MachineryInspectionRepository>();
  final _searchCtrl = TextEditingController();

  bool _availabilityLoaded = false;
  bool _bookingsLoaded = false;
  bool _reviewsLoaded = false;
  bool _loadingReviews = false;
  String? _reviewsError;
  List<mach_booking.CompletionReviewInboxItem> _pendingReviews = const [];
  bool _availableOnly = false;
  bool _slotSearchMode = false;
  bool _showDepartmentRequests = false;
  String _availabilityKpiFilter = 'TOTAL';
  int? _cachedReqTotal;
  int? _cachedReqAccepted;
  int? _cachedReqDraft;
  int? _cachedReqSubmitted;
  DateTime? _availFrom;
  DateTime? _availTo;
  String? _selectedCategoryId;
  String? _selectedDepartmentId;
  List<NamedEntityRef> _categories = const [];
  List<NamedEntityRef> _departments = const [];

  @override
  void initState() {
    super.initState();
    _bookingBloc = MachineryBookingBloc();
    _selectedDepartmentId = context
        .read<AuthBloc>()
        .state
        .user
        ?.primaryDepartment
        ?.departmentId;
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 2),
    )..addListener(_onTabChanged);
    _loadFilterOptions();
    _loadForTab(_tabController.index);
  }

  Future<void> _loadFilterOptions() async {
    final siteId = _activeSiteId();
    try {
      final results = await Future.wait([
        _repo.listMachineCategories(),
        if (siteId != null && siteId.isNotEmpty)
          _repo.listSiteDepartments(siteId)
        else
          Future.value(const <NamedEntityRef>[]),
      ]);
      if (!mounted) return;
      final cats = results[0];
      final depts = results[1];
      setState(() {
        _categories = cats;
        _departments = depts;
        if (_selectedDepartmentId == null && _departments.isNotEmpty) {
          _selectedDepartmentId = _departments.first.id;
        }
      });
    } catch (_) {}
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() {});
    _loadForTab(_tabController.index);
  }

  String? _activeSiteId() {
    return context
        .read<AuthBloc>()
        .state
        .user
        ?.resolveAttendanceAnchor()
        .siteId;
  }

  void _loadForTab(int index) {
    final siteId = _activeSiteId();
    if (index == 0 && !_availabilityLoaded) {
      _availabilityLoaded = true;
      _bookingBloc.add(
        LoadMachinesAvailabilityEvent(
          siteId: siteId,
          categoryId: _selectedCategoryId,
          availableOnly: _availableOnly ? true : null,
          from: _availFrom,
          to: _availTo,
          query: _searchCtrl.text,
        ),
      );
    } else if (index == 1 && !_bookingsLoaded) {
      _bookingsLoaded = true;
      _bookingBloc.add(LoadMachineryRequestsEvent(siteId: siteId));
    } else if (index == 2 && !_reviewsLoaded) {
      _reviewsLoaded = true;
      _loadPendingReviews();
    }
  }

  Future<void> _loadPendingReviews() async {
    setState(() {
      _loadingReviews = true;
      _reviewsError = null;
    });
    final repo = ServiceLocator.instance.get<MachineryBookingRepository>();
    final res = await repo.listCompletionReviews(limit: 25);
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _reviewsError = f.message;
        _loadingReviews = false;
      }),
      (items) => setState(() {
        _pendingReviews = items;
        _loadingReviews = false;
      }),
    );
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    _searchCtrl.dispose();
    _bookingBloc.close();
    super.dispose();
  }

  void _reloadAvailability() {
    final siteId = _activeSiteId();
    if (_slotSearchMode &&
        siteId != null &&
        siteId.isNotEmpty &&
        _availFrom != null &&
        _availTo != null) {
      _bookingBloc.add(
        SearchMachineryScheduleEvent(
          siteId: siteId,
          categoryId: _selectedCategoryId,
          query: _searchCtrl.text,
          from: _availFrom!,
          to: _availTo!,
        ),
      );
      return;
    }
    _bookingBloc.add(
      LoadMachinesAvailabilityEvent(
        siteId: siteId,
        categoryId: _selectedCategoryId,
        availableOnly: _availableOnly ? true : null,
        from: _availFrom,
        to: _availTo,
        query: _searchCtrl.text,
      ),
    );
  }

  void _reloadBookings(String? status) {
    _bookingBloc.add(
      LoadMachineryRequestsEvent(
        siteId: _activeSiteId(),
        departmentId: _showDepartmentRequests ? _selectedDepartmentId : null,
        status: status,
      ),
    );
  }

  Future<T?> _showSearchablePickerSheet<T>({
    required String title,
    required List<T> items,
    required String Function(T item) labelOf,
    String? Function(T item)? subtitleOf,
    required bool Function(T item) isSelected,
    T? allOption,
    String allLabel = 'All',
    bool allSelected = false,
  }) {
    var query = '';
    return showSpringModalBottomSheet<T>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final theme = Theme.of(ctx);
          final q = query.trim().toLowerCase();
          final filtered = q.isEmpty
              ? items
              : items.where((item) {
                  final lbl = labelOf(item).toLowerCase();
                  final sub = (subtitleOf?.call(item) ?? '').toLowerCase();
                  return lbl.contains(q) || sub.contains(q);
                }).toList();

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.72,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: TextField(
                        autofocus: false,
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () =>
                                      setSheetState(() => query = ''),
                                )
                              : null,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onChanged: (v) => setSheetState(() => query = v),
                      ),
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: filtered.isEmpty && allOption == null
                          ? const Padding(
                              padding: EdgeInsets.all(24),
                              child: Text('No matching items'),
                            )
                          : ListView(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              children: [
                                if (allOption != null && q.isEmpty)
                                  ListTile(
                                    selected: allSelected,
                                    selectedTileColor: theme.colorScheme.primary
                                        .withValues(alpha: 0.08),
                                    title: Text(
                                      allLabel,
                                      style: TextStyle(
                                        fontWeight: allSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    trailing: allSelected
                                        ? Icon(
                                            Icons.check_circle_rounded,
                                            color: theme.colorScheme.primary,
                                          )
                                        : null,
                                    onTap: () => Navigator.pop(ctx, allOption),
                                  ),
                                ...filtered.map((item) {
                                  final selected = isSelected(item);
                                  final sub = subtitleOf?.call(item);
                                  return ListTile(
                                    selected: selected,
                                    selectedTileColor: theme.colorScheme.primary
                                        .withValues(alpha: 0.08),
                                    title: Text(
                                      labelOf(item),
                                      style: TextStyle(
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: sub != null && sub.isNotEmpty
                                        ? Text(sub)
                                        : null,
                                    trailing: selected
                                        ? Icon(
                                            Icons.check_circle_rounded,
                                            color: theme.colorScheme.primary,
                                          )
                                        : null,
                                    onTap: () => Navigator.pop(ctx, item),
                                  );
                                }),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickCategoryFilter() async {
    final selected = await _showSearchablePickerSheet<String>(
      title: 'Select Category',
      items: _categories.map((c) => c.id).toList(),
      labelOf: (id) =>
          _categories.where((c) => c.id == id).firstOrNull?.name ?? id,
      isSelected: (id) => _selectedCategoryId == id,
      allOption: '',
      allLabel: 'All Categories',
      allSelected: _selectedCategoryId == null,
    );
    if (selected == null || !mounted) return;
    setState(() => _selectedCategoryId = selected.isEmpty ? null : selected);
    _reloadAvailability();
  }

  Future<void> _pickDepartmentFilter() async {
    if (_departments.isEmpty) return;
    final selected = await _showSearchablePickerSheet<String>(
      title: 'Select Department',
      items: _departments.map((d) => d.id).toList(),
      labelOf: (id) =>
          _departments.where((d) => d.id == id).firstOrNull?.name ?? id,
      subtitleOf: (id) =>
          _departments.where((d) => d.id == id).firstOrNull?.code,
      isSelected: (id) => _selectedDepartmentId == id,
    );
    if (selected == null || !mounted) return;
    setState(() => _selectedDepartmentId = selected);
  }

  Future<void> _pickAvailabilityWindow() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 7)),
      lastDate: now.add(const Duration(days: 180)),
      initialDateRange: _availFrom != null && _availTo != null
          ? DateTimeRange(start: _availFrom!, end: _availTo!)
          : DateTimeRange(start: now, end: now.add(const Duration(days: 3))),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _availFrom = DateTime(
        picked.start.year,
        picked.start.month,
        picked.start.day,
      );
      _availTo = DateTime(
        picked.end.year,
        picked.end.month,
        picked.end.day,
        23,
        59,
        59,
      );
    });
    _reloadAvailability();
  }

  Color _availabilityStatusColor(String status) {
    switch (status) {
      case 'AVAILABLE':
        return AppPalette.success;
      case 'RESERVED_NOW':
      case 'HANDED_OVER':
      case 'IN_USE':
      case 'AWAITING_RETURN_CONFIRM':
        return AppPalette.warning;
      case 'LATE_RETURN':
      case 'SAFETY_HOLD':
      case 'NOT_READY':
      case 'UNAVAILABLE':
        return AppPalette.danger;
      default:
        return AppPalette.info;
    }
  }

  Color _requestStatusColor(String status) {
    switch (status) {
      case 'DRAFT':
        return AppPalette.info;
      case 'SUBMITTED':
      case 'UNDER_REVIEW':
        return AppPalette.warning;
      case 'ACCEPTED':
        return AppPalette.success;
      case 'REJECTED':
      case 'CANCELLED':
        return AppPalette.danger;
      default:
        return AppPalette.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final siteId = _activeSiteId();
    return BlocProvider<MachineryBookingBloc>.value(
      value: _bookingBloc,
      child: RealtimeNotificationListener(
        onNotification: (notif) {
          if (notif.eventType.toUpperCase().contains('MACHINE')) {
            if (_availabilityLoaded) _reloadAvailability();
            if (_bookingsLoaded) {
              _bookingBloc.add(
                LoadMachineryRequestsEvent(
                  siteId: siteId,
                  status: _bookingBloc.state.requestStatusFilter,
                ),
              );
            }
          }
        },
        child: BlocConsumer<MachineryBookingBloc, MachineryBookingState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: AppPalette.danger,
                ),
              );
              _bookingBloc.add(const ClearBookingMessagesEvent());
            } else if (state.successMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.successMessage!),
                  backgroundColor: AppPalette.success,
                ),
              );
              _bookingBloc.add(const ClearBookingMessagesEvent());
            }
          },
          builder: (context, state) {
            final theme = Theme.of(context);
            final primary = theme.colorScheme.primary;
            final topPad = MediaQuery.paddingOf(context).top;
            final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
            return Scaffold(
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerFloat,
              floatingActionButton: (_tabController.index == 1 && !keyboardOpen)
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: primary.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onPressed: () async {
                            final created = await Navigator.of(context)
                                .push<MachineryRequestItem>(
                                  MaterialPageRoute<MachineryRequestItem>(
                                    builder: (_) => MachineryBookingFormScreen(
                                      siteId: siteId,
                                      initialCategoryId: _selectedCategoryId,
                                      initialDepartmentId:
                                          _selectedDepartmentId,
                                    ),
                                  ),
                                );
                            if (created != null && mounted) {
                              _reloadBookings(state.requestStatusFilter);
                            }
                          },
                          icon: const Icon(Icons.add_rounded, size: 22),
                          label: const Text('New booking request'),
                        ),
                      ),
                    )
                  : null,
              body: Column(
                children: [
                  Container(height: topPad, color: primary),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        if (_tabController.index == 0) {
                          _reloadAvailability();
                        } else if (_tabController.index == 1) {
                          _reloadBookings(state.requestStatusFilter);
                        } else {
                          await _loadPendingReviews();
                        }
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Container(
                              width: double.infinity,
                              color: primary,
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Machinery Availability',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Check availability & book equipment',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: PinnedSegmentHeaderDelegate(
                              height: 60,
                              backgroundColor: primary,
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 8),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: AnimatedBuilder(
                                    animation: _tabController,
                                    builder: (context, _) {
                                      final activeIndex = _tabController.index;
                                      const tabs = [
                                        'Availability',
                                        'My Bookings',
                                        'Reviews',
                                      ];
                                      return Row(
                                        children: [
                                          for (var i = 0; i < tabs.length; i++)
                                            Expanded(
                                              child: InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(11),
                                                onTap: () =>
                                                    _tabController.animateTo(i),
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 180,
                                                  ),
                                                  height: 36,
                                                  decoration: BoxDecoration(
                                                    color: activeIndex == i
                                                        ? Colors.white
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      11,
                                                    ),
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    tabs[i],
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: activeIndex == i
                                                          ? primary
                                                          : Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (_tabController.index == 0)
                            ..._buildAvailabilitySlivers(state, siteId)
                          else if (_tabController.index == 1)
                            SliverFillRemaining(
                              hasScrollBody: true,
                              child: _buildBookingsTab(state, siteId),
                            )
                          else
                            SliverFillRemaining(
                              hasScrollBody: true,
                              child: _buildReviewsTab(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildAvailabilitySlivers(
    MachineryBookingState state,
    String? siteId,
  ) {
    final df = DateFormat('dd MMM, hh:mm a');
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final totalCount = state.availabilityItems.length;
    bool isAwaiting(String s) =>
        s == 'RESERVED_NOW' ||
        s == 'HANDED_OVER' ||
        s == 'IN_USE' ||
        s == 'AWAITING_RETURN_CONFIRM';
    bool isNotReady(String s) =>
        s == 'LATE_RETURN' ||
        s == 'SAFETY_HOLD' ||
        s == 'NOT_READY' ||
        s == 'UNAVAILABLE';
    final availCount = state.availabilityItems
        .where((i) => i.availabilityNow == 'AVAILABLE')
        .length;
    final awaitingCount = state.availabilityItems
        .where((i) => isAwaiting(i.availabilityNow))
        .length;
    final notReadyCount = state.availabilityItems
        .where((i) => isNotReady(i.availabilityNow))
        .length;
    final displayedItems = switch (_availabilityKpiFilter) {
      'AVAILABLE' => state.availabilityItems
          .where((i) => i.availabilityNow == 'AVAILABLE')
          .toList(),
      'AWAITING' => state.availabilityItems
          .where((i) => isAwaiting(i.availabilityNow))
          .toList(),
      'NOT_READY' => state.availabilityItems
          .where((i) => isNotReady(i.availabilityNow))
          .toList(),
      _ => state.availabilityItems,
    };

    return [
      // Curved primary backdrop straddling halfway behind 4 KPI cards
      SliverToBoxAdapter(
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 42,
              child: Container(
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(24),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _AvailKpiCard(
                      icon: Icons.format_list_bulleted_rounded,
                      count: '$totalCount',
                      label: 'Total',
                      color: primary,
                      isSelected: _availabilityKpiFilter == 'TOTAL',
                      onTap: () =>
                          setState(() => _availabilityKpiFilter = 'TOTAL'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AvailKpiCard(
                      icon: Icons.check_rounded,
                      count: '$availCount',
                      label: 'Available',
                      color: AppPalette.success,
                      isSelected: _availabilityKpiFilter == 'AVAILABLE',
                      onTap: () =>
                          setState(() => _availabilityKpiFilter = 'AVAILABLE'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AvailKpiCard(
                      icon: Icons.schedule_rounded,
                      count: '$awaitingCount',
                      label: 'Awaiting',
                      color: AppPalette.warning,
                      isSelected: _availabilityKpiFilter == 'AWAITING',
                      onTap: () =>
                          setState(() => _availabilityKpiFilter = 'AWAITING'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AvailKpiCard(
                      icon: Icons.close_rounded,
                      count: '$notReadyCount',
                      label: 'Not ready',
                      color: AppPalette.danger,
                      isSelected: _availabilityKpiFilter == 'NOT_READY',
                      onTap: () =>
                          setState(() => _availabilityKpiFilter = 'NOT_READY'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      SliverPersistentHeader(
        pinned: true,
        delegate: PinnedSegmentHeaderDelegate(
          height: 66,
          backgroundColor: theme.scaffoldBackgroundColor,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: isDark ? 0.45 : 0.6,
                        ),
                      ),
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _reloadAvailability(),
                      decoration: const InputDecoration(
                        hintText: 'Search machine code or name',
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _reloadAvailability,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
          child: Row(
            children: [
              _pillToggleChip(
                label: 'Slot search',
                selected: _slotSearchMode,
                onTap: () async {
                  final val = !_slotSearchMode;
                  if (val && (_availFrom == null || _availTo == null)) {
                    final now = DateTime.now();
                    final start = DateTime(
                      now.year,
                      now.month,
                      now.day,
                      8,
                      0,
                    ).add(const Duration(days: 1));
                    final end = start.add(const Duration(hours: 4));
                    setState(() {
                      _slotSearchMode = true;
                      _availFrom = start;
                      _availTo = end;
                    });
                  } else {
                    setState(() => _slotSearchMode = val);
                  }
                  _reloadAvailability();
                },
              ),
              const SizedBox(width: 8),
              _pillToggleChip(
                label: 'Available only',
                selected: _availableOnly,
                onTap: () {
                  setState(() => _availableOnly = !_availableOnly);
                  _reloadAvailability();
                },
              ),
              const SizedBox(width: 8),
              _pillToggleChip(
                label: _selectedCategoryId != null
                    ? (_categories
                              .where((c) => c.id == _selectedCategoryId)
                              .firstOrNull
                              ?.name ??
                          'Category')
                    : 'All categories',
                selected: _selectedCategoryId != null,
                onTap: _pickCategoryFilter,
              ),
              if (_departments.isNotEmpty) ...[
                const SizedBox(width: 8),
                _pillToggleChip(
                  label: _departments
                          .where((d) => d.id == _selectedDepartmentId)
                          .firstOrNull
                          ?.name ??
                      'Department',
                  selected: _selectedDepartmentId != null,
                  onTap: _pickDepartmentFilter,
                ),
              ],
              const SizedBox(width: 8),
              _pillToggleChip(
                label: _availFrom != null && _availTo != null
                    ? '${DateFormat('dd MMM').format(_availFrom!)} – ${DateFormat('dd MMM').format(_availTo!)}'
                    : 'Select window',
                selected: _availFrom != null && _availTo != null,
                onTap: _pickAvailabilityWindow,
              ),
              if (_availFrom != null)
                IconButton(
                  tooltip: 'Clear Window',
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    setState(() {
                      _availFrom = null;
                      _availTo = null;
                    });
                    _reloadAvailability();
                  },
                ),
            ],
          ),
        ),
      ),
      if (_slotSearchMode)
        SliverFillRemaining(
          hasScrollBody: true,
          child: _buildSlotSearchList(state, siteId, df),
        )
      else if (state.isLoadingAvailability && state.availabilityItems.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        )
      else if (displayedItems.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: Text('No machines match the availability filter'),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.builder(
            itemCount: displayedItems.length +
                (_availabilityKpiFilter == 'TOTAL' &&
                        state.availabilityNextCursor != null
                    ? 1
                    : 0),
            itemBuilder: (context, index) {
                      if (index >= displayedItems.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: OutlinedButton(
                              onPressed: () => _bookingBloc.add(
                                LoadMachinesAvailabilityEvent(
                                  siteId: siteId,
                                  categoryId: _selectedCategoryId,
                                  availableOnly: _availableOnly ? true : null,
                                  from: _availFrom,
                                  to: _availTo,
                                  query: _searchCtrl.text,
                                  loadMore: true,
                                ),
                              ),
                              child: const Text('Load More'),
                            ),
                          ),
                        );
                      }
                      final item = displayedItems[index];
                      final m = item.machine;
                      final statusColor = _availabilityStatusColor(
                        item.availabilityNow,
                      );
                      final theme = Theme.of(context);
                      final isDark = theme.brightness == Brightness.dark;
                      final cardBg = theme.cardColor;
                      return StaggerListRow(
                        index: index,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant
                                  .withValues(alpha: isDark ? 0.38 : 0.45),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.18 : 0.038,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      MachineAvailabilityDetailScreen(
                                        machineId: m.id,
                                        initialName: m.name,
                                        initialCode: m.code,
                                        siteId: m.siteId ?? siteId,
                                        initialDepartmentId:
                                            _selectedDepartmentId,
                                        initialFrom: _availFrom,
                                        initialTo: _availTo,
                                      ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      MachinePhotoThumb(
                                        photoDocumentId: m.photoDocumentId,
                                        siteId: m.siteId ?? siteId,
                                        size: 62,
                                        borderRadius: 12,
                                      ),
                                      const SizedBox(width: 11),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    m.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: theme.colorScheme
                                                          .onSurface,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2.5,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: statusColor
                                                        .withValues(
                                                      alpha:
                                                          isDark ? 0.24 : 0.13,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    _titleCase(
                                                      formatApiLabel(
                                                        item.availabilityNow,
                                                      ),
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: statusColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 1.5),
                                            Text(
                                              [
                                                m.code,
                                                if (m.categoryName != null &&
                                                    m.categoryName!.isNotEmpty)
                                                  m.categoryName!,
                                                if (m.subcategory != null &&
                                                    m.subcategory!.isNotEmpty)
                                                  m.subcategory!,
                                              ].join(' • '),
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (item.site != null &&
                                                item.site!.name.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.location_on_outlined,
                                                    size: 12.5,
                                                    color: theme.colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Expanded(
                                                    child: Text(
                                                      item.site!.name,
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: theme.colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 7),
                                  Wrap(
                                    spacing: 5,
                                    runSpacing: 5,
                                    children: [
                                      if (m.ownershipType != null)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          _titleCase(
                                            formatApiLabel(m.ownershipType),
                                          ),
                                        ),
                                      if (m.condition != null)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          'Cond: ${_titleCase(formatApiLabel(m.condition))}',
                                        ),
                                      if (m.registrationStatus != null)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          _titleCase(
                                            formatApiLabel(
                                              m.registrationStatus,
                                            ),
                                          ),
                                        ),
                                      if (item.readiness != null)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          _titleCase(
                                            formatApiLabel(
                                              item.readiness!.state,
                                            ),
                                          ),
                                          borderColor:
                                              item.readiness!.state == 'READY'
                                              ? AppPalette.success
                                              : AppPalette.warning,
                                        ),
                                      if (item.openMaintenanceEpisodes > 0)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          '${item.openMaintenanceEpisodes} Maint.',
                                          borderColor: AppPalette.warning,
                                        ),
                                      ...item.flags.map(
                                        (f) => _availBadge(
                                          theme,
                                          cardBg,
                                          _titleCase(formatApiLabel(f)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (item.readiness != null &&
                                      item
                                          .readiness!
                                          .blockerCodes
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      'Blockers: ${item.readiness!.blockerCodes.map(formatApiLabel).join(', ')}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(color: AppPalette.danger),
                                    ),
                                  ],
                                  if (item.expectedReleaseAt != null) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      'Est. next available: ${df.format(item.expectedReleaseAt!.toLocal())}',
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          ),
                        ),
                      );
                    },
                  ),
        ),
      ];
  }

  Widget _buildBookingsTab(MachineryBookingState state, String? siteId) {
    final df = DateFormat('dd MMM, hh:mm a');
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    const statuses = <String?>[
      null,
      'DRAFT',
      'SUBMITTED',
      'UNDER_REVIEW',
      'ACCEPTED',
      'REJECTED',
    ];
    if (state.requestStatusFilter == null && !state.isLoadingRequests) {
      _cachedReqTotal = state.requests.length;
      _cachedReqAccepted =
          state.requests.where((r) => r.status == 'ACCEPTED').length;
      _cachedReqDraft = state.requests.where((r) => r.status == 'DRAFT').length;
      _cachedReqSubmitted =
          state.requests.where((r) => r.status == 'SUBMITTED').length;
    }
    final totalReq = _cachedReqTotal ?? state.requests.length;
    final acceptedReq = _cachedReqAccepted ??
        state.requests.where((r) => r.status == 'ACCEPTED').length;
    final draftReq = _cachedReqDraft ??
        state.requests.where((r) => r.status == 'DRAFT').length;
    final submittedReq = _cachedReqSubmitted ??
        state.requests.where((r) => r.status == 'SUBMITTED').length;

    return Column(
      children: [
        // Curved primary backdrop straddling halfway behind 4 KPI cards
        Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 42,
              child: Container(
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(24),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _AvailKpiCard(
                      icon: Icons.format_list_bulleted_rounded,
                      count: '$totalReq',
                      label: 'Total',
                      color: primary,
                      isSelected: state.requestStatusFilter == null,
                      onTap: () => _reloadBookings(null),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AvailKpiCard(
                      icon: Icons.check_rounded,
                      count: '$acceptedReq',
                      label: 'Accepted',
                      color: AppPalette.success,
                      isSelected: state.requestStatusFilter == 'ACCEPTED',
                      onTap: () => _reloadBookings('ACCEPTED'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AvailKpiCard(
                      icon: Icons.description_outlined,
                      count: '$draftReq',
                      label: 'Draft',
                      color: theme.colorScheme.onSurfaceVariant,
                      isSelected: state.requestStatusFilter == 'DRAFT',
                      onTap: () => _reloadBookings('DRAFT'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AvailKpiCard(
                      icon: Icons.send_outlined,
                      count: '$submittedReq',
                      label: 'Submitted',
                      color: AppPalette.info,
                      isSelected: state.requestStatusFilter == 'SUBMITTED',
                      onTap: () => _reloadBookings('SUBMITTED'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Row(
            children: [
              _pillToggleChip(
                label: 'My requests',
                selected: !_showDepartmentRequests,
                onTap: () {
                  if (!_showDepartmentRequests) return;
                  setState(() {
                    _showDepartmentRequests = false;
                    _cachedReqTotal = null;
                    _cachedReqAccepted = null;
                    _cachedReqDraft = null;
                    _cachedReqSubmitted = null;
                  });
                  _reloadBookings(state.requestStatusFilter);
                },
              ),
              const SizedBox(width: 8),
              _pillToggleChip(
                label: 'Department',
                selected: _showDepartmentRequests,
                onTap: () {
                  if (_showDepartmentRequests) return;
                  setState(() {
                    _showDepartmentRequests = true;
                    _cachedReqTotal = null;
                    _cachedReqAccepted = null;
                    _cachedReqDraft = null;
                    _cachedReqSubmitted = null;
                  });
                  _reloadBookings(state.requestStatusFilter);
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: statuses.map((s) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _pillToggleChip(
                    label: s != null ? formatApiLabel(s) : 'All',
                    selected: state.requestStatusFilter == s,
                    onTap: () => _reloadBookings(s),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _reloadBookings(state.requestStatusFilter),
            child: state.isLoadingRequests && state.requests.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.requests.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(32),
                    children: const [
                      SizedBox(height: 48),
                      Center(child: Text('No booking requests found')),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 92),
                    itemCount:
                        state.requests.length +
                        (state.requestsNextCursor != null ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= state.requests.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: OutlinedButton(
                              onPressed: () => _bookingBloc.add(
                                LoadMachineryRequestsEvent(
                                  siteId: siteId,
                                  status: state.requestStatusFilter,
                                  loadMore: true,
                                ),
                              ),
                              child: const Text('Load More'),
                            ),
                          ),
                        );
                      }
                      final req = state.requests[index];
                      final statusColor = _requestStatusColor(req.status);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant
                                .withValues(alpha: isDark ? 0.38 : 0.45),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.20 : 0.045,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => MachineryRequestDetailScreen(
                                    requestId: req.id,
                                    initialRequest: req,
                                  ),
                                ),
                              );
                              if (mounted) {
                                _bookingBloc.add(
                                  LoadMachineryRequestsEvent(
                                    siteId: siteId,
                                    status: state.requestStatusFilter,
                                  ),
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor.withValues(
                                            alpha: isDark ? 0.24 : 0.13,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          formatApiLabel(req.status),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: statusColor,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        req.code,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: primary,
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme
                                              .surfaceContainerHighest
                                              .withValues(
                                            alpha: isDark ? 0.45 : 0.65,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          formatApiLabel(req.priority),
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    req.workTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2.5),
                                  Text(
                                    [
                                      if (req.machine != null)
                                        req.machine!.name
                                      else if (req.category != null)
                                        req.category!.name
                                      else
                                        formatApiLabel(req.selectionMode),
                                      formatApiLabel(req.purpose),
                                    ].join(' • '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  if (req.requestedStartAt != null &&
                                      req.requestedEndAt != null) ...[
                                    const SizedBox(height: 5),
                                    Text(
                                      '${df.format(req.requestedStartAt!.toLocal())} → ${df.format(req.requestedEndAt!.toLocal())}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                  if (req.isDraft) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        OutlinedButton(
                                          onPressed: state.isSubmitting
                                              ? null
                                              : () async {
                                                  final updated =
                                                      await Navigator.of(
                                                        context,
                                                      ).push<
                                                        MachineryRequestItem
                                                      >(
                                                        MaterialPageRoute<
                                                          MachineryRequestItem
                                                        >(
                                                          builder: (_) =>
                                                              MachineryBookingFormScreen(
                                                                existingRequest:
                                                                    req,
                                                              ),
                                                        ),
                                                      );
                                                  if (updated != null &&
                                                      mounted) {
                                                    _bookingBloc.add(
                                                      LoadMachineryRequestsEvent(
                                                        siteId: siteId,
                                                        status: state
                                                            .requestStatusFilter,
                                                      ),
                                                    );
                                                  }
                                                },
                                          child: const Text('Edit'),
                                        ),
                                        const SizedBox(width: 8),
                                        FilledButton(
                                          onPressed: state.isSubmitting
                                              ? null
                                              : () => _bookingBloc.add(
                                                  SubmitMachineryRequestEvent(
                                                    requestId: req.id,
                                                    expectedVersion:
                                                        req.version,
                                                  ),
                                                ),
                                          child: state.isSubmitting
                                              ? const SizedBox(
                                                  width: 14,
                                                  height: 14,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                      ),
                                                )
                                              : const Text('Submit'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSlotSearchList(
    MachineryBookingState state,
    String? siteId,
    DateFormat df,
  ) {
    if (state.isSearchingSchedule && state.scheduleSearchResult == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final res = state.scheduleSearchResult;
    if (res == null || res.candidates.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        children: const [
          SizedBox(height: 48),
          Center(child: Text('No machines found for the selected slot')),
        ],
      );
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: res.candidates.length,
      itemBuilder: (context, index) {
        final cand = res.candidates[index];
        final m = cand.machine;
        final isSlotAvail = cand.slot.available;
        final slotColor = isSlotAvail ? AppPalette.success : AppPalette.danger;
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MachineAvailabilityDetailScreen(
                    machineId: m.id,
                    initialName: m.name,
                    initialCode: m.code,
                    siteId: m.siteId ?? siteId,
                    initialDepartmentId: _selectedDepartmentId,
                    initialFrom: _availFrom,
                    initialTo: _availTo,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: slotColor.withValues(alpha: 0.14),
                        child: Icon(
                          isSlotAvail
                              ? Icons.check_circle_outline_rounded
                              : Icons.lock_outline_rounded,
                          size: 18,
                          color: slotColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${m.name} (${m.code})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              [
                                formatApiLabel(cand.availabilityNow),
                                if (cand.readinessState != null)
                                  'Readiness: ${formatApiLabel(cand.readinessState)}',
                              ].join(' • '),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: slotColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isSlotAvail ? 'Slot Free' : 'Conflict',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: slotColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (cand.slot.conflicts.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    ...cand.slot.conflicts.map(
                      (c) => Text(
                        '• ${formatApiLabel(c.state)}${c.startUtc != null ? ' (${df.format(c.startUtc!.toLocal())})' : ''}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppPalette.danger,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _pillToggleChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant
                    .withValues(alpha: isDark ? 0.45 : 0.65),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  String _titleCase(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return cleaned;
    return cleaned
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }

  Widget _availBadge(
    ThemeData theme,
    Color cardBg,
    String text, {
    Color? borderColor,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    final tone = borderColor ?? theme.colorScheme.onSurfaceVariant;
    final bg = borderColor != null
        ? borderColor.withValues(alpha: isDark ? 0.22 : 0.12)
        : theme.colorScheme.surfaceContainerHighest
              .withValues(alpha: isDark ? 0.42 : 0.6);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: tone,
        ),
      ),
    );
  }

  Widget _buildReviewsTab() {
    final df = DateFormat('dd MMM yyyy, hh:mm a');
    return RefreshIndicator(
      onRefresh: _loadPendingReviews,
      child: _loadingReviews && _pendingReviews.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _reviewsError != null && _pendingReviews.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 48),
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: AppPalette.danger,
                    ),
                    const SizedBox(height: 12),
                    Text(_reviewsError!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    Center(
                      child: FilledButton.tonal(
                        onPressed: _loadPendingReviews,
                        child: const Text('Retry'),
                      ),
                    ),
                  ],
                )
              : _pendingReviews.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: const [
                        SizedBox(height: 64),
                        Icon(
                          Icons.fact_check_outlined,
                          size: 52,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No pending completion reviews.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: _pendingReviews.length,
                      itemBuilder: (context, idx) {
                        final item = _pendingReviews[idx];
                        final finishedDt = DateTime.tryParse(
                          item.workFinishedAt ?? '',
                        )?.toLocal();
                        final returnDt = DateTime.tryParse(
                          item.returnConfirmedAt ?? '',
                        )?.toLocal();
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            leading: CircleAvatar(
                              backgroundColor: Colors.indigo.withValues(
                                alpha: 0.12,
                              ),
                              child: const Icon(
                                Icons.fact_check_outlined,
                                color: Colors.indigo,
                              ),
                            ),
                            title: Text(
                              '${item.allocationCode} • ${item.machineName ?? item.machineCode ?? 'Machine'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  'Status: ${formatApiLabel(item.completionReviewStatus)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                if (finishedDt != null)
                                  Text(
                                    'Finished: ${df.format(finishedDt)}',
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                if (returnDt != null)
                                  Text(
                                    'Return Confirmed: ${df.format(returnDt)}',
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => CompletionReviewScreen(
                                    allocationId: item.allocationId,
                                    siteId: item.siteId,
                                    isReviewer: true,
                                  ),
                                ),
                              );
                              if (mounted) await _loadPendingReviews();
                            },
                          ),
                        );
                      },
                    ),
    );
  }
}

class _AvailKpiCard extends StatelessWidget {
  final IconData icon;
  final String count;
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback? onTap;

  const _AvailKpiCard({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: isSelected
          ? Color.alphaBlend(
              color.withValues(alpha: isDark ? 0.18 : 0.08),
              theme.cardColor,
            )
          : theme.cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? color
                  : theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.45 : 0.45),
              width: isSelected ? 1.6 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(height: 5),
              Text(
                count,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? color : theme.colorScheme.onSurface,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      isSelected ? color : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
