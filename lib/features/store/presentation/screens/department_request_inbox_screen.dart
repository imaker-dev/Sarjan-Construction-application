import 'package:flutter/material.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/domain/models/store_models.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';

class DepartmentRequestInboxScreen extends StatefulWidget {
  const DepartmentRequestInboxScreen({super.key});

  @override
  State<DepartmentRequestInboxScreen> createState() => _DepartmentRequestInboxScreenState();
}

class _DepartmentRequestInboxScreenState extends State<DepartmentRequestInboxScreen> {
  final _repository = StoreRepository();
  String _selectedStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final requests = _repository.requests.where((r) {
      if (_selectedStatus == 'Pending') return r.status == MaterialRequestStatus.pending;
      if (_selectedStatus == 'Reserved') return r.status == MaterialRequestStatus.acceptedReserved;
      if (_selectedStatus == 'Issued') return r.status == MaterialRequestStatus.issued;
      if (_selectedStatus == 'Confirmed') return r.status == MaterialRequestStatus.confirmed;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(StoreStrings.departmentInboxTitle),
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
                Icon(Icons.inbox_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    StoreStrings.departmentInboxSubtitleLong,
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

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Pending', 'Reserved', 'Issued', 'Confirmed'].map((st) {
                final isSelected = _selectedStatus == st;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(st, style: const TextStyle(fontSize: 12)),
                    selected: isSelected,
                    onSelected: (val) => setState(() => _selectedStatus = st),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          ...requests.map((req) => _buildRequestCard(req, theme)),
        ],
      ),
    );
  }

  Widget _buildRequestCard(DepartmentMaterialRequest req, ThemeData theme) {
    Color statusColor;
    String statusText;
    switch (req.status) {
      case MaterialRequestStatus.pending:
        statusColor = Colors.orange;
        statusText = 'Pending Store Review';
        break;
      case MaterialRequestStatus.acceptedReserved:
        statusColor = Colors.blue;
        statusText = 'Accepted & Stock Reserved';
        break;
      case MaterialRequestStatus.issued:
        statusColor = Colors.purple;
        statusText = 'Issued (Pending Receiver Confirm)';
        break;
      case MaterialRequestStatus.confirmed:
        statusColor = AppPalette.success;
        statusText = 'Confirmed & Closed';
        break;
      case MaterialRequestStatus.rejected:
        statusColor = AppPalette.danger;
        statusText = 'Rejected';
        break;
    }

    final isUrgent = req.priority == MaterialRequestPriority.urgent || req.priority == MaterialRequestPriority.emergency;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${req.requestNumber} • ${req.department}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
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
            const SizedBox(height: 3),
            Text(
              'Requested by: ${req.requestedBy} • Site: ${req.site}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 11.5),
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
                  Icon(Icons.inventory_2_outlined, size: 14, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      req.items.map((i) => '${i.itemName} (${i.requestedQuantity} ${i.unit})').join(', '),
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5, fontWeight: FontWeight.w500) ?? const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.timer_outlined, size: 13, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  'Required: ${req.requiredDate.toString().split(" ")[0]}',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11, color: theme.colorScheme.onSurfaceVariant) ?? TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant),
                ),
                const Spacer(),
                if (isUrgent)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(color: AppPalette.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                    child: const Text(StoreStrings.urgent, style: TextStyle(color: AppPalette.danger, fontSize: 9.5, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (req.status == MaterialRequestStatus.pending) ...[
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Request ${req.requestNumber} rejected.')),
                        );
                      },
                      child: const Text(StoreStrings.reject, style: TextStyle(fontSize: 11.5)),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        _repository.acceptAndReserveRequest(req.requestNumber);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Request ${req.requestNumber} accepted! Stock reserved.')),
                        );
                      },
                      icon: const Icon(Icons.check_rounded, size: 14),
                      label: const Text(StoreStrings.reserveStock, style: TextStyle(fontSize: 11.5)),
                    ),
                  ] else if (req.status == MaterialRequestStatus.acceptedReserved) ...[
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        _repository.issueMaterialRequest(req.requestNumber);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Issued voucher created for ${req.requestNumber}.')),
                        );
                      },
                      icon: const Icon(Icons.send_rounded, size: 14),
                      label: const Text(StoreStrings.issueMaterials, style: TextStyle(fontSize: 11.5)),
                    ),
                  ] else if (req.status == MaterialRequestStatus.issued) ...[
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppPalette.success,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        _repository.confirmReceipt(req.requestNumber);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text(StoreStrings.receiverConfirmedMaterialsReceived)),
                        );
                      },
                      icon: const Icon(Icons.verified_rounded, size: 14),
                      label: const Text(StoreStrings.confirmReceipt, style: TextStyle(fontSize: 11.5)),
                    ),
                  ] else ...[
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Viewing closed voucher ${req.issueVoucherNumber ?? req.requestNumber}')),
                        );
                      },
                      icon: const Icon(Icons.receipt_rounded, size: 16),
                      label: const Text(StoreStrings.store055ViewVoucher, style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
