import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sarjan_construction/core/di/service_locator.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_booking_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_operator_models.dart';
import 'package:sarjan_construction/features/machinery/domain/models/work_quantity_unit.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_booking_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_onboarding_repository.dart';
import 'package:sarjan_construction/features/machinery/domain/repositories/machinery_operator_repository.dart';
import 'package:sarjan_construction/features/machinery/presentation/screens/machinery_operator_form_screen.dart';

void _popSheet(BuildContext context, [Object? result]) {
  AppBottomSheet.pop(context, result);
}

Future<T?> _showBookingBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return AppBottomSheet.show<T>(
    context,
    builder: builder,
  );
}

Widget _sheetContainer(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  return AppBottomSheet(
    title: title,
    icon: Icons.precision_manufacturing_outlined,
    child: child,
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
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
                    onPressed: () => _popSheet(context),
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
                        _popSheet(context, _controller.text.trim());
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
                  onPressed: () => _popSheet(context, null),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      _popSheet(context, _controller.text.trim()),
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
  final _operatorIdController = TextEditingController();
  final _noteController = TextEditingController();

  bool _loadingOptions = true;
  List<MachineryOperatorRecord> _operators = const [];
  String? _selectedOperatorId;

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    final operatorRepo =
        ServiceLocator.instance.get<MachineryOperatorRepository>();
    final opRes = await operatorRepo.listOperators(
      eligibility: 'ACTIVE',
      limit: 50,
    );
    if (!mounted) return;
    setState(() {
      opRes.fold((_) {}, (MachineryOperatorPage page) {
        _operators = page.items;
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
    _operatorIdController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  onPressed: () => _popSheet(context),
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
                    final opId = _operatorIdController.text.trim();
                    final note = _noteController.text.trim();
                    _popSheet(
                      context,
                      AcceptSheetResult(
                        operatorEmployeeId: opId.isEmpty ? null : opId,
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
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
                    onPressed: () => _popSheet(context),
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
                        _popSheet(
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
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
                    onPressed: () => _popSheet(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        final machId = _machineIdController.text.trim();
                        _popSheet(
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
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
                    onPressed: () => _popSheet(context),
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
                        _popSheet(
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

/// Bottom sheet for Finish Allocation Work (`POST .../work-finish`).
Future<
    ({
      String? workFinishedAt,
      String? description,
      num? workQuantity,
      String? workQuantityUnit,
      List<String>? photoDocumentIds,
      String? remarks,
    })?> showFinishWorkSheet(
  BuildContext context, {
  required MachineryBookingRequestItem request,
  MachineryAllocationRecord? allocation,
}) {
  return _showBookingBottomSheet(
    context,
    builder: (_) => _FinishWorkSheet(
      request: request,
      allocation: allocation,
    ),
  );
}

class _FinishWorkSheet extends StatefulWidget {
  final MachineryBookingRequestItem request;
  final MachineryAllocationRecord? allocation;

  const _FinishWorkSheet({
    required this.request,
    this.allocation,
  });

  @override
  State<_FinishWorkSheet> createState() => _FinishWorkSheetState();
}

class _FinishWorkSheetState extends State<_FinishWorkSheet> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _qtyController = TextEditingController();
  WorkQuantityUnit? _selectedUnit;
  final _remarksController = TextEditingController();

  DateTime _workFinishedAt = DateTime.now();
  bool _uploading = false;
  final List<({String documentId, String localPath})> _photos = [];

  @override
  void initState() {
    super.initState();
    _selectedUnit = WorkQuantityUnit.tryFromApi(
      widget.request.workQuantityUnit,
    );
  }

  @override
  void dispose() {
    _descController.dispose();
    _qtyController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: source, imageQuality: 80);
    if (xfile == null || !mounted) return;
    setState(() => _uploading = true);
    final repo = ServiceLocator.instance.get<MachineryOnboardingRepository>();
    final res = await repo.uploadSiteDocument(
      siteId: widget.request.siteId,
      filePath: xfile.path,
      documentType: 'OTHER',
      title: xfile.name,
    );
    if (!mounted) return;
    setState(() => _uploading = false);
    res.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Photo upload failed: ${f.message}'),
          backgroundColor: AppPalette.danger,
        ),
      ),
      (uploaded) => setState(() {
        _photos.add(
          (documentId: uploaded.documentId, localPath: xfile.path),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startedAt =
        DateTime.tryParse(widget.allocation?.workStartedAt ?? '')?.toLocal();
    return _sheetContainer(
      context,
      title: 'Finish Allocation Work',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_uploading) ...[
              const LinearProgressIndicator(minHeight: 2),
              const SizedBox(height: 8),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Work Finished At'),
              subtitle: Text(_formatDateTimeShort(_workFinishedAt)),
              trailing: const Icon(Icons.schedule),
              onTap: () async {
                final picked = await _pickSheetDateTime(
                  context,
                  initial: _workFinishedAt,
                );
                if (picked != null && context.mounted) {
                  if (picked.isAfter(DateTime.now())) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Finish time cannot be in the future.'),
                        backgroundColor: AppPalette.danger,
                      ),
                    );
                    return;
                  }
                  setState(() => _workFinishedAt = picked);
                }
              },
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Work Description (optional)',
                hintText: 'e.g. Foundation trench excavation completed.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qtyController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Work Quantity',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final raw = v?.trim() ?? '';
                      if (raw.isEmpty) return null;
                      final n = num.tryParse(raw);
                      if (n == null || n <= 0) {
                        return 'Enter a positive number';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<WorkQuantityUnit?>(
                    isExpanded: true,
                    initialValue: _selectedUnit,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<WorkQuantityUnit?>(
                        value: null,
                        child: Text('None'),
                      ),
                      ...WorkQuantityUnit.values.map(
                        (u) => DropdownMenuItem<WorkQuantityUnit?>(
                          value: u,
                          child: Text(
                            u.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _selectedUnit = v),
                    validator: (v) {
                      if (_qtyController.text.trim().isNotEmpty && v == null) {
                        return 'Unit is required';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Evidence Photos (${_photos.length}, optional)',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_photos.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _photos.asMap().entries.map((entry) {
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(entry.value.localPath),
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: InkWell(
                                onTap: () => setState(
                                  () => _photos.removeAt(entry.key),
                                ),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(2),
                                  child: const Icon(
                                    Icons.close,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _uploading
                              ? null
                              : () => _pickPhoto(ImageSource.camera),
                          icon:
                              const Icon(Icons.camera_alt_outlined, size: 17),
                          label: const Text('Camera'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _uploading
                              ? null
                              : () => _pickPhoto(ImageSource.gallery),
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 17,
                          ),
                          label: const Text('Gallery'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _remarksController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Remarks (optional)',
                hintText: 'e.g. Preparing final report and machine return.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _uploading ? null : () => _popSheet(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _uploading
                        ? null
                        : () {
                            if (!(_formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            if (_workFinishedAt.isAfter(DateTime.now())) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Finish time cannot be in the future.',
                                  ),
                                  backgroundColor: AppPalette.danger,
                                ),
                              );
                              return;
                            }
                            if (startedAt != null &&
                                _workFinishedAt.isBefore(startedAt)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Finish time cannot be before work started.',
                                  ),
                                  backgroundColor: AppPalette.danger,
                                ),
                              );
                              return;
                            }
                            final desc = _descController.text.trim();
                            final remarks = _remarksController.text.trim();
                            final qtyRaw = _qtyController.text.trim();
                            final unitValue = qtyRaw.isEmpty
                                ? null
                                : _selectedUnit?.apiValue;
                            _popSheet(
                              context,
                              (
                                workFinishedAt:
                                    _workFinishedAt.toUtc().toIso8601String(),
                                description: desc.isEmpty ? null : desc,
                                workQuantity: qtyRaw.isEmpty
                                    ? null
                                    : num.tryParse(qtyRaw),
                                workQuantityUnit: unitValue,
                                photoDocumentIds: _photos.isEmpty
                                    ? null
                                    : _photos
                                        .map((p) => p.documentId)
                                        .toList(),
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
      ),
    );
  }
}

/// Bottom sheet to select (or create) an operator when starting work without one assigned.
Future<String?> showSelectOperatorSheet(
  BuildContext context, {
  required String siteId,
}) {
  return _showBookingBottomSheet<String>(
    context,
    builder: (_) => _SelectOperatorSheet(siteId: siteId),
  );
}

class _SelectOperatorSheet extends StatefulWidget {
  final String siteId;

  const _SelectOperatorSheet({required this.siteId});

  @override
  State<_SelectOperatorSheet> createState() => _SelectOperatorSheetState();
}

class _SelectOperatorSheetState extends State<_SelectOperatorSheet> {
  bool _loading = true;
  List<MachineryOperatorRecord> _operators = const [];
  String? _selectedOperatorId;

  @override
  void initState() {
    super.initState();
    _loadOperators();
  }

  Future<void> _loadOperators() async {
    final operatorRepo =
        ServiceLocator.instance.get<MachineryOperatorRepository>();
    final res = await operatorRepo.listOperators(
      eligibility: 'ACTIVE',
      limit: 50,
    );
    if (!mounted) return;
    setState(() {
      res.fold((_) {}, (page) => _operators = page.items);
      _loading = false;
    });
  }

  Future<void> _createNewOperator() async {
    final created = await Navigator.push<MachineryOperatorRecord>(
      context,
      MaterialPageRoute(
        builder: (_) => MachineryOperatorFormScreen(
          initialSiteId: widget.siteId,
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
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: 'Assign Operator Before Starting',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'An operator must be assigned to this allocation before work can start.',
            style: TextStyle(fontSize: 12.5, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          if (_loading) ...[
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: 12),
          ],
          DropdownButtonFormField<String?>(
            isExpanded: true,
            initialValue:
                _operators.any((e) => e.employeeId == _selectedOperatorId)
                    ? _selectedOperatorId
                    : null,
            decoration: const InputDecoration(
              labelText: 'Select Operator *',
              border: OutlineInputBorder(),
            ),
            items: _operators
                .map(
                  (op) => DropdownMenuItem<String?>(
                    value: op.employeeId,
                    child: Text(
                      op.employeeCode != null && op.employeeCode!.isNotEmpty
                          ? '${op.displayName} (${op.employeeCode})'
                          : op.displayName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) => setState(() => _selectedOperatorId = val),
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
                child: OutlinedButton(
                  onPressed: () => _popSheet(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _selectedOperatorId == null
                      ? null
                      : () => _popSheet(context, _selectedOperatorId),
                  child: const Text('Assign & Continue'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet to reschedule a RESERVED allocation (`POST .../reschedule`).
Future<({String newStartAt, String newEndAt, String reason})?>
    showRescheduleBookingSheet(
  BuildContext context, {
  required MachineryAllocationRecord allocation,
}) {
  return _showBookingBottomSheet(
    context,
    builder: (_) => _RescheduleBookingSheet(allocation: allocation),
  );
}

class _RescheduleBookingSheet extends StatefulWidget {
  final MachineryAllocationRecord allocation;

  const _RescheduleBookingSheet({required this.allocation});

  @override
  State<_RescheduleBookingSheet> createState() =>
      _RescheduleBookingSheetState();
}

class _RescheduleBookingSheetState extends State<_RescheduleBookingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  late DateTime _startDt;
  late DateTime _endDt;

  @override
  void initState() {
    super.initState();
    _startDt = DateTime.tryParse(widget.allocation.reservedStartAt ?? '')
            ?.toLocal() ??
        DateTime.now().add(const Duration(hours: 2));
    _endDt = DateTime.tryParse(widget.allocation.reservedEndAt ?? '')
            ?.toLocal() ??
        _startDt.add(const Duration(hours: 3));
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: 'Reschedule Allocation',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('New Start *'),
              subtitle: Text(_formatDateTimeShort(_startDt)),
              trailing: const Icon(Icons.schedule),
              onTap: () async {
                final picked =
                    await _pickSheetDateTime(context, initial: _startDt);
                if (picked != null && mounted) {
                  setState(() {
                    _startDt = picked;
                    if (!_endDt.isAfter(_startDt)) {
                      _endDt = _startDt.add(const Duration(hours: 2));
                    }
                  });
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('New End *'),
              subtitle: Text(_formatDateTimeShort(_endDt)),
              trailing: const Icon(Icons.schedule),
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
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reschedule Reason (min 10 chars) *',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if ((v?.trim().length ?? 0) < 10) {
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
                    onPressed: () => _popSheet(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      if (!_endDt.isAfter(_startDt)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('New end must be after new start.'),
                            backgroundColor: AppPalette.danger,
                          ),
                        );
                        return;
                      }
                      _popSheet(
                        context,
                        (
                          newStartAt: _startDt.toUtc().toIso8601String(),
                          newEndAt: _endDt.toUtc().toIso8601String(),
                          reason: _reasonController.text.trim(),
                        ),
                      );
                    },
                    child: const Text('Reschedule'),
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

/// Bottom sheet for original requester to request an extension (`POST .../extension-request`).
Future<({String requestedEndAt, String reason})?> showRequestExtensionSheet(
  BuildContext context, {
  required String? currentEndAt,
}) {
  return _showBookingBottomSheet(
    context,
    builder: (_) => _RequestExtensionSheet(currentEndAt: currentEndAt),
  );
}

class _RequestExtensionSheet extends StatefulWidget {
  final String? currentEndAt;

  const _RequestExtensionSheet({required this.currentEndAt});

  @override
  State<_RequestExtensionSheet> createState() => _RequestExtensionSheetState();
}

class _RequestExtensionSheetState extends State<_RequestExtensionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  late DateTime _currentEnd;
  late DateTime _requestedEnd;

  @override
  void initState() {
    super.initState();
    _currentEnd = DateTime.tryParse(widget.currentEndAt ?? '')?.toLocal() ??
        DateTime.now();
    _requestedEnd = _currentEnd.add(const Duration(hours: 1));
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: 'Request Time Extension',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.currentEndAt != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Current End: ${_formatDateTimeShort(_currentEnd)}',
                  style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                ),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Requested New End *'),
              subtitle: Text(_formatDateTimeShort(_requestedEnd)),
              trailing: const Icon(Icons.more_time_rounded),
              onTap: () async {
                final picked =
                    await _pickSheetDateTime(context, initial: _requestedEnd);
                if (picked != null && mounted) {
                  setState(() => _requestedEnd = picked);
                }
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Extension Reason (min 5 chars) *',
                hintText: 'Explain why additional time is needed...',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if ((v?.trim().length ?? 0) < 5) {
                  return 'Please enter at least 5 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _popSheet(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      if (!_requestedEnd.isAfter(_currentEnd)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Requested end must be after current end.',
                            ),
                            backgroundColor: AppPalette.danger,
                          ),
                        );
                        return;
                      }
                      _popSheet(
                        context,
                        (
                          requestedEndAt:
                              _requestedEnd.toUtc().toIso8601String(),
                          reason: _reasonController.text.trim(),
                        ),
                      );
                    },
                    child: const Text('Request Extension'),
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

/// Bottom sheet for Machinery to approve (`APPROVED`) or reject (`REJECTED`) an extension.
Future<({String decision, String? approvedEndAt, String? reason})?>
    showDecideExtensionSheet(
  BuildContext context, {
  required MachineryAllocationRecord allocation,
  required String initialDecision,
}) {
  return _showBookingBottomSheet(
    context,
    builder: (_) => _DecideExtensionSheet(
      allocation: allocation,
      initialDecision: initialDecision,
    ),
  );
}

class _DecideExtensionSheet extends StatefulWidget {
  final MachineryAllocationRecord allocation;
  final String initialDecision;

  const _DecideExtensionSheet({
    required this.allocation,
    required this.initialDecision,
  });

  @override
  State<_DecideExtensionSheet> createState() => _DecideExtensionSheetState();
}

class _DecideExtensionSheetState extends State<_DecideExtensionSheet> {
  final _reasonController = TextEditingController();
  late String _decision;
  DateTime? _approvedEnd;

  @override
  void initState() {
    super.initState();
    _decision = widget.initialDecision;
    _approvedEnd = DateTime.tryParse(
      widget.allocation.requestedEndAtExtension ?? '',
    )?.toLocal();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isApprove = _decision == 'APPROVED';
    return _sheetContainer(
      context,
      title: isApprove ? 'Approve Extension' : 'Reject Extension',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _decision,
            decoration: const InputDecoration(
              labelText: 'Decision *',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'APPROVED', child: Text('Approve')),
              DropdownMenuItem(value: 'REJECTED', child: Text('Reject')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _decision = v);
            },
          ),
          if (isApprove && _approvedEnd != null) ...[
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Approved End Time'),
              subtitle: Text(_formatDateTimeShort(_approvedEnd!)),
              trailing: const Icon(Icons.schedule),
              onTap: () async {
                final picked = await _pickSheetDateTime(
                  context,
                  initial: _approvedEnd,
                );
                if (picked != null && mounted) {
                  setState(() => _approvedEnd = picked);
                }
              },
            ),
          ],
          const SizedBox(height: 10),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Decision Reason / Notes (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _popSheet(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        isApprove ? AppPalette.success : AppPalette.danger,
                  ),
                  onPressed: () {
                    final reason = _reasonController.text.trim();
                    _popSheet(
                      context,
                      (
                        decision: _decision,
                        approvedEndAt: isApprove && _approvedEnd != null
                            ? _approvedEnd!.toUtc().toIso8601String()
                            : null,
                        reason: reason.isEmpty ? null : reason,
                      ),
                    );
                  },
                  child: Text(isApprove ? 'Approve' : 'Reject'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for physical return submission (`POST .../return`) or confirmation (`POST .../return-confirm`).
Future<
    ({
      String? returnedAt,
      Map<String, dynamic>? returnLocation,
      String? conditionObservations,
      Map<String, dynamic>? damage,
      String? remarks,
    })?> showReturnActionSheet(
  BuildContext context, {
  required bool isConfirm,
}) {
  return _showBookingBottomSheet(
    context,
    builder: (_) => _ReturnActionSheet(isConfirm: isConfirm),
  );
}

class _ReturnActionSheet extends StatefulWidget {
  final bool isConfirm;

  const _ReturnActionSheet({required this.isConfirm});

  @override
  State<_ReturnActionSheet> createState() => _ReturnActionSheetState();
}

class _ReturnActionSheetState extends State<_ReturnActionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _zoneCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _conditionCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _damageItemKeyCtrl = TextEditingController();
  final _damageDescCtrl = TextEditingController();
  final _damageActionCtrl = TextEditingController();
  bool _hasDamage = false;
  String _damageSeverity = 'LOW';
  DateTime _returnedAt = DateTime.now();

  @override
  void dispose() {
    _zoneCtrl.dispose();
    _landmarkCtrl.dispose();
    _conditionCtrl.dispose();
    _remarksCtrl.dispose();
    _damageItemKeyCtrl.dispose();
    _damageDescCtrl.dispose();
    _damageActionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: widget.isConfirm
          ? 'Confirm Physical Return'
          : 'Submit Physical Return',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.isConfirm) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Returned At'),
                subtitle: Text(_formatDateTimeShort(_returnedAt)),
                trailing: const Icon(Icons.schedule),
                onTap: () async {
                  final picked = await _pickSheetDateTime(
                    context,
                    initial: _returnedAt,
                  );
                  if (picked != null && mounted) {
                    setState(() => _returnedAt = picked);
                  }
                },
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _zoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'Return Zone (optional)',
                  hintText: 'e.g. Machinery yard',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _landmarkCtrl,
                decoration: const InputDecoration(
                  labelText: 'Return Landmark / Bay (optional)',
                  hintText: 'e.g. Parking bay 2',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _conditionCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Condition Observations (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _remarksCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Remarks (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Report Newly Observed Damage'),
              value: _hasDamage,
              onChanged: (v) => setState(() => _hasDamage = v),
            ),
            if (_hasDamage) ...[
              DropdownButtonFormField<String>(
                initialValue: _damageSeverity,
                decoration: const InputDecoration(
                  labelText: 'Damage Severity *',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'LOW', child: Text('Low')),
                  DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                  DropdownMenuItem(value: 'HIGH', child: Text('High')),
                  DropdownMenuItem(value: 'CRITICAL', child: Text('Critical')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _damageSeverity = v);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _damageItemKeyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Affected Part / Item Key (optional)',
                  hintText: 'e.g. hydraulic_hose',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _damageDescCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Damage Description (min 5 chars) *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (_hasDamage && (v?.trim().length ?? 0) < 5) {
                    return 'Please enter at least 5 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _damageActionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Immediate Action (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _popSheet(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.teal,
                    ),
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      final zone = _zoneCtrl.text.trim();
                      final landmark = _landmarkCtrl.text.trim();
                      final cond = _conditionCtrl.text.trim();
                      final remarks = _remarksCtrl.text.trim();
                      final loc = <String, dynamic>{
                        if (zone.isNotEmpty) 'zone': zone,
                        if (landmark.isNotEmpty) 'landmark': landmark,
                      };
                      final damage = _hasDamage
                          ? <String, dynamic>{
                              'severity': _damageSeverity,
                              'description': _damageDescCtrl.text.trim(),
                              if (_damageItemKeyCtrl.text.trim().isNotEmpty)
                                'itemKey': _damageItemKeyCtrl.text.trim(),
                              if (_damageActionCtrl.text.trim().isNotEmpty)
                                'immediateAction':
                                    _damageActionCtrl.text.trim(),
                            }
                          : null;
                      _popSheet(
                        context,
                        (
                          returnedAt: widget.isConfirm
                              ? null
                              : _returnedAt.toUtc().toIso8601String(),
                          returnLocation:
                              widget.isConfirm || loc.isEmpty ? null : loc,
                          conditionObservations: cond.isEmpty ? null : cond,
                          damage: damage,
                          remarks: remarks.isEmpty ? null : remarks,
                        ),
                      );
                    },
                    child: Text(
                      widget.isConfirm ? 'Confirm Return' : 'Submit Return',
                    ),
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

/// Bottom sheet to resolve a disputed completion review (`POST .../completion-review/dispute-resolve`).
Future<({String decision, String remarks})?> showResolveDisputeSheet(
  BuildContext context,
) {
  return _showBookingBottomSheet(
    context,
    builder: (_) => const _ResolveDisputeSheet(),
  );
}

class _ResolveDisputeSheet extends StatefulWidget {
  const _ResolveDisputeSheet();

  @override
  State<_ResolveDisputeSheet> createState() => _ResolveDisputeSheetState();
}

class _ResolveDisputeSheetState extends State<_ResolveDisputeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _remarksCtrl = TextEditingController();
  String _decision = 'DISPUTE_REQUIRE_CORRECTION';

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _sheetContainer(
      context,
      title: 'Resolve Completion Dispute',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _decision,
              decoration: const InputDecoration(
                labelText: 'Resolution Decision *',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'DISPUTE_REQUIRE_CORRECTION',
                  child: Text('Require Correction'),
                ),
                DropdownMenuItem(
                  value: 'DISPUTE_ACCEPT',
                  child: Text('Accept Work'),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _decision = v);
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _remarksCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Resolution Remarks (min 10 chars) *',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if ((v?.trim().length ?? 0) < 10) {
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
                    onPressed: () => _popSheet(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      _popSheet(
                        context,
                        (
                          decision: _decision,
                          remarks: _remarksCtrl.text.trim(),
                        ),
                      );
                    },
                    child: const Text('Submit Resolution'),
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
