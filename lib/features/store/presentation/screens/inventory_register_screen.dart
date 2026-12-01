import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/domain/models/store_models.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';
import 'package:sarjan_construction/features/store/presentation/screens/inventory_item_details_screen.dart';

class InventoryRegisterScreen extends StatefulWidget {
  const InventoryRegisterScreen({super.key});

  @override
  State<InventoryRegisterScreen> createState() => _InventoryRegisterScreenState();
}

class _InventoryRegisterScreenState extends State<InventoryRegisterScreen> {
  final _repository = StoreRepository();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedOwnership = 'All';

  final List<String> _categories = [
    'All',
    'Cement',
    'Steel',
    'Safety Equipment',
    'Tools & Machinery',
    'Paint & Finishes',
    'Electrical',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final filtered = _repository.inventory.where((item) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final match = item.itemName.toLowerCase().contains(q) || item.itemCode.toLowerCase().contains(q);
        if (!match) return false;
      }
      if (_selectedCategory != 'All' && item.category != _selectedCategory) {
        return false;
      }
      if (_selectedOwnership == 'Company' && item.ownership != StockOwnership.company) {
        return false;
      }
      if (_selectedOwnership == 'Client' && item.ownership != StockOwnership.client) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.inventoryRegisterTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: StoreStrings.scanItemBarcodeStore012,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(StoreStrings.itemQrBarcodeScannerReady)),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(StoreStrings.btnAddItemFab),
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
                Icon(Icons.inventory_2_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store007CentralConstructionMaterialStock,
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

          TextField(
            decoration: InputDecoration(
              hintText: StoreStrings.searchMaterialByNameOrCodeEGMatCem,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () => setState(() => _searchQuery = ''),
                    )
                  : null,
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),

          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat, style: const TextStyle(fontSize: 12)),
                    selected: isSelected,
                    onSelected: (val) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text(StoreStrings.ownership, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurfaceVariant) ?? TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text(StoreStrings.allOwnerships, style: TextStyle(fontSize: 11)),
                  selected: _selectedOwnership == 'All',
                  onSelected: (val) => setState(() => _selectedOwnership = 'All'),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: const Text(StoreStrings.companyOwned, style: TextStyle(fontSize: 11)),
                  selected: _selectedOwnership == 'Company',
                  onSelected: (val) => setState(() => _selectedOwnership = 'Company'),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: const Text(StoreStrings.clientOwnedStore035, style: TextStyle(fontSize: 11)),
                  selected: _selectedOwnership == 'Client',
                  onSelected: (val) => setState(() => _selectedOwnership = 'Client'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          ...filtered.map((item) => _buildInventoryCard(item, theme, isDark)),
        ],
      ),
    );
  }

  Widget _buildInventoryCard(InventoryItem item, ThemeData theme, bool isDark) {
    Color statusColor;
    String statusText;
    switch (item.status) {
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

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.16)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showItemDetailsDialog(context, item),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.itemCode} • ${item.category} • ${item.ownership == StockOwnership.client ? "Client (${item.clientName})" : "Company"}',
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 11),
                      ),
                    ],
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

            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStockStat(StoreStrings.available, '${item.availableQuantity} ${item.unit}', AppPalette.success),
                  ),
                  Container(width: 1, height: 24, color: theme.colorScheme.outline.withValues(alpha: 0.15)),
                  Expanded(
                    child: _buildStockStat(StoreStrings.reserved, '${item.reservedQuantity} ${item.unit}', Colors.orange),
                  ),
                  Container(width: 1, height: 24, color: theme.colorScheme.outline.withValues(alpha: 0.15)),
                  Expanded(
                    child: _buildStockStat(StoreStrings.total, '${item.totalQuantity} ${item.unit}', Colors.blueGrey),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(Icons.warehouse_outlined, size: 13, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${item.warehouse} (${item.rackLocation})',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11, color: theme.colorScheme.onSurfaceVariant) ?? TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _showItemDetailsDialog(context, item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 13),
                        SizedBox(width: 3),
                        Text(StoreStrings.details, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _showStockAdjustDialog(context, item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.tune_rounded, size: 13, color: theme.colorScheme.primary),
                        const SizedBox(width: 3),
                        Text(
                          StoreStrings.adjust,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildStockStat(String label, String value, Color color) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(fontSize: 11, color: theme.colorScheme.onSurfaceVariant) ?? TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(fontSize: 13, fontWeight: FontWeight.bold, color: color) ?? TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  void _showAddItemDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController(text: 'MAT-NEW-${DateTime.now().millisecondsSinceEpoch % 1000}');
    final unitCtrl = TextEditingController(text: StoreStrings.nos);
    final qtyCtrl = TextEditingController(text: StoreStrings.txt100);
    final reorderCtrl = TextEditingController(text: StoreStrings.txt20);
    String category = 'Hardware & Tools';
    const type = InventoryType.nonRetainable;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: const Text(StoreStrings.addInventoryItemTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: StoreStrings.itemName)),
                const SizedBox(height: 8),
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: StoreStrings.itemCode)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: StoreStrings.itemCategoryLabel),
                  items: ['Hardware & Tools', 'Cement', 'Steel', 'Safety Equipment', 'Electrical'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setDlgState(() => category = v!),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: StoreStrings.initialQty))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: unitCtrl, decoration: const InputDecoration(labelText: StoreStrings.unit))),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(controller: reorderCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: StoreStrings.reorderLevelLabel)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(StoreStrings.cancel)),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.isNotEmpty) {
                  final qty = double.tryParse(qtyCtrl.text) ?? 50;
                  final reorder = double.tryParse(reorderCtrl.text) ?? 10;
                  _repository.addInventoryItem(
                    InventoryItem(
                      id: 'INV-${DateTime.now().millisecondsSinceEpoch}',
                      itemCode: codeCtrl.text.trim(),
                      itemName: nameCtrl.text.trim(),
                      category: category,
                      itemType: type,
                      unit: unitCtrl.text.trim(),
                      totalQuantity: qty,
                      availableQuantity: qty,
                      reservedQuantity: 0,
                      issuedQuantity: 0,
                      reorderLevel: reorder,
                      status: StockStatus.available,
                    ),
                  );
                  Navigator.pop(ctx);
                  setState(() {});
                }
              },
              child: const Text(StoreStrings.btnSaveItem),
            ),
          ],
        ),
      ),
    );
  }

  void _showItemDetailsDialog(BuildContext context, InventoryItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InventoryItemDetailsScreen(item: item),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _showStockAdjustDialog(BuildContext context, InventoryItem item) {
    final qtyCtrl = TextEditingController(text: StoreStrings.txt10);
    final reasonCtrl = TextEditingController(text: StoreStrings.cycleCountPhysicalCountDifference);
    String adjType = 'Increase';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text('Adjust Stock: ${item.itemName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: adjType,
                decoration: const InputDecoration(labelText: StoreStrings.adjustmentType),
                items: ['Increase', 'Decrease', 'Damaged', 'Loss'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setDlgState(() => adjType = v!),
              ),
              const SizedBox(height: 8),
              TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: StoreStrings.quantity)),
              const SizedBox(height: 8),
              TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: StoreStrings.mandatoryReasonStore032)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(StoreStrings.cancel)),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Stock adjusted for ${item.itemCode}: $adjType ${qtyCtrl.text} ${item.unit}')),
                );
                Navigator.pop(ctx);
              },
              child: const Text(StoreStrings.btnConfirmAdjustment),
            ),
          ],
        ),
      ),
    );
  }
}
