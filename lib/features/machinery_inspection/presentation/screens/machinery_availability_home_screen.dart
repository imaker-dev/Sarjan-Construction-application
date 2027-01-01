import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/animations/animations.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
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
            return Scaffold(
              appBar: AppCommonAppBar(
                title: 'Machinery Availability',
                subtitle: 'Check Availability & Book Equipment',
                bottom: TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'Availability'),
                    Tab(text: 'My Bookings'),
                    Tab(text: 'Reviews'),
                  ],
                ),
              ),
              body: TabBarView(
                controller: _tabController,
                children: [
                  _buildAvailabilityTab(state, siteId),
                  _buildBookingsTab(state, siteId),
                  _buildReviewsTab(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAvailabilityTab(MachineryBookingState state, String? siteId) {
    final df = DateFormat('dd MMM, hh:mm a');
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: TextField(
            controller: _searchCtrl,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _reloadAvailability(),
            decoration: InputDecoration(
              hintText: 'Search by machine code or name...',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                onPressed: _reloadAvailability,
              ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Row(
            children: [
              FilterChip(
                label: const Text('Slot Search'),
                selected: _slotSearchMode,
                avatar: const Icon(Icons.manage_search_rounded, size: 16),
                onSelected: (val) async {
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
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Available Only'),
                selected: _availableOnly,
                onSelected: (val) {
                  setState(() => _availableOnly = val);
                  _reloadAvailability();
                },
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.category_outlined, size: 16),
                label: Text(
                  _selectedCategoryId != null
                      ? (_categories
                                .where((c) => c.id == _selectedCategoryId)
                                .firstOrNull
                                ?.name ??
                            'Category')
                      : 'All Categories',
                ),
                onPressed: _pickCategoryFilter,
                visualDensity: VisualDensity.compact,
              ),
              if (_departments.isNotEmpty) ...[
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.apartment_outlined, size: 16),
                  label: Text(
                    _departments
                            .where((d) => d.id == _selectedDepartmentId)
                            .firstOrNull
                            ?.name ??
                        'Department',
                  ),
                  onPressed: _pickDepartmentFilter,
                  visualDensity: VisualDensity.compact,
                ),
              ],
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.date_range_rounded, size: 16),
                label: Text(
                  _availFrom != null && _availTo != null
                      ? '${DateFormat('dd MMM').format(_availFrom!)} – ${DateFormat('dd MMM').format(_availTo!)}'
                      : 'Select Window',
                ),
                onPressed: _pickAvailabilityWindow,
                visualDensity: VisualDensity.compact,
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
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _reloadAvailability(),
            child: _slotSearchMode
                ? _buildSlotSearchList(state, siteId, df)
                : state.isLoadingAvailability && state.availabilityItems.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.availabilityItems.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(32),
                    children: const [
                      SizedBox(height: 48),
                      Center(
                        child: Text(
                          'No machines match the availability filter',
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount:
                        state.availabilityItems.length +
                        (state.availabilityNextCursor != null ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= state.availabilityItems.length) {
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
                      final item = state.availabilityItems[index];
                      final m = item.machine;
                      final statusColor = _availabilityStatusColor(
                        item.availabilityNow,
                      );
                      final theme = Theme.of(context);
                      final cardBg = theme.brightness == Brightness.dark
                          ? Colors.black
                          : Colors.white;
                      return StaggerListRow(
                        index: index,
                        child: Card(
                          elevation: 0,
                          color: cardBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          margin: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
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
                              padding: const EdgeInsets.all(12),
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
                                        size: 72,
                                        borderRadius: 10,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    '${m.name} (${m.code})',
                                                    style: theme
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 7,
                                                        vertical: 3,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: cardBg,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                    border: Border.all(
                                                      color: statusColor,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    formatApiLabel(
                                                      item.availabilityNow,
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
                                            if (m.categoryName != null &&
                                                m.categoryName!.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                [
                                                  m.categoryName!,
                                                  if (m.subcategory != null &&
                                                      m.subcategory!.isNotEmpty)
                                                    m.subcategory!,
                                                ].join(' • '),
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: theme
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                            if (item.site != null &&
                                                item.site!.name.isNotEmpty) ...[
                                              const SizedBox(height: 3),
                                              Text(
                                                item.site!.name,
                                                style: theme
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: theme
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      if (m.ownershipType != null)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          formatApiLabel(m.ownershipType),
                                        ),
                                      if (m.condition != null)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          'Cond: ${formatApiLabel(m.condition)}',
                                        ),
                                      if (m.registrationStatus != null)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          formatApiLabel(m.registrationStatus),
                                        ),
                                      if (item.readiness != null)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          'Readiness: ${formatApiLabel(item.readiness!.state)}',
                                          borderColor:
                                              item.readiness!.state == 'READY'
                                              ? AppPalette.success
                                              : AppPalette.warning,
                                        ),
                                      if (item.openMaintenanceEpisodes > 0)
                                        _availBadge(
                                          theme,
                                          cardBg,
                                          '${item.openMaintenanceEpisodes} Maintenance',
                                          borderColor: AppPalette.warning,
                                        ),
                                      ...item.flags.map(
                                        (f) => _availBadge(
                                          theme,
                                          cardBg,
                                          formatApiLabel(f),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (item.readiness != null &&
                                      item
                                          .readiness!
                                          .blockerCodes
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      'Blockers: ${item.readiness!.blockerCodes.map(formatApiLabel).join(', ')}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(color: AppPalette.danger),
                                    ),
                                  ],
                                  if (item.expectedReleaseAt != null) ...[
                                    const SizedBox(height: 4),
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
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookingsTab(MachineryBookingState state, String? siteId) {
    final df = DateFormat('dd MMM, hh:mm a');
    const statuses = <String?>[
      null,
      'DRAFT',
      'SUBMITTED',
      'UNDER_REVIEW',
      'ACCEPTED',
      'REJECTED',
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('My Requests'),
                selected: !_showDepartmentRequests,
                onSelected: (_) {
                  if (!_showDepartmentRequests) return;
                  setState(() => _showDepartmentRequests = false);
                  _reloadBookings(state.requestStatusFilter);
                },
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Department'),
                selected: _showDepartmentRequests,
                onSelected: (_) {
                  if (_showDepartmentRequests) return;
                  setState(() => _showDepartmentRequests = true);
                  _reloadBookings(state.requestStatusFilter);
                },
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: statuses.map((s) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(s != null ? formatApiLabel(s) : 'All'),
                          selected: state.requestStatusFilter == s,
                          onSelected: (_) => _reloadBookings(s),
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: () async {
                  final created = await Navigator.of(context)
                      .push<MachineryRequestItem>(
                        MaterialPageRoute<MachineryRequestItem>(
                          builder: (_) => MachineryBookingFormScreen(
                            siteId: siteId,
                            initialCategoryId: _selectedCategoryId,
                            initialDepartmentId: _selectedDepartmentId,
                          ),
                        ),
                      );
                  if (created != null && mounted) {
                    _reloadBookings(state.requestStatusFilter);
                  }
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New'),
              ),
            ],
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
                    padding: const EdgeInsets.all(16),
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
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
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
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        formatApiLabel(req.status),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: statusColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      req.code,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelMedium,
                                    ),
                                    const Spacer(),
                                    Text(
                                      formatApiLabel(req.priority),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  req.workTitle,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 3),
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
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (req.requestedStartAt != null &&
                                    req.requestedEndAt != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '${df.format(req.requestedStartAt!.toLocal())} → ${df.format(req.requestedEndAt!.toLocal())}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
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
                                                  expectedVersion: req.version,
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

  Widget _availBadge(
    ThemeData theme,
    Color cardBg,
    String text, {
    Color? borderColor,
  }) {
    final tone = borderColor ?? theme.colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: borderColor ?? theme.colorScheme.outlineVariant,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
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
