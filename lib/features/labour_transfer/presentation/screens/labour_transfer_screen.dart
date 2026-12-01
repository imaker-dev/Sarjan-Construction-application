import 'package:sarjan_construction/features/labour_transfer/presentation/constants/labour_transfer_strings.dart';
import 'package:sarjan_construction/features/safety/presentation/constants/safety_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/app_button.dart';

class LabourTransferScreen extends StatefulWidget {
  const LabourTransferScreen({super.key});

  @override
  State<LabourTransferScreen> createState() => _LabourTransferScreenState();
}

class _LabourTransferScreenState extends State<LabourTransferScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _labourIdCtrl = TextEditingController(text: LabourTransferStrings.lab0982RameshPatel);
  String _destinationSite = 'Commercial Block A';
  String _destDept = 'Reinforcement & Rebar';
  final _reasonCtrl = TextEditingController(text: LabourTransferStrings.urgentSlabCastingScheduleRequirementAtComm);

  final List<Map<String, dynamic>> _transfers = [
    {
      'id': 'TRF-2026-001',
      'labour': 'Ramesh Patel (LAB-0982)',
      'trade': 'Mason',
      'from': 'Sarjan Heights Phase 2',
      'to': 'Commercial Block A',
      'effective': '20-Nov-2026',
      'status': 'Pending PI Review',
      'color': AppPalette.warning,
      'reInduction': true,
    },
    {
      'id': 'TRF-2026-002',
      'labour': 'Mohd. Salim (LAB-1102)',
      'trade': 'Scaffolder',
      'from': 'Commercial Block A',
      'to': 'Sarjan Heights Phase 2',
      'effective': '12-Nov-2026',
      'status': 'Transfer Completed',
      'color': AppPalette.success,
      'reInduction': false,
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
    _labourIdCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.labourTransferTitle),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: LabourTransferStrings.safety052Request),
            Tab(text: LabourTransferStrings.safety053054ReviewComplete),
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
                    Icon(Icons.swap_horiz_rounded, size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        LabourTransferStrings.safety052InterSiteWorkforceTransferReque,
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

              TextFormField(
                controller: _labourIdCtrl,
                decoration: const InputDecoration(labelText: LabourTransferStrings.labourIdName, prefixIcon: Icon(Icons.person_outline_rounded)),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: _destinationSite,
                decoration: const InputDecoration(labelText: LabourTransferStrings.destinationProjectSite, prefixIcon: Icon(Icons.location_on_outlined)),
                items: ['Commercial Block A', 'Sarjan Heights Phase 2', 'Industrial Hub Vadodara'].map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _destinationSite = v);
                },
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: _destDept,
                decoration: const InputDecoration(labelText: LabourTransferStrings.destinationDepartment, prefixIcon: Icon(Icons.business_outlined)),
                items: ['Reinforcement & Rebar', 'Formwork & Shuttering', 'Finishing & Masonry', 'Plant & Equipment'].map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 13)))).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _destDept = v);
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _reasonCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: LabourTransferStrings.transferReasonWorkOrderReference),
              ),

              const SizedBox(height: 20),

              AppButton(
                text: LabourTransferStrings.submitInterSiteTransferRequest,
                icon: Icons.send_rounded,
                onPressed: () {
                  setState(() {
                    _transfers.insert(0, {
                      'id': 'TRF-2026-00${_transfers.length + 1}',
                      'labour': _labourIdCtrl.text.trim(),
                      'trade': 'Mason',
                      'from': 'Sarjan Heights Phase 2',
                      'to': _destinationSite,
                      'effective': DateTime.now().add(const Duration(days: 2)).toString().split(' ')[0],
                      'status': 'Pending PI Review',
                      'color': AppPalette.warning,
                      'reInduction': true,
                    });
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(LabourTransferStrings.labourTransferRequestSubmittedForPiSafet)),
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
                  color: AppPalette.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppPalette.success.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded, size: 18, color: AppPalette.success),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        LabourTransferStrings.safety053054TransferApprovalReInductionV,
                        style: TextStyle(
                          color: AppPalette.success,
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

              ..._transfers.map((trf) => Card(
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
                          Text(trf['id'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (trf['color'] as Color).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: trf['color'] as Color),
                            ),
                            child: Text(
                              trf['status'] as String,
                              style: TextStyle(color: trf['color'] as Color, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(trf['labour'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('Trade: ${trf['trade']} • Effective: ${trf['effective']}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
                      const Divider(height: 20),
                      Row(
                        children: [
                          const Icon(Icons.arrow_forward_rounded, size: 15, color: Colors.blueGrey),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text('${trf['from']}  ➔  ${trf['to']}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (trf['reInduction'] == true) ...[
                        const Row(
                          children: [
                            Icon(Icons.notification_important_rounded, size: 15, color: AppPalette.warning),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                LabourTransferStrings.mandatorySiteReInductionRequiredUponArri,
                                style: TextStyle(fontSize: 11, color: AppPalette.warning, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  trf['status'] = 'Transfer Completed';
                                  trf['color'] = AppPalette.success;
                                  trf['reInduction'] = false;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${trf['labour']} transfer approved and activated at ${trf['to']}!')),
                                );
                              },
                              child: const Text(SafetyStrings.approveAndCompleteTransfer),
                            ),
                          ],
                        ),
                      ],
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
