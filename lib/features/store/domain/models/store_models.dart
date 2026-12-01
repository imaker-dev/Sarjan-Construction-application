enum InventoryType { retainable, nonRetainable }

enum StockOwnership { company, client }

enum StockStatus { available, lowStock, outOfStock }

class InventoryItem {
  final String id;
  final String itemCode;
  final String itemName;
  final String category;
  final String subcategory;
  final InventoryType itemType;
  final StockOwnership ownership;
  final String unit;
  final double totalQuantity;
  final double availableQuantity;
  final double reservedQuantity;
  final double issuedQuantity;
  final double damagedQuantity;
  final double maintenanceQuantity;
  final double reorderLevel;
  final String warehouse;
  final String rackLocation;
  final StockStatus status;
  final double rate;
  final String? clientName;

  const InventoryItem({
    required this.id,
    required this.itemCode,
    required this.itemName,
    required this.category,
    this.subcategory = 'General',
    required this.itemType,
    this.ownership = StockOwnership.company,
    required this.unit,
    required this.totalQuantity,
    required this.availableQuantity,
    required this.reservedQuantity,
    required this.issuedQuantity,
    this.damagedQuantity = 0,
    this.maintenanceQuantity = 0,
    required this.reorderLevel,
    this.warehouse = 'Main Site Central Store',
    this.rackLocation = 'Rack A - Shelf 2',
    required this.status,
    this.rate = 0.0,
    this.clientName,
  });

  InventoryItem copyWith({
    String? id,
    String? itemCode,
    String? itemName,
    String? category,
    String? subcategory,
    InventoryType? itemType,
    StockOwnership? ownership,
    String? unit,
    double? totalQuantity,
    double? availableQuantity,
    double? reservedQuantity,
    double? issuedQuantity,
    double? damagedQuantity,
    double? maintenanceQuantity,
    double? reorderLevel,
    String? warehouse,
    String? rackLocation,
    StockStatus? status,
    double? rate,
    String? clientName,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      itemType: itemType ?? this.itemType,
      ownership: ownership ?? this.ownership,
      unit: unit ?? this.unit,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      reservedQuantity: reservedQuantity ?? this.reservedQuantity,
      issuedQuantity: issuedQuantity ?? this.issuedQuantity,
      damagedQuantity: damagedQuantity ?? this.damagedQuantity,
      maintenanceQuantity: maintenanceQuantity ?? this.maintenanceQuantity,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      warehouse: warehouse ?? this.warehouse,
      rackLocation: rackLocation ?? this.rackLocation,
      status: status ?? this.status,
      rate: rate ?? this.rate,
      clientName: clientName ?? this.clientName,
    );
  }
}

enum MaterialRequestPriority { normal, high, urgent, emergency }

enum MaterialRequestStatus { pending, acceptedReserved, issued, rejected, confirmed }

class RequestedItemLine {
  final String itemCode;
  final String itemName;
  final double requestedQuantity;
  final double approvedQuantity;
  final double issuedQuantity;
  final String unit;
  final String? remarks;

  const RequestedItemLine({
    required this.itemCode,
    required this.itemName,
    required this.requestedQuantity,
    this.approvedQuantity = 0,
    this.issuedQuantity = 0,
    required this.unit,
    this.remarks,
  });

  RequestedItemLine copyWith({
    String? itemCode,
    String? itemName,
    double? requestedQuantity,
    double? approvedQuantity,
    double? issuedQuantity,
    String? unit,
    String? remarks,
  }) {
    return RequestedItemLine(
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      requestedQuantity: requestedQuantity ?? this.requestedQuantity,
      approvedQuantity: approvedQuantity ?? this.approvedQuantity,
      issuedQuantity: issuedQuantity ?? this.issuedQuantity,
      unit: unit ?? this.unit,
      remarks: remarks ?? this.remarks,
    );
  }
}

class DepartmentMaterialRequest {
  final String requestNumber;
  final String department;
  final String requestedBy;
  final String employeeId;
  final String project;
  final String site;
  final DateTime requestDate;
  final DateTime requiredDate;
  final MaterialRequestPriority priority;
  final MaterialRequestStatus status;
  final String purpose;
  final List<RequestedItemLine> items;
  final String? issueVoucherNumber;
  final String? receiverSignature;
  final bool isReceiverConfirmed;

  const DepartmentMaterialRequest({
    required this.requestNumber,
    required this.department,
    required this.requestedBy,
    required this.employeeId,
    required this.project,
    required this.site,
    required this.requestDate,
    required this.requiredDate,
    required this.priority,
    required this.status,
    required this.purpose,
    required this.items,
    this.issueVoucherNumber,
    this.receiverSignature,
    this.isReceiverConfirmed = false,
  });

  DepartmentMaterialRequest copyWith({
    String? requestNumber,
    String? department,
    String? requestedBy,
    String? employeeId,
    String? project,
    String? site,
    DateTime? requestDate,
    DateTime? requiredDate,
    MaterialRequestPriority? priority,
    MaterialRequestStatus? status,
    String? purpose,
    List<RequestedItemLine>? items,
    String? issueVoucherNumber,
    String? receiverSignature,
    bool? isReceiverConfirmed,
  }) {
    return DepartmentMaterialRequest(
      requestNumber: requestNumber ?? this.requestNumber,
      department: department ?? this.department,
      requestedBy: requestedBy ?? this.requestedBy,
      employeeId: employeeId ?? this.employeeId,
      project: project ?? this.project,
      site: site ?? this.site,
      requestDate: requestDate ?? this.requestDate,
      requiredDate: requiredDate ?? this.requiredDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      purpose: purpose ?? this.purpose,
      items: items ?? this.items,
      issueVoucherNumber: issueVoucherNumber ?? this.issueVoucherNumber,
      receiverSignature: receiverSignature ?? this.receiverSignature,
      isReceiverConfirmed: isReceiverConfirmed ?? this.isReceiverConfirmed,
    );
  }
}

