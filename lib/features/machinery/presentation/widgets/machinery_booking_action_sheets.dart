import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_form_screen.dart';

Future<T?> _showBookingBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: builder,
  );
}

Widget _sheetContainer(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  final bottomInset = MediaQuery.of(context).viewInsets.bottom;
  return Padding(
    padding: EdgeInsets.fromLTRB(16, 10, 16, 16 + bottomInset),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    ),
  );
}

String _formatDateTimeShort(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$y-$m-$d $hh:$mm';
}

Future<DateTime?> _pickSheetDateTime(
  BuildContext context, {
  DateTime? initial,
}) async {
  final now = DateTime.now();
  final seed = initial ?? now.add(const Duration(hours: 2));
  final date = await showDatePicker(
    context: context,
    initialDate: seed,
    firstDate: DateTime(now.year - 1),
    lastDate: DateTime(now.year + 3),
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(seed),
  );
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}

/// Bottom sheet for min-10-char text inputs (Reject, Ask Clarification, Release, No-Show).
Future<String?> showMinLengthReasonSheet(
  BuildContext context, {
  required String title,
  required String label,
  required String hint,
  required String confirmLabel,
  Color? confirmColor,
}) {
  return _showBookingBottomSheet<String>(
    context,
    builder: (_) => _MinLengthReasonSheet(
      title: title,
      label: label,
      hint: hint,
      confirmLabel: confirmLabel,
      confirmColor: confirmColor,
    ),
  );
}

class _MinLengthReasonSheet extends StatefulWidget {
  final String title;
  final String label;
  final String hint;
  final String confirmLabel;
  final Color? confirmColor;

  const _MinLengthReasonSheet({
    required this.title,
    required this.label,
    required this.hint,
    required this.confirmLabel,
    this.confirmColor,
  });

  @override
  State<_MinLengthReasonSheet> createState() => _MinLengthReasonSheetState();
}

