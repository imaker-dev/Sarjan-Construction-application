import 'dart:math';
import 'package:sarjan_construction/features/store/domain/models/store_models.dart';

class StoreRepository {
  static final StoreRepository _instance = StoreRepository._internal();
  factory StoreRepository() => _instance;
  StoreRepository._internal() {
  }

  final List<InventoryItem> _inventory = [];
  final List<DepartmentMaterialRequest> _requests = [];
  final List<RetainableAsset> _assets = [];
  final List<GoodsReceiptItem> _receipts = [];
  final List<DirectIssueRecord> _directIssues = [];
  final List<ClientInventoryItem> _clientInventory = [];
  final List<PurchaseRequisitionItem> _purchaseRequests = [];
  final List<StockTransferRecord> _transfers = [];
  final List<StockAuditRecord> _audits = [];

  List<InventoryItem> get inventory => List.unmodifiable(_inventory);
  List<DepartmentMaterialRequest> get requests => List.unmodifiable(_requests);
  List<RetainableAsset> get assets => List.unmodifiable(_assets);
  List<GoodsReceiptItem> get receipts => List.unmodifiable(_receipts);
  List<DirectIssueRecord> get directIssues => List.unmodifiable(_directIssues);
  List<ClientInventoryItem> get clientInventory => List.unmodifiable(_clientInventory);
  List<PurchaseRequisitionItem> get purchaseRequests => List.unmodifiable(_purchaseRequests);
  List<StockTransferRecord> get transfers => List.unmodifiable(_transfers);
  List<StockAuditRecord> get audits => List.unmodifiable(_audits);

  void addInventoryItem(InventoryItem item) {
    _inventory.insert(0, item);
  }

  void acceptAndReserveRequest(String requestNumber) {
    final idx = _requests.indexWhere((r) => r.requestNumber == requestNumber);
    if (idx != -1) {
      final req = _requests[idx];
      _requests[idx] = req.copyWith(
        status: MaterialRequestStatus.acceptedReserved,
        issueVoucherNumber: 'VCH-2026-00${Random().nextInt(90) + 10}',
      );
    }
  }

  void issueMaterialRequest(String requestNumber) {
    final idx = _requests.indexWhere((r) => r.requestNumber == requestNumber);
    if (idx != -1) {
      final req = _requests[idx];
      _requests[idx] = req.copyWith(
        status: MaterialRequestStatus.issued,
        isReceiverConfirmed: false,
      );
    }
  }

  void confirmReceipt(String requestNumber) {
    final idx = _requests.indexWhere((r) => r.requestNumber == requestNumber);
    if (idx != -1) {
      final req = _requests[idx];
      _requests[idx] = req.copyWith(
        status: MaterialRequestStatus.confirmed,
        isReceiverConfirmed: true,
      );
    }
  }

  void assignAsset({
    required String assetId,
    required String receiverName,
    required String department,
    required DateTime returnDate,
    required List<String> checklistNotes,
  }) {
    final idx = _assets.indexWhere((a) => a.assetId == assetId);
    if (idx != -1) {
      final ast = _assets[idx];
      _assets[idx] = ast.copyWith(
        status: AssetStatus.assigned,
        currentHolder: receiverName,
        department: department,
        assignmentDate: DateTime.now(),
        expectedReturnDate: returnDate,
        conditionChecklistNotes: checklistNotes,
      );
    }
  }

  void returnAsset({
    required String assetId,
    required AssetCondition condition,
    required AssetStatus newStatus,
  }) {
    final idx = _assets.indexWhere((a) => a.assetId == assetId);
    if (idx != -1) {
      final ast = _assets[idx];
      _assets[idx] = ast.copyWith(
        status: newStatus,
        condition: condition,
        currentHolder: null,
        currentHolderEmpId: null,
      );
    }
  }

  void adjustStock(String itemId, double adjustmentQuantity, String reason, String adjustedBy) {
    final idx = _inventory.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      final current = _inventory[idx];
      final newTotal = (current.totalQuantity + adjustmentQuantity).clamp(0.0, 999999.0);
      final newAvail = (current.availableQuantity + adjustmentQuantity).clamp(0.0, 999999.0);
      final newStatus = newAvail <= 0
          ? StockStatus.outOfStock
          : (newAvail <= current.reorderLevel ? StockStatus.lowStock : StockStatus.available);

      _inventory[idx] = current.copyWith(
        totalQuantity: newTotal,
        availableQuantity: newAvail,
        status: newStatus,
      );
    }
  }
}
