import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/core/widgets/app_text_field.dart';
import 'package:sarjan_construction/features/machinery/presentation/constants/machinery_strings.dart';

class MachineryFeedbackScreen extends StatefulWidget {
  final int initialTab;

  const MachineryFeedbackScreen({super.key, this.initialTab = 0});

  @override
  State<MachineryFeedbackScreen> createState() =>
      _MachineryFeedbackScreenState();
}

class _MachineryFeedbackScreenState extends State<MachineryFeedbackScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _feedbackController = TextEditingController();
  String _feedbackCategory = 'Machinery Condition';
  int _feedbackRating = 4;

  final _complaintSubjectController = TextEditingController();
  final _complaintDescController = TextEditingController();
  String _complaintCategory = 'Mechanical Defect / Delay';
  String _complaintPriority = 'High';

  bool _sosTriggered = false;

  final List<Map<String, dynamic>> _complaintsList = [
    {
      'id': 'CMP-MACH-01',
      'subject': 'Hydraulic Oil Leakage on Boom Cylinder',
      'category': 'Mechanical Defect',
      'priority': 'Critical',
      'status': 'Under Investigation',
      'date': 'Today, 10:15 AM',
    },
    {
      'id': 'CMP-MACH-02',
      'subject': 'Delay in Diesel Bowser Refueling at Basin 2',
      'category': 'Fuel Supply Delay',
      'priority': 'High',
      'status': 'Resolved',
      'date': 'Yesterday, 03:40 PM',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 2),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _feedbackController.dispose();
    _complaintSubjectController.dispose();
    _complaintDescController.dispose();
    super.dispose();
  }

  void _submitFeedback() {
    if (_feedbackController.text.trim().isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(MachineryStrings.feedbackSubmittedMsg),
        backgroundColor: AppPalette.success,
      ),
    );
    _feedbackController.clear();
  }

  void _submitComplaint() {
    if (_complaintSubjectController.text.trim().isEmpty ||
        _complaintDescController.text.trim().isEmpty) {
      return;
    }
    setState(() {
      _complaintsList.insert(0, {
        'id': 'CMP-MACH-0${_complaintsList.length + 1}',
        'subject': _complaintSubjectController.text.trim(),
        'category': _complaintCategory,
        'priority': _complaintPriority,
        'status': 'Pending Review',
        'date': 'Just now',
      });
      _complaintSubjectController.clear();
      _complaintDescController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(MachineryStrings.complaintLoggedMsg),
        backgroundColor: AppPalette.success,
      ),
    );
  }

  void _triggerSos() {
    setState(() => _sosTriggered = true);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: AppPalette.danger,
              size: 28,
            ),
            SizedBox(width: 8),
            Text(MachineryStrings.emergencySosSentTitle),
          ],
        ),
        content: const Text(
          MachineryStrings.emergencySosBroadcastedWithYourSiteGpsLo,
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppPalette.danger),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(MachineryStrings.btnAcknowledge),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              MachineryStrings.feedbackComplaintsSos,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              MachineryStrings.mach059060061RedressalEmergency,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: MachineryStrings.tabFeedback),
            Tab(text: MachineryStrings.complaints),
            Tab(text: MachineryStrings.sosAlert),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildFeedbackTab(), _buildComplaintTab(), _buildSosTab()],
      ),
    );
  }

  Widget _buildFeedbackTab() {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 14),
      children: [
        const Text(
          MachineryStrings.machineryFeedbackMach059,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          MachineryStrings.shareYourOperationalExperienceRegardingF,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 14),

        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _feedbackCategory,
          decoration: InputDecoration(
            labelText: MachineryStrings.feedbackCategory,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: const [
            DropdownMenuItem(
              value: 'Machinery Condition',
              child: Text(MachineryStrings.catMachineryCondition),
            ),
            DropdownMenuItem(
              value: 'Operator Performance',
              child: Text(MachineryStrings.catOperatorSkill),
            ),
            DropdownMenuItem(
              value: 'Fuel Efficiency',
              child: Text(MachineryStrings.catFuelRefueling),
            ),
            DropdownMenuItem(
              value: 'Dispatch Punctuality',
              child: Text(MachineryStrings.catDispatchPunctuality),
            ),
            DropdownMenuItem(
              value: 'General Suggestion',
              child: Text(MachineryStrings.catGeneralSuggestion),
            ),
          ],
          onChanged: (val) {
            if (val != null) setState(() => _feedbackCategory = val);
          },
        ),
        const SizedBox(height: 14),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              MachineryStrings.ratingLabel,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            Row(
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _feedbackRating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: Colors.amber,
                    size: 28,
                  ),
                  onPressed: () => setState(() => _feedbackRating = index + 1),
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 12),

        AppTextField(
          controller: _feedbackController,
          labelText: MachineryStrings.yourRemarksFeedback,
          hintText: MachineryStrings.enterYourSuggestionsOrCompliments,
          maxLines: 4,
        ),
        const SizedBox(height: 20),

        AppButton(
          text: MachineryStrings.btnSubmitFeedback,
          icon: Icons.send_rounded,
          onPressed: _submitFeedback,
        ),
      ],
    );
  }

  Widget _buildComplaintTab() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: context.w(4), vertical: 14),
      children: [
        const Text(
          MachineryStrings.machineryGrievanceComplaintBoxMach060,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          MachineryStrings.lodgeFormalComplaintsRegardingMachineBre,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 14),

        AppTextField(
          controller: _complaintSubjectController,
          labelText: MachineryStrings.complaintSubject,
          hintText: MachineryStrings.eGHydraulicLeakUnattendedFor3Hours,
          prefixIcon: Icons.subject_rounded,
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _complaintCategory,
                decoration: InputDecoration(
                  labelText: MachineryStrings.categoryLabel,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Mechanical Defect / Delay',
                    child: Text(
                      MachineryStrings.catMechanicalDefect,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Fuel Supply Delay',
                    child: Text(
                      MachineryStrings.catFuelSupplyDelay,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Operator Issue',
                    child: Text(
                      MachineryStrings.catOperatorConduct,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Safety Non-Compliance',
                    child: Text(
                      MachineryStrings.catSafetyNonCompliance,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _complaintCategory = val);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _complaintPriority,
                decoration: InputDecoration(
                  labelText: MachineryStrings.priority,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Critical',
                    child: Text(
                      MachineryStrings.priorityCritical,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'High',
                    child: Text(
                      MachineryStrings.priorityHigh,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Normal',
                    child: Text(
                      MachineryStrings.priorityNormal,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _complaintPriority = val);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        AppTextField(
          controller: _complaintDescController,
          labelText: MachineryStrings.detailedExplanation,
          hintText: MachineryStrings.describeWhatOccurredImpactedMachinesOrSite,
          maxLines: 3,
        ),
        const SizedBox(height: 14),

        AppButton(
          text: MachineryStrings.lodgeGrievanceTicket,
          icon: Icons.report_problem_rounded,
          onPressed: _submitComplaint,
        ),

        const SizedBox(height: 24),
        const Text(
          MachineryStrings.pastComplaintTickets,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        ..._complaintsList.map((c) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? Colors.white12
                    : Colors.grey.withValues(alpha: 0.15),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      c['id'] as String,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      c['status'] as String,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  c['subject'] as String,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${c['category']} • Priority: ${c['priority']} • ${c['date']}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSosTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Center(
            child: Column(
              children: [
                Text(
                  MachineryStrings.machineryEmergencySosMach061,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  MachineryStrings.pressAndHoldInCaseOfMachineryOverturnFir,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: Colors.grey),
                ),
              ],
            ),
          ),
          const Spacer(),
          Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(100),
              onTap: _triggerSos,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  color: AppPalette.danger,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppPalette.danger.withValues(alpha: 0.45),
                      blurRadius: 30,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.emergency_rounded,
                      size: 64,
                      color: Colors.white,
                    ),
                    SizedBox(height: 6),
                    Text(
                      MachineryStrings.sos,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Spacer(),
          if (_sosTriggered)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppPalette.danger),
              ),
              child: const Text(
                MachineryStrings.activeAlertEmergencyRespondersMachineryS,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppPalette.danger,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
