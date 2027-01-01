import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_date_formatter.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/core/widgets/realtime_notification_listener.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/core/widgets/app_shimmer.dart';
import 'package:sarjan_construction/features/leave/domain/models/leave_models.dart';
import 'package:sarjan_construction/features/leave/domain/repositories/leave_repository.dart';
import 'package:sarjan_construction/features/leave/presentation/bloc/leave_bloc.dart';
import 'package:sarjan_construction/features/leave/presentation/bloc/leave_event.dart';
import 'package:sarjan_construction/features/leave/presentation/bloc/leave_state.dart';
import 'package:sarjan_construction/features/leave/presentation/constants/leave_strings.dart';

class LeaveScreen extends StatelessWidget {
  final bool showAppBar;

  const LeaveScreen({super.key, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    final employeeId =
        context.select((AuthBloc b) => b.state.user?.employeeId);
    final repo = context.read<LeaveRepository>();

    return BlocProvider(
      create: (_) => LeaveBloc(repository: repo)
        ..add(LoadLeaveDataRequested(employeeId: employeeId)),
      child: Builder(
        builder: (innerCtx) => RealtimeNotificationListener(
          onNotification: (notif) {
            final evt = notif.eventType.toUpperCase();
            final res = (notif.resourceType ?? '').toUpperCase();
            if (evt.startsWith('LEAVE_') || res == 'LEAVE_REQUEST') {
              final bloc = innerCtx.read<LeaveBloc>();
              bloc.add(
                LoadLeaveDataRequested(
                  employeeId: employeeId,
                  statusFilter: bloc.state.statusFilter,
                  year: bloc.state.selectedYear,
                ),
              );
            }
          },
          onReconnect: () {
            final bloc = innerCtx.read<LeaveBloc>();
            bloc.add(
              LoadLeaveDataRequested(
                employeeId: employeeId,
                statusFilter: bloc.state.statusFilter,
                year: bloc.state.selectedYear,
              ),
            );
          },
          child: _LeaveView(
            employeeId: employeeId,
            showAppBar: showAppBar,
          ),
        ),
      ),
    );
  }
}

class _LeaveView extends StatefulWidget {
  final String? employeeId;
  final bool showAppBar;

  const _LeaveView({this.employeeId, this.showAppBar = true});