class _MinLengthReasonSheetState extends State<_MinLengthReasonSheet> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: widget.title,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _controller,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: widget.label,
                hintText: widget.hint,
                border: const OutlineInputBorder(),
              ),
              validator: (val) {
                if ((val?.trim().length ?? 0) < 10) {
                  return 'Please enter at least 10 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: widget.confirmColor != null
                        ? FilledButton.styleFrom(
                            backgroundColor: widget.confirmColor,
                          )
                        : null,
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        Navigator.pop(context, _controller.text.trim());
                      }
                    },
                    child: Text(widget.confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet for optional single-field remarks (Start Work, Confirm Return).
Future<(bool confirmed, String? remarks)> showOptionalRemarksSheet(
  BuildContext context, {
  required String title,
  required String label,
  required String confirmLabel,
}) async {
  final result = await _showBookingBottomSheet<String?>(
    context,
    builder: (_) => _OptionalRemarksSheet(
      title: title,
      label: label,
      confirmLabel: confirmLabel,
    ),
  );
  if (result == null) return (false, null);
  return (true, result.isEmpty ? null : result);
}

class _OptionalRemarksSheet extends StatefulWidget {
  final String title;
  final String label;
  final String confirmLabel;

  const _OptionalRemarksSheet({
    required this.title,
    required this.label,
    required this.confirmLabel,
  });

  @override
  State<_OptionalRemarksSheet> createState() => _OptionalRemarksSheetState();
}

class _OptionalRemarksSheetState extends State<_OptionalRemarksSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: widget.label,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, null),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      Navigator.pop(context, _controller.text.trim()),
                  child: Text(widget.confirmLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for Accept Request (with Employee & Machine API dropdowns).
Future<AcceptSheetResult?> showAcceptBookingSheet(
  BuildContext context, {
  required MachineryBookingRequestItem request,
}) {
  return _showBookingBottomSheet<AcceptSheetResult>(
    context,
    builder: (_) => _AcceptBookingSheet(request: request),
  );
}

class AcceptSheetResult {
  final String? machineId;
  final String? operatorEmployeeId;
  final String? approvedStartAt;
  final String? approvedEndAt;
  final int? bufferBeforeMinutes;
  final int? bufferAfterMinutes;
  final String? note;

  const AcceptSheetResult({
    this.machineId,
    this.operatorEmployeeId,
    this.approvedStartAt,
    this.approvedEndAt,
    this.bufferBeforeMinutes,
    this.bufferAfterMinutes,
    this.note,
  });
}

class _AcceptBookingSheet extends StatefulWidget {
  final MachineryBookingRequestItem request;

  const _AcceptBookingSheet({required this.request});

  @override
  State<_AcceptBookingSheet> createState() => _AcceptBookingSheetState();
}

class _AcceptBookingSheetState extends State<_AcceptBookingSheet> {
  final _machineIdController = TextEditingController();
  final _operatorIdController = TextEditingController();
  final _bufferBeforeController = TextEditingController();
  final _bufferAfterController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime? _startDt;
  DateTime? _endDt;
  bool _loadingOptions = true;
  List<MachineryOperatorRecord> _operators = const [];
  List<MachineRecord> _machines = const [];
  String? _selectedOperatorId;
  String? _selectedMachineId;

  @override
  void initState() {
    super.initState();
    _selectedMachineId = widget.request.machineId;
    _machineIdController.text = widget.request.machineId ?? '';
    _startDt =
        DateTime.tryParse(widget.request.requestedStartAt ?? '')?.toLocal();
    _endDt =
        DateTime.tryParse(widget.request.requestedEndAt ?? '')?.toLocal();
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    final operatorRepo =
        ServiceLocator.instance.get<MachineryOperatorRepository>();
    final onboardingRepo =
        ServiceLocator.instance.get<MachineryOnboardingRepository>();
    final results = await Future.wait([
      operatorRepo.listOperators(eligibility: 'ACTIVE', limit: 50),
      onboardingRepo.listMachines(
        siteId: widget.request.siteId,
        status: 'REGISTERED',
        limit: 50,
      ),
    ]);
    if (!mounted) return;
    final opRes = results[0] as dynamic;
    final machRes = results[1] as dynamic;
    setState(() {
      opRes.fold((_) {}, (MachineryOperatorPage page) {
        _operators = page.items;
      });
      machRes.fold((_) {}, (MachineListPage page) {
        _machines = page.items;
      });
      _loadingOptions = false;
    });
  }

  Future<void> _createNewOperator() async {
    final created = await Navigator.push<MachineryOperatorRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => MachineryOperatorFormScreen(
          initialSiteId: widget.request.siteId,
        ),
      ),
    );
    if (created != null && mounted) {
      setState(() {
        _operators = [
          created,
          ..._operators.where((o) => o.employeeId != created.employeeId),
        ];
        _selectedOperatorId = created.employeeId;
        _operatorIdController.text = created.employeeId;
      });
    }
  }

  @override
  void dispose() {
    _machineIdController.dispose();
    _operatorIdController.dispose();
    _bufferBeforeController.dispose();
    _bufferAfterController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final needsMachinePicker = widget.request.selectionMode == 'CATEGORY' ||
        (widget.request.machineId ?? '').isEmpty;

    return _sheetContainer(
      context,
      title: 'Accept Booking Request',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loadingOptions) ...[
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: 12),
          ],
          if (needsMachinePicker) ...[
            if (_machines.isNotEmpty)
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: _machines.any((m) => m.id == _selectedMachineId)
                    ? _selectedMachineId
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Select Machine (optional if already set)',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('None / Keep Existing'),
                  ),
                  ..._machines.map(
                    (m) => DropdownMenuItem<String?>(
                      value: m.id,
                      child: Text(
                        '${m.code} • ${m.name}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (val) {
                  setState(() {
                    _selectedMachineId = val;
                    _machineIdController.text = val ?? '';
                  });
                },
              )
            else
              TextField(
                controller: _machineIdController,
                decoration: const InputDecoration(
                  labelText: 'Machine UUID (optional if already set)',
                  border: OutlineInputBorder(),
                ),
              ),
            const SizedBox(height: 12),
          ],
          if (_operators.isNotEmpty)
            DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue:
                  _operators.any((e) => e.employeeId == _selectedOperatorId)
                      ? _selectedOperatorId
                      : null,
              decoration: const InputDecoration(
                labelText: 'Assign Operator (optional)',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('No Operator Assigned'),
                ),
                ..._operators.map(
                  (op) => DropdownMenuItem<String?>(
                    value: op.employeeId,
                    child: Text(
                      op.employeeCode != null && op.employeeCode!.isNotEmpty
                          ? '${op.displayName} (${op.employeeCode})'
                          : op.displayName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (val) {
                setState(() {
                  _selectedOperatorId = val;
                  _operatorIdController.text = val ?? '';
                });
              },
            )
          else
            TextField(
              controller: _operatorIdController,
              decoration: const InputDecoration(
                labelText: 'Operator Employee UUID (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _createNewOperator,
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: const Text('Create New Operator'),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _bufferBeforeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Buffer Before (min)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _bufferAfterController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Buffer After (min)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Approved Start'),
            subtitle: Text(
              _startDt != null
                  ? _formatDateTimeShort(_startDt!)
                  : 'Use requested start',
            ),
            trailing: const Icon(Icons.calendar_today_outlined, size: 18),
            onTap: () async {
              final picked = await _pickSheetDateTime(context, initial: _startDt);
              if (picked != null && mounted) {
                setState(() => _startDt = picked);
              }
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Approved End'),
            subtitle: Text(
              _endDt != null
                  ? _formatDateTimeShort(_endDt!)
                  : 'Use requested end',
            ),
            trailing: const Icon(Icons.calendar_today_outlined, size: 18),
            onTap: () async {
              final picked = await _pickSheetDateTime(context, initial: _endDt);
              if (picked != null && mounted) {
                setState(() => _endDt = picked);
              }
            },
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Approval Note (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppPalette.success,
                  ),
                  onPressed: () {
                    final machId = _machineIdController.text.trim();
                    final opId = _operatorIdController.text.trim();
                    final note = _noteController.text.trim();
                    Navigator.pop(
                      context,
                      AcceptSheetResult(
                        machineId: machId.isEmpty ? null : machId,
                        operatorEmployeeId: opId.isEmpty ? null : opId,
                        approvedStartAt: _startDt?.toUtc().toIso8601String(),
                        approvedEndAt: _endDt?.toUtc().toIso8601String(),
                        bufferBeforeMinutes: int.tryParse(
                          _bufferBeforeController.text.trim(),
                        ),
                        bufferAfterMinutes: int.tryParse(
                          _bufferAfterController.text.trim(),
                        ),
                        note: note.isEmpty ? null : note,
                      ),
                    );
                  },
                  child: const Text('Accept'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for Hold Request.
Future<({String reason, String reviewAt})?> showHoldBookingSheet(
  BuildContext context,
) {
  return _showBookingBottomSheet<({String reason, String reviewAt})>(
    context,
    builder: (_) => const _HoldBookingSheet(),
  );
}

class _HoldBookingSheet extends StatefulWidget {
  const _HoldBookingSheet();

  @override
  State<_HoldBookingSheet> createState() => _HoldBookingSheetState();
}

class _HoldBookingSheetState extends State<_HoldBookingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  DateTime _reviewAt = DateTime.now().add(const Duration(days: 1));

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: 'Put Request On Hold',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Hold Reason (min 10 chars)',
                border: OutlineInputBorder(),
              ),
              validator: (val) {
                if ((val?.trim().length ?? 0) < 10) {
                  return 'Please enter at least 10 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Review Follow-up At'),
              subtitle: Text(_formatDateTimeShort(_reviewAt)),
              trailing: const Icon(Icons.schedule),
              onTap: () async {
                final picked = await _pickSheetDateTime(
                  context,
                  initial: _reviewAt,
                );
                if (picked != null && mounted) {
                  setState(() => _reviewAt = picked);
                }
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        Navigator.pop(
                          context,
                          (
                            reason: _reasonController.text.trim(),
                            reviewAt: _reviewAt.toUtc().toIso8601String(),
                          ),
                        );
                      }
                    },
                    child: const Text('Put On Hold'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet for Propose Alternative (with Machine API dropdown).
Future<
    ({
      String proposedStartAt,
      String proposedEndAt,
      String note,
      String? machineId,
    })?> showAlternativeBookingSheet(
  BuildContext context, {
  required MachineryBookingRequestItem request,
}) {
  return _showBookingBottomSheet(
    context,
    builder: (_) => _AlternativeBookingSheet(request: request),
  );
}

class _AlternativeBookingSheet extends StatefulWidget {
  final MachineryBookingRequestItem request;

  const _AlternativeBookingSheet({required this.request});

  @override
  State<_AlternativeBookingSheet> createState() =>
      _AlternativeBookingSheetState();
}

class _AlternativeBookingSheetState extends State<_AlternativeBookingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  final _machineIdController = TextEditingController();
  late DateTime _startDt;
  late DateTime _endDt;
  bool _loadingMachines = true;
  List<MachineRecord> _machines = const [];
  String? _selectedMachineId;

  @override
  void initState() {
    super.initState();
    _selectedMachineId = widget.request.machineId;
    _machineIdController.text = widget.request.machineId ?? '';
    _startDt =
        DateTime.tryParse(widget.request.requestedStartAt ?? '')?.toLocal() ??
            DateTime.now().add(const Duration(days: 1));
    _endDt =
        DateTime.tryParse(widget.request.requestedEndAt ?? '')?.toLocal() ??
            _startDt.add(const Duration(hours: 8));
    _loadMachines();
  }

  Future<void> _loadMachines() async {
    final repo = ServiceLocator.instance.get<MachineryOnboardingRepository>();
    final res = await repo.listMachines(
      siteId: widget.request.siteId,
      status: 'REGISTERED',
      limit: 50,
    );
    if (!mounted) return;
    setState(() {
      res.fold((_) {}, (page) => _machines = page.items);
      _loadingMachines = false;
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    _machineIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: 'Propose Alternative',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_loadingMachines) ...[
              const LinearProgressIndicator(minHeight: 2),
              const SizedBox(height: 12),
            ],
            if (_machines.isNotEmpty)
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: _machines.any((m) => m.id == _selectedMachineId)
                    ? _selectedMachineId
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Alternative Machine (optional)',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Keep Requested Machine'),
                  ),
                  ..._machines.map(
                    (m) => DropdownMenuItem<String?>(
                      value: m.id,
                      child: Text(
                        '${m.code} • ${m.name}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (val) {
                  setState(() {
                    _selectedMachineId = val;
                    _machineIdController.text = val ?? '';
                  });
                },
              )
            else
              TextField(
                controller: _machineIdController,
                decoration: const InputDecoration(
                  labelText: 'Alternative Machine UUID (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Proposed Start'),
              subtitle: Text(_formatDateTimeShort(_startDt)),
              trailing: const Icon(Icons.calendar_today_outlined, size: 18),
              onTap: () async {
                final picked =
                    await _pickSheetDateTime(context, initial: _startDt);
                if (picked != null && mounted) {
                  setState(() => _startDt = picked);
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Proposed End'),
              subtitle: Text(_formatDateTimeShort(_endDt)),
              trailing: const Icon(Icons.calendar_today_outlined, size: 18),
              onTap: () async {
                final picked =
                    await _pickSheetDateTime(context, initial: _endDt);
                if (picked != null && mounted) {
                  setState(() => _endDt = picked);
                }
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Proposal Note (min 10 chars)',
                border: OutlineInputBorder(),
              ),
              validator: (val) {
                if ((val?.trim().length ?? 0) < 10) {
                  return 'Please enter at least 10 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        final machId = _machineIdController.text.trim();
                        Navigator.pop(
                          context,
                          (
                            proposedStartAt:
                                _startDt.toUtc().toIso8601String(),
                            proposedEndAt: _endDt.toUtc().toIso8601String(),
                            note: _noteController.text.trim(),
                            machineId: machId.isEmpty ? null : machId,
                          ),
                        );
                      }
                    },
                    child: const Text('Propose'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet for Handover Machine (with Employee API dropdown).
Future<
    ({
      String handoverToEmployeeId,
      String? conditionObservations,
      String? notes,
    })?> showHandoverBookingSheet(
  BuildContext context, {
  required MachineryBookingRequestItem request,
}) {
  return _showBookingBottomSheet(
    context,
    builder: (_) => _HandoverBookingSheet(request: request),
  );
}

class _HandoverBookingSheet extends StatefulWidget {
  final MachineryBookingRequestItem request;

  const _HandoverBookingSheet({required this.request});

  @override
  State<_HandoverBookingSheet> createState() => _HandoverBookingSheetState();
}

class _HandoverBookingSheetState extends State<_HandoverBookingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _conditionController = TextEditingController();
  final _notesController = TextEditingController();
  bool _loadingEmployees = true;
  List<MachineOptionItem> _employees = const [];
  String? _selectedEmployeeId;

  @override
  void initState() {
    super.initState();
    _selectedEmployeeId = widget.request.responsibleEmployeeId;
    _recipientController.text = widget.request.responsibleEmployeeId ?? '';
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    final repo = ServiceLocator.instance.get<MachineryBookingRepository>();
    final res = await repo.listEmployees(siteId: widget.request.siteId);
    if (!mounted) return;
    setState(() {
      res.fold((_) {}, (list) => _employees = list);
      _loadingEmployees = false;
    });
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _conditionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasMatchedEmployee =
        _employees.any((e) => e.id == _selectedEmployeeId);

    return _sheetContainer(
      context,
      title: 'Handover Machine',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_loadingEmployees) ...[
              const LinearProgressIndicator(minHeight: 2),
              const SizedBox(height: 12),
            ],
            if (_employees.isNotEmpty) ...[
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: hasMatchedEmployee ? _selectedEmployeeId : null,
                decoration: const InputDecoration(
                  labelText: 'Handover To Employee *',
                  border: OutlineInputBorder(),
                ),
                items: _employees
                    .map(
                      (e) => DropdownMenuItem<String?>(
                        value: e.id,
                        child: Text(
                          e.code != null && e.code!.isNotEmpty
                              ? '${e.name} (${e.code})'
                              : e.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedEmployeeId = val;
                    _recipientController.text = val ?? '';
                  });
                },
                validator: (_) {
                  if (_recipientController.text.trim().isEmpty) {
                    return 'Please select an employee';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
            ] else ...[
              TextFormField(
                controller: _recipientController,
                decoration: const InputDecoration(
                  labelText: 'Handover To Employee UUID *',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if ((val?.trim().length ?? 0) == 0) {
                    return 'Recipient employee UUID is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _conditionController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Condition Observations (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Handover Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        final cond = _conditionController.text.trim();
                        final notes = _notesController.text.trim();
                        Navigator.pop(
                          context,
                          (
                            handoverToEmployeeId:
                                _recipientController.text.trim(),
                            conditionObservations: cond.isEmpty ? null : cond,
                            notes: notes.isEmpty ? null : notes,
                          ),
                        );
                      }
                    },
                    child: const Text('Confirm Handover'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet for Finish Allocation Work.
Future<
    ({
      String? description,
      num? workQuantity,
      String? workQuantityUnit,
      String? remarks,
    })?> showFinishWorkSheet(
  BuildContext context, {
  required MachineryBookingRequestItem request,
}) {
  return _showBookingBottomSheet(
    context,
    builder: (_) => _FinishWorkSheet(request: request),
  );
}

class _FinishWorkSheet extends StatefulWidget {
  final MachineryBookingRequestItem request;

  const _FinishWorkSheet({required this.request});

  @override
  State<_FinishWorkSheet> createState() => _FinishWorkSheetState();
}

class _FinishWorkSheetState extends State<_FinishWorkSheet> {
  final _descController = TextEditingController();
  final _qtyController = TextEditingController();
  late final TextEditingController _unitController;
  final _remarksController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _unitController = TextEditingController(
      text: widget.request.workQuantityUnit ?? '',
    );
  }

  @override
  void dispose() {
    _descController.dispose();
    _qtyController.dispose();
    _unitController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: 'Finish Allocation Work',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _descController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Work Summary (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qtyController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _unitController,
                  decoration: const InputDecoration(
                    labelText: 'Unit (e.g. m3)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _remarksController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Remarks (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final desc = _descController.text.trim();
                    final unit = _unitController.text.trim();
                    final remarks = _remarksController.text.trim();
                    Navigator.pop(
                      context,
                      (
                        description: desc.isEmpty ? null : desc,
                        workQuantity: num.tryParse(_qtyController.text.trim()),
                        workQuantityUnit: unit.isEmpty ? null : unit,
                        remarks: remarks.isEmpty ? null : remarks,
                      ),
                    );
                  },
                  child: const Text('Finish Work'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
