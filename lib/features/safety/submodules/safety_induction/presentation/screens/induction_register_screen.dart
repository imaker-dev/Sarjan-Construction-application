import 'package:sarjan_construction/features/safety/submodules/safety_induction/presentation/constants/safety_induction_strings.dart';
import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/data/repositories/induction_repository_impl.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/domain/models/induction_models.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/presentation/screens/induction_assessment_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/presentation/screens/induction_session_screen.dart';
import 'package:sarjan_construction/features/safety/submodules/safety_induction/presentation/screens/toolbox_talk_screen.dart';

class InductionRegisterScreen extends StatefulWidget {
  const InductionRegisterScreen({super.key});

  @override
  State<InductionRegisterScreen> createState() => _InductionRegisterScreenState();
}

class _InductionRegisterScreenState extends State<InductionRegisterScreen> {
  final _repository = InductionRepositoryImpl();
  List<InductionRecord> _records = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _repository.getInductionRecords();
    setState(() {
      _records = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final filtered = _records.where((r) {
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Scheduled') return r.status == InductionStatus.scheduled;
      if (_selectedFilter == 'In Progress') return r.status == InductionStatus.inProgress;
      if (_selectedFilter == 'Completed') return r.status == InductionStatus.completed;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.safetyInductionTitle),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.record_voice_over_rounded),
            tooltip: AppStrings.toolboxTalks,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ToolboxTalkScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.event_seat_rounded),
            tooltip: SafetyInductionStrings.sessions,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const InductionSessionScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showScheduleDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.conductInductionSession),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: context.pAll(4),
                children: [

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.primary.withValues(alpha: 0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  SafetyInductionStrings.safety016InductionRegister,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.school_rounded, color: Colors.white),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          SafetyInductionStrings.workforceSafetyInductionTraining,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          SafetyInductionStrings.mandatorySafetyTrainingAssessmentsAndCer,
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => const InductionSessionScreen()),
                            );
                          },
                          icon: const Icon(Icons.groups_rounded, size: 18),
                          label: const Text(SafetyInductionStrings.safety017Nsessions, textAlign: TextAlign.center, style: TextStyle(fontSize: 11)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => const ToolboxTalkScreen()),
                            );
                          },
                          icon: const Icon(Icons.campaign_rounded, size: 18),
                          label: const Text(SafetyInductionStrings.safety019NtoolboxTalks, textAlign: TextAlign.center, style: TextStyle(fontSize: 11)),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Scheduled', 'In Progress', 'Completed'].map((tab) {
                        final isSel = _selectedFilter == tab;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(tab),
                            selected: isSel,
                            onSelected: (_) => setState(() => _selectedFilter = tab),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: Text(SafetyInductionStrings.noInductionRecordsMatchFilter)),
                    )
                  else
                    ...filtered.map((record) => _buildRecordCard(record, theme)),
                ],
              ),
            ),
    );
  }

  Widget _buildRecordCard(InductionRecord record, ThemeData theme) {
    Color statusColor;
    String statusText;
    switch (record.status) {
      case InductionStatus.completed:
        statusColor = AppPalette.success;
        statusText = 'Completed';
        break;
      case InductionStatus.inProgress:
        statusColor = AppPalette.warning;
        statusText = 'In Progress';
        break;
      case InductionStatus.scheduled:
        statusColor = theme.colorScheme.primary;
        statusText = 'Scheduled';
        break;
      case InductionStatus.failed:
        statusColor = AppPalette.error;
        statusText = 'Failed';
        break;
      case InductionStatus.expired:
        statusColor = Colors.grey;
        statusText = 'Expired';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                    record.labourName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${record.trade} â€¢ ${record.labourId} â€¢ ${record.contractor}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.bookmark_outline_rounded, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    record.inductionType,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.person_pin_rounded, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Trainer: ${record.trainer}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (record.score != null) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text('Score: ${record.score}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (record.status != InductionStatus.completed)
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<dynamic>(
                          builder: (_) => InductionAssessmentScreen(record: record),
                        ),
                      ).then((_) => _loadData());
                    },
                    icon: const Icon(Icons.assignment_turned_in_rounded, size: 16),
                    label: const Text(SafetyInductionStrings.conductQuizSafety018, style: TextStyle(fontSize: 12)),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Induction certificate verified for ${record.labourName}. Valid until ${record.validUntil?.toString().split(" ")[0]}')),
                      );
                    },
                    icon: const Icon(Icons.verified_rounded, size: 16, color: AppPalette.success),
                    label: const Text(SafetyInductionStrings.viewValidity, style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showScheduleDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final idCtrl = TextEditingController();
    final typeCtrl = TextEditingController(text: SafetyInductionStrings.generalSiteSafetyHeightSafety);
    final trainerCtrl = TextEditingController(text: SafetyInductionStrings.vikasSharmaSafetyOfficer);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(SafetyInductionStrings.scheduleInduction),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: SafetyInductionStrings.labourFullName, hintText: SafetyInductionStrings.eGAmitVerma),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: idCtrl,
                decoration: const InputDecoration(labelText: SafetyInductionStrings.labourId, hintText: SafetyInductionStrings.eGLab1205),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: typeCtrl,
                decoration: const InputDecoration(labelText: SafetyInductionStrings.inductionTopicCategory),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: trainerCtrl,
                decoration: const InputDecoration(labelText: SafetyInductionStrings.assignedTrainer),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(SafetyStrings.cancel)),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              navigator.pop();
              await _repository.scheduleInduction(
                InductionRecord(
                  id: 'IND-${DateTime.now().millisecondsSinceEpoch % 10000}',
                  labourId: idCtrl.text.trim().isEmpty ? 'LAB-9999' : idCtrl.text.trim(),
                  labourName: nameCtrl.text.trim(),
                  trade: 'General Worker',
                  contractor: 'Apex Buildtech Ltd',
                  inductionType: typeCtrl.text.trim(),
                  scheduledDate: DateTime.now(),
                  trainer: trainerCtrl.text.trim(),
                  status: InductionStatus.scheduled,
                ),
              );
              await _loadData();
              messenger.showSnackBar(
                const SnackBar(content: Text(SafetyInductionStrings.inductionScheduledSuccessfully)),
              );
            },
            child: const Text(SafetyStrings.schedule),
          ),
        ],
      ),
    );
  }
}
