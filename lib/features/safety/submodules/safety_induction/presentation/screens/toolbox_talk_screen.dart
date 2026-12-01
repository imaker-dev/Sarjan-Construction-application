import 'package:sarjan_construction/features/safety/submodules/safety_induction/presentation/constants/safety_induction_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/data/repositories/induction_repository_impl.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/domain/models/induction_models.dart';

class ToolboxTalkScreen extends StatefulWidget {
  const ToolboxTalkScreen({super.key});

  @override
  State<ToolboxTalkScreen> createState() => _ToolboxTalkScreenState();
}

class _ToolboxTalkScreenState extends State<ToolboxTalkScreen> {
  final _repository = InductionRepositoryImpl();
  List<ToolboxTalk> _talks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTalks();
  }

  Future<void> _loadTalks() async {
    setState(() => _isLoading = true);
    final data = await _repository.getToolboxTalks();
    setState(() {
      _talks = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(SafetyInductionStrings.toolboxTalksTbt),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateTbtDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(SafetyInductionStrings.scheduleTbt),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: context.pAll(4),
              children: [

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade700.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.campaign_rounded, size: 18, color: Colors.amber.shade900),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          SafetyInductionStrings.safety019DailySiteToolboxTalks,
                          style: TextStyle(
                            color: Colors.amber.shade900,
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
                ..._talks.map((tbt) => _buildTbtCard(tbt, theme)),
              ],
            ),
    );
  }

  Widget _buildTbtCard(ToolboxTalk tbt, ThemeData theme) {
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
                    tbt.topic,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: tbt.isCompleted
                        ? AppPalette.success.withValues(alpha: 0.1)
                        : theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tbt.isCompleted ? SafetyInductionStrings.conducted : SafetyInductionStrings.scheduled,
                    style: TextStyle(
                      color: tbt.isCompleted ? AppPalette.success : theme.colorScheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${tbt.site} â€¢ ${tbt.workArea}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.person_rounded, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Presenter: ${tbt.presenter}', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.groups_rounded, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text('${tbt.attendanceCount} Attendees', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(SafetyInductionStrings.discussionNotes, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(tbt.discussionNotes, style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  const Text(SafetyInductionStrings.safetyInstructions, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(tbt.safetyInstructions, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Attendance roster logged for ${tbt.attendanceCount} workers.')),
                    );
                  },
                  icon: const Icon(Icons.checklist_rounded, size: 16),
                  label: const Text(SafetyInductionStrings.attendanceRoster, style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateTbtDialog(BuildContext context) {
    final topicCtrl = TextEditingController();
    final siteCtrl = TextEditingController(text: SafetyInductionStrings.sarjanHeightsPhase2);
    final areaCtrl = TextEditingController(text: SafetyInductionStrings.groundFloorPouringZone);
    final presenterCtrl = TextEditingController(text: SafetyInductionStrings.vikasSharma);
    final notesCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(SafetyInductionStrings.scheduleToolboxTalk),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: topicCtrl,
                decoration: const InputDecoration(labelText: SafetyInductionStrings.tbtTopic, hintText: SafetyInductionStrings.eGScaffoldingInspection),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: siteCtrl,
                decoration: const InputDecoration(labelText: SafetyInductionStrings.site),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: areaCtrl,
                decoration: const InputDecoration(labelText: SafetyInductionStrings.workArea),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: presenterCtrl,
                decoration: const InputDecoration(labelText: SafetyInductionStrings.presenterLead),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: SafetyInductionStrings.safetyInstructionsKeyPoints),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(SafetyInductionStrings.cancel)),
          ElevatedButton(
            onPressed: () async {
              if (topicCtrl.text.trim().isEmpty) return;
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              navigator.pop();
              await _repository.recordToolboxTalk(
                ToolboxTalk(
                  id: 'TBT-${DateTime.now().millisecondsSinceEpoch % 10000}',
                  topic: topicCtrl.text.trim(),
                  site: siteCtrl.text.trim(),
                  workArea: areaCtrl.text.trim(),
                  dateTime: DateTime.now(),
                  presenter: presenterCtrl.text.trim(),
                  relatedHazard: 'Daily Work Safety',
                  attendanceCount: 25,
                  discussionNotes: notesCtrl.text.trim().isEmpty
                      ? 'Discussed daily work safety protocols.'
                      : notesCtrl.text.trim(),
                  safetyInstructions: 'Follow standard PPE and task instructions.',
                  isCompleted: false,
                ),
              );
              await _loadTalks();
              messenger.showSnackBar(
                const SnackBar(content: Text(SafetyInductionStrings.toolboxTalkScheduledSuccessfully)),
              );
            },
            child: const Text(SafetyInductionStrings.save),
          ),
        ],
      ),
    );
  }
}