enum AssetCondition { brandNew, good, fair, damaged, malfunctioning, unserviceable, scrap }

enum AssetStatus { available, assigned, underInspection, underMaintenance, unserviceable, scrapped }

class RetainableAsset {
  final String assetId;
  final String itemName;
  final String itemCode;
  final String qrCode;
  final String category;
  final String brand;
  final String model;
  final String serialNumber;
  final StockOwnership ownership;
  final AssetCondition condition;
  final AssetStatus status;
  final String? currentHolder;
  final String? currentHolderEmpId;
  final String? department;
  final String site;
  final DateTime? assignmentDate;
  final DateTime? expectedReturnDate;
  final List<String> conditionChecklistNotes;

  const RetainableAsset({
    required this.assetId,
    required this.itemName,
    required this.itemCode,
    required this.qrCode,
    required this.category,
    required this.brand,
    required this.model,
    required this.serialNumber,
    this.ownership = StockOwnership.company,
    required this.condition,
    required this.status,
    this.currentHolder,
    this.currentHolderEmpId,
    this.department,
    this.site = 'Sarjan Heights Phase 2',
    this.assignmentDate,
    this.expectedReturnDate,
    this.conditionChecklistNotes = const [],
  });

  RetainableAsset copyWith({
    String? assetId,
    String? itemName,
    String? itemCode,
    String? qrCode,
    String? category,
    String? brand,
    String? model,
    String? serialNumber,
    StockOwnership? ownership,
    AssetCondition? condition,
    AssetStatus? status,
    String? currentHolder,
    String? currentHolderEmpId,
    String? department,
    String? site,
    DateTime? assignmentDate,
    DateTime? expectedReturnDate,
    List<String>? conditionChecklistNotes,
  }) {
    return RetainableAsset(
      assetId: assetId ?? this.assetId,
      itemName: itemName ?? this.itemName,
      itemCode: itemCode ?? this.itemCode,
      qrCode: qrCode ?? this.qrCode,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      ownership: ownership ?? this.ownership,
      condition: condition ?? this.condition,
      status: status ?? this.status,
      currentHolder: currentHolder ?? this.currentHolder,
      currentHolderEmpId: currentHolderEmpId ?? this.currentHolderEmpId,
      department: department ?? this.department,
      site: site ?? this.site,
      assignmentDate: assignmentDate ?? this.assignmentDate,
      expectedReturnDate: expectedReturnDate ?? this.expectedReturnDate,
      conditionChecklistNotes: conditionChecklistNotes ?? this.conditionChecklistNotes,
    );
  }
}

class GoodsReceiptItem {
  final String grnNumber;
  final String poNumber;
  final String supplier;
  final String invoiceNumber;
  final DateTime receivedDate;
  final int itemCount;
  final double receivedQuantity;
  final double verifiedQuantity;
  final double rejectedQuantity;
  final String status;
  final String receivedBy;
  final String warehouse;

  const GoodsReceiptItem({
    required this.grnNumber,
    required this.poNumber,
    required this.supplier,
    required this.invoiceNumber,
    required this.receivedDate,
    required this.itemCount,
    required this.receivedQuantity,
    required this.verifiedQuantity,
    this.rejectedQuantity = 0,
    required this.status,
    required this.receivedBy,
    this.warehouse = 'Central Site Store',
  });
}

class DirectIssueRecord {
  final String issueNumber;
  final String receiverName;
  final String department;
  final String itemCode;
  final String itemName;
  final double quantity;
  final String unit;
  final DateTime issueDate;
  final String purpose;
  final String issuedBy;

  const DirectIssueRecord({
    required this.issueNumber,
    required this.receiverName,
    required this.department,
    required this.itemCode,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.issueDate,
    required this.purpose,
    required this.issuedBy,
  });
}

class ClientInventoryItem {
  final String itemCode;
  final String itemName;
  final String clientName;
  final String category;
  final double totalReceived;
  final double availableQuantity;
  final double issuedQuantity;
  final String unit;
  final String challanReference;

  const ClientInventoryItem({
    required this.itemCode,
    required this.itemName,
    required this.clientName,
    required this.category,
    required this.totalReceived,
    required this.availableQuantity,
    required this.issuedQuantity,
    required this.unit,
    required this.challanReference,
  });
}

class PurchaseRequisitionItem {
  final String prNumber;
  final String itemName;
  final double quantity;
  final String unit;
  final String priority;
  final String status;
  final DateTime requiredDate;
  final String requestedBy;
  final String reason;

  const PurchaseRequisitionItem({
    required this.prNumber,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.priority,
    required this.status,
    required this.requiredDate,
    required this.requestedBy,
    required this.reason,
  });
}

class StockTransferRecord {
  final String transferId;
  final String fromLocation;
  final String toLocation;
  final String itemName;
  final double quantity;
  final String unit;
  final String status;
  final DateTime transferDate;

  const StockTransferRecord({
    required this.transferId,
    required this.fromLocation,
    required this.toLocation,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.status,
    required this.transferDate,
  });
}

class StockAuditRecord {
  final String auditId;
  final String auditType;
  final String warehouse;
  final DateTime auditDate;
  final String leadAuditor;
  final int totalCounted;
  final int discrepancyCount;
  final String status;

  const StockAuditRecord({
    required this.auditId,
    required this.auditType,
    required this.warehouse,
    required this.auditDate,
    required this.leadAuditor,
    required this.totalCounted,
    required this.discrepancyCount,
    required this.status,
  });
}
