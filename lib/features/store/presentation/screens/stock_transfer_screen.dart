import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class StockTransferScreen extends StatelessWidget {
  const StockTransferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transfers = StoreRepository().transfers;

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.stockTransferTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(StoreStrings.interStoreTransitDispatchVoucherGenerate)),
          );
        },
        icon: const Icon(Icons.swap_horiz_rounded),
        label: const Text(StoreStrings.btnInitiateTransfer),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.indigo.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.indigo.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.swap_horiz_rounded, size: 18, color: Colors.indigo),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store045InterStoreInterSiteStockMovement,
                    style: TextStyle(
                      color: Colors.indigo,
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
          ...transfers.map((trf) => Card(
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
                      Text(trf.transferId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                        child: Text(trf.status, style: const TextStyle(color: Colors.blue, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('${trf.itemName} • ${trf.quantity} ${trf.unit}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.blueGrey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text('${trf.fromLocation}  ➔  ${trf.toLocation}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                  const Divider(height: 18),
                  Text('Dispatched: ${trf.transferDate.toString().split(" ")[0]}', style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5, color: theme.colorScheme.onSurfaceVariant) ?? TextStyle(fontSize: 11.5, color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Received confirmation logged for ${trf.transferId}. Stock added to target warehouse.')),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                      label: const Text(StoreStrings.btnConfirmReceipt, style: TextStyle(fontSize: 12)),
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
