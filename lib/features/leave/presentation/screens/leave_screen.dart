import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_card.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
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

    final view = BlocProvider(
      create: (_) => LeaveBloc(repository: repo)
        ..add(LoadLeaveDataRequested(employeeId: employeeId)),
      child: _LeaveView(employeeId: employeeId),
    );

    if (!showAppBar) return view;

    return Scaffold(
      appBar: AppBar(
        title: const Text(LeaveStrings.leaveTitle),
      ),
      body: view,
    );
  }
}

class _LeaveView extends StatefulWidget {
  final String? employeeId;

  const _LeaveView({this.employeeId});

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
    List<LeaveTypeOption> activeTypes,
  ) async {
    final bloc = context.read<LeaveBloc>();
    if (activeTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active leave types available.')),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _ApplyLeaveSheet(activeTypes: activeTypes),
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
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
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
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                tabs: const [
                  Tab(height: 38, text: LeaveStrings.myLeavesTab),
                  Tab(height: 38, text: LeaveStrings.balancesTab),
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
                    onApplyTap: () =>
                        _showApplyLeaveDialog(context, state.leaveTypes),
                  ),
                  _BalancesTab(
                    state: state,
                    employeeId: widget.employeeId,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MyLeavesTab extends StatelessWidget {
  final LeaveState state;
  final String? employeeId;
  final VoidCallback onApplyTap;

  const _MyLeavesTab({
    required this.state,
    required this.employeeId,
    required this.onApplyTap,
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
              ),
            );
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppButton(
            text: LeaveStrings.applyLeave,
            icon: Icons.add_rounded,
            isLoading: state.isSubmitting,
            onPressed: onApplyTap,
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final s in statuses)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(s ?? LeaveStrings.filterAll),
                      selected: state.statusFilter == s,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) {
                        context.read<LeaveBloc>().add(
                              LoadLeaveDataRequested(
                                employeeId: employeeId,
                                statusFilter: s,
                              ),
                            );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (state.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (state.requests.isEmpty)
            const AppCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(LeaveStrings.noLeaveRequests),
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
  final List<LeaveTypeOption> activeTypes;

  const _ApplyLeaveSheet({required this.activeTypes});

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

  @override
  void initState() {
    super.initState();
    _selectedType = widget.activeTypes.first.leaveType;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                  items: widget.activeTypes
                      .map(
                        (t) => DropdownMenuItem<String>(
                          value: t.leaveType,
                          child: Text('${t.name} (${t.code})'),
                        ),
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
                          DateFormat('yyyy-MM-dd').format(_startDate),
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
                          DateFormat('yyyy-MM-dd').format(_endDate),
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
                AppButton(
                  text: LeaveStrings.submitRequest,
                  onPressed: () {
                    if (!(_formKey.currentState?.validate() ?? false)) {
                      return;
                    }
                    final reason = _reasonController.text.trim();
                    final bloc = context.read<LeaveBloc>();
                    Navigator.of(context).pop();
                    bloc.add(
                      ApplyLeaveRequested(
                        leaveType: _selectedType,
                        startDate: DateFormat('yyyy-MM-dd').format(_startDate),
                        endDate: DateFormat('yyyy-MM-dd')
                            .format(_isHalfDay ? _startDate : _endDate),
                        reason: reason,
                        isHalfDay: _isHalfDay,
                        halfDayPortion: _isHalfDay ? _halfDayPortion : null,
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
                          DateFormat('yyyy-MM-dd').format(_startDate),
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
                          DateFormat('yyyy-MM-dd').format(_endDate),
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
                AppButton(
                  text: LeaveStrings.resubmitRequest,
                  onPressed: () {
                    if (!(_formKey.currentState?.validate() ?? false)) {
                      return;
                    }
                    final reason = _reasonController.text.trim();
                    final bloc = context.read<LeaveBloc>();
                    Navigator.of(context).pop();
                    bloc.add(
                      ResubmitLeaveRequested(
                        requestId: widget.request.id,
                        startDate: DateFormat('yyyy-MM-dd').format(_startDate),
                        endDate: DateFormat('yyyy-MM-dd').format(_endDate),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canCancel = request.status == 'PENDING' ||
        request.status == 'RETURNED' ||
        request.status == 'APPROVED';

    return AppCard(
      padding: const EdgeInsets.all(12),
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              AppStatusChip(label: request.status, color: statusColor),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${request.startDate.split('T').first} → ${request.endDate.split('T').first} · ${request.totalDays} day(s)'
            '${request.isHalfDay ? ' (${request.halfDayPortion ?? 'Half Day'})' : ''}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (request.reason != null && request.reason!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(request.reason!, style: theme.textTheme.bodySmall),
          ],
          if (request.reviewRemarks != null &&
              request.reviewRemarks!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Remarks: ${request.reviewRemarks}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
          if (canCancel || request.status == 'RETURNED') ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (request.status == 'RETURNED')
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () {
                            final bloc = context.read<LeaveBloc>();
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: () async {
        context
            .read<LeaveBloc>()
            .add(LoadLeaveDataRequested(employeeId: employeeId));
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (state.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (state.balances.isEmpty)
            const AppCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(LeaveStrings.noLeaveBalances),
                ),
              ),
            )
          else
            for (final bal in state.balances) ...[
              AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            bal.leaveName ??
                                (bal.leaveCode != null
                                    ? '${bal.leaveType} (${bal.leaveCode})'
                                    : bal.leaveType),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        AppStatusChip(
                          label:
                              '${LeaveStrings.availableDays}: ${bal.availableDays.toStringAsFixed(1)}',
                          color: AppPalette.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${LeaveStrings.allocatedDays}: ${bal.allocatedDays}',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          '${LeaveStrings.usedDays}: ${bal.usedDays}',
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          '${LeaveStrings.pendingDays}: ${bal.pendingDays}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
