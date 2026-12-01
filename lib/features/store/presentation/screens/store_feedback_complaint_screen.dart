import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class StoreFeedbackComplaintScreen extends StatefulWidget {
  const StoreFeedbackComplaintScreen({super.key});

  @override
  State<StoreFeedbackComplaintScreen> createState() => _StoreFeedbackComplaintScreenState();
}

class _StoreFeedbackComplaintScreenState extends State<StoreFeedbackComplaintScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _feedbackDescCtrl = TextEditingController();
  String _feedbackCategory = 'Material Quality';
  int _rating = 4;

  final _complaintSubjectCtrl = TextEditingController();
  final _complaintDescCtrl = TextEditingController();
  String _complaintCategory = 'Delivery Delay';
  String _complaintPriority = 'High';

  final List<Map<String, dynamic>> _recentFeedbacks = [
    {
      'category': 'Service & Turnaround',
      'desc': 'Cement bag unloading was completed within 30 minutes. Excellent yard coordination.',
      'rating': 5,
      'date': 'Yesterday',
      'by': 'Rajesh Sharma (Civil Foreman)',
    },
    {
      'category': 'Material Quality',
      'desc': 'Recent binding wire roll packaging was damp upon opening.',
      'rating': 3,
      'date': '3 days ago',
      'by': 'Devendra Patel (Rebar Supervisor)',
    },
  ];

  final List<Map<String, dynamic>> _recentComplaints = [
    {
      'ticketId': 'CMP-STR-001',
      'subject': 'Wrong diameter anchor bolts dispatched',
      'category': 'Dispatch Discrepancy',
      'priority': 'High',
      'status': 'Resolved',
      'color': AppPalette.success,
      'date': '15-Nov-2026',
      'remarks': 'Replaced with 16mm bolts within 1 hour.',
    },
    {
      'ticketId': 'CMP-STR-002',
      'subject': 'Delay in issuance of grinding machine safety guard',
      'category': 'Tool Room Delay',
      'priority': 'Medium',
      'status': 'Under Review',
      'color': AppPalette.warning,
      'date': '16-Nov-2026',
      'remarks': 'Tool room incharge investigating stock replenishment.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _feedbackDescCtrl.dispose();
    _complaintSubjectCtrl.dispose();
    _complaintDescCtrl.dispose();
    super.dispose();
  }

  void _submitFeedback() {
    if (_feedbackDescCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(StoreStrings.pleaseEnterFeedbackDescription)),
      );
      return;
    }
    setState(() {
      _recentFeedbacks.insert(0, {
        'category': _feedbackCategory,
        'desc': _feedbackDescCtrl.text.trim(),
        'rating': _rating,
        'date': 'Just now',
        'by': 'You (Store Staff)',
      });
      _feedbackDescCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(StoreStrings.store051FeedbackSubmittedSuccessfully),
        backgroundColor: AppPalette.success,
      ),
    );
  }

  void _submitComplaint() {
    if (_complaintSubjectCtrl.text.trim().isEmpty || _complaintDescCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(StoreStrings.pleaseFillInSubjectAndDescription)),
      );
      return;
    }
    setState(() {
      _recentComplaints.insert(0, {
        'ticketId': 'CMP-STR-00${_recentComplaints.length + 1}',
        'subject': _complaintSubjectCtrl.text.trim(),
        'category': _complaintCategory,
        'priority': _complaintPriority,
        'status': 'Open / Logged',
        'color': AppPalette.danger,
        'date': 'Today',
        'remarks': 'Escalated to Store Incharge for action.',
      });
      _complaintSubjectCtrl.clear();
      _complaintDescCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(StoreStrings.store052ComplaintTicketRegisteredAndEsca),
        backgroundColor: AppPalette.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.feedbackAndGrievances),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: StoreStrings.feedbackStore051),
            Tab(text: StoreStrings.complaintStore052),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [

          ListView(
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
                    Icon(Icons.rate_review_rounded, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        StoreStrings.store051StoreDepartmentOperationsMateria,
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
              const SizedBox(height: 14),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        StoreStrings.submitStoreOperationalFeedback,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _feedbackCategory,
                        decoration: const InputDecoration(labelText: StoreStrings.feedbackCategory),
                        items: ['Material Quality', 'Turnaround Time', 'Tool Condition', 'Yard Organization', 'Service & Staff']
                            .map((c) => DropdownMenuItem(value: c, child: Text(c, style: theme.textTheme.bodyMedium)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _feedbackCategory = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(StoreStrings.rating, style: theme.textTheme.bodyMedium),
                          const SizedBox(width: 8),
                          ...List.generate(5, (index) {
                            return IconButton(
                              icon: Icon(
                                index < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: Colors.amber,
                                size: 28,
                              ),
                              onPressed: () => setState(() => _rating = index + 1),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _feedbackDescCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: StoreStrings.feedbackObservationsRemarks,
                          hintText: StoreStrings.shareConstructiveFeedbackOnStoreHandlingPa,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        text: StoreStrings.submitFeedbackStore051,
                        icon: Icons.send_rounded,
                        onPressed: _submitFeedback,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                StoreStrings.recentStoreFeedbackLog,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._recentFeedbacks.map((fb) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            fb['category'] as String,
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Row(
                            children: List.generate(
                              fb['rating'] as int,
                              (_) => const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(fb['desc'] as String, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 6),
                      Text(
                        'By: ${fb['by']} • ${fb['date']}',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              )),
            ],
          ),

          ListView(
            padding: context.pAll(4),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppPalette.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppPalette.danger.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.report_problem_rounded, size: 18, color: AppPalette.danger),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        StoreStrings.store052StoreGrievanceDiscrepancyEscalat,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppPalette.danger,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        StoreStrings.registerStoreComplaintGrievance,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _complaintCategory,
                              decoration: const InputDecoration(labelText: StoreStrings.itemCategoryLabel),
                              items: ['Delivery Delay', 'Dispatch Discrepancy', 'Damaged Packaging', 'Tool Room Delay', 'Incorrect Specs']
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c, style: theme.textTheme.bodySmall)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _complaintCategory = v);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _complaintPriority,
                              decoration: const InputDecoration(labelText: StoreStrings.priority),
                              items: ['Normal', 'Medium', 'High', 'Urgent']
                                  .map((p) => DropdownMenuItem(value: p, child: Text(p, style: theme.textTheme.bodyMedium)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _complaintPriority = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _complaintSubjectCtrl,
                        decoration: const InputDecoration(
                          labelText: StoreStrings.subject,
                          hintText: StoreStrings.eGBrokenWeldingCableClampDelivered,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _complaintDescCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: StoreStrings.detailedGrievanceDescription,
                          hintText: StoreStrings.describeTheIssueWorkLocationSupervisorName,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        text: StoreStrings.registerComplaintStore052,
                        icon: Icons.campaign_rounded,
                        onPressed: _submitComplaint,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                StoreStrings.trackedStoreComplaintsEscalations,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._recentComplaints.map((cmp) {
                final color = cmp['color'] as Color;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              cmp['ticketId'] as String,
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                cmp['status'] as String,
                                style: theme.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cmp['subject'] as String,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Category: ${cmp['category']} • Priority: ${cmp['priority']}',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Resolution Notes: ${cmp['remarks']}',
                          style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}
