import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';

class ManualAttendanceScreen extends StatefulWidget {
  final String? initialLabourId;

  const ManualAttendanceScreen({
    super.key,
    this.initialLabourId,
  });

  @override
  State<ManualAttendanceScreen> createState() => _ManualAttendanceScreenState();
}

class _ManualAttendanceScreenState extends State<ManualAttendanceScreen> {
  late final TextEditingController _labourIdController;
  late final TextEditingController _timeController;
  late final TextEditingController _reasonController;
  String _selectedEvent = 'Morning TVT Session';

  final List<String> _eventTypes = [
    'Morning TVT Session',
    'General Check-in',
    'Overtime Shift Check-in',
    'Shift Check-out',
  ];

  final List<String> _presetReasons = [
    'QR Card Damaged / Unreadable',
    'Scanner Camera / Hardware Glitch',
    'Network Offline Fallback',
    'Authorized Exception by Site PI',
    'Worker Replaced Physical Badge',
  ];

  @override
  void initState() {
    super.initState();
    _labourIdController =
        TextEditingController(text: widget.initialLabourId ?? 'LBR-1001');
    _timeController = TextEditingController(text: WorkforceStrings.txt0815Am);
    _reasonController = TextEditingController(text: _presetReasons.first);
  }

  @override
  void dispose() {
    _labourIdController.dispose();
    _timeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    final labourId = _labourIdController.text.trim();
    if (labourId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(WorkforceStrings.pleaseEnterAValidLabourId),
          backgroundColor: AppPalette.danger,
        ),
      );
      return;
    }

    context.read<WorkforceBloc>().add(
          RecordManualAttendanceEvent(
            labourId: labourId,
            eventType: _selectedEvent,
            reason: _reasonController.text.trim(),
            time: _timeController.text.trim(),
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Manual attendance logged for $labourId (requires review)'),
        backgroundColor: AppPalette.warning,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(WorkforceStrings.manualAttendance),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppPalette.warning.withValues(alpha: 0.35),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: AppPalette.warning, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      WorkforceStrings.manualAttendanceIsRecordedAsAnExceptionA,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppPalette.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _labourIdController,
              decoration: const InputDecoration(
                labelText: WorkforceStrings.labourId,
                hintText: WorkforceStrings.eGLbr1001,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              initialValue: _selectedEvent,
              decoration: const InputDecoration(
                labelText: WorkforceStrings.attendanceEventType,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.event_note_outlined),
              ),
              items: _eventTypes.map((e) {
                return DropdownMenuItem(value: e, child: Text(e));
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedEvent = val);
              },
            ),

            const SizedBox(height: 14),

            TextField(
              controller: _timeController,
              decoration: const InputDecoration(
                labelText: WorkforceStrings.actualPunchTime,
                hintText: WorkforceStrings.eG0815Am,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.schedule_outlined),
              ),
            ),

            const SizedBox(height: 14),

            Text(
              WorkforceStrings.selectJustificationReason,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presetReasons.map((reason) {
                final isSel = _reasonController.text == reason;
                return ChoiceChip(
                  label: Text(reason, style: const TextStyle(fontSize: 11)),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) setState(() => _reasonController.text = reason);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: _reasonController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: WorkforceStrings.detailedJustificationRemarks,
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text(
                  WorkforceStrings.submitManualAttendance,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
