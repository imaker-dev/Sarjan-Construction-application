import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/size_util.dart';
import 'package:sarjan_construction/core/widgets/common_ui_components.dart';
import 'package:sarjan_construction/features/auth/domain/models/user.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/home/presentation/screens/main_nav_screen.dart';
import 'package:sarjan_construction/features/notifications/presentation/widgets/notification_bell_button.dart';
import 'package:sarjan_construction/features/store/data/repositories/store_repository_impl.dart';
import 'package:sarjan_construction/features/store/domain/models/store_models.dart';
import 'package:sarjan_construction/features/store/presentation/constants/store_strings.dart';
import 'package:sarjan_construction/features/store/presentation/screens/direct_issue_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/goods_receipt_screen.dart';
import 'package:sarjan_construction/features/store/presentation/screens/purchase_request_screen.dart';

class StoreDashboardScreen extends StatefulWidget {
  const StoreDashboardScreen({super.key});

  @override
  State<StoreDashboardScreen> createState() => _StoreDashboardScreenState();
}

class _StoreDashboardScreenState extends State<StoreDashboardScreen> {
  final _repository = StoreRepository();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final inventory = _repository.inventory;
    final requests = _repository.requests;
    final assets = _repository.assets;
    final receipts = _repository.receipts;

    final lowStockCount = inventory.where((i) => i.status == StockStatus.lowStock || i.status == StockStatus.outOfStock).length;
    final pendingRequestsCount = requests.where((r) => r.status == MaterialRequestStatus.pending).length;
    final assignedAssetsCount = assets.where((a) => a.status == AssetStatus.assigned).length;

    AuthUser? currentUser;
    try {
      currentUser = context.watch<AuthBloc>().state.user;
    } catch (_) {
      currentUser = null;
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => MainNavScreen.openUserDrawer(context),
          icon: CircleAvatar(
            radius: 16,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              (currentUser?.name.isNotEmpty ?? false)
                  ? currentUser!.name[0].toUpperCase()
                  : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        title: GestureDetector(
          onTap: () => MainNavScreen.openUserDrawer(context),
          child: const Text(StoreStrings.storeDashboardTitle),
        ),
        centerTitle: false,
        actions: [
          const NotificationBellButton(),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: StoreStrings.scanItemQrTooltip,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(StoreStrings.scannerActiveMsg)),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: ListView(
          padding: context.pAll(4),
          children: [

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primary.withValues(alpha: 0.85),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.warehouse_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                StoreStrings.store006Operations,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          StoreStrings.centralMaterialsAssetStore,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            if (lowStockCount > 0)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppPalette.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppPalette.danger.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppPalette.danger, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$lowStockCount Item(s) Below Reorder Level. Replenish soon.',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: AppPalette.danger,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const PurchaseRequestScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppPalette.danger,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          StoreStrings.replenish,
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.6,
              children: [
                AppMetricCard(
                  title: StoreStrings.totalItemsTracked,
                  value: '${inventory.length} SKUs',
                  icon: Icons.inventory_2_rounded,
                  color: theme.colorScheme.primary,
                  isDark: isDark,
                ),
                AppMetricCard(
                  title: StoreStrings.pendingRequests,
                  value: '$pendingRequestsCount Indents',
                  icon: Icons.inbox_rounded,
                  color: Colors.orange,
                  isDark: isDark,
                ),
                AppMetricCard(
                  title: StoreStrings.retainableInUse,
                  value: '$assignedAssetsCount Assigned',
                  icon: Icons.handyman_rounded,
                  color: Colors.teal,
                  isDark: isDark,
                ),
                AppMetricCard(
                  title: StoreStrings.recentReceipts,
                  value: '${receipts.length} GRNs',
                  icon: Icons.local_shipping_rounded,
                  color: AppPalette.success,
                  isDark: isDark,
                ),
              ],
            ),

            const SizedBox(height: 16),

            const AppSectionHeader(title: StoreStrings.quickStoreOperations),
            const SizedBox(height: 8),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.flash_on_rounded, size: 15, color: Colors.blue),
                    label: const Text(StoreStrings.actionDirectIssue, style: TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const DirectIssueScreen()),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.add_shopping_cart_rounded, size: 15, color: Colors.green),
                    label: const Text(StoreStrings.actionCreateGrn, style: TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const GoodsReceiptScreen()),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.shopping_bag_outlined, size: 15, color: Colors.purple),
                    label: const Text(StoreStrings.actionPurchaseIndent, style: TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const PurchaseRequestScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            AppSectionHeader(
              title: StoreStrings.recentDepartmentRequests,
              badge: '${requests.length} Total',
            ),
            const SizedBox(height: 8),

            ...requests.take(3).map((req) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
              ),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: req.priority == MaterialRequestPriority.urgent
                      ? AppPalette.danger.withValues(alpha: 0.15)
                      : theme.colorScheme.primary.withValues(alpha: 0.15),
                  child: Icon(
                    req.priority == MaterialRequestPriority.urgent ? Icons.priority_high_rounded : Icons.description_rounded,
                    color: req.priority == MaterialRequestPriority.urgent ? AppPalette.danger : theme.colorScheme.primary,
                    size: 18,
                  ),
                ),
                title: Text(
                  '${req.requestNumber} • ${req.department}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  '${req.requestedBy} • ${req.items.length} items requested',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: (req.status == MaterialRequestStatus.pending ? Colors.orange : AppPalette.success).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    req.status == MaterialRequestStatus.pending ? StoreStrings.pending : StoreStrings.reserved,
                    style: TextStyle(
                      color: req.status == MaterialRequestStatus.pending ? Colors.orange : AppPalette.success,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}
