import 'package:sarjan_construction/features/safety/submodules/safety_meetings/presentation/constants/safety_meetings_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_meetings/domain/models/meeting_models.dart';

class MeetingDetailsScreen extends StatefulWidget {
  final SafetyMeetingItem meeting;

  const MeetingDetailsScreen({
    super.key,
    required this.meeting,
  });

  @override
  State<MeetingDetailsScreen> createState() => _MeetingDetailsScreenState();
}

class _MeetingDetailsScreenState extends State<MeetingDetailsScreen> {
  late final TextEditingController _notesCtrl;
  late final TextEditingController _actionOwnerCtrl;
  late final TextEditingController _actionItemCtrl;

  @override
  void initState() {
    super.initState();
    _notesCtrl = TextEditingController(text: widget.meeting.notes);
    _actionOwnerCtrl = TextEditingController(text: SafetyMeetingsStrings.sunilRaoCivilEngineer);
    _actionItemCtrl = TextEditingController(text: SafetyMeetingsStrings.providePhysicalToeBoardsOnAllPerimeterFloo);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _actionOwnerCtrl.dispose();
    _actionItemCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyMeetingsStrings.meetingDetailsMinutes),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        SafetyMeetingsStrings.safety062MinutesOfMeetingMom,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(widget.meeting.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(widget.meeting.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text('${widget.meeting.site} â€¢ ${widget.meeting.meetingType}', style: const TextStyle(fontSize: 12)),
                Text('Date: ${widget.meeting.dateTime.toString().split(".")[0]}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          const Text(SafetyMeetingsStrings.meetingAgendaDiscussionTopics, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(widget.meeting.agenda, style: const TextStyle(fontSize: 13)),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: SafetyMeetingsStrings.discussionNotesAgreedDecisions,
              hintText: SafetyMeetingsStrings.recordKeyAgreementsFindingsAndResolutions,
            ),
          ),

          const SizedBox(height: 16),

          const Text(SafetyMeetingsStrings.followUpAssignedActions, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),

          TextFormField(
            controller: _actionItemCtrl,
            decoration: const InputDecoration(labelText: SafetyMeetingsStrings.actionItemDescription),
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: _actionOwnerCtrl,
            decoration: const InputDecoration(labelText: SafetyMeetingsStrings.responsibleOwnerTargetDate),
          ),

          const SizedBox(height: 24),

          AppButton(
            text: SafetyMeetingsStrings.savePublishMeetingMinutes,
            icon: Icons.check_circle_outline_rounded,
            onPressed: () {
              final updated = widget.meeting.copyWith(
                notes: _notesCtrl.text.trim(),
                isMinutesSubmitted: true,
                actionsCount: widget.meeting.actionsCount + 1,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(SafetyMeetingsStrings.meetingMinutesMomSavedAndDistributedToSi)),
              );
              Navigator.of(context).pop(updated);
            },
          ),
        ],
      ),
    );
  }
}
