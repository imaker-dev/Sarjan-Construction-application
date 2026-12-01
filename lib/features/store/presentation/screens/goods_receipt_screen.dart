import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class GoodsReceiptScreen extends StatefulWidget {
  const GoodsReceiptScreen({super.key});

  @override
  State<GoodsReceiptScreen> createState() => _GoodsReceiptScreenState();
}

class _GoodsReceiptScreenState extends State<GoodsReceiptScreen> {
  final _repository = StoreRepository();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final receipts = _repository.receipts;

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.goodsReceiptTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(StoreStrings.grnCreationFormOpenedConsignmentDetailsV)),
          );
        },
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text(StoreStrings.btnCreateGrnFab),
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
                Icon(Icons.local_shipping_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store013To016InwardConsignmentsGoodsRece,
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
          ...receipts.map((grn) => Card(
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
                          grn.grnNumber,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: grn.rejectedQuantity > 0 ? Colors.orange.withValues(alpha: 0.12) : AppPalette.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: grn.rejectedQuantity > 0 ? Colors.orange : AppPalette.success),
                        ),
                        child: Text(
                          grn.status,
                          style: TextStyle(
                            color: grn.rejectedQuantity > 0 ? Colors.orange : AppPalette.success,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Supplier: ${grn.supplier} • PO: ${grn.poNumber}', style: const TextStyle(fontSize: 12.5)),
                  Text('Invoice: ${grn.invoiceNumber} • Received: ${grn.receivedDate.toString().split(" ")[0]}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 11.5)),
                  const Divider(height: 18),
                  Row(
                    children: [
                      Expanded(child: Text('Received: ${grn.receivedQuantity} items', style: const TextStyle(fontSize: 12))),
                      Expanded(child: Text('Verified: ${grn.verifiedQuantity}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppPalette.success))),
                      if (grn.rejectedQuantity > 0)
                        Expanded(child: Text('Discrepancy: ${grn.rejectedQuantity}', style: const TextStyle(fontSize: 12, color: AppPalette.danger, fontWeight: FontWeight.bold))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Viewing Inspection Report & Challan for ${grn.grnNumber}')),
                        );
                      },
                      icon: const Icon(Icons.assignment_turned_in_rounded, size: 16),
                      label: const Text(StoreStrings.btnInspectionPhotos, style: TextStyle(fontSize: 12)),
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
