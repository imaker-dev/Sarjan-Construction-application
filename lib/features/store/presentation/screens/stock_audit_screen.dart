import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class StockAuditScreen extends StatelessWidget {
  const StockAuditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audits = StoreRepository().audits;

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.stockAuditsTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(StoreStrings.cycleCountAuditSheetInitiated)),
          );
        },
        icon: const Icon(Icons.add_task_rounded),
        label: const Text(StoreStrings.btnCreateAudit),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade700.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.fact_check_rounded, size: 18, color: Colors.amber.shade900),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store046To050PhysicalStockCountingLedger,
                    style: TextStyle(
                      color: Colors.amber.shade900,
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
          ...audits.map((aud) => Card(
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
                      Text(aud.auditId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppPalette.success.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                        child: Text(aud.status, style: const TextStyle(color: AppPalette.success, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(aud.auditType, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                  Text('Warehouse: ${aud.warehouse} • Auditor: ${aud.leadAuditor}', style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                  const Divider(height: 18),
                  Row(
                    children: [
                      Expanded(child: Text('Counted SKUs: ${aud.totalCounted}', style: const TextStyle(fontSize: 12))),
                      Expanded(child: Text('Discrepancies: ${aud.discrepancyCount}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: aud.discrepancyCount > 0 ? Colors.orange : AppPalette.success))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Opening physical counting sheet (STORE-048) for ${aud.auditId}')),
                        );
                      },
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                      label: const Text(StoreStrings.btnStockCount, style: TextStyle(fontSize: 12)),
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
