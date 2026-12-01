import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/domain/models/store_models.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class RetainableRegisterScreen extends StatefulWidget {
  const RetainableRegisterScreen({super.key});

  @override
  State<RetainableRegisterScreen> createState() => _RetainableRegisterScreenState();
}

class _RetainableRegisterScreenState extends State<RetainableRegisterScreen> {
  final _repository = StoreRepository();
  String _selectedStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final assets = _repository.assets.where((a) {
      if (_selectedStatus == 'Available') return a.status == AssetStatus.available;
      if (_selectedStatus == 'Assigned') return a.status == AssetStatus.assigned;
      if (_selectedStatus == 'Maintenance') return a.status == AssetStatus.underMaintenance;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.retainableTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: StoreStrings.scanAssetQrStore012,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(StoreStrings.assetScannerActivePointAtPowerToolLadder)),
              );
            },
          ),
        ],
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
                Icon(Icons.handyman_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.retainableSubtitleLong,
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

          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Available', 'Assigned', 'Maintenance'].map((st) {
                final isSelected = _selectedStatus == st;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(st, style: const TextStyle(fontSize: 12)),
                    selected: isSelected,
                    onSelected: (val) => setState(() => _selectedStatus = st),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          ...assets.map((asset) => _buildAssetCard(asset, theme)),
        ],
      ),
    );
  }

  Widget _buildAssetCard(RetainableAsset asset, ThemeData theme) {
    Color statusColor;
    String statusText;
    switch (asset.status) {
      case AssetStatus.available:
        statusColor = AppPalette.success;
        statusText = 'Available for Issue';
        break;
      case AssetStatus.assigned:
        statusColor = Colors.orange;
        statusText = 'In Custody / Assigned';
        break;
      case AssetStatus.underMaintenance:
        statusColor = Colors.purple;
        statusText = 'In Maintenance';
        break;
      case AssetStatus.underInspection:
        statusColor = Colors.blue;
        statusText = 'Under Return Inspection';
        break;
      case AssetStatus.unserviceable:
      case AssetStatus.scrapped:
        statusColor = AppPalette.danger;
        statusText = 'Quarantined / Scrap';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    asset.itemName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontSize: 10.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '${asset.brand} ${asset.model} • SN: ${asset.serialNumber} • ID: ${asset.assetId}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 11.5),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.qr_code_2_rounded, size: 14, color: Colors.blueGrey),
                const SizedBox(width: 4),
                Text('Tag: ${asset.qrCode}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                const Spacer(),
                Icon(Icons.health_and_safety_outlined, size: 14, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text('Condition: ${asset.condition.name}', style: const TextStyle(fontSize: 11.5)),
              ],
            ),

            if (asset.currentHolder != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person_pin_circle_rounded, size: 14, color: Colors.orange),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Assigned to: ${asset.currentHolder} (${asset.department})',
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),

            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (asset.status == AssetStatus.available)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        _showAssignAssetDialog(context, asset);
                      },
                      icon: const Icon(Icons.assignment_ind_rounded, size: 14),
                      label: const Text(StoreStrings.btnAssignAsset, style: TextStyle(fontSize: 11.5)),
                    ),
                  if (asset.status == AssetStatus.assigned)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        _showReturnInspectDialog(context, asset);
                      },
                      icon: const Icon(Icons.assignment_return_rounded, size: 14),
                      label: const Text(StoreStrings.btnReturnInspect, style: TextStyle(fontSize: 11.5)),
                    ),
                  if (asset.status == AssetStatus.underMaintenance)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        _repository.returnAsset(
                          assetId: asset.assetId,
                          condition: AssetCondition.good,
                          newStatus: AssetStatus.available,
                        );
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${asset.itemName} repaired & restored to Available stock!')),
                        );
                      },
                      icon: const Icon(Icons.check_circle_rounded, size: 14),
                      label: const Text(StoreStrings.btnRestoreToAvailable, style: TextStyle(fontSize: 11.5)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAssignAssetDialog(BuildContext context, RetainableAsset asset) {
    final receiverCtrl = TextEditingController(text: StoreStrings.dineshKumar);
    final deptCtrl = TextEditingController(text: StoreStrings.civilShutteringTeam);
    bool chkCable = true;
    bool chkBody = true;
    bool chkAccessories = true;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text('Assign: ${asset.itemName}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(controller: receiverCtrl, decoration: const InputDecoration(labelText: StoreStrings.receiverEmployeeName)),
                const SizedBox(height: 8),
                TextField(controller: deptCtrl, decoration: const InputDecoration(labelText: StoreStrings.departmentTrade)),
                const SizedBox(height: 12),
                const Text(StoreStrings.conditionPreChecklist, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                CheckboxListTile(
                  dense: true,
                  title: const Text(StoreStrings.checkPhysicalUndamaged, style: TextStyle(fontSize: 12)),
                  value: chkBody,
                  onChanged: (v) => setDlgState(() => chkBody = v!),
                ),
                CheckboxListTile(
                  dense: true,
                  title: const Text(StoreStrings.checkCablePowerSocket, style: TextStyle(fontSize: 12)),
                  value: chkCable,
                  onChanged: (v) => setDlgState(() => chkCable = v!),
                ),
                CheckboxListTile(
                  dense: true,
                  title: const Text(StoreStrings.checkChuckBitsAccessories, style: TextStyle(fontSize: 12)),
                  value: chkAccessories,
                  onChanged: (v) => setDlgState(() => chkAccessories = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(StoreStrings.cancel)),
            ElevatedButton(
              onPressed: () {
                _repository.assignAsset(
                  assetId: asset.assetId,
                  receiverName: receiverCtrl.text.trim(),
                  department: deptCtrl.text.trim(),
                  returnDate: DateTime.now().add(const Duration(days: 7)),
                  checklistNotes: ['Body OK', 'Cable OK', 'Accessories checked'],
                );
                Navigator.pop(ctx);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${asset.itemName} assigned to ${receiverCtrl.text}!')),
                );
              },
              child: const Text(StoreStrings.btnConfirmAssignment),
            ),
          ],
        ),
      ),
    );
  }

  void _showReturnInspectDialog(BuildContext context, RetainableAsset asset) {
    AssetCondition returnCondition = AssetCondition.good;
    AssetStatus disposition = AssetStatus.available;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text('Return Inspection (STORE-027): ${asset.itemName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Returned by: ${asset.currentHolder ?? "Worker"}'),
              const SizedBox(height: 12),
              DropdownButtonFormField<AssetCondition>(
                initialValue: returnCondition,
                decoration: const InputDecoration(labelText: StoreStrings.observedReturnCondition),
                items: [
                  AssetCondition.good,
                  AssetCondition.fair,
                  AssetCondition.malfunctioning,
                  AssetCondition.damaged,
                  AssetCondition.unserviceable,
                ].map((c) => DropdownMenuItem(value: c, child: Text(c.name.toUpperCase()))).toList(),
                onChanged: (v) {
                  if (v != null) {
                    setDlgState(() {
                      returnCondition = v;
                      if (v == AssetCondition.good || v == AssetCondition.fair) {
                        disposition = AssetStatus.available;
                      } else if (v == AssetCondition.malfunctioning) {
                        disposition = AssetStatus.underMaintenance;
                      } else {
                        disposition = AssetStatus.unserviceable;
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              Text(
                'STORE-028 Disposition: ${disposition.name.toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blueGrey),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(StoreStrings.cancel)),
            ElevatedButton(
              onPressed: () {
                _repository.returnAsset(
                  assetId: asset.assetId,
                  condition: returnCondition,
                  newStatus: disposition,
                );
                Navigator.pop(ctx);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${asset.itemName} returned! Disposition: ${disposition.name}')),
                );
              },
              child: const Text(StoreStrings.btnSubmitReturnInspection),
            ),
          ],
        ),
      ),
    );
  }
}
