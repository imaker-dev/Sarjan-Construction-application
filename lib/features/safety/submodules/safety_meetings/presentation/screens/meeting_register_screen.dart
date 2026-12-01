import 'package:sarjan_construction/features/safety/submodules/safety_meetings/presentation/constants/safety_meetings_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_meetings/domain/models/meeting_models.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_meetings/presentation/screens/meeting_details_screen.dart';

class MeetingRegisterScreen extends StatefulWidget {
  const MeetingRegisterScreen({super.key});

  @override
  State<MeetingRegisterScreen> createState() => _MeetingRegisterScreenState();
}

class _MeetingRegisterScreenState extends State<MeetingRegisterScreen> {
  final List<SafetyMeetingItem> _meetings = [
    SafetyMeetingItem(
      id: 'MTG-2026-001',
      title: SafetyMeetingsStrings.weeklyContractorSafetyCoordinationMeeting,
      meetingType: 'Contractor Coordination',
      site: 'Sarjan Heights Phase 2',
      dateTime: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      organizer: 'Vikas Sharma (Safety Officer)',
      participantsCount: 14,
      agenda: 'Review open hazard actions, monsoon de-watering plan & scaffold re-tagging.',
      notes: 'All contractors instructed to submit weekly inspection logs by Thursday.',
      actionsCount: 3,
      isMinutesSubmitted: true,
    ),
    SafetyMeetingItem(
      id: 'MTG-2026-002',
      title: SafetyMeetingsStrings.apexSiteSafetyCommitteeReviewApexClientPi,
      meetingType: 'Site Safety Committee',
      site: 'Sarjan Heights Phase 2',
      dateTime: DateTime.now().add(const Duration(days: 2)),
      organizer: 'Anil Desai (Senior Safety Officer)',
      participantsCount: 8,
      agenda: 'Permit to Work compliance, third-party crane certs and medical checks.',
      notes: 'Agenda circulated. Pre-meeting documents uploaded.',
      actionsCount: 1,
      isMinutesSubmitted: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.safetyMeetingsTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showScheduleMeetingDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.recordMeetingMom),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.forum_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    SafetyMeetingsStrings.safety061SafetyCommitteeCoordinationMeet,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          ..._meetings.map((meeting) => _buildMeetingCard(meeting, theme)),
        ],
      ),
    );
  }

  Widget _buildMeetingCard(SafetyMeetingItem meeting, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    meeting.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: meeting.isMinutesSubmitted
                        ? AppPalette.success.withValues(alpha: 0.1)
                        : theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: meeting.isMinutesSubmitted ? AppPalette.success : theme.colorScheme.primary,
                    ),
                  ),
                  child: Text(
                    meeting.isMinutesSubmitted ? SafetyMeetingsStrings.momPublished : SafetyMeetingsStrings.scheduled,
                    style: TextStyle(
                      color: meeting.isMinutesSubmitted ? AppPalette.success : theme.colorScheme.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${meeting.site} â€¢ ${meeting.meetingType}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
            ),
            const Divider(height: 20),
            Text(
              'Agenda: ${meeting.agenda}',
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline_rounded, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Organizer: ${meeting.organizer}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.groups_outlined, size: 15, color: Colors.grey),
                const SizedBox(width: 6),
                Text('${meeting.participantsCount} Attendees', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<dynamic>(
                        builder: (_) => MeetingDetailsScreen(meeting: meeting),
                      ),
                    ).then((updated) {
                      if (updated is SafetyMeetingItem) {
                        setState(() {
                          final idx = _meetings.indexWhere((m) => m.id == updated.id);
                          if (idx != -1) _meetings[idx] = updated;
                        });
                      }
                    });
                  },
                  icon: const Icon(Icons.receipt_long_rounded, size: 16),
                  label: const Text(SafetyMeetingsStrings.safety062DetailsMom, style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showScheduleMeetingDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final agendaCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(SafetyMeetingsStrings.scheduleSafetyMeeting),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: SafetyMeetingsStrings.meetingTitle, hintText: SafetyMeetingsStrings.eGMonthlyEhsReview),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: agendaCtrl,
              decoration: const InputDecoration(labelText: SafetyMeetingsStrings.keyAgendaTopics),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(SafetyMeetingsStrings.cancel)),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              setState(() {
                _meetings.insert(
                  0,
                  SafetyMeetingItem(
                    id: 'MTG-2026-00${_meetings.length + 1}',
                    title: titleCtrl.text.trim(),
                    meetingType: 'Site Safety Review',
                    site: 'Sarjan Heights Phase 2',
                    dateTime: DateTime.now().add(const Duration(days: 3)),
                    organizer: 'Vikas Sharma (Safety Officer)',
                    participantsCount: 10,
                    agenda: agendaCtrl.text.trim().isEmpty ? 'General safety discussion' : agendaCtrl.text.trim(),
                    notes: 'Scheduled for conference cabin.',
                    actionsCount: 0,
                    isMinutesSubmitted: false,
                  ),
                );
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(SafetyMeetingsStrings.meetingScheduledSuccessfully)),
              );
            },
            child: const Text(SafetyMeetingsStrings.schedule),
          ),
        ],
      ),
    );
  }
}
