import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class StoreTasksApprovalsScreen extends StatefulWidget {
  const StoreTasksApprovalsScreen({super.key});

  @override
  State<StoreTasksApprovalsScreen> createState() => _StoreTasksApprovalsScreenState();
}

class _StoreTasksApprovalsScreenState extends State<StoreTasksApprovalsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final pendingApprovals = [
      {'title': 'Material Request #REQ-2026-0041', 'dept': 'Safety Department (20 Helmets, 1 Drill)', 'priority': 'Urgent', 'time': '2 hours ago'},
      {'title': 'Direct Issue Request #DIR-0015', 'dept': 'MEP Electrical (100m Armoured Cable)', 'priority': 'Normal', 'time': 'Yesterday'},
      {'title': 'Asset Disposal #AST-WLD-003', 'dept': 'ESAB Welding Machine Scrap Approval', 'priority': 'Review', 'time': '2 days ago'},
    ];

    final myTasks = [
      {'title': 'Receive Cement Consignment (UltraTech 500 Bags)', 'due': 'Today 04:00 PM', 'status': 'Pending Verification', 'color': AppPalette.warning},
      {'title': 'Weekly Physical Stock Count of Fasteners', 'due': 'Tomorrow 11:00 AM', 'status': 'Scheduled', 'color': theme.colorScheme.primary},
      {'title': 'Check Calibration Due on Digital Scales', 'due': 'Friday', 'status': 'Upcoming', 'color': theme.colorScheme.onSurfaceVariant},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.storeTasksAndApprovals),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: StoreStrings.approvalInboxStore064),
            Tab(text: StoreStrings.myStoreTasksStore005),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [

          ListView(
            padding: context.pAll(4),
            children: [
              ...pendingApprovals.map((appr) => Card(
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
                            child: Text(appr['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(color: AppPalette.danger.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                            child: Text(appr['priority']!, style: const TextStyle(color: AppPalette.danger, fontSize: 10.5, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(appr['dept']!, style: const TextStyle(fontSize: 12.5)),
                      Text('Received: ${appr['time']}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 11.5)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Clarification requested for ${appr['title']}')),
                              );
                            },
                            child: const Text(StoreStrings.btnClarify, style: TextStyle(fontSize: 12)),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${appr['title']} approved successfully!')),
                              );
                            },
                            child: const Text(StoreStrings.btnApprove, style: TextStyle(fontSize: 12)),
                          ),
                        ],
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
              ...myTasks.map((tsk) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: (tsk['color'] as Color).withValues(alpha: 0.15),
                    child: Icon(Icons.task_alt_rounded, color: tsk['color'] as Color),
                  ),
                  title: Text(tsk['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                  subtitle: Text('Due: ${tsk['due']}\nStatus: ${tsk['status']}', style: const TextStyle(fontSize: 11.5)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Opening task details for ${tsk['title']}')),
                    );
                  },
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }
}
