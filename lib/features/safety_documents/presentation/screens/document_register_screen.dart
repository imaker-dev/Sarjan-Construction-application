import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/pinned_segment_header_delegate.dart';
import 'package:sarjan_construction/core/widgets/realtime_notification_listener.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/domain/models/safety_record_models.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_event.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/constants/safety_documents_strings.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/safety_record_detail_screen.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/safety_record_form_screen.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/widgets/safety_record_card.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/widgets/safety_records_calendar_tab.dart';

class DocumentRegisterScreen extends StatefulWidget {
  const DocumentRegisterScreen({super.key});

  @override
  State<DocumentRegisterScreen> createState() => _DocumentRegisterScreenState();
}

class _DocumentRegisterScreenState extends State<DocumentRegisterScreen>
    with SingleTickerProviderStateMixin {
  late final SafetyDocumentsBloc _bloc;
  late final TabController _tabController;
  final _searchCtrl = TextEditingController();
  String _statusFilter = SafetyDocumentsStrings.allFilter;
  DateTime? _workDateFilter;
  bool _initialLoadTriggered = false;
  bool _calendarLoaded = false;

  @override
  void initState() {
    super.initState();
    _bloc = SafetyDocumentsBloc();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() {});
    if (_tabController.index == 1 && !_calendarLoaded) {
      final siteId = _bloc.state.activeScopeId ??
          context.read<AuthBloc>().state.user?.resolveAttendanceAnchor().siteId;
      if (siteId != null && siteId.isNotEmpty) {
        _calendarLoaded = true;
        final employeeId = context.read<AuthBloc>().state.user?.employeeId;
        _bloc.add(
          LoadSafetyRecordsCalendarEvent(
            siteId: siteId,
            month: DateFormat('yyyy-MM').format(DateTime.now()),
            employeeId: employeeId,
          ),
        );
        _bloc.add(
          LoadRegisterDocumentsEvent(
            scopeType: RegisterScopeType.site,
            scopeId: siteId,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    _searchCtrl.dispose();
    _bloc.close();
    super.dispose();
  }

  void _triggerInitialLoad(AuthState authState) {
    if (_initialLoadTriggered) return;
    _initialLoadTriggered = true;
    final siteId = authState.user?.resolveAttendanceAnchor().siteId;
    _bloc.add(LoadSafetyRecordsEvent(siteId: siteId));
  }

  Future<void> _pickFilterDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial =
        (_workDateFilter != null && !_workDateFilter!.isAfter(today))
            ? _workDateFilter!
            : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null && mounted) {
      setState(() => _workDateFilter = picked);
    }
  }

  Future<void> _openCreateRecord(
    BuildContext context,
    SafetyDocumentsState state,
  ) async {
    final siteId = state.activeScopeId ?? '';
    if (siteId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active site available.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }
    final saved = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute<dynamic>(
        builder: (_) => BlocProvider<SafetyDocumentsBloc>.value(
          value: _bloc,
          child: SafetyRecordFormScreen(
            siteId: siteId,
            initialWorkDate: _workDateFilter,
          ),
        ),
      ),
    );
    if (saved != null && mounted) {
      _bloc.add(LoadSafetyRecordsEvent(siteId: siteId, silent: true));
    }
  }

  Future<void> _openRecordDetail(
    BuildContext context,
    SafetyRecord record,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<SafetyDocumentsBloc>.value(
          value: _bloc,
          child: SafetyRecordDetailScreen(record: record),
        ),
      ),
    );
    if (mounted && (_bloc.state.activeScopeId ?? '').isNotEmpty) {
      _bloc.add(
        LoadSafetyRecordsEvent(
          siteId: _bloc.state.activeScopeId,
          silent: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        _triggerInitialLoad(authState);
        final user = authState.user ?? const AuthUser.empty();
        final access = authState.access;
        final canCreate = access.hasOperation(OperationKeys.documentUpload) ||
            user.isSafetyUser ||
            user.roleType == UserRole.siteEngineer ||
            user.roleType == UserRole.projectInCharge ||
            user.roleType == UserRole.admin;
        final canEditMetadata =
            access.hasOperation(OperationKeys.documentLink) ||
                user.roleType == UserRole.projectInCharge ||
                user.roleType == UserRole.admin;

        return BlocProvider<SafetyDocumentsBloc>.value(
          value: _bloc,
          child: RealtimeNotificationListener(
            onNotification: (notif) {
              final evt = notif.eventType.toUpperCase();
              if (evt.contains('RECORD') || evt.contains('SAFETY')) {
                _bloc.add(
                  LoadSafetyRecordsEvent(
                    siteId: _bloc.state.activeScopeId,
                    silent: true,
                  ),
                );
              }
            },
            onReconnect: () => _bloc.add(
              LoadSafetyRecordsEvent(
                siteId: _bloc.state.activeScopeId,
                silent: true,
              ),
            ),
            child: BlocConsumer<SafetyDocumentsBloc, SafetyDocumentsState>(
              listener: (context, state) {
                if (state.recordsError != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.recordsError!),
                      backgroundColor: AppPalette.danger,
                    ),
                  );
                }
              },
              builder: (context, state) {
                final records = state.records;
                const statusOrder = [
                  SafetyDocumentsStrings.allFilter,
                  'DRAFT',
                  'SUBMITTED',
                  'UNDER_REVIEW',
                  'RETURNED',
                  'ACCEPTED',
                  'REJECTED',
                ];
                final presentStatuses =
                    records.map((r) => r.status.apiValue).toSet();
                final filterChips = statusOrder
                    .where((s) =>
                        s == SafetyDocumentsStrings.allFilter ||
                        s == 'DRAFT' ||
                        s == 'SUBMITTED' ||
                        s == 'RETURNED' ||
                        presentStatuses.contains(s))
                    .toList();
                if (!filterChips.contains(_statusFilter)) {
                  _statusFilter = SafetyDocumentsStrings.allFilter;
                }

                final query = _searchCtrl.text.trim().toLowerCase();
                final dateFilterApi = _workDateFilter != null
                    ? DateFormat('yyyy-MM-dd').format(_workDateFilter!)
                    : null;
                final dateFilterDisplay = _workDateFilter != null
                    ? DateFormat('dd/MM/yyyy').format(_workDateFilter!)
                    : null;

                final filtered = records.where((r) {
                  if (_statusFilter != SafetyDocumentsStrings.allFilter &&
                      r.status.apiValue != _statusFilter) {
                    return false;
                  }
                  if (dateFilterApi != null && r.workDate != dateFilterApi) {
                    return false;
                  }
                  if (query.isNotEmpty) {
                    final hay = [
                      r.displayTypeName,
                      r.recordTypeKey ?? '',
                      r.zone ?? '',
                      r.floor ?? '',
                      r.shiftKey ?? '',
                      r.workActivity ?? '',
                      r.contractorName ?? '',
                      r.reportingDepartmentName ?? '',
                      r.formattedWorkDate,
                    ].join(' ').toLowerCase();
                    if (!hay.contains(query)) return false;
                  }
                  return true;
                }).toList();

                final primary = theme.colorScheme.primary;
                final isDark = theme.brightness == Brightness.dark;
                final topPad = MediaQuery.paddingOf(context).top;

                final totalCount = records.length;
                final draftCount = records
                    .where((r) => r.status == SafetyRecordStatus.draft)
                    .length;
                final submittedCount = records
                    .where((r) => r.status == SafetyRecordStatus.submitted)
                    .length;
                final returnedCount = records
                    .where((r) => r.status == SafetyRecordStatus.returned)
                    .length;

                final keyboardOpen =
                    MediaQuery.viewInsetsOf(context).bottom > 0;
                return Scaffold(
                  floatingActionButtonLocation:
                      FloatingActionButtonLocation.centerFloat,
                  floatingActionButton: (_tabController.index == 0 &&
                          canCreate &&
                          !keyboardOpen)
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SizedBox(
                            width: double.infinity,
                            height: 48,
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
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              onPressed: () =>
                                  _openCreateRecord(context, state),
                              icon: const Icon(Icons.add_rounded, size: 21),
                              label: const Text('New record'),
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
                              _bloc.add(
                                LoadSafetyRecordsEvent(
                                  siteId: state.activeScopeId,
                                ),
                              );
                              await _bloc.stream
                                  .firstWhere((s) => !s.isLoadingRecords);
                            }
                          },
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              SliverToBoxAdapter(
                                child: Container(
                                  width: double.infinity,
                                  color: primary,
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 10, 16, 4),
                                  child: Row(
                                    children: [
                                      const Expanded(
                                        child: Text(
                                          'Safety Records',
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            height: 1.15,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        onTap: _pickFilterDate,
                                        child: Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: Colors.black
                                                .withValues(alpha: 0.16),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.calendar_today_outlined,
                                            color: Colors.white,
                                            size: 18,
                                          ),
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
                                        color: Colors.black
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: AnimatedBuilder(
                                        animation: _tabController,
                                        builder: (context, _) {
                                          final activeIndex =
                                              _tabController.index;
                                          const tabs = ['Records', 'Calendar'];
                                          return Row(
                                            children: [
                                              for (var i = 0;
                                                  i < tabs.length;
                                                  i++)
                                                Expanded(
                                                  child: InkWell(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            11),
                                                    onTap: () => _tabController
                                                        .animateTo(i),
                                                    child: AnimatedContainer(
                                                      duration: const Duration(
                                                        milliseconds: 180,
                                                      ),
                                                      height: 36,
                                                      decoration: BoxDecoration(
                                                        color: activeIndex == i
                                                            ? Colors.white
                                                            : Colors
                                                                .transparent,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(11),
                                                      ),
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                        tabs[i],
                                                        style: TextStyle(
                                                          fontSize: 13.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: activeIndex ==
                                                                  i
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
                              if (_tabController.index == 0) ...[
                                if (state.isLoadingRecords)
                                  const SliverToBoxAdapter(
                                    child: LinearProgressIndicator(
                                      minHeight: 2.5,
                                    ),
                                  ),
                                // Curved primary backdrop behind 4 compact KPI cards
                                SliverToBoxAdapter(
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        right: 0,
                                        height: 40,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: primary,
                                            borderRadius:
                                                const BorderRadius.vertical(
                                              bottom: Radius.circular(24),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          14,
                                          2,
                                          14,
                                          0,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: _RecordKpiCard(
                                                icon: Icons.assignment_outlined,
                                                count: '$totalCount',
                                                label: 'Total',
                                                color: primary,
                                                isSelected: _statusFilter ==
                                                    SafetyDocumentsStrings
                                                        .allFilter,
                                                onTap: () => setState(
                                                  () => _statusFilter =
                                                      SafetyDocumentsStrings
                                                          .allFilter,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _RecordKpiCard(
                                                icon: Icons.edit_note_rounded,
                                                count: '$draftCount',
                                                label: 'Draft',
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                                isSelected:
                                                    _statusFilter == 'DRAFT',
                                                onTap: () => setState(
                                                  () => _statusFilter = 'DRAFT',
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _RecordKpiCard(
                                                icon: Icons.check_circle_outline,
                                                count: '$submittedCount',
                                                label: 'Submitted',
                                                color: AppPalette.success,
                                                isSelected: _statusFilter ==
                                                    'SUBMITTED',
                                                onTap: () => setState(
                                                  () => _statusFilter =
                                                      'SUBMITTED',
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: _RecordKpiCard(
                                                icon: Icons.replay_rounded,
                                                count: '$returnedCount',
                                                label: 'Returned',
                                                color: AppPalette.warning,
                                                isSelected:
                                                    _statusFilter == 'RETURNED',
                                                onTap: () => setState(
                                                  () => _statusFilter =
                                                      'RETURNED',
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (state.sites.length > 1)
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        12,
                                        14,
                                        0,
                                      ),
                                      child: DropdownButtonFormField<String>(
                                        initialValue: state.sites.any(
                                          (s) => s['id'] == state.activeScopeId,
                                        )
                                            ? state.activeScopeId
                                            : null,
                                        decoration: const InputDecoration(
                                          labelText:
                                              SafetyDocumentsStrings.siteLabel,
                                          isDense: true,
                                        ),
                                        items: state.sites
                                            .map(
                                              (s) => DropdownMenuItem<String>(
                                                value: s['id'],
                                                child: Text(
                                                  s['name'] ?? s['id'] ?? '',
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            _calendarLoaded = false;
                                            _bloc.add(
                                              LoadSafetyRecordsEvent(
                                                siteId: val,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: 2),
                                ),
                                SliverPersistentHeader(
                                  pinned: true,
                                  delegate: PinnedSegmentHeaderDelegate(
                                    height: 66,
                                    backgroundColor:
                                        theme.scaffoldBackgroundColor,
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        10,
                                        14,
                                        8,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: _searchCtrl,
                                              onChanged: (_) =>
                                                  setState(() {}),
                                              decoration: InputDecoration(
                                                hintText:
                                                    'Search type, zone, activity...',
                                                prefixIcon: const Icon(
                                                  Icons.search,
                                                  size: 20,
                                                ),
                                                isDense: true,
                                                filled: true,
                                                fillColor: theme.cardColor,
                                                suffixIcon:
                                                    _searchCtrl.text.isNotEmpty
                                                        ? IconButton(
                                                            icon: const Icon(
                                                              Icons.close,
                                                              size: 18,
                                                            ),
                                                            onPressed: () {
                                                              _searchCtrl
                                                                  .clear();
                                                              setState(() {});
                                                            },
                                                          )
                                                        : null,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          OutlinedButton.icon(
                                            onPressed: _pickFilterDate,
                                            icon: const Icon(
                                              Icons.calendar_today_outlined,
                                              size: 15,
                                            ),
                                            label: Text(
                                              dateFilterDisplay ?? 'Date',
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          if (_workDateFilter != null)
                                            IconButton(
                                              tooltip: SafetyDocumentsStrings
                                                  .clearDateFilter,
                                              icon: const Icon(
                                                Icons.close,
                                                size: 18,
                                              ),
                                              onPressed: () => setState(
                                                () => _workDateFilter = null,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      2,
                                      14,
                                      10,
                                    ),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: filterChips.map((statusApi) {
                                          final isSel =
                                              _statusFilter == statusApi;
                                          final label = statusApi ==
                                                  SafetyDocumentsStrings
                                                      .allFilter
                                              ? 'All'
                                              : SafetyRecordStatus.fromApi(
                                                  statusApi,
                                                ).label;
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(right: 8),
                                            child: InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                              onTap: () => setState(
                                                () => _statusFilter = statusApi,
                                              ),
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 160,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 14,
                                                  vertical: 7,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isSel
                                                      ? primary
                                                      : theme.cardColor,
                                                  borderRadius:
                                                      BorderRadius.circular(24),
                                                  border: Border.all(
                                                    color: isSel
                                                        ? primary
                                                        : theme.colorScheme
                                                            .outlineVariant
                                                            .withValues(
                                                            alpha: isDark
                                                                ? 0.45
                                                                : 0.65,
                                                          ),
                                                  ),
                                                ),
                                                child: Text(
                                                  label,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: isSel
                                                        ? Colors.white
                                                        : theme.colorScheme
                                                            .onSurface,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ),
                                ),
                                if (filtered.isEmpty && !state.isLoadingRecords)
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 52,
                                        horizontal: 24,
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.assignment_outlined,
                                            size: 46,
                                            color: theme
                                                .colorScheme.onSurfaceVariant
                                                .withValues(alpha: 0.55),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            'No safety records found.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Tap "+ New record" to create a draft or submit a safety record.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  SliverPadding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    sliver: SliverList.builder(
                                      itemCount: filtered.length,
                                      itemBuilder: (context, index) {
                                        final rec = filtered[index];
                                        return SafetyRecordCard(
                                          record: rec,
                                          onTap: () =>
                                              _openRecordDetail(context, rec),
                                        );
                                      },
                                    ),
                                  ),
                                const SliverToBoxAdapter(
                                  child: SizedBox(height: 92),
                                ),
                              ] else
                                SliverFillRemaining(
                                  hasScrollBody: true,
                                  child: SafetyRecordsCalendarTab(
                                    siteId: state.activeScopeId ??
                                        authState.user
                                            ?.resolveAttendanceAnchor()
                                            .siteId,
                                    employeeId: authState.user?.employeeId,
                                    canUpload: canCreate,
                                    canEditMetadata: canEditMetadata,
                                  ),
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
      },
    );
  }
}

class _RecordKpiCard extends StatelessWidget {
  final IconData icon;
  final String count;
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback? onTap;

  const _RecordKpiCard({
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
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected
                  ? color
                  : theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.45 : 0.45),
              width: isSelected ? 1.6 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(height: 4),
              Text(
                count,
                style: TextStyle(
                  fontSize: 16,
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
                  fontSize: 9.5,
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
