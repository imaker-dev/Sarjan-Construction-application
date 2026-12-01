import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class ClientInventoryScreen extends StatefulWidget {
  const ClientInventoryScreen({super.key});

  @override
  State<ClientInventoryScreen> createState() => _ClientInventoryScreenState();
}

class _ClientInventoryScreenState extends State<ClientInventoryScreen> {
  final _repository = StoreRepository();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clientItems = _repository.clientInventory;

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.clientInventoryTitle),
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
                Icon(Icons.domain_verification_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store034To038SeparateClientStockLedgerRe,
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
          const SizedBox(height: 14),
          ...clientItems.map((cli) => Card(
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
                        child: Text(
                          cli.itemName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                        child: Text(cli.clientName, style: const TextStyle(color: Colors.teal, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Code: ${cli.itemCode} • Category: ${cli.category}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
                  Text('Inward DC Ref: ${cli.challanReference}', style: const TextStyle(fontSize: 11.5, color: Colors.blueGrey)),
                  const Divider(height: 18),
                  Row(
                    children: [
                      Expanded(child: Text('Received: ${cli.totalReceived} ${cli.unit}', style: const TextStyle(fontSize: 12))),
                      Expanded(child: Text('Available: ${cli.availableQuantity} ${cli.unit}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppPalette.success))),
                      Expanded(child: Text('Issued: ${cli.issuedQuantity} ${cli.unit}', style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.bold))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Client reconciliation generated for ${cli.itemName} (STORE-038)')),
                        );
                      },
                      icon: const Icon(Icons.handshake_rounded, size: 16),
                      label: const Text(StoreStrings.btnReconciliationReport, style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }
}