  @override
  State<_LeaveView> createState() => _LeaveViewState();
}

class _LeaveViewState extends State<_LeaveView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _showApplyLeaveDialog(
    BuildContext context,
    List<LeaveBalance> balances,
    int selectedYear,
  ) async {
    final bloc = context.read<LeaveBloc>();
    final availableBalances =
        balances.where((b) => b.availableDays > 0).toList();
    if (availableBalances.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No available leave balance for $selectedYear.'),
        ),
      );
      return;
    }

    await AppBottomSheet.show<void>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _ApplyLeaveSheet(availableBalances: availableBalances),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<LeaveBloc, LeaveState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        } else if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: theme.colorScheme.primary,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: widget.showAppBar
              ? AppBar(title: const Text(LeaveStrings.leaveTitle))
              : null,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: state.isSubmitting
                ? null
                : () => _showApplyLeaveDialog(
                      context,
                      state.balances,
                      state.selectedYear,
                    ),
            icon: state.isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.add_rounded),
            label: const Text(LeaveStrings.applyLeave),
          ),
          body: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    bottom: BorderSide(
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.45),
                    ),
                  ),
                ),
                child: TabBar(
                  controller: _tabController,
                  dividerColor: Colors.transparent,
                  indicatorColor: theme.colorScheme.primary,
                  indicatorWeight: 2.5,
                  labelColor: theme.colorScheme.primary,
                  unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                  labelStyle: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                  tabs: const [
                    Tab(height: 42, text: LeaveStrings.myLeavesTab),
                    Tab(height: 42, text: LeaveStrings.balancesTab),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _MyLeavesTab(
                      state: state,
                      employeeId: widget.employeeId,
                    ),
                    _BalancesTab(
                      state: state,
                      employeeId: widget.employeeId,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MyLeavesTab extends StatelessWidget {
  final LeaveState state;
  final String? employeeId;

  const _MyLeavesTab({
    required this.state,
    required this.employeeId,
  });

  Color _statusColor(String status) {
    return switch (status) {
      'APPROVED' => AppPalette.success,
      'REJECTED' || 'CANCELLED' => AppPalette.danger,
      'RETURNED' => AppPalette.warning,
      _ => AppPalette.info,
    };
  }

  @override
  Widget build(BuildContext context) {
    const statuses = <String?>[
      null,
      'PENDING',
      'APPROVED',
      'RETURNED',
      'REJECTED',
      'CANCELLED',
    ];

    return RefreshIndicator(
      onRefresh: () async {
        context.read<LeaveBloc>().add(
              LoadLeaveDataRequested(
                employeeId: employeeId,
                statusFilter: state.statusFilter,
                year: state.selectedYear,
              ),
            );
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        children: [
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: statuses.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final s = statuses[index];
                final label = s == null
                    ? LeaveStrings.filterAll
                    : '${s[0]}${s.substring(1).toLowerCase()}';
                return ChoiceChip(
                  label: Text(label, style: const TextStyle(fontSize: 12.5)),
                  selected: state.statusFilter == s,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onSelected: (_) {
                    context.read<LeaveBloc>().add(
                          LoadLeaveDataRequested(
                            employeeId: employeeId,
                            statusFilter: s,
                            year: state.selectedYear,
                          ),
                        );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (state.isLoading && state.requests.isEmpty)
            const AppShimmerList(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              showAvatar: false,
              lines: 3,
              itemCount: 4,
            )
          else if (state.requests.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.event_note_outlined,
                      size: 40,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant
                          .withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      LeaveStrings.noLeaveRequests,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final req in state.requests) ...[
              _LeaveRequestCard(
                request: req,
                statusColor: _statusColor(req.status),
                isSubmitting: state.isSubmitting,
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _ApplyLeaveSheet extends StatefulWidget {
  final List<LeaveBalance> availableBalances;

  const _ApplyLeaveSheet({required this.availableBalances});

  @override
  State<_ApplyLeaveSheet> createState() => _ApplyLeaveSheetState();
}

class _ApplyLeaveSheetState extends State<_ApplyLeaveSheet> {
  final _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late String _selectedType;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  bool _isHalfDay = false;
  String _halfDayPortion = 'FIRST_HALF';
  bool _submitted = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.availableBalances.first.leaveType;
  }

  String _formatDays(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }

  String _formatLeaveType(String raw) {
    return raw
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0]}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<LeaveBloc, LeaveState>(
      listener: (context, state) {
        if (!_submitted || state.isSubmitting) return;
        if (state.successMessage != null) {
          AppBottomSheet.pop<void>(context);
        } else if (state.errorMessage != null) {
          setState(() {
            _submitted = false;
            _inlineError = state.errorMessage;
          });
        }
      },
      builder: (context, state) {
        return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  LeaveStrings.applyLeave,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(
                    labelText: LeaveStrings.leaveTypeLabel,
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: widget.availableBalances
                      .map(
                        (b) {
                          final label = b.leaveName ??
                              (b.leaveCode != null
                                  ? '${_formatLeaveType(b.leaveType)} (${b.leaveCode})'
                                  : _formatLeaveType(b.leaveType));
                          return DropdownMenuItem<String>(
                            value: b.leaveType,
                            child: Text(
                              '$label (${_formatDays(b.availableDays)} left)',
                            ),
                          );
                        },
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedType = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                        label: Text(
                          AppDateFormatter.formatDisplay(_startDate),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _startDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null && mounted) {
                            setState(() {
                              _startDate = picked;
                              if (_endDate.isBefore(_startDate)) {
                                _endDate = _startDate;
                              }
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                        label: Text(
                          AppDateFormatter.formatDisplay(_endDate),
                        ),
                        onPressed: _isHalfDay
                            ? null
                            : () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _endDate,
                                  firstDate: _startDate,
                                  lastDate: DateTime(2100),
                                );
                                if (picked != null && mounted) {
                                  setState(() => _endDate = picked);
                                }
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(LeaveStrings.halfDayLabel),
                  value: _isHalfDay,
                  onChanged: (v) {
                    setState(() {
                      _isHalfDay = v;
                      if (v) _endDate = _startDate;
                    });
                  },
                ),
                if (_isHalfDay) ...[
                  DropdownButtonFormField<String>(
                    initialValue: _halfDayPortion,
                    decoration: const InputDecoration(
                      labelText: LeaveStrings.halfDayPortionLabel,
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'FIRST_HALF',
                        child: Text(LeaveStrings.firstHalf),
                      ),
                      DropdownMenuItem(
                        value: 'SECOND_HALF',
                        child: Text(LeaveStrings.secondHalf),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _halfDayPortion = v);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                AppTextField(
                  controller: _reasonController,
                  labelText: LeaveStrings.reasonLabel,
                  hintText: LeaveStrings.reasonHint,
                  maxLines: 3,
                  validator: (v) {
                    if (v == null || v.trim().length < 3) {
                      return LeaveStrings.reasonError;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                if (_inlineError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppPalette.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppPalette.danger.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      _inlineError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppPalette.danger,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                AppButton(
                  text: LeaveStrings.submitRequest,
                  isLoading: state.isSubmitting,
                  onPressed: state.isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final reason = _reasonController.text.trim();
                          setState(() {
                            _submitted = true;
                            _inlineError = null;
                          });
                          context.read<LeaveBloc>().add(
                                ApplyLeaveRequested(
                                  leaveType: _selectedType,
                                  startDate:
                                      AppDateFormatter.formatApiDate(_startDate),
                                  endDate: AppDateFormatter.formatApiDate(
                                    _isHalfDay ? _startDate : _endDate,
                                  ),
                                  reason: reason,
                                  isHalfDay: _isHalfDay,
                                  halfDayPortion:
                                      _isHalfDay ? _halfDayPortion : null,
                                ),
                              );
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
      },
    );
  }
}

class _ResubmitLeaveSheet extends StatefulWidget {
  final LeaveRequest request;

  const _ResubmitLeaveSheet({required this.request});

  @override
  State<_ResubmitLeaveSheet> createState() => _ResubmitLeaveSheetState();
}

class _ResubmitLeaveSheetState extends State<_ResubmitLeaveSheet> {
  late final TextEditingController _reasonController;
  final _formKey = GlobalKey<FormState>();
  late DateTime _startDate;
  late DateTime _endDate;
  bool _submitted = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _reasonController =
        TextEditingController(text: widget.request.reason ?? '');
    _startDate =
        DateTime.tryParse(widget.request.startDate.split('T').first) ??
            DateTime.now();
    _endDate =
        DateTime.tryParse(widget.request.endDate.split('T').first) ??
            _startDate;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<LeaveBloc, LeaveState>(
      listener: (context, state) {
        if (!_submitted || state.isSubmitting) return;
        if (state.successMessage != null) {
          AppBottomSheet.pop<void>(context);
        } else if (state.errorMessage != null) {
          setState(() {
            _submitted = false;
            _inlineError = state.errorMessage;
          });
        }
      },
      builder: (context, state) {
        return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  LeaveStrings.resubmitRequest,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                        label: Text(
                          AppDateFormatter.formatDisplay(_startDate),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _startDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null && mounted) {
                            setState(() {
                              _startDate = picked;
                              if (_endDate.isBefore(_startDate)) {
                                _endDate = _startDate;
                              }
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                        label: Text(
                          AppDateFormatter.formatDisplay(_endDate),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _endDate,
                            firstDate: _startDate,
                            lastDate: DateTime(2100),
                          );
                          if (picked != null && mounted) {
                            setState(() => _endDate = picked);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _reasonController,
                  labelText: LeaveStrings.reasonLabel,
                  hintText: LeaveStrings.reasonHint,
                  maxLines: 3,
                  validator: (v) {
                    if (v == null || v.trim().length < 3) {
                      return LeaveStrings.reasonError;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                if (_inlineError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppPalette.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppPalette.danger.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      _inlineError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppPalette.danger,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                AppButton(
                  text: LeaveStrings.resubmitRequest,
                  isLoading: state.isSubmitting,
                  onPressed: state.isSubmitting
                      ? null
                      : () {
                          if (!(_formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final reason = _reasonController.text.trim();
                          setState(() {
                            _submitted = true;
                            _inlineError = null;
                          });
                          context.read<LeaveBloc>().add(
                                ResubmitLeaveRequested(
                                  requestId: widget.request.id,
                                  startDate:
                                      AppDateFormatter.formatApiDate(_startDate),
                                  endDate:
                                      AppDateFormatter.formatApiDate(_endDate),
                                  reason: reason,
                                  expectedVersion: widget.request.version,
                                ),
                              );
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
      },
    );
  }
}

class _LeaveRequestCard extends StatelessWidget {
  final LeaveRequest request;
  final Color statusColor;
  final bool isSubmitting;

  const _LeaveRequestCard({
    required this.request,
    required this.statusColor,
    required this.isSubmitting,
  });

  String _formatDateLabel(String raw) {
    return AppDateFormatter.formatFromIso(raw.split('T').first);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canCancel = request.status == 'PENDING' ||
        request.status == 'RETURNED' ||
        request.status == 'APPROVED';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.leaveName ??
                      (request.leaveCode != null
                          ? '${request.leaveType} (${request.leaveCode})'
                          : request.leaveType),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AppStatusChip(label: request.status, color: statusColor),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 13.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${_formatDateLabel(request.startDate)} – ${_formatDateLabel(request.endDate)} · ${request.totalDays} day(s)'
                  '${request.isHalfDay ? ' (${request.halfDayPortion ?? 'Half Day'})' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (request.reason != null && request.reason!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              request.reason!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
              ),
            ),
          ],
          if (request.reviewRemarks != null &&
              request.reviewRemarks!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Remarks: ${request.reviewRemarks}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
          if (canCancel || request.status == 'RETURNED') ...[
            const SizedBox(height: 8),
            Divider(
              height: 1,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (request.status == 'RETURNED')
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () {
                            final bloc = context.read<LeaveBloc>();
                            AppBottomSheet.show<void>(
                              context,
                              builder: (_) => BlocProvider.value(
                                value: bloc,
                                child: _ResubmitLeaveSheet(request: request),
                              ),
                            );
                          },
                    child: const Text(LeaveStrings.resubmitRequest),
                  ),
                if (canCancel)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () {
                            context.read<LeaveBloc>().add(
                                  CancelLeaveRequested(
                                    requestId: request.id,
                                    expectedVersion: request.version,
                                  ),
                                );
                          },
                    child: Text(
                      LeaveStrings.cancelRequest,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BalancesTab extends StatelessWidget {
  final LeaveState state;
  final String? employeeId;

  const _BalancesTab({required this.state, required this.employeeId});

  String _formatDays(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
  }

  String _formatLeaveType(String raw) {
    return raw
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0]}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  void _selectYear(BuildContext context, int year) {
    context.read<LeaveBloc>().add(
          LoadLeaveDataRequested(
            employeeId: employeeId,
            statusFilter: state.statusFilter,
            year: year,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUtcYear = DateTime.now().toUtc().year;
    final selectedYear = state.selectedYear;
    final totalAvailable = state.balances.fold<double>(
      0,
      (sum, b) => sum + b.availableDays,
    );

    return RefreshIndicator(
      onRefresh: () async {
        _selectYear(context, selectedYear);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Previous year',
                  visualDensity: VisualDensity.compact,
                  onPressed: state.isLoading
                      ? null
                      : () => _selectYear(context, selectedYear - 1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'Year $selectedYear',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (selectedYear == currentUtcYear)
                        Text(
                          'Current Year',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Next year',
                  visualDensity: VisualDensity.compact,
                  onPressed: state.isLoading
                      ? null
                      : () => _selectYear(context, selectedYear + 1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (state.isLoading && state.balances.isEmpty)
            const AppShimmerList(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              showAvatar: false,
              lines: 2,
              itemCount: 4,
            )
          else if (state.balances.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.event_busy_outlined,
                      size: 40,
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No leave balances available for $selectedYear.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Total Available ($selectedYear): ${_formatDays(totalAvailable)} days',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final bal in state.balances) ...[
              Builder(
                builder: (context) {
                  final total = bal.allocatedDays + bal.carriedOverDays;
                  final progress = total > 0
                      ? ((bal.usedDays + bal.pendingDays) / total)
                          .clamp(0.0, 1.0)
                      : 0.0;
                  final title = bal.leaveName ??
                      (bal.leaveCode != null
                          ? '${_formatLeaveType(bal.leaveType)} (${bal.leaveCode})'
                          : _formatLeaveType(bal.leaveType));
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${_formatDays(bal.availableDays)} left',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: AppPalette.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 4,
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: 0.1),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            Text(
                              '${LeaveStrings.allocatedDays}: ${_formatDays(bal.allocatedDays)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (bal.carriedOverDays > 0)
                              Text(
                                '${LeaveStrings.carriedOverDays}: ${_formatDays(bal.carriedOverDays)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            Text(
                              '${LeaveStrings.usedDays}: ${_formatDays(bal.usedDays)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${LeaveStrings.pendingDays}: ${_formatDays(bal.pendingDays)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}
