import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';

class StoreMastersScreen extends StatelessWidget {
  const StoreMastersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final masters = [
      {'title': 'Warehouse & Location Master (STORE-058)', 'desc': 'Central Store, Silo Shed, Chemical Store, Racks, Shelves & Bins', 'icon': Icons.warehouse_rounded},
      {'title': 'Stock Threshold Configuration (STORE-059)', 'desc': 'Reorder levels, minimum and maximum thresholds per SKU', 'icon': Icons.tune_rounded},
      {'title': 'Asset Condition Master (STORE-060)', 'desc': 'New, Good, Fair, Malfunctioning, Damaged, Scrap states', 'icon': Icons.rule_rounded},
      {'title': 'Store Workflow & Approval Rules (STORE-061)', 'desc': 'Department approval limits, scrap signoffs & receiver rules', 'icon': Icons.schema_outlined},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.storeMasters),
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
                Icon(Icons.settings_suggest_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store058To061WarehousesBinLocationsThres,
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
          ...masters.map((m) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
                child: Icon(m['icon'] as IconData, color: theme.colorScheme.primary),
              ),
              title: Text(
                m['title'] as String,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                m['desc'] as String,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              trailing: const Icon(Icons.edit_note_rounded),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Configuring ${m['title']}')),
                );
              },
            ),
          )),
        ],
      ),
    );
  }
}
