import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';
import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/config/app_strings.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';

class StoreDocumentsScreen extends StatelessWidget {
  const StoreDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final docs = [
      {'title': 'Material Issue Voucher #VCH-2026-018', 'type': 'Issue Voucher', 'ref': 'REQ-2026-0038', 'date': '2026-11-16'},
      {'title': 'Goods Receipt Note #GRN-2026-0089', 'type': 'GRN Report', 'ref': 'PO-2026-441', 'date': '2026-11-15'},
      {'title': 'Retainable Asset Handover #AST-DRL-001', 'type': 'Custody Voucher', 'ref': 'Ramesh Verma', 'date': '2026-11-14'},
      {'title': 'Supplier Delivery Challan #INV-UTC-9921', 'type': 'Vendor Invoice', 'ref': 'UltraTech Cement', 'date': '2026-11-15'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.storeDocuments),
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
                Icon(Icons.folder_shared_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store054To056InvoicesDeliveryChallansIss,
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
          ...docs.map((d) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.picture_as_pdf_rounded, color: AppPalette.danger),
              ),
              title: Text(
                d['title']!,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${d['type']} • Ref: ${d['ref']}\nDate: ${d['date']}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.download_rounded),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Downloading official PDF for ${d['title']}')),
                  );
                },
              ),
            ),
          )),
        ],
      ),
    );
  }
}
