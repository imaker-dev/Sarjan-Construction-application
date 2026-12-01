import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';

class StoreReportsScreen extends StatelessWidget {
  const StoreReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final reports = [
      {'title': 'Current Stock & Valuation Ledger', 'desc': 'On-hand, available, reserved, and damaged balances', 'icon': Icons.inventory_2_outlined},
      {'title': 'Material Consumption by Department', 'desc': 'Safety, Civil, MEP, Planning weekly consumption', 'icon': Icons.pie_chart_outline_rounded},
      {'title': 'Retainable Asset Custody & Overdue Returns', 'desc': 'Power tools, ladders, welding equipment in field', 'icon': Icons.handyman_outlined},
      {'title': 'Client Stock Reconciliation Report', 'desc': 'Client-supplied items vs consumption audits', 'icon': Icons.domain_verification_rounded},
      {'title': 'Physical Stock Audit Variance Analysis', 'desc': 'Discrepancy reports and authorized adjustments', 'icon': Icons.fact_check_outlined},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.storeReports),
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
                Icon(Icons.bar_chart_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store057SiteMaterialConsumptionCustodySt,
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
          ...reports.map((r) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
                child: Icon(r['icon'] as IconData, color: theme.colorScheme.primary),
              ),
              title: Text(
                r['title'] as String,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                r['desc'] as String,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Generating ${r['title']} in PDF/Excel format...')),
                );
              },
            ),
          )),
        ],
      ),
    );
  }
}
