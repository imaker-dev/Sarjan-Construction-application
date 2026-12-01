import 'package:sarjan_construction/features/safety/submodules/housekeeping/presentation/constants/housekeeping_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';

class HousekeepingScreen extends StatefulWidget {
  const HousekeepingScreen({super.key});

  @override
  State<HousekeepingScreen> createState() => _HousekeepingScreenState();
}

class _HousekeepingScreenState extends State<HousekeepingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final Map<int, bool> _checklistAnswers = {
    0: true,
    1: true,
    2: false,
    3: true,
    4: true,
  };

  final List<String> _checklistQuestions = [
    'Emergency walkways, stairs & access routes cleared of tripping hazards & debris',
    'Steel rebar cut-pieces, nails & scrap wood disposed in segregated scrap bins',
    'No oil/diesel/chemical leaks or ponding around generators & hydraulic machinery',
    'Raw building materials (blocks, cement, plywood) stacked neatly & stable',
    'Temporary electrical distribution cables hung overhead and protected from water',
  ];

  final List<Map<String, dynamic>> _housekeepingActions = [
    {
      'id': 'HK-ACT-01',
      'location': 'Tower B - Ground Floor Unloading Bay',
      'desc': 'Excess packaging plastics and timber pallets blocking pedestrian walkway.',
      'dept': 'Store & General Civil',
      'owner': 'Mahesh Solanki',
      'target': 'Today, 5:00 PM',
      'status': 'In Progress',
      'color': AppPalette.warning,
    },
    {
      'id': 'HK-ACT-02',
      'location': 'Basement 1 DG Set Area',
      'desc': 'Minor oil drip tray overflow near diesel generator 2.',
      'dept': 'Plant & Machinery',
      'owner': 'Karan Dave',
      'target': 'Completed',
      'status': 'Verified Compliant',
      'color': AppPalette.success,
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.housekeepingTitle),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: HousekeepingStrings.safety050Checklist),
            Tab(text: HousekeepingStrings.safety051Tracking),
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
                    Icon(Icons.cleaning_services_rounded, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        HousekeepingStrings.safety050DailyZoneHousekeepingAssessment,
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

              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(HousekeepingStrings.zoneTowerBFloors10To14, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(HousekeepingStrings.inspectorVikasSharmaSiteSarjanHeightsPha, style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              ...List.generate(_checklistQuestions.length, (idx) {
                final isPass = _checklistAnswers[idx] ?? false;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: SwitchListTile(
                    title: Text(_checklistQuestions[idx], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    subtitle: Text(
                      isPass ? HousekeepingStrings.compliantPass : HousekeepingStrings.deviationDetectedAutoCreatesCapa,
                      style: TextStyle(fontSize: 11, color: isPass ? AppPalette.success : AppPalette.error),
                    ),
                    value: isPass,
                    onChanged: (val) {
                      setState(() => _checklistAnswers[idx] = val);
                    },
                  ),
                );
              }),

              const SizedBox(height: 20),

              AppButton(
                text: HousekeepingStrings.submitHousekeepingInspection,
                icon: Icons.check_circle_outline_rounded,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(HousekeepingStrings.housekeepingChecklistSubmittedNonConform)),
                  );
                },
              ),
            ],
          ),

          ListView(
            padding: context.pAll(4),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppPalette.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppPalette.warning.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.track_changes_rounded, size: 18, color: AppPalette.warning),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        HousekeepingStrings.safety051HousekeepingCorrectiveActionTra,
                        style: TextStyle(
                          color: AppPalette.warning,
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

              ..._housekeepingActions.map((act) => Card(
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
                          Text(act['id'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (act['color'] as Color).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: act['color'] as Color),
                            ),
                            child: Text(
                              act['status'] as String,
                              style: TextStyle(color: act['color'] as Color, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(act['desc'] as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text('Location: ${act['location']}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
                      const Divider(height: 20),
                      Row(
                        children: [
                          const Icon(Icons.person_outline_rounded, size: 15, color: Colors.grey),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text('Owner: ${act['owner']} (${act['dept']})', style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                          ),
                          const SizedBox(width: 8),
                          Text(act['target'] as String, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }
}
