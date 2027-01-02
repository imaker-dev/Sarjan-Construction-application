import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_date_formatter.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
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
    List<LeaveTypeOption> leaveTypes,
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
        child: _ApplyLeaveSheet(
          availableBalances: availableBalances,
          leaveTypes: leaveTypes,
        ),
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
              ? AppBar(
                  title: const Text(
                    LeaveStrings.leaveTitle,
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                )
              : null,
          floatingActionButton: FloatingActionButton.extended(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            onPressed: state.isSubmitting
                ? null
                : () => _showApplyLeaveDialog(
                      context,
                      state.balances,
                      state.leaveTypes,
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
            label: const Text(
              LeaveStrings.applyLeave,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    bottom: BorderSide(
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.4),
                    ),
                  ),
                ),
                child: AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, _) {
                    final activeIndex = _tabController.index;
                    final tabs = <(IconData, String)>[
                      (Icons.calendar_today_outlined, LeaveStrings.myLeavesTab),
                      (Icons.layers_outlined, LeaveStrings.balancesTab),
                    ];
                    return Row(
                      children: [
                        for (var i = 0; i < tabs.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () => _tabController.animateTo(i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                height: 38,
                                decoration: BoxDecoration(
                                  color: activeIndex == i
                                      ? theme.colorScheme.primary
                                      : theme.cardColor,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: activeIndex == i
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.outlineVariant
                                            .withValues(alpha: 0.65),
                                  ),
                                  boxShadow: activeIndex == i
                                      ? [
                                          BoxShadow(
                                            color: theme.colorScheme.primary
                                                .withValues(alpha: 0.24),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      tabs[i].$1,
                                      size: 17,
                                      color: activeIndex == i
                                          ? Colors.white
                                          : theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      tabs[i].$2,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: activeIndex == i
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: activeIndex == i
                                            ? Colors.white
                                            : theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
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
                final isSelected = state.statusFilter == s;
                final theme = Theme.of(context);
                final label = s == null
                    ? LeaveStrings.filterAll
                    : '${s[0]}${s.substring(1).toLowerCase()}';
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    context.read<LeaveBloc>().add(
                          LoadLeaveDataRequested(
                            employeeId: employeeId,
                            statusFilter: s,
                            year: state.selectedYear,
                          ),
                        );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant
                                .withValues(alpha: 0.65),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSelected) ...[
                          const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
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
                leaveTypes: state.leaveTypes,
                statusColor: _statusColor(req.status),
                isSubmitting: state.isSubmitting,
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _ApplyLeaveSheet extends StatefulWidget {
  final List<LeaveBalance> availableBalances;
  final List<LeaveTypeOption> leaveTypes;

  const _ApplyLeaveSheet({
    required this.availableBalances,
    this.leaveTypes = const [],
  });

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
                          final matched = widget.leaveTypes
                              .where((t) =>
                                  t.leaveType == b.leaveType ||
                                  t.code.toUpperCase() ==
                                      (b.leaveCode ?? '').toUpperCase())
                              .firstOrNull;
                          final label = b.leaveName ??
                              matched?.name ??
                              (b.leaveCode != null
                                  ? '${_formatLeaveType(b.leaveType)} (${b.leaveCode})'
                                  : (matched != null && matched.code.isNotEmpty
                                      ? '${_formatLeaveType(b.leaveType)} (${matched.code})'
                                      : _formatLeaveType(b.leaveType)));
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
  final List<LeaveTypeOption> leaveTypes;
  final Color statusColor;
  final bool isSubmitting;

  const _LeaveRequestCard({
    required this.request,
    this.leaveTypes = const [],
    required this.statusColor,
    required this.isSubmitting,
  });

  String _formatDateLabel(String raw) {
    return AppDateFormatter.formatFromIso(raw.split('T').first);
  }

  String _statusLabel(String status) {
    if (status.isEmpty) return status;
    return '${status[0]}${status.substring(1).toLowerCase()}';
  }

  IconData _statusIcon(String status) {
    return switch (status) {
      'APPROVED' => Icons.check_circle_outline_rounded,
      'REJECTED' || 'CANCELLED' => Icons.cancel_outlined,
      'RETURNED' => Icons.replay_rounded,
      _ => Icons.schedule_rounded,
    };
  }

  String _formatLeaveType(String raw) {
    return raw
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0]}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canCancel = request.status == 'PENDING' ||
        request.status == 'RETURNED' ||
        request.status == 'APPROVED';

    final matched = leaveTypes
        .where((t) =>
            t.leaveType == request.leaveType ||
            t.code.toUpperCase() == (request.leaveCode ?? '').toUpperCase())
        .firstOrNull;
    final title = (request.leaveName ??
            matched?.name ??
            (request.leaveCode != null
                ? '${_formatLeaveType(request.leaveType)} (${request.leaveCode})'
                : _formatLeaveType(request.leaveType)))
        .toUpperCase();

    final isErrorCard =
        request.status == 'REJECTED' || request.status == 'CANCELLED';
    final cardBg = isErrorCard
        ? Color.alphaBlend(
            statusColor.withValues(alpha: isDark ? 0.11 : 0.055),
            theme.cardColor,
          )
        : Color.alphaBlend(
            statusColor.withValues(alpha: isDark ? 0.05 : 0.018),
            theme.cardColor,
          );

    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: statusColor.withValues(alpha: isDark ? 0.28 : 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.12 : 0.02),
            blurRadius: 6,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: isDark ? 0.2 : 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.event_note_outlined,
                  size: 18,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(
                              alpha: isDark ? 0.22 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _statusIcon(request.status),
                                size: 12,
                                color: statusColor,
                              ),
                              const SizedBox(width: 3.5),
                              Text(
                                _statusLabel(request.status),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${_formatDateLabel(request.startDate)} – ${_formatDateLabel(request.endDate)} · ${request.totalDays} day(s)'
                            '${request.isHalfDay ? ' (${request.halfDayPortion ?? 'Half Day'})' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (request.reason != null &&
                        request.reason!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        request.reason!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                    if (request.reviewRemarks != null &&
                        request.reviewRemarks!.isNotEmpty) ...[
                      const SizedBox(height: 2.5),
                      Text(
                        'Remarks: ${request.reviewRemarks}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.info,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (canCancel || request.status == 'RETURNED') ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (request.status == 'RETURNED')
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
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
                    icon: const Icon(Icons.replay_rounded, size: 13.5),
                    label: const Text(
                      LeaveStrings.resubmitRequest,
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                if (canCancel)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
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
                    icon: Icon(
                      Icons.cancel_outlined,
                      size: 14,
                      color: theme.colorScheme.error,
                    ),
                    label: Text(
                      LeaveStrings.cancelRequest,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.error,
                      ),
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

  static const List<Color> _chartPalette = [
    Color(0xFF16A34A), // Green
    Color(0xFF2563EB), // Blue
    Color(0xFFF59E0B), // Amber
    Color(0xFF7C3AED), // Purple
    Color(0xFF0EA5E9), // Sky
    Color(0xFFEF4444), // Red
  ];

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

  IconData _iconForLeaveType(String type) {
    final upper = type.toUpperCase();
    if (upper.contains('CASUAL')) return Icons.beach_access_outlined;
    if (upper.contains('SICK') || upper.contains('MEDICAL')) {
      return Icons.medical_services_outlined;
    }
    if (upper.contains('PRIVILEGE') ||
        upper.contains('EARNED') ||
        upper.contains('ANNUAL')) {
      return Icons.wb_sunny_outlined;
    }
    if (upper.contains('LOSS_OF_PAY') || upper.contains('LOP')) {
      return Icons.money_off_csred_outlined;
    }
    if (upper.contains('COMP')) return Icons.swap_horiz_rounded;
    if (upper.contains('MATERNITY') || upper.contains('PATERNITY')) {
      return Icons.child_friendly_outlined;
    }
    return Icons.event_available_outlined;
  }

  Color _colorForLeaveType(String type, int index) {
    final upper = type.toUpperCase();
    if (upper.contains('CASUAL')) return const Color(0xFF16A34A); // Green
    if (upper.contains('SICK') || upper.contains('MEDICAL')) {
      return const Color(0xFF2563EB); // Blue
    }
    if (upper.contains('PRIVILEGE') ||
        upper.contains('EARNED') ||
        upper.contains('ANNUAL')) {
      return const Color(0xFFF59E0B); // Amber
    }
    if (upper.contains('LOSS_OF_PAY') || upper.contains('LOP')) {
      return const Color(0xFF64748B); // Slate
    }
    return _chartPalette[index % _chartPalette.length];
  }

  String _formatTypeLabel(String name, String? code) {
    if (code != null && code.isNotEmpty && !name.contains('($code)')) {
      return '$name ($code)';
    }
    return name;
  }

  List<_MergedLeaveItem> _buildMergedItems() {
    final items = <_MergedLeaveItem>[];
    final matchedBalanceIds = <String>{};

    if (state.leaveTypes.isNotEmpty) {
      for (var i = 0; i < state.leaveTypes.length; i++) {
        final t = state.leaveTypes[i];
        final bal = state.balances
            .where((b) =>
                b.leaveType == t.leaveType ||
                (b.leaveCode ?? '').toUpperCase() == t.code.toUpperCase())
            .firstOrNull;
        if (bal != null) matchedBalanceIds.add(bal.id);
        final isUnpaid = t.leaveType.toUpperCase().contains('LOSS_OF_PAY') ||
            t.code.toUpperCase() == 'LOP';
        items.add(
          _MergedLeaveItem(
            leaveType: t.leaveType,
            label: _formatTypeLabel(t.name, t.code),
            description: t.description,
            balance: bal,
            isUnpaid: isUnpaid,
            color: _colorForLeaveType(t.leaveType, i),
          ),
        );
      }
    }

    // Include any balances not already covered by leaveTypes API.
    for (var i = 0; i < state.balances.length; i++) {
      final bal = state.balances[i];
      if (matchedBalanceIds.contains(bal.id)) continue;
      final name = bal.leaveName ?? _formatLeaveType(bal.leaveType);
      final isUnpaid = bal.leaveType.toUpperCase().contains('LOSS_OF_PAY') ||
          (bal.leaveCode ?? '').toUpperCase() == 'LOP';
      items.add(
        _MergedLeaveItem(
          leaveType: bal.leaveType,
          label: _formatTypeLabel(name, bal.leaveCode),
          balance: bal,
          isUnpaid: isUnpaid,
          color: _colorForLeaveType(bal.leaveType, items.length),
        ),
      );
    }

    return items;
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

  Future<void> _pickYear(BuildContext context, int selectedYear) async {
    final currentYear = DateTime.now().toUtc().year;
    final years = [for (var y = currentYear - 3; y <= currentYear + 2; y++) y];
    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Select Year'),
        children: [
          for (final y in years)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(y),
              child: Text(
                'Year $y',
                style: TextStyle(
                  fontWeight:
                      y == selectedYear ? FontWeight.w800 : FontWeight.w500,
                  color: y == selectedYear
                      ? Theme.of(ctx).colorScheme.primary
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
    if (picked != null && picked != selectedYear && context.mounted) {
      _selectYear(context, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final selectedYear = state.selectedYear;

    final mergedItems = _buildMergedItems();

    final chartSegments = <_DonutSegment>[
      for (final item in mergedItems)
        if (item.balance != null &&
            (item.balance!.allocatedDays + item.balance!.carriedOverDays) > 0)
          _DonutSegment(
            label: item.label,
            value: item.balance!.allocatedDays + item.balance!.carriedOverDays,
            available: item.balance!.availableDays,
            color: item.color,
          ),
    ];
    final totalAllocated = chartSegments.fold<double>(
      0,
      (sum, s) => sum + s.value,
    );
    final totalAvailable = state.balances.fold<double>(
      0,
      (sum, b) => sum + b.availableDays,
    );

    return RefreshIndicator(
      onRefresh: () async {
        _selectYear(context, selectedYear);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 88),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: theme.colorScheme.outlineVariant
                    .withValues(alpha: isDark ? 0.45 : 0.6),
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
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: state.isLoading
                        ? null
                        : () => _pickYear(context, selectedYear),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: primary,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Year $selectedYear',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: primary,
                          ),
                        ],
                      ),
                    ),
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
          const SizedBox(height: 14),
          if (state.isLoading && state.balances.isEmpty)
            const AppShimmerList(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              showAvatar: false,
              lines: 2,
              itemCount: 4,
            )
          else if (mergedItems.isEmpty)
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
            // Grouped Leave Balances Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.45 : 0.6),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.14 : 0.025),
                    blurRadius: 6,
                    offset: const Offset(0, 1.5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.layers_outlined, size: 18, color: primary),
                      const SizedBox(width: 6),
                      Text(
                        'Leave Balances',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < mergedItems.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Divider(
                          height: 1,
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: 0.35),
                        ),
                      ),
                    Builder(
                      builder: (context) {
                        final item = mergedItems[i];
                        final bal = item.balance;
                        final color = item.color;
                        final total = bal != null
                            ? bal.allocatedDays + bal.carriedOverDays
                            : 0.0;
                        final available = bal?.availableDays ?? 0.0;
                        final progress = total > 0
                            ? (available / total).clamp(0.0, 1.0)
                            : 0.0;
                        final isUnpaidNoBal = item.isUnpaid && bal == null;
                        return Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: color.withValues(
                                  alpha: isDark ? 0.2 : 0.1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _iconForLeaveType(item.leaveType),
                                size: 20,
                                color: color,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 1.5),
                                  Text(
                                    isUnpaidNoBal
                                        ? (item.description?.isNotEmpty == true
                                            ? item.description!
                                            : 'Unpaid leave')
                                        : '${available.toStringAsFixed(1)} of ${total.toStringAsFixed(1)} days',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  if (!isUnpaidNoBal) ...[
                                    const SizedBox(height: 5),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 6,
                                        backgroundColor: theme.colorScheme
                                            .surfaceContainerHighest
                                            .withValues(alpha: 0.7),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(color),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 64,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: color.withValues(
                                  alpha: isDark ? 0.2 : 0.1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: isUnpaidNoBal
                                  ? Center(
                                      child: Text(
                                        'Unpaid',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: color,
                                        ),
                                      ),
                                    )
                                  : Column(
                                      children: [
                                        Text(
                                          available.toStringAsFixed(1),
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                            color: color,
                                          ),
                                        ),
                                        Text(
                                          'Days Left',
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                            color: color,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Balance Summary Donut Chart Card (live data from leave balances)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: isDark ? 0.45 : 0.6),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.14 : 0.025),
                    blurRadius: 6,
                    offset: const Offset(0, 1.5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bar_chart_rounded, size: 18, color: primary),
                      const SizedBox(width: 6),
                      Text(
                        'Balance Summary',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      SizedBox(
                        width: 106,
                        height: 106,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(106, 106),
                              painter: _LeaveBalanceDonutPainter(
                                segments: chartSegments,
                                trackColor: theme
                                    .colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatDays(totalAvailable),
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  'Days Left',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          children: [
                            for (var i = 0; i < chartSegments.length; i++) ...[
                              if (i > 0)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 5),
                                  child: Divider(
                                    height: 1,
                                    color: theme.colorScheme.outlineVariant
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                              Row(
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: chartSegments[i].color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      chartSegments[i].label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    chartSegments[i].value.toStringAsFixed(1),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (totalAllocated > 0) ...[
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 5),
                                child: Divider(
                                  height: 1,
                                  color: theme.colorScheme.outlineVariant
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Total Allocated',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    totalAllocated.toStringAsFixed(1),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: primary,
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
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MergedLeaveItem {
  final String leaveType;
  final String label;
  final String? description;
  final LeaveBalance? balance;
  final bool isUnpaid;
  final Color color;

  const _MergedLeaveItem({
    required this.leaveType,
    required this.label,
    this.description,
    this.balance,
    required this.isUnpaid,
    required this.color,
  });
}

class _DonutSegment {
  final String label;
  final double value;
  final double available;
  final Color color;

  const _DonutSegment({
    required this.label,
    required this.value,
    required this.available,
    required this.color,
  });
}

class _LeaveBalanceDonutPainter extends CustomPainter {
  final List<_DonutSegment> segments;
  final Color trackColor;

  const _LeaveBalanceDonutPainter({
    required this.segments,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 14.0;
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final total = segments.fold<double>(0, (sum, s) => sum + s.value);
    if (total <= 0) return;

    const fullCircle = 2 * 3.141592653589793;
    const gap = 0.04;
    var startAngle = -3.141592653589793 / 2;

    for (final seg in segments) {
      if (seg.value <= 0) continue;
      final sweep = (seg.value / total) * fullCircle;
      final effectiveSweep =
          segments.length > 1 && sweep > gap ? sweep - gap : sweep;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, effectiveSweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _LeaveBalanceDonutPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.trackColor != trackColor;
  }
}
