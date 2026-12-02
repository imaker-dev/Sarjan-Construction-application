import 'dart:math';
import 'package:sarjan_construction/features/store/domain/models/store_models.dart';

class StoreRepository {
  static final StoreRepository _instance = StoreRepository._internal();
  factory StoreRepository() => _instance;
  StoreRepository._internal() {
    _initSeedData();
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

  void _initSeedData() {
    _inventory.addAll([
      const InventoryItem(
        id: 'INV-001',
        itemCode: 'MAT-CEM-01',
        itemName: 'OPC 53 Grade Cement',
        category: 'Cement',
        itemType: InventoryType.nonRetainable,
        unit: 'Bags',
        totalQuantity: 450,
        availableQuantity: 370,
        reservedQuantity: 80,
        issuedQuantity: 1200,
        reorderLevel: 100,
        warehouse: 'Main Yard Silo Shed',
        rackLocation: 'Zone C - Bay 1',
        status: StockStatus.available,
        rate: 380,
      ),
      const InventoryItem(
        id: 'INV-002',
        itemCode: 'MAT-STL-02',
        itemName: 'TMT Steel Rebar 16mm Fe500D',
        category: 'Steel',
        itemType: InventoryType.nonRetainable,
        unit: 'Tons',
        totalQuantity: 18.5,
        availableQuantity: 14.0,
        reservedQuantity: 4.5,
        issuedQuantity: 45.0,
        reorderLevel: 8.0,
        warehouse: 'Central Rebar Yard',
        rackLocation: 'Yard Block 4',
        status: StockStatus.available,
        rate: 62000,
      ),
      const InventoryItem(
        id: 'INV-003',
        itemCode: 'MAT-PPE-03',
        itemName: 'Safety Helmets (IS 2925 Certified)',
        category: 'Safety Equipment',
        itemType: InventoryType.nonRetainable,
        unit: 'Nos',
        totalQuantity: 35,
        availableQuantity: 15,
        reservedQuantity: 20,
        issuedQuantity: 180,
        reorderLevel: 50,
        warehouse: 'Main Store Room B',
        rackLocation: 'Rack S - Shelf 1',
        status: StockStatus.lowStock,
        rate: 220,
      ),
      const InventoryItem(
        id: 'INV-004',
        itemCode: 'EQP-DRL-04',
        itemName: 'Bosch Rotary Hammer Drill 800W',
        category: 'Tools & Machinery',
        itemType: InventoryType.retainable,
        unit: 'Nos',
        totalQuantity: 12,
        availableQuantity: 4,
        reservedQuantity: 1,
        issuedQuantity: 7,
        maintenanceQuantity: 1,
        reorderLevel: 3,
        warehouse: 'Asset Locker A',
        rackLocation: 'Tool Cabinet 2',
        status: StockStatus.available,
        rate: 8500,
      ),
      const InventoryItem(
        id: 'INV-005',
        itemCode: 'MAT-PNT-05',
        itemName: 'Weatherproof Exterior Primer (20L)',
        category: 'Paint & Finishes',
        itemType: InventoryType.nonRetainable,
        unit: 'Buckets',
        totalQuantity: 0,
        availableQuantity: 0,
        reservedQuantity: 0,
        issuedQuantity: 40,
        reorderLevel: 10,
        warehouse: 'Chemical & Paint Store',
        rackLocation: 'Rack P - Shelf 4',
        status: StockStatus.outOfStock,
        rate: 2400,
      ),
      const InventoryItem(
        id: 'INV-006',
        itemCode: 'CLN-CBL-06',
        itemName: 'Client Supplied 4-Core Armoured Cable',
        category: 'Electrical',
        itemType: InventoryType.nonRetainable,
        ownership: StockOwnership.client,
        unit: 'Meters',
        totalQuantity: 650,
        availableQuantity: 500,
        reservedQuantity: 150,
        issuedQuantity: 350,
        reorderLevel: 100,
        warehouse: 'Client Bonded Enclosure',
        rackLocation: 'Cable Drum Bay 2',
        status: StockStatus.available,
        clientName: 'Metro Rail Corp',
      ),
    ]);

    _requests.addAll([
      DepartmentMaterialRequest(
        requestNumber: 'REQ-2026-0041',
        department: 'Safety Department',
        requestedBy: 'Vikas Sharma (Safety Lead)',
        employeeId: 'EMP-SAF-102',
        project: 'Sarjan Heights Phase 2',
        site: 'Tower B - Floor 12',
        requestDate: DateTime.now().subtract(const Duration(hours: 4)),
        requiredDate: DateTime.now().add(const Duration(hours: 2)),
        priority: MaterialRequestPriority.urgent,
        status: MaterialRequestStatus.pending,
        purpose: 'Fall protection replacement for external shuttering gang.',
        items: const [
          RequestedItemLine(
            itemCode: 'MAT-PPE-03',
            itemName: 'Safety Helmets (IS 2925 Certified)',
            requestedQuantity: 20,
            approvedQuantity: 20,
            unit: 'Nos',
          ),
          RequestedItemLine(
            itemCode: 'EQP-DRL-04',
            itemName: 'Bosch Rotary Hammer Drill 800W',
            requestedQuantity: 1,
            approvedQuantity: 1,
            unit: 'Nos',
          ),
        ],
      ),
      DepartmentMaterialRequest(
        requestNumber: 'REQ-2026-0038',
        department: 'Site Engineering',
        requestedBy: 'Rajesh Patel (Civil Engineer)',
        employeeId: 'EMP-CIV-044',
        project: 'Sarjan Heights Phase 2',
        site: 'Raft Foundation Grid 3',
        requestDate: DateTime.now().subtract(const Duration(days: 1)),
        requiredDate: DateTime.now(),
        priority: MaterialRequestPriority.high,
        status: MaterialRequestStatus.acceptedReserved,
        purpose: 'Columns concrete pour shuttering support.',
        items: const [
          RequestedItemLine(
            itemCode: 'MAT-CEM-01',
            itemName: 'OPC 53 Grade Cement',
            requestedQuantity: 80,
            approvedQuantity: 80,
            issuedQuantity: 0,
            unit: 'Bags',
          ),
        ],
        issueVoucherNumber: 'VCH-2026-018',
      ),
    ]);

    _assets.addAll([
      const RetainableAsset(
        assetId: 'AST-DRL-001',
        itemName: 'Bosch Rotary Hammer Drill 800W',
        itemCode: 'EQP-DRL-04',
        qrCode: 'QR-AST-001',
        category: 'Power Tools',
        brand: 'Bosch',
        model: 'GBH 2-26 DFR',
        serialNumber: 'SN-BSH-882190',
        condition: AssetCondition.good,
        status: AssetStatus.assigned,
        currentHolder: 'Ramesh Verma (Technician)',
        currentHolderEmpId: 'EMP-CIV-108',
        department: 'Civil Engineering',
        assignmentDate: null,
      ),
      const RetainableAsset(
        assetId: 'AST-LDR-002',
        itemName: 'Fiberglass Heavy Duty A-Frame Ladder 12ft',
        itemCode: 'EQP-LDR-02',
        qrCode: 'QR-AST-002',
        category: 'Access Equipment',
        brand: 'Youngman',
        model: 'PRO-12-FG',
        serialNumber: 'SN-YNG-2024-91',
        condition: AssetCondition.good,
        status: AssetStatus.available,
      ),
      const RetainableAsset(
        assetId: 'AST-WLD-003',
        itemName: 'Inverter Welding Machine 400A',
        itemCode: 'EQP-WLD-01',
        qrCode: 'QR-AST-003',
        category: 'Welding & Hot Work',
        brand: 'ESAB',
        model: 'Arc 400i',
        serialNumber: 'SN-ESB-40912',
        condition: AssetCondition.malfunctioning,
        status: AssetStatus.underMaintenance,
      ),
    ]);

    _receipts.addAll([
      GoodsReceiptItem(
        grnNumber: 'GRN-2026-0089',
        poNumber: 'PO-2026-441',
        supplier: 'UltraTech Cement Ltd',
        invoiceNumber: 'INV-UTC-9921',
        receivedDate: DateTime.now().subtract(const Duration(days: 1)),
        itemCount: 1,
        receivedQuantity: 500,
        verifiedQuantity: 500,
        status: 'Verified & Stocked',
        receivedBy: 'Harish Mehta (Store Incharge)',
      ),
      GoodsReceiptItem(
        grnNumber: 'GRN-2026-0090',
        poNumber: 'PO-2026-448',
        supplier: 'Tata Steel Tubes & Rebars',
        invoiceNumber: 'INV-TAT-1102',
        receivedDate: DateTime.now(),
        itemCount: 2,
        receivedQuantity: 25,
        verifiedQuantity: 22,
        rejectedQuantity: 3,
        status: 'Inspection Discrepancy',
        receivedBy: 'Harish Mehta (Store Incharge)',
      ),
    ]);

    _directIssues.addAll([
      DirectIssueRecord(
        issueNumber: 'DIR-2026-0012',
        receiverName: 'Suresh Kumar',
        department: 'MEP Electrical',
        itemCode: 'MAT-PPE-03',
        itemName: 'Safety Helmets',
        quantity: 5,
        unit: 'Nos',
        issueDate: DateTime.now().subtract(const Duration(days: 2)),
        purpose: 'Direct site gate issue for replacement of broken helmets',
        issuedBy: 'Store Staff',
      ),
    ]);

    _clientInventory.addAll([
      const ClientInventoryItem(
        itemCode: 'CLN-CBL-06',
        itemName: '4-Core Armoured Cable',
        clientName: 'Metro Rail Corp',
        category: 'Electrical',
        totalReceived: 1000,
        availableQuantity: 500,
        issuedQuantity: 500,
        unit: 'Meters',
        challanReference: 'MRC-DC-2026-08',
      ),
    ]);

    _purchaseRequests.addAll([
      PurchaseRequisitionItem(
        prNumber: 'PR-2026-0031',
        itemName: 'Weatherproof Exterior Primer (20L)',
        quantity: 50,
        unit: 'Buckets',
        priority: 'High',
        status: 'Under Review by Purchase',
        requiredDate: DateTime.now().add(const Duration(days: 3)),
        requestedBy: 'Harish Mehta',
        reason: 'Current stock is zero, exterior painting scheduled next week',
      ),
    ]);

    _transfers.addAll([
      StockTransferRecord(
        transferId: 'TRF-2026-004',
        fromLocation: 'Sarjan Heights Central Store',
        toLocation: 'Commercial Tower A Sub-Store',
        itemName: 'OPC 53 Grade Cement',
        quantity: 50,
        unit: 'Bags',
        status: 'In Transit',
        transferDate: DateTime.now(),
      ),
    ]);

    _audits.addAll([
      StockAuditRecord(
        auditId: 'AUD-STR-2026-01',
        auditType: 'Monthly Cycle Count (Critical Materials)',
        warehouse: 'Main Central Store',
        auditDate: DateTime.now().subtract(const Duration(days: 5)),
        leadAuditor: 'Vikas Sharma & Harish Mehta',
        totalCounted: 45,
        discrepancyCount: 2,
        status: 'Completed & Reconciled',
      ),
    ]);
  }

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
