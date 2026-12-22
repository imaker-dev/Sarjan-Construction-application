import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_common_app_bar.dart';
import 'package:sarjan_construction/core/widgets/realtime_notification_listener.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_state.dart';
import 'package:sarjan_construction/features/safety_documents/domain/enums/document_enums.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_bloc.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_event.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/bloc/safety_documents_state.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/constants/safety_documents_strings.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_details_screen.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/screens/document_upload_screen.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/widgets/document_register_card.dart';
import 'package:sarjan_construction/features/safety_documents/presentation/widgets/link_existing_document_sheet.dart';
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
  DateTime? _issueDateFilter;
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
    _bloc.add(
      LoadRegisterDocumentsEvent(
        scopeType: RegisterScopeType.site,
        scopeId: siteId,
      ),
    );
  }

  Future<void> _pickFilterDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial =
        (_issueDateFilter != null && !_issueDateFilter!.isAfter(today))
            ? _issueDateFilter!
            : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null && mounted) {
      setState(() => _issueDateFilter = picked);
    }
  }

  void _openUploadScreen(BuildContext context, SafetyDocumentsState state) {
    final scopeId = state.activeScopeId ?? '';
    if (scopeId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active site or project available.'),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider<SafetyDocumentsBloc>.value(
          value: _bloc,
          child: DocumentUploadScreen(
            scopeType: state.activeScopeType,
            scopeId: scopeId,
          ),
        ),
      ),
    );
  }

  void _openLinkExistingSheet(
      BuildContext context, SafetyDocumentsState state) {
    final scopeId = state.activeScopeId ?? '';
    if (scopeId.isEmpty) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider<SafetyDocumentsBloc>.value(
        value: _bloc,
        child: LinkExistingDocumentSheet(
          scopeType: state.activeScopeType,
          scopeId: scopeId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        _triggerInitialLoad(authState);
        final user = authState.user ?? const AuthUser.empty();
        final access = authState.access;
        final canUpload = access.hasOperation(OperationKeys.documentUpload) ||
            user.isSafetyUser ||
            user.roleType == UserRole.siteEngineer ||
            user.roleType == UserRole.projectInCharge ||
            user.roleType == UserRole.admin;
        final canLinkOrEdit = access.hasOperation(OperationKeys.documentLink) ||
            user.roleType == UserRole.projectInCharge ||
            user.roleType == UserRole.admin;

        return BlocProvider<SafetyDocumentsBloc>.value(
          value: _bloc,
          child: RealtimeNotificationListener(
            onNotification: (notif) {
              if (notif.eventType.toUpperCase().contains('DOCUMENT')) {
                _bloc.add(
                  LoadRegisterDocumentsEvent(
                    scopeType: _bloc.state.activeScopeType,
                    scopeId: _bloc.state.activeScopeId,
                  ),
                );
              }
            },
            onReconnect: () => _bloc.add(
              LoadRegisterDocumentsEvent(
                scopeType: _bloc.state.activeScopeType,
                scopeId: _bloc.state.activeScopeId,
              ),
            ),
            child: BlocConsumer<SafetyDocumentsBloc, SafetyDocumentsState>(
              listener: (context, state) {
                if (state.errorMessage != null &&
                    state.status == SafetyDocumentsStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorMessage!),
                      backgroundColor: AppPalette.danger,
                    ),
                  );
                  _bloc.add(const ClearSafetyDocumentMessagesEvent());
                }
              },
              builder: (context, state) {
                final dynamicStatuses = <String>{
                  SafetyDocumentsStrings.allFilter,
                  ...state.documents.map((d) => d.linkStatus.apiValue),
                }.toList();
                if (!dynamicStatuses.contains(_statusFilter)) {
                  _statusFilter = SafetyDocumentsStrings.allFilter;
                }

                final query = _searchCtrl.text.trim().toLowerCase();
                final dateFilterStr = _issueDateFilter != null
                    ? DateFormat('yyyy-MM-dd').format(_issueDateFilter!)
                    : null;

                final filtered = state.documents.where((d) {
                  if (_statusFilter != SafetyDocumentsStrings.allFilter &&
                      d.linkStatus.apiValue != _statusFilter) {
                    return false;
                  }
                  if (dateFilterStr != null) {
                    final docDateStr = d.issueDate != null
                        ? DateFormat('yyyy-MM-dd')
                            .format(d.issueDate!.toLocal())
                        : null;
                    if (docDateStr != dateFilterStr) return false;
                  }
                  if (query.isNotEmpty) {
                    final hay = [
                      d.title,
                      d.documentType.label,
                      d.documentNumber ?? '',
                      d.discipline?.label ?? '',
                      d.revision ?? '',
                      d.fileName ?? '',
                    ].join(' ').toLowerCase();
                    if (!hay.contains(query)) return false;
                  }
                  return true;
                }).toList();

                return Scaffold(
                  appBar: AppCommonAppBar(
                    title: AppStrings.safetyDocumentsTitle,
                    actions: [
                      if (_tabController.index == 0 &&
                          canLinkOrEdit &&
                          (state.activeScopeId ?? '').isNotEmpty)
                        IconButton(
                          tooltip: SafetyDocumentsStrings.linkExistingDocument,
                          icon: const Icon(Icons.add_link_rounded),
                          onPressed: () =>
                              _openLinkExistingSheet(context, state),
                        ),
                    ],
                    bottom: TabBar(
                      controller: _tabController,
                      tabs: const [
                        Tab(
                          icon: Icon(Icons.folder_copy_outlined, size: 18),
                          text: SafetyDocumentsStrings.documentsTabLabel,
                        ),
                        Tab(
                          icon: Icon(Icons.calendar_month_rounded, size: 18),
                          text: SafetyDocumentsStrings.uploadCalendarTabLabel,
                        ),
                      ],
                    ),
                  ),
                  floatingActionButton: (_tabController.index == 0 && canUpload)
                      ? FloatingActionButton.extended(
                          onPressed: () => _openUploadScreen(context, state),
                          icon: const Icon(Icons.upload_file_rounded),
                          label:
                              const Text(SafetyDocumentsStrings.uploadDocument),
                        )
                      : null,
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      Column(
                    children: [
                      if (state.status == SafetyDocumentsStatus.loading)
                        const LinearProgressIndicator(minHeight: 2.5),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () async {
                            _bloc.add(
                              LoadRegisterDocumentsEvent(
                                scopeType: state.activeScopeType,
                                scopeId: state.activeScopeId,
                              ),
                            );
                            await _bloc.stream.firstWhere(
                              (s) => s.status != SafetyDocumentsStatus.loading,
                            );
                          },
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: context.pAll(4),
                            children: [
                              if (state.sites.length > 1) ...[
                                DropdownButtonFormField<String>(
                                  initialValue: state.sites.any(
                                          (s) => s['id'] == state.activeScopeId)
                                      ? state.activeScopeId
                                      : null,
                                  decoration: const InputDecoration(
                                    labelText: SafetyDocumentsStrings.siteLabel,
                                    isDense: true,
                                  ),
                                  items: state.sites
                                      .map(
                                        (s) => DropdownMenuItem<String>(
                                          value: s['id'],
                                          child: Text(
                                            s['name'] ?? s['id'] ?? '',
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                const TextStyle(fontSize: 13),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      _bloc.add(
                                        LoadRegisterDocumentsEvent(
                                          scopeType: RegisterScopeType.site,
                                          scopeId: val,
                                        ),
                                      );
                                    }
                                  },
                                ),
                                const SizedBox(height: 10),
                              ],
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _searchCtrl,
                                      onChanged: (_) => setState(() {}),
                                      decoration: InputDecoration(
                                        hintText:
                                            SafetyDocumentsStrings.searchHint,
                                        prefixIcon:
                                            const Icon(Icons.search, size: 20),
                                        isDense: true,
                                        suffixIcon: _searchCtrl.text.isNotEmpty
                                            ? IconButton(
                                                icon: const Icon(Icons.close,
                                                    size: 18),
                                                onPressed: () {
                                                  _searchCtrl.clear();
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
                                        size: 16),
                                    label: Text(
                                      dateFilterStr ?? 'Date',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  if (_issueDateFilter != null)
                                    IconButton(
                                      tooltip: SafetyDocumentsStrings
                                          .clearDateFilter,
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () => setState(
                                          () => _issueDateFilter = null),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: dynamicStatuses.map((statusApi) {
                                    final isSel = _statusFilter == statusApi;
                                    final label = statusApi ==
                                            SafetyDocumentsStrings.allFilter
                                        ? 'All'
                                        : OrgDocumentLinkStatus.fromApi(
                                                statusApi)
                                            .label;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: FilterChip(
                                        label: Text(label),
                                        selected: isSel,
                                        onSelected: (_) => setState(
                                            () => _statusFilter = statusApi),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (filtered.isEmpty &&
                                  state.status !=
                                      SafetyDocumentsStatus.loading)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 48),
                                  child: Center(
                                    child: Text(
                                      SafetyDocumentsStrings.noDocumentsFound,
                                      style: TextStyle(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                ...filtered.map(
                                  (doc) => DocumentRegisterCard(
                                    document: doc,
                                    onTap: () {
                                      final scopeId = state.activeScopeId ?? '';
                                      if (scopeId.isEmpty) return;
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => BlocProvider<
                                              SafetyDocumentsBloc>.value(
                                            value: _bloc,
                                            child: DocumentDetailsScreen(
                                              document: doc,
                                              scopeType: state.activeScopeType,
                                              scopeId: scopeId,
                                              canEditMetadata: canLinkOrEdit,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                      SafetyRecordsCalendarTab(
                        siteId: state.activeScopeId ??
                            authState.user?.resolveAttendanceAnchor().siteId,
                        employeeId: authState.user?.employeeId,
                        canUpload: canUpload,
                        canEditMetadata: canLinkOrEdit,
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
