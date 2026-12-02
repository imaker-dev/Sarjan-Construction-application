import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/domain/models/store_models.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';
import 'package:sarjan_construction/features/store/presentation/screens/direct_issue_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/purchase_request_screen.dart';

class InventoryItemDetailsScreen extends StatefulWidget {
  final InventoryItem item;

  const InventoryItemDetailsScreen({
    super.key,
    required this.item,
  });

  @override
  State<InventoryItemDetailsScreen> createState() => _InventoryItemDetailsScreenState();
}

class _InventoryItemDetailsScreenState extends State<InventoryItemDetailsScreen> {
  final _repository = StoreRepository();
  late InventoryItem _item;
  String _selectedLedgerFilter = 'All';

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  void _showAdjustStockDialog() {
    final qtyCtrl = TextEditingController(text: StoreStrings.txt10);
    final reasonCtrl = TextEditingController(text: StoreStrings.physicalCycleCountVariance);
    String adjType = 'Increase';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text('Adjust Stock: ${_item.itemName}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: adjType,
                  decoration: const InputDecoration(labelText: StoreStrings.adjustmentType),
                  items: ['Increase', 'Decrease', 'Damaged / Scrap', 'Loss'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setDlgState(() => adjType = v!),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Quantity (${_item.unit})'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(labelText: StoreStrings.mandatoryReasonStore032),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(StoreStrings.cancel)),
            ElevatedButton(
              onPressed: () {
                final qty = double.tryParse(qtyCtrl.text) ?? 0;
                final factor = (adjType == 'Decrease' || adjType == 'Damaged / Scrap' || adjType == 'Loss') ? -qty : qty;
                _repository.adjustStock(_item.id, factor, reasonCtrl.text.trim(), 'Store In-Charge');

                setState(() {
                  _item = _repository.inventory.firstWhere((i) => i.id == _item.id);
                });

                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Stock adjusted by $factor ${_item.unit}. New available: ${_item.availableQuantity}')),
                );
              },
              child: const Text(StoreStrings.btnConfirmAdjustment),
            ),
          ],
        ),
      ),
    );
  }

  void _showQrDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          title: Text('${_item.itemCode} Barcode / QR'),
          content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Icon(Icons.qr_code_2_rounded, size: 140, color: theme.colorScheme.onSurface),
                  const SizedBox(height: 8),
                  Text(_item.itemCode, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold) ?? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(_item.itemName, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant) ?? TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              StoreStrings.attachBarcodeLabelToBinShelfForQuickMobi,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant) ?? TextStyle(fontSize: 11.5, color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(StoreStrings.close)),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(StoreStrings.sentItemBarcodeLabelToSiteBluetoothPrint)),
              );
            },
            icon: const Icon(Icons.print_rounded, size: 16),
            label: const Text(StoreStrings.printLabel),
          ),
        ],
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color statusColor;
    String statusText;
    switch (_item.status) {
      case StockStatus.available:
        statusColor = AppPalette.success;
        statusText = 'In Stock';
        break;
      case StockStatus.lowStock:
        statusColor = Colors.orange;
        statusText = 'Low Stock';
        break;
      case StockStatus.outOfStock:
        statusColor = AppPalette.danger;
        statusText = 'Out of Stock';
        break;
    }

    final stockHealth = _item.totalQuantity > 0 ? (_item.availableQuantity / _item.totalQuantity).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.itemDetailsAndLedger),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_2_rounded),
            tooltip: StoreStrings.viewQrCodeStore012,
            onPressed: _showQrDialog,
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: StoreStrings.adjustStockStore032,
            onPressed: _showAdjustStockDialog,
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
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Icon(Icons.inventory_2_rounded, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store008StockItemMasterRealTimeMaterialL,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.category_rounded, color: theme.colorScheme.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _item.itemName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Code: ${_item.itemCode} • Category: ${_item.category} (${_item.subcategory})',
                            style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildMetaChip(
                      icon: Icons.business_rounded,
                      label: _item.ownership == StockOwnership.client ? 'Client Owned (${_item.clientName ?? "Client"})' : 'Company Stock',
                      color: _item.ownership == StockOwnership.client ? Colors.purple : Colors.blueGrey,
                    ),
                    _buildMetaChip(
                      icon: Icons.layers_outlined,
                      label: _item.itemType == InventoryType.retainable ? StoreStrings.retainableAsset : StoreStrings.consumableMaterial,
                      color: Colors.indigo,
                    ),
                    if (_item.rate > 0)
                      _buildMetaChip(
                        icon: Icons.currency_rupee_rounded,
                        label: '₹${_item.rate.toStringAsFixed(2)} / ${_item.unit}',
                        color: Colors.teal,
                      ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _buildQuantityBox(
                  title: StoreStrings.availableForIssue,
                  value: '${_item.availableQuantity}',
                  unit: _item.unit,
                  color: AppPalette.success,
                  icon: Icons.check_circle_outline_rounded,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuantityBox(
                  title: StoreStrings.reservedForIndents,
                  value: '${_item.reservedQuantity}',
                  unit: _item.unit,
                  color: Colors.orange,
                  icon: Icons.lock_clock_rounded,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildQuantityBox(
                  title: StoreStrings.totalPhysicalStock,
                  value: '${_item.totalQuantity}',
                  unit: _item.unit,
                  color: theme.colorScheme.primary,
                  icon: Icons.inventory_rounded,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildQuantityBox(
                  title: StoreStrings.minimumReorderLevel,
                  value: '${_item.reorderLevel}',
                  unit: _item.unit,
                  color: Colors.redAccent,
                  icon: Icons.warning_amber_rounded,
                  isDark: isDark,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(StoreStrings.availableStockRatio, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    Text(
                      '${(stockHealth * 100).toStringAsFixed(0)}% available',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: stockHealth,
                    minHeight: 6,
                    backgroundColor: Colors.grey.withValues(alpha: 0.2),
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 16, color: Colors.blueGrey),
                    SizedBox(width: 6),
                    Text(
                      StoreStrings.warehouseStorageLocation,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildLocationPill(StoreStrings.centralWarehouse, _item.warehouse),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildLocationPill(StoreStrings.rackShelfLocation, _item.rackLocation),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const DirectIssueScreen()),
                    );
                  },
                  icon: const Icon(Icons.outbox_rounded, size: 16),
                  label: const Text(StoreStrings.directIssue, style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const PurchaseRequestScreen()),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart_checkout_rounded, size: 16),
                  label: const Text(StoreStrings.purchaseIndent, style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                StoreStrings.materialLedger,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  StoreStrings.auditTrail,
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Receipts', 'Issues', 'Adjustments'].map((filter) {
                final isSelected = _selectedLedgerFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(filter, style: const TextStyle(fontSize: 11)),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedLedgerFilter = filter),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          ..._buildLedgerEntries(theme),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMetaChip({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildQuantityBox({
    required String title,
    required String value,
    required String unit,
    required Color color,
    required IconData icon,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ) ?? TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: color, size: 15),
            ],
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              text: value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ) ?? TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              children: [
                TextSpan(
                  text: ' $unit',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.normal,
                    color: theme.colorScheme.onSurfaceVariant,
                  ) ?? TextStyle(fontSize: 11.5, fontWeight: FontWeight.normal, color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationPill(String title, String val) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ) ?? TextStyle(fontSize: 10, color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 2),
          Text(
            val,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ) ?? const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildLedgerEntries(ThemeData theme) {
    final entries = [
      _LedgerEntry(
        voucherId: 'GRN-2026-0089',
        type: 'Receipts',
        description: StoreStrings.vendorDeliveryReceivedUltratech,
        deltaText: '+500 ${_item.unit}',
        isPositive: true,
        date: '2026-11-15 11:30 AM',
        runningBalance: '${_item.totalQuantity} ${_item.unit}',
      ),
      _LedgerEntry(
        voucherId: 'REQ-2026-0041',
        type: 'Issues',
        description: StoreStrings.siteIndentIssueShutteringWorks,
        deltaText: '-50 ${_item.unit}',
        isPositive: false,
        date: '2026-11-16 02:45 PM',
        runningBalance: '${_item.availableQuantity} ${_item.unit}',
      ),
      _LedgerEntry(
        voucherId: 'ADJ-2026-0019',
        type: 'Adjustments',
        description: StoreStrings.physicalAuditReconciliation,
        deltaText: '+10 ${_item.unit}',
        isPositive: true,
        date: '2026-11-17 09:15 AM',
        runningBalance: '${_item.totalQuantity} ${_item.unit}',
      ),
    ];

    final filtered = entries.where((e) {
      if (_selectedLedgerFilter == 'All') return true;
      return e.type == _selectedLedgerFilter;
    }).toList();

    return filtered.map((e) => Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: (e.isPositive ? AppPalette.success : Colors.redAccent).withValues(alpha: 0.12),
              child: Icon(
                e.isPositive ? Icons.south_west_rounded : Icons.north_east_rounded,
                color: e.isPositive ? AppPalette.success : Colors.redAccent,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${e.voucherId} • ${e.description}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${e.date} • Balance: ${e.runningBalance}',
                    style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              e.deltaText,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: e.isPositive ? AppPalette.success : Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    )).toList();
  }
}

class _LedgerEntry {
  final String voucherId;
  final String type;
  final String description;
  final String deltaText;
  final bool isPositive;
  final String date;
  final String runningBalance;

  const _LedgerEntry({
    required this.voucherId,
    required this.type,
    required this.description,
    required this.deltaText,
    required this.isPositive,
    required this.date,
    required this.runningBalance,
  });
}
