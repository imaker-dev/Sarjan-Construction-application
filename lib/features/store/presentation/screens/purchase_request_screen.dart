import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class PurchaseRequestScreen extends StatefulWidget {
  const PurchaseRequestScreen({super.key});

  @override
  State<PurchaseRequestScreen> createState() => _PurchaseRequestScreenState();
}

class _PurchaseRequestScreenState extends State<PurchaseRequestScreen> {
  final _repository = StoreRepository();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prs = _repository.purchaseRequests;

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.purchaseReplenishmentTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(StoreStrings.newPurchaseRequestDispatchedToCentralPro)),
          );
        },
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text(StoreStrings.btnRaisePr),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.purple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.purple.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.shopping_bag_outlined, size: 18, color: Colors.purple),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store041042PurchaseIndentsProcurementTra,
                    style: TextStyle(
                      color: Colors.purple,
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
          ...prs.map((pr) => Card(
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
                      Text(pr.prNumber, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.purple.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                        child: Text(pr.status, style: const TextStyle(color: Colors.purple, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${pr.itemName} • Qty: ${pr.quantity} ${pr.unit}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  Text('Priority: ${pr.priority} • Required By: ${pr.requiredDate.toString().split(" ")[0]}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
                  const Divider(height: 18),
                  Text('Reason: ${pr.reason}', style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('Requested by: ${pr.requestedBy}', style: theme.textTheme.bodySmall?.copyWith(fontSize: 11, color: theme.colorScheme.onSurfaceVariant) ?? TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }
}
