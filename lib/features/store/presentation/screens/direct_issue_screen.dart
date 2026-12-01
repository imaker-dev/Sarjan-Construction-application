import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class DirectIssueScreen extends StatefulWidget {
  const DirectIssueScreen({super.key});

  @override
  State<DirectIssueScreen> createState() => _DirectIssueScreenState();
}

class _DirectIssueScreenState extends State<DirectIssueScreen> {
  final _repository = StoreRepository();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final issues = _repository.directIssues;

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.directIssueTitleFull),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(StoreStrings.directIssueHandoverVoucherGenerated)),
          );
        },
        icon: const Icon(Icons.flash_on_rounded),
        label: const Text(StoreStrings.btnNewDirectIssue),
      ),
      body: ListView(
        padding: context.pAll(4),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.bolt_rounded, size: 18, color: Colors.blue),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.store031ImmediateGateDirectMaterialIssue,
                    style: TextStyle(
                      color: Colors.blue,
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
          ...issues.map((iss) => Card(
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
                      Text(iss.issueNumber, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppPalette.success.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                        child: const Text(StoreStrings.handedOverLabel, style: TextStyle(color: AppPalette.success, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Issued to: ${iss.receiverName} (${iss.department})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  Text('Material: ${iss.itemName} • Qty: ${iss.quantity} ${iss.unit}', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
                  const Divider(height: 18),
                  Text('Reason: ${iss.purpose}', style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  Text('Date: ${iss.issueDate.toString().split(" ")[0]} • Issued By: ${iss.issuedBy}', style: theme.textTheme.bodySmall?.copyWith(fontSize: 11, color: theme.colorScheme.onSurfaceVariant) ?? TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }
}
