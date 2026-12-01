import 'package:sarjan_construction/features/safety/submodules/safety_induction/presentation/constants/safety_induction_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/data/repositories/induction_repository_impl.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/domain/models/induction_models.dart';

class InductionSessionScreen extends StatefulWidget {
  const InductionSessionScreen({super.key});

  @override
  State<InductionSessionScreen> createState() => _InductionSessionScreenState();
}

class _InductionSessionScreenState extends State<InductionSessionScreen> {
  final _repository = InductionRepositoryImpl();
  List<InductionSession> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoading = true);
    final data = await _repository.getInductionSessions();
    setState(() {
      _sessions = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyInductionStrings.inductionSessions),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: SafetyInductionStrings.scanAttendeeQr,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(SafetyInductionStrings.sessionAttendeeQrScannerActive)),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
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
                      Icon(Icons.video_library_rounded, size: 18, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          SafetyInductionStrings.safety017InductionClassroomFieldSessions,
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ..._sessions.map((session) => _buildSessionCard(session, theme)),
              ],
            ),
    );
  }

  Widget _buildSessionCard(InductionSession session, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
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
                    session.sessionTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: session.isCompleted
                        ? AppPalette.success.withValues(alpha: 0.1)
                        : theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    session.isCompleted ? SafetyInductionStrings.completed : SafetyInductionStrings.activeScheduled,
                    style: TextStyle(
                      color: session.isCompleted ? AppPalette.success : theme.colorScheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${session.site} â€¢ Category: ${session.category}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
            ),
            const Divider(height: 24),
            _buildDetailRow(Icons.person_rounded, SafetyInductionStrings.trainer, session.trainer),
            _buildDetailRow(Icons.language_rounded, SafetyInductionStrings.language, session.language),
            _buildDetailRow(Icons.timer_outlined, SafetyInductionStrings.duration, session.duration),
            _buildDetailRow(Icons.menu_book_rounded, SafetyInductionStrings.materials, session.trainingMaterial),
            _buildDetailRow(
              Icons.people_outline_rounded,
              'Attendees',
              '${session.attendeeIds.length} enrolled / ${session.requiredAttendees} target',
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Scanned 1 attendee QR for session ${session.sessionTitle}')),
                      );
                    },
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                    label: const Text(SafetyInductionStrings.scanQr, style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: session.isCompleted
                        ? null
                        : () async {
                            final messenger = ScaffoldMessenger.of(context);
                            await _repository.completeSession(session.id);
                            await _loadSessions();
                            messenger.showSnackBar(
                              const SnackBar(content: Text(SafetyInductionStrings.inductionSessionMarkedCompleted)),
                            );
                          },
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                    label: const Text(SafetyInductionStrings.completeSession, style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: Colors.grey),
          const SizedBox(width: 8),
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
