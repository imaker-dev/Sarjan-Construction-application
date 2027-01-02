import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery/domain/models/fuel_enums.dart';

class FuelStorage extends Equatable {
  final String id;
  final String code;
  final String name;
  final String siteId;
  final String? projectId;
  final String? departmentId;
  final String? locationText;
  final num? measuredCapacityLitres;
  final FuelMeasurementMethod measurementMethod;
  final num postedBalanceLitres;
  final num? lowStockThresholdLitres;
  final num? lowStockRecoveryLitres;
  final String? initializedAt;
  final bool active;
  final int version;

  const FuelStorage({
    required this.id,
    required this.code,
    required this.name,
    required this.siteId,
    this.projectId,
    this.departmentId,
    this.locationText,
    this.measuredCapacityLitres,
    this.measurementMethod = FuelMeasurementMethod.dipRod,
    this.postedBalanceLitres = 0,
    this.lowStockThresholdLitres,
    this.lowStockRecoveryLitres,
    this.initializedAt,
    this.active = true,
    this.version = 1,
  });

  bool get isInitialized =>
      initializedAt != null && initializedAt!.trim().isNotEmpty;

  bool get isLowStock =>
      lowStockThresholdLitres != null &&
      postedBalanceLitres <= lowStockThresholdLitres!;

  factory FuelStorage.fromJson(Map<String, dynamic> json) {
    final map = json['storage'] is Map<String, dynamic>
        ? json['storage'] as Map<String, dynamic>
        : json;
    return FuelStorage(
      id: (map['id'] ?? '').toString(),
      code: (map['code'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      siteId: (map['siteId'] ?? '').toString(),
      projectId: map['projectId']?.toString(),
      departmentId: map['departmentId']?.toString(),
      locationText: map['locationText']?.toString(),
      measuredCapacityLitres: _toNum(map['measuredCapacityLitres']),
      measurementMethod: FuelMeasurementMethod.fromApi(
        map['measurementMethod']?.toString(),
      ),
      postedBalanceLitres: _toNum(map['postedBalanceLitres']) ?? 0,
      lowStockThresholdLitres: _toNum(map['lowStockThresholdLitres']),
      lowStockRecoveryLitres: _toNum(map['lowStockRecoveryLitres']),
      initializedAt: map['initializedAt']?.toString(),
      active: map['active'] as bool? ?? true,
      version: (map['version'] as num?)?.toInt() ?? 1,
    );
  }

  @override
  List<Object?> get props => [
        id,
        code,
        name,
        siteId,
        postedBalanceLitres,
        initializedAt,
        active,
        version,
      ];
}

class FuelLevelObservation extends Equatable {
  final FuelLevelMethod method;
  final num? quantityLitres;
  final num? percentVisual;
  final String? photoDocumentId;
  final String? measuredAt;

  const FuelLevelObservation({
    required this.method,
    this.quantityLitres,
    this.percentVisual,
    this.photoDocumentId,
    this.measuredAt,
  });

  Map<String, dynamic> toJson() {
    if (method == FuelLevelMethod.unknown) {
      return {'method': method.apiValue};
    }
    return {
      'method': method.apiValue,
      if (method != FuelLevelMethod.visualPercent && quantityLitres != null)
        'quantityLitres': quantityLitres,
      if (method == FuelLevelMethod.visualPercent && percentVisual != null)
        'percentVisual': percentVisual,
      if (photoDocumentId != null && photoDocumentId!.isNotEmpty)
        'photoDocumentId': photoDocumentId,
      if (measuredAt != null && measuredAt!.isNotEmpty) 'measuredAt': measuredAt,
    };
  }

  factory FuelLevelObservation.fromJson(Map<String, dynamic> map) {
    return FuelLevelObservation(
      method: FuelLevelMethod.fromApi(map['method']?.toString()),
      quantityLitres: _toNum(map['quantityLitres']),
      percentVisual: _toNum(map['percentVisual']),
      photoDocumentId: map['photoDocumentId']?.toString(),
      measuredAt: map['measuredAt']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        method,
        quantityLitres,
        percentVisual,
        photoDocumentId,
        measuredAt,
      ];
}

class DirectFuelIssuePayload {
  final String storageId;
  final String machineId;
  final num quantityLitres;
  final String dispensedAt;
  final String? requestId;
  final String? allocationId;
  final String? recipientEmployeeId;
  final String? recipientNameText;
  final String? operatorEmployeeId;
  final num? hourMeterReading;
  final String? hourMeterPhotoDocumentId;
  final num? odometerReading;
  final String? odometerPhotoDocumentId;
  final FuelLevelObservation? preFillLevel;
  final FuelLevelObservation? postFillLevel;
  final bool? fullTankIndicator;
  final String? fullTankEvidenceDocumentId;
  final String? pumpReference;
  final num? totalizerOpeningLitres;
  final num? totalizerClosingLitres;
  final String? slipVoucherNumber;
  final List<String> photoDocumentIds;
  final List<String> dispenserPhotoDocumentIds;
  final String? workLocationText;
  final num? geoLatitude;
  final num? geoLongitude;
  final String? remarks;
  final String? directIssueReason;
  final bool offlineCaptured;
  final String idempotencyKey;

  const DirectFuelIssuePayload({
    required this.storageId,
    required this.machineId,
    required this.quantityLitres,
    required this.dispensedAt,
    this.requestId,
    this.allocationId,
    this.recipientEmployeeId,
    this.recipientNameText,
    this.operatorEmployeeId,
    this.hourMeterReading,
    this.hourMeterPhotoDocumentId,
    this.odometerReading,
    this.odometerPhotoDocumentId,
    this.preFillLevel,
    this.postFillLevel,
    this.fullTankIndicator,
    this.fullTankEvidenceDocumentId,
    this.pumpReference,
    this.totalizerOpeningLitres,
    this.totalizerClosingLitres,
    this.slipVoucherNumber,
    this.photoDocumentIds = const [],
    this.dispenserPhotoDocumentIds = const [],
    this.workLocationText,
    this.geoLatitude,
    this.geoLongitude,
    this.remarks,
    this.directIssueReason,
    this.offlineCaptured = false,
    required this.idempotencyKey,
  });

  /// Builds POST `/api/v1/machinery/fuel/issues` body.
  /// `requestId` is intentionally omitted for direct issue.
  Map<String, dynamic> toJson() => {
        'storageId': storageId,
        'machineId': machineId,
        'quantityLitres': quantityLitres,
        'dispensedAt': dispensedAt,
        if (requestId != null && requestId!.isNotEmpty) 'requestId': requestId,
        if (allocationId != null && allocationId!.isNotEmpty)
          'allocationId': allocationId,
        if (recipientEmployeeId != null && recipientEmployeeId!.isNotEmpty)
          'recipientEmployeeId': recipientEmployeeId,
        if (recipientNameText != null && recipientNameText!.trim().isNotEmpty)
          'recipientNameText': recipientNameText!.trim(),
        if (operatorEmployeeId != null && operatorEmployeeId!.isNotEmpty)
          'operatorEmployeeId': operatorEmployeeId,
        if (hourMeterReading != null) 'hourMeterReading': hourMeterReading,
        if (hourMeterPhotoDocumentId != null &&
            hourMeterPhotoDocumentId!.isNotEmpty)
          'hourMeterPhotoDocumentId': hourMeterPhotoDocumentId,
        if (odometerReading != null) 'odometerReading': odometerReading,
        if (odometerPhotoDocumentId != null &&
            odometerPhotoDocumentId!.isNotEmpty)
          'odometerPhotoDocumentId': odometerPhotoDocumentId,
        if (preFillLevel != null) 'preFillLevel': preFillLevel!.toJson(),
        if (postFillLevel != null) 'postFillLevel': postFillLevel!.toJson(),
        if (fullTankIndicator != null) 'fullTankIndicator': fullTankIndicator,
        if (fullTankEvidenceDocumentId != null &&
            fullTankEvidenceDocumentId!.isNotEmpty)
          'fullTankEvidenceDocumentId': fullTankEvidenceDocumentId,
        if (pumpReference != null && pumpReference!.trim().isNotEmpty)
          'pumpReference': pumpReference!.trim(),
        if (totalizerOpeningLitres != null && totalizerClosingLitres != null) ...{
          'totalizerOpeningLitres': totalizerOpeningLitres,
          'totalizerClosingLitres': totalizerClosingLitres,
        },
        if (slipVoucherNumber != null && slipVoucherNumber!.trim().isNotEmpty)
          'slipVoucherNumber': slipVoucherNumber!.trim(),
        if (photoDocumentIds.isNotEmpty) 'photoDocumentIds': photoDocumentIds,
        if (dispenserPhotoDocumentIds.isNotEmpty)
          'dispenserPhotoDocumentIds': dispenserPhotoDocumentIds,
        if (workLocationText != null && workLocationText!.trim().isNotEmpty)
          'workLocationText': workLocationText!.trim(),
        if (geoLatitude != null && geoLongitude != null) ...{
          'geoLatitude': geoLatitude,
          'geoLongitude': geoLongitude,
        },
        if (remarks != null && remarks!.trim().isNotEmpty)
          'remarks': remarks!.trim(),
        if (directIssueReason != null && directIssueReason!.trim().isNotEmpty)
          'directIssueReason': directIssueReason!.trim(),
        'offlineCaptured': offlineCaptured,
        'idempotencyKey': idempotencyKey,
      };
}

class FuelRequestRecord extends Equatable {
  final String id;
  final String requestCode;
  final String storageId;
  final String? storageCode;
  final String? storageName;
  final String machineId;
  final String? machineCode;
  final String? machineName;
  final String? allocationId;
  final num requestedQuantityLitres;
  final num? approvedQuantityLitres;
  final num issuedQuantityLitres;
  final String purposeText;
  final String? neededByAt;
  final String status;
  final String? requesterEmployeeId;
  final String? decisionNote;
  final int version;

  const FuelRequestRecord({
    required this.id,
    required this.requestCode,
    required this.storageId,
    this.storageCode,
    this.storageName,
    required this.machineId,
    this.machineCode,
    this.machineName,
    this.allocationId,
    required this.requestedQuantityLitres,
    this.approvedQuantityLitres,
    this.issuedQuantityLitres = 0,
    required this.purposeText,
    this.neededByAt,
    this.status = 'SUBMITTED',
    this.requesterEmployeeId,
    this.decisionNote,
    this.version = 1,
  });

  num get remainingApprovedLitres {
    final cap = approvedQuantityLitres ?? requestedQuantityLitres;
    final rem = cap - issuedQuantityLitres;
    return rem < 0 ? 0 : rem;
  }

  factory FuelRequestRecord.fromJson(Map<String, dynamic> json) {
    final map = json['request'] is Map<String, dynamic>
        ? json['request'] as Map<String, dynamic>
        : json;
    final machineMap = map['machine'] is Map<String, dynamic>
        ? map['machine'] as Map<String, dynamic>
        : null;
    final storageMap = map['storage'] is Map<String, dynamic>
        ? map['storage'] as Map<String, dynamic>
        : null;
    return FuelRequestRecord(
      id: (map['id'] ?? '').toString(),
      requestCode:
          (map['requestCode'] ?? map['code'] ?? map['id'] ?? '').toString(),
      storageId: (map['storageId'] ?? storageMap?['id'] ?? '').toString(),
      storageCode: storageMap?['code']?.toString(),
      storageName: storageMap?['name']?.toString(),
      machineId: (map['machineId'] ?? machineMap?['id'] ?? '').toString(),
      machineCode: machineMap?['code']?.toString(),
      machineName: machineMap?['name']?.toString(),
      allocationId: map['allocationId']?.toString(),
      requestedQuantityLitres: _toNum(map['requestedQuantityLitres']) ?? 0,
      approvedQuantityLitres: _toNum(map['approvedQuantityLitres']),
      issuedQuantityLitres: _toNum(map['issuedQuantityLitres']) ?? 0,
      purposeText: (map['purposeText'] ?? '').toString(),
      neededByAt: map['neededByAt']?.toString(),
      status: (map['status'] ?? 'SUBMITTED').toString().toUpperCase(),
      requesterEmployeeId: map['requesterEmployeeId']?.toString(),
      decisionNote: map['decisionNote']?.toString(),
      version: (map['version'] as num?)?.toInt() ?? 1,
    );
  }

  @override
  List<Object?> get props => [
        id,
        requestCode,
        storageId,
        machineId,
        requestedQuantityLitres,
        approvedQuantityLitres,
        status,
        version,
      ];
}

class FuelFillRecord extends Equatable {
  final String id;
  final String issueId;
  final String issueCode;
  final String voucherNumber;
  final num quantityLitres;
  final String dispensedAt;
  final String status;
  final FuelAckStatus acknowledgement;
  final String? directIssueReason;
  final String machineId;
  final String? machineCode;
  final String? machineName;
  final String? storageId;
  final String? storageCode;
  final String? storageName;
  final String? sourceType;
  final String? fuelType;
  final String? serverRecordedAt;
  final String? recipientEmployeeId;
  final String? recipientName;
  final String? operatorEmployeeId;
  final num? hourMeterReading;
  final String? hourMeterPhotoDocumentId;
  final FuelDocumentRef? hourMeterPhotoDocument;
  final num? odometerReading;
  final String? odometerPhotoDocumentId;
  final FuelDocumentRef? odometerPhotoDocument;
  final FuelLevelObservation? preFillLevel;
  final FuelDocumentRef? preFillLevelPhotoDocument;
  final FuelLevelObservation? postFillLevel;
  final FuelDocumentRef? postFillLevelPhotoDocument;
  final bool fullTankIndicator;
  final String? fullTankEvidenceDocumentId;
  final FuelDocumentRef? fullTankEvidenceDocument;
  final List<String> photoDocumentIds;
  final List<FuelDocumentRef> photoDocuments;
  final List<String> dispenserPhotoDocumentIds;
  final List<FuelDocumentRef> dispenserPhotoDocuments;
  final String? slipVoucherNumber;
  final String? pumpReference;
  final String? workLocationText;
  final num? geoLatitude;
  final num? geoLongitude;
  final String? remarks;
  final bool hasAcknowledgement;
  final int version;

  const FuelFillRecord({
    required this.id,
    required this.issueId,
    required this.issueCode,
    required this.voucherNumber,
    required this.quantityLitres,
    required this.dispensedAt,
    this.status = 'POSTED',
    this.acknowledgement = FuelAckStatus.pending,
    this.directIssueReason,
    required this.machineId,
    this.machineCode,
    this.machineName,
    this.storageId,
    this.storageCode,
    this.storageName,
    this.sourceType,
    this.fuelType,
    this.serverRecordedAt,
    this.recipientEmployeeId,
    this.recipientName,
    this.operatorEmployeeId,
    this.hourMeterReading,
    this.hourMeterPhotoDocumentId,
    this.hourMeterPhotoDocument,
    this.odometerReading,
    this.odometerPhotoDocumentId,
    this.odometerPhotoDocument,
    this.preFillLevel,
    this.preFillLevelPhotoDocument,
    this.postFillLevel,
    this.postFillLevelPhotoDocument,
    this.fullTankIndicator = false,
    this.fullTankEvidenceDocumentId,
    this.fullTankEvidenceDocument,
    this.photoDocumentIds = const [],
    this.photoDocuments = const [],
    this.dispenserPhotoDocumentIds = const [],
    this.dispenserPhotoDocuments = const [],
    this.slipVoucherNumber,
    this.pumpReference,
    this.workLocationText,
    this.geoLatitude,
    this.geoLongitude,
    this.remarks,
    this.hasAcknowledgement = true,
    this.version = 1,
  });

  int get totalEvidenceCount {
    var count = photoDocumentIds.length + dispenserPhotoDocumentIds.length;
    if (hourMeterPhotoDocumentId != null &&
        hourMeterPhotoDocumentId!.isNotEmpty) {
      count++;
    }
    if (odometerPhotoDocumentId != null &&
        odometerPhotoDocumentId!.isNotEmpty) {
      count++;
    }
    if (preFillLevel?.photoDocumentId != null &&
        preFillLevel!.photoDocumentId!.isNotEmpty) {
      count++;
    }
    if (postFillLevel?.photoDocumentId != null &&
        postFillLevel!.photoDocumentId!.isNotEmpty) {
      count++;
    }
    if (fullTankEvidenceDocumentId != null &&
        fullTankEvidenceDocumentId!.isNotEmpty) {
      count++;
    }
    return count;
  }

  factory FuelFillRecord.fromJson(Map<String, dynamic> json) {
    final hasNestedIssue = json['issue'] is Map<String, dynamic>;
    final issue = hasNestedIssue ? json['issue'] as Map<String, dynamic> : json;
    final fill = json['fill'] is Map<String, dynamic>
        ? json['fill'] as Map<String, dynamic>
        : json;
    final machineMap = fill['machine'] is Map<String, dynamic>
        ? fill['machine'] as Map<String, dynamic>
        : (issue['machine'] is Map<String, dynamic>
            ? issue['machine'] as Map<String, dynamic>
            : null);
    final storageMap = fill['storage'] is Map<String, dynamic>
        ? fill['storage'] as Map<String, dynamic>
        : (issue['storage'] is Map<String, dynamic>
            ? issue['storage'] as Map<String, dynamic>
            : null);
    final recipientMap = fill['recipientEmployee'] is Map<String, dynamic>
        ? fill['recipientEmployee'] as Map<String, dynamic>
        : (issue['recipientEmployee'] is Map<String, dynamic>
            ? issue['recipientEmployee'] as Map<String, dynamic>
            : null);

    final resolvedIssueId = hasNestedIssue
        ? (issue['id'] ?? fill['issueId'] ?? '')
        : (fill['issueId'] ?? json['issueId'] ?? fill['id'] ?? '');

    return FuelFillRecord(
      id: (fill['id'] ?? issue['id'] ?? '').toString(),
      issueId: resolvedIssueId.toString(),
      issueCode: (issue['issueCode'] ??
              fill['issueCode'] ??
              issue['voucherNumber'] ??
              '')
          .toString(),
      voucherNumber: (issue['voucherNumber'] ??
              fill['voucherNumber'] ??
              issue['issueCode'] ??
              '')
          .toString(),
      quantityLitres:
          _toNum(issue['quantityLitres'] ?? fill['quantityLitres']) ?? 0,
      dispensedAt:
          (issue['dispensedAt'] ?? fill['dispensedAt'] ?? '').toString(),
      status: (issue['status'] ?? fill['status'] ?? 'POSTED').toString(),
      acknowledgement: FuelAckStatus.fromApi(
        (issue['acknowledgement'] ??
                issue['acknowledgementStatus'] ??
                fill['acknowledgement'])
            ?.toString(),
      ),
      hasAcknowledgement: issue['acknowledgement'] != null ||
          issue['acknowledgementStatus'] != null ||
          fill['acknowledgement'] != null,
      directIssueReason:
          (issue['directIssueReason'] ?? fill['directIssueReason'])?.toString(),
      machineId: (fill['machineId'] ??
              issue['machineId'] ??
              machineMap?['id'] ??
              '')
          .toString(),
      machineCode:
          (machineMap?['code'] ?? fill['machineCode'])?.toString(),
      machineName:
          (machineMap?['name'] ?? fill['machineName'])?.toString(),
      storageId:
          (fill['storageId'] ?? issue['storageId'] ?? storageMap?['id'])
              ?.toString(),
      storageCode:
          (storageMap?['code'] ?? fill['storageCode'])?.toString(),
      storageName:
          (storageMap?['name'] ?? fill['storageName'])?.toString(),
      sourceType: (fill['sourceType'] ?? issue['sourceType'])?.toString(),
      fuelType: (fill['fuelType'] ?? issue['fuelType'])?.toString(),
      serverRecordedAt:
          (fill['serverRecordedAt'] ?? issue['serverRecordedAt'])?.toString(),
      recipientEmployeeId:
          (fill['recipientEmployeeId'] ?? issue['recipientEmployeeId'])
              ?.toString(),
      recipientName: (recipientMap?['displayName'] ??
              fill['recipientNameText'] ??
              issue['recipientNameText'])
          ?.toString(),
      operatorEmployeeId:
          (fill['operatorEmployeeId'] ?? issue['operatorEmployeeId'])
              ?.toString(),
      hourMeterReading:
          _toNum(fill['hourMeterReading'] ?? issue['hourMeterReading']),
      hourMeterPhotoDocumentId:
          (fill['hourMeterPhotoDocumentId'] ??
                  issue['hourMeterPhotoDocumentId'])
              ?.toString(),
      hourMeterPhotoDocument: _parseDocRef(
        fill['hourMeterPhotoDocument'] ?? issue['hourMeterPhotoDocument'],
      ),
      odometerReading:
          _toNum(fill['odometerReading'] ?? issue['odometerReading']),
      odometerPhotoDocumentId:
          (fill['odometerPhotoDocumentId'] ?? issue['odometerPhotoDocumentId'])
              ?.toString(),
      odometerPhotoDocument: _parseDocRef(
        fill['odometerPhotoDocument'] ?? issue['odometerPhotoDocument'],
      ),
      preFillLevel: _parseFillLevel(
        fill['preFillLevelJson'] ??
            fill['preFillLevel'] ??
            issue['preFillLevelJson'] ??
            issue['preFillLevel'],
      ),
      preFillLevelPhotoDocument: _parseDocRef(
        fill['preFillLevelPhotoDocument'] ?? issue['preFillLevelPhotoDocument'],
      ),
      postFillLevel: _parseFillLevel(
        fill['postFillLevelJson'] ??
            fill['postFillLevel'] ??
            issue['postFillLevelJson'] ??
            issue['postFillLevel'],
      ),
      postFillLevelPhotoDocument: _parseDocRef(
        fill['postFillLevelPhotoDocument'] ??
            issue['postFillLevelPhotoDocument'],
      ),
      fullTankIndicator:
          (fill['fullTankIndicator'] ?? issue['fullTankIndicator']) as bool? ??
              false,
      fullTankEvidenceDocumentId:
          (fill['fullTankEvidenceDocumentId'] ??
                  issue['fullTankEvidenceDocumentId'])
              ?.toString(),
      fullTankEvidenceDocument: _parseDocRef(
        fill['fullTankEvidenceDocument'] ?? issue['fullTankEvidenceDocument'],
      ),
      photoDocumentIds: _parseStringList(
        fill['photoDocumentIds'] ?? issue['photoDocumentIds'],
      ),
      photoDocuments: _parseDocRefList(
        fill['photoDocuments'] ?? issue['photoDocuments'],
      ),
      dispenserPhotoDocumentIds: _parseStringList(
        fill['dispenserPhotoDocumentIds'] ?? issue['dispenserPhotoDocumentIds'],
      ),
      dispenserPhotoDocuments: _parseDocRefList(
        fill['dispenserPhotoDocuments'] ?? issue['dispenserPhotoDocuments'],
      ),
      slipVoucherNumber:
          (fill['slipVoucherNumber'] ?? issue['slipVoucherNumber'])?.toString(),
      pumpReference:
          (fill['pumpReference'] ?? issue['pumpReference'])?.toString(),
      workLocationText:
          (fill['workLocationText'] ?? issue['workLocationText'])?.toString(),
      geoLatitude: _toNum(fill['geoLatitude'] ?? issue['geoLatitude']),
      geoLongitude: _toNum(fill['geoLongitude'] ?? issue['geoLongitude']),
      remarks: (fill['remarks'] ?? issue['remarks'])?.toString(),
      version: (issue['version'] as num?)?.toInt() ??
          (fill['version'] as num?)?.toInt() ??
          1,
    );
  }

  @override
  List<Object?> get props => [
        id,
        issueId,
        issueCode,
        quantityLitres,
        dispensedAt,
        acknowledgement,
        machineId,
        version,
      ];
}

class FuelDocumentRef extends Equatable {
  final String documentId;
  final String? url;
  final String? originalFileName;
  final String? contentType;

  const FuelDocumentRef({
    required this.documentId,
    this.url,
    this.originalFileName,
    this.contentType,
  });

  bool get isPdf =>
      (contentType ?? '').toLowerCase().contains('pdf') ||
      (originalFileName ?? '').toLowerCase().endsWith('.pdf');

  factory FuelDocumentRef.fromJson(Map<String, dynamic> map) {
    return FuelDocumentRef(
      documentId: (map['documentId'] ?? map['id'] ?? '').toString(),
      url: map['url']?.toString(),
      originalFileName:
          (map['originalFileName'] ?? map['fileName'] ?? map['title'])
              ?.toString(),
      contentType: map['contentType']?.toString(),
    );
  }

  @override
  List<Object?> get props => [documentId, url, originalFileName, contentType];
}

class FuelReceiptRecord extends Equatable {
  final String id;
  final String storageId;
  final String deliveredAt;
  final num actualQuantityLitres;
  final num? statedQuantityLitres;
  final String? discrepancyNote;
  final String? supplierName;
  final String? challanNumber;
  final String? invoiceNumber;
  final num? unitPriceInr;
  final String? vehicleRegistration;
  final String? remarks;
  final List<String> receiptSlipDocumentIds;
  final List<String> photoDocumentIds;
  final List<FuelDocumentRef> receiptSlipDocuments;
  final List<FuelDocumentRef> photoDocuments;
  final FuelReceiptStatus status;
  final int version;

  const FuelReceiptRecord({
    required this.id,
    required this.storageId,
    required this.deliveredAt,
    required this.actualQuantityLitres,
    this.statedQuantityLitres,
    this.discrepancyNote,
    this.supplierName,
    this.challanNumber,
    this.invoiceNumber,
    this.unitPriceInr,
    this.vehicleRegistration,
    this.remarks,
    this.receiptSlipDocumentIds = const [],
    this.photoDocumentIds = const [],
    this.receiptSlipDocuments = const [],
    this.photoDocuments = const [],
    this.status = FuelReceiptStatus.draft,
    this.version = 1,
  });

  factory FuelReceiptRecord.fromJson(Map<String, dynamic> json) {
    final map = json['receipt'] is Map<String, dynamic>
        ? json['receipt'] as Map<String, dynamic>
        : json;
    return FuelReceiptRecord(
      id: (map['id'] ?? '').toString(),
      storageId: (map['storageId'] ?? '').toString(),
      deliveredAt: (map['deliveredAt'] ?? '').toString(),
      actualQuantityLitres: _toNum(map['actualQuantityLitres']) ?? 0,
      statedQuantityLitres: _toNum(map['statedQuantityLitres']),
      discrepancyNote: map['discrepancyNote']?.toString(),
      supplierName: map['supplierName']?.toString(),
      challanNumber: map['challanNumber']?.toString(),
      invoiceNumber: map['invoiceNumber']?.toString(),
      unitPriceInr: _toNum(map['unitPriceInr']),
      vehicleRegistration: map['vehicleRegistration']?.toString(),
      remarks: map['remarks']?.toString(),
      receiptSlipDocumentIds: (map['receiptSlipDocumentIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [],
      photoDocumentIds: (map['photoDocumentIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [],
      receiptSlipDocuments: (map['receiptSlipDocuments'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(FuelDocumentRef.fromJson)
              .where((e) => e.documentId.isNotEmpty)
              .toList() ??
          const [],
      photoDocuments: (map['photoDocuments'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(FuelDocumentRef.fromJson)
              .where((e) => e.documentId.isNotEmpty)
              .toList() ??
          const [],
      status: FuelReceiptStatus.fromApi(map['status']?.toString()),
      version: (map['version'] as num?)?.toInt() ?? 1,
    );
  }

  @override
  List<Object?> get props => [
        id,
        storageId,
        actualQuantityLitres,
        status,
        version,
      ];
}

class FuelVoucher extends Equatable {
  final String issueId;
  final String voucherNumber;
  final String? issueCode;
  final String? status;
  final String? dispensedAt;
  final num quantityLitres;
  final String? storageCode;
  final String? storageName;
  final String? machineCode;
  final String? machineName;
  final String? recipientName;
  final String? operatorName;
  final String? slipVoucherNumber;
  final String? pumpReference;
  final num? totalizerOpeningLitres;
  final num? totalizerClosingLitres;
  final num? hourMeterReading;
  final num? odometerReading;
  final String? acknowledgement;
  final num? acknowledgedQuantityLitres;
  final String? acknowledgedAt;
  final String? ackNote;
  final String? directIssueReason;
  final String? remarks;
  final Map<String, dynamic> raw;

  const FuelVoucher({
    required this.issueId,
    required this.voucherNumber,
    this.issueCode,
    this.status,
    this.dispensedAt,
    required this.quantityLitres,
    this.storageCode,
    this.storageName,
    this.machineCode,
    this.machineName,
    this.recipientName,
    this.operatorName,
    this.slipVoucherNumber,
    this.pumpReference,
    this.totalizerOpeningLitres,
    this.totalizerClosingLitres,
    this.hourMeterReading,
    this.odometerReading,
    this.acknowledgement,
    this.acknowledgedQuantityLitres,
    this.acknowledgedAt,
    this.ackNote,
    this.directIssueReason,
    this.remarks,
    this.raw = const {},
  });

  factory FuelVoucher.fromJson(Map<String, dynamic> json) {
    final map = json['voucher'] is Map<String, dynamic>
        ? json['voucher'] as Map<String, dynamic>
        : json;
    final storage = map['storage'] is Map<String, dynamic>
        ? map['storage'] as Map<String, dynamic>
        : null;
    final machine = map['machine'] is Map<String, dynamic>
        ? map['machine'] as Map<String, dynamic>
        : null;
    final recipient = map['recipient'] is Map<String, dynamic>
        ? map['recipient'] as Map<String, dynamic>
        : null;
    final operator = map['operator'] is Map<String, dynamic>
        ? map['operator'] as Map<String, dynamic>
        : null;
    final fill = map['fill'] is Map<String, dynamic>
        ? map['fill'] as Map<String, dynamic>
        : null;

    return FuelVoucher(
      issueId: (map['issueId'] ?? map['id'] ?? '').toString(),
      voucherNumber:
          (map['voucherNumber'] ?? map['issueCode'] ?? '').toString(),
      issueCode: map['issueCode']?.toString(),
      status: map['status']?.toString(),
      dispensedAt: (map['dispensedAt'] ?? fill?['dispensedAt'])?.toString(),
      quantityLitres:
          _toNum(map['quantityLitres'] ?? fill?['quantityLitres']) ?? 0,
      storageCode: (map['storageCode'] ?? storage?['code'])?.toString(),
      storageName: (map['storageName'] ?? storage?['name'])?.toString(),
      machineCode: (map['machineCode'] ?? machine?['code'])?.toString(),
      machineName: (map['machineName'] ?? machine?['name'])?.toString(),
      recipientName: (map['recipientName'] ??
              map['recipientNameText'] ??
              recipient?['displayName'] ??
              recipient?['name'])
          ?.toString(),
      operatorName: (map['operatorName'] ??
              operator?['displayName'] ??
              operator?['name'])
          ?.toString(),
      slipVoucherNumber:
          (map['slipVoucherNumber'] ?? fill?['slipVoucherNumber'])?.toString(),
      pumpReference:
          (map['pumpReference'] ?? fill?['pumpReference'])?.toString(),
      totalizerOpeningLitres: _toNum(
        map['totalizerOpeningLitres'] ?? fill?['totalizerOpeningLitres'],
      ),
      totalizerClosingLitres: _toNum(
        map['totalizerClosingLitres'] ?? fill?['totalizerClosingLitres'],
      ),
      hourMeterReading:
          _toNum(map['hourMeterReading'] ?? fill?['hourMeterReading']),
      odometerReading:
          _toNum(map['odometerReading'] ?? fill?['odometerReading']),
      acknowledgement: map['acknowledgement']?.toString(),
      acknowledgedQuantityLitres: _toNum(map['acknowledgedQuantityLitres']),
      acknowledgedAt: map['acknowledgedAt']?.toString(),
      ackNote: (map['ackNote'] ?? map['acknowledgementNote'])?.toString(),
      directIssueReason:
          (map['directIssueReason'] ?? fill?['directIssueReason'])?.toString(),
      remarks: (map['remarks'] ?? fill?['remarks'])?.toString(),
      raw: map,
    );
  }

  @override
  List<Object?> get props => [
        issueId,
        voucherNumber,
        quantityLitres,
        acknowledgement,
        status,
      ];
}

class FuelLedgerEntry extends Equatable {
  final String id;
  final String? entryCode;
  final String? storageId;
  final String? storageCode;
  final String? storageName;
  final String entryType;
  final String direction; // 'IN', 'OUT', or ''
  final num quantityInLitres;
  final num quantityOutLitres;
  final num quantityLitres;
  final num? signedDeltaLitres;
  final num? balanceBeforeLitres;
  final num? balanceAfterLitres;
  final int? ledgerVersion;
  final int? postingSeq;
  final String? occurredAt;
  final String? postedAt;
  final String? createdAt;
  final String? machineId;
  final String? issueId;
  final String? receiptId;
  final String? requestId;
  final String? returnId;
  final String? transferId;
  final String? adjustmentId;
  final String? countId;
  final String? reversedByEntryId;
  final String? reversalOfEntryId;
  final String? referenceType;
  final String? referenceId;
  final String? referenceCode;
  final String? reason;
  final String? note;
  final String? actorName;
  final String? actorCode;
  final List<String> evidenceDocumentIds;
  final Map<String, dynamic> metaJson;
  final Map<String, dynamic> raw;

  const FuelLedgerEntry({
    required this.id,
    this.entryCode,
    this.storageId,
    this.storageCode,
    this.storageName,
    required this.entryType,
    this.direction = '',
    this.quantityInLitres = 0,
    this.quantityOutLitres = 0,
    this.quantityLitres = 0,
    this.signedDeltaLitres,
    this.balanceBeforeLitres,
    this.balanceAfterLitres,
    this.ledgerVersion,
    this.postingSeq,
    this.occurredAt,
    this.postedAt,
    this.createdAt,
    this.machineId,
    this.issueId,
    this.receiptId,
    this.requestId,
    this.returnId,
    this.transferId,
    this.adjustmentId,
    this.countId,
    this.reversedByEntryId,
    this.reversalOfEntryId,
    this.referenceType,
    this.referenceId,
    this.referenceCode,
    this.reason,
    this.note,
    this.actorName,
    this.actorCode,
    this.evidenceDocumentIds = const [],
    this.metaJson = const {},
    this.raw = const {},
  });

  bool get isInflow {
    if (quantityInLitres > 0 && quantityOutLitres == 0) return true;
    if (quantityOutLitres > 0 && quantityInLitres == 0) return false;
    final dir = direction.toUpperCase();
    if (dir == 'IN' || dir == 'CREDIT' || dir == 'INFLOW') return true;
    if (dir == 'OUT' || dir == 'DEBIT' || dir == 'OUTFLOW') return false;
    if (signedDeltaLitres != null) return signedDeltaLitres! >= 0;
    final t = entryType.toUpperCase();
    if (t.contains('ISSUE') ||
        t.contains('TRANSFER_OUT') ||
        t.contains('DISPATCH') ||
        t.contains('OUT')) {
      return false;
    }
    return true;
  }

  bool get isReversed =>
      reversedByEntryId != null && reversedByEntryId!.isNotEmpty;

  num get displayQuantity {
    if (quantityInLitres > 0 && quantityOutLitres == 0) {
      return quantityInLitres;
    }
    if (quantityOutLitres > 0 && quantityInLitres == 0) {
      return quantityOutLitres;
    }
    if (signedDeltaLitres != null) return signedDeltaLitres!.abs();
    return quantityLitres.abs();
  }

  factory FuelLedgerEntry.fromJson(Map<String, dynamic> json) {
    final map = json['entry'] is Map<String, dynamic>
        ? json['entry'] as Map<String, dynamic>
        : (json['ledgerEntry'] is Map<String, dynamic>
            ? json['ledgerEntry'] as Map<String, dynamic>
            : json);
    final storage = map['storage'] is Map<String, dynamic>
        ? map['storage'] as Map<String, dynamic>
        : null;
    final actor = map['actor'] is Map<String, dynamic>
        ? map['actor'] as Map<String, dynamic>
        : (map['createdBy'] is Map<String, dynamic>
            ? map['createdBy'] as Map<String, dynamic>
            : null);

    final qtyIn = _toNum(map['quantityInLitres']) ?? 0;
    final qtyOut = _toNum(map['quantityOutLitres']) ?? 0;
    final signed = _toNum(
      map['signedQuantityLitres'] ??
          map['deltaLitres'] ??
          map['signedDeltaLitres'] ??
          map['changeLitres'],
    );
    final qty = qtyIn > 0
        ? qtyIn
        : (qtyOut > 0
            ? qtyOut
            : (_toNum(
                  map['quantityLitres'] ?? map['amountLitres'] ?? map['litres'],
                ) ??
                signed?.abs() ??
                0));
    final rawDir = (map['direction'] ?? map['flow'] ?? map['side'] ?? '')
        .toString()
        .toUpperCase();
    final inferredDir = rawDir.isNotEmpty
        ? rawDir
        : (qtyIn > 0 && qtyOut == 0
            ? 'IN'
            : (qtyOut > 0 && qtyIn == 0
                ? 'OUT'
                : (signed != null ? (signed < 0 ? 'OUT' : 'IN') : '')));

    final rawMeta = map['metaJson'];
    final metaMap = rawMeta is Map<String, dynamic>
        ? rawMeta
        : const <String, dynamic>{};

    return FuelLedgerEntry(
      id: (map['id'] ?? map['entryId'] ?? '').toString(),
      entryCode: map['entryCode']?.toString(),
      storageId: (map['storageId'] ?? storage?['id'])?.toString(),
      storageCode: (map['storageCode'] ?? storage?['code'])?.toString(),
      storageName: (map['storageName'] ?? storage?['name'])?.toString(),
      entryType: (map['entryType'] ?? map['type'] ?? 'MOVEMENT').toString(),
      direction: inferredDir,
      quantityInLitres: qtyIn,
      quantityOutLitres: qtyOut,
      quantityLitres: qty,
      signedDeltaLitres: signed,
      balanceBeforeLitres: _toNum(
        map['balanceBeforeLitres'] ??
            map['openingBalanceLitres'] ??
            map['previousBalanceLitres'],
      ),
      balanceAfterLitres: _toNum(
        map['balanceAfterLitres'] ??
            map['runningBalanceLitres'] ??
            map['closingBalanceLitres'] ??
            map['postedBalanceAfterLitres'],
      ),
      ledgerVersion: (map['ledgerVersionAfter'] as num?)?.toInt() ??
          (map['ledgerVersion'] as num?)?.toInt(),
      postingSeq: (map['postingSeq'] as num?)?.toInt(),
      occurredAt: (map['effectiveAt'] ??
              map['occurredAt'] ??
              map['postedAt'] ??
              map['dispensedAt'] ??
              map['deliveredAt'])
          ?.toString(),
      postedAt: map['postedAt']?.toString(),
      createdAt: map['createdAt']?.toString(),
      machineId: map['machineId']?.toString(),
      issueId: map['issueId']?.toString(),
      receiptId: map['receiptId']?.toString(),
      requestId: map['requestId']?.toString(),
      returnId: map['returnId']?.toString(),
      transferId: map['transferId']?.toString(),
      adjustmentId: map['adjustmentId']?.toString(),
      countId: map['countId']?.toString(),
      reversedByEntryId: map['reversedByEntryId']?.toString(),
      reversalOfEntryId: map['reversalOfEntryId']?.toString(),
      referenceType:
          (map['referenceType'] ?? map['sourceType'] ?? map['refType'])
              ?.toString(),
      referenceId:
          (map['referenceId'] ?? map['sourceId'] ?? map['refId'])?.toString(),
      referenceCode: (map['entryCode'] ??
              map['referenceCode'] ??
              map['voucherNumber'] ??
              map['issueCode'] ??
              map['sourceCode'] ??
              map['documentCode'])
          ?.toString(),
      reason: (map['reasonText'] ?? map['reason'] ?? map['directIssueReason'])
          ?.toString(),
      note: (map['note'] ?? map['remarks'] ?? map['description'])?.toString(),
      actorName: (map['actorName'] ??
              actor?['displayName'] ??
              actor?['name'] ??
              map['createdByName'])
          ?.toString(),
      actorCode: (map['actorCode'] ?? actor?['employeeCode'])?.toString(),
      evidenceDocumentIds: _parseStringList(map['evidenceDocumentIds']),
      metaJson: metaMap,
      raw: map,
    );
  }

  @override
  List<Object?> get props => [
        id,
        entryCode,
        storageId,
        entryType,
        direction,
        quantityInLitres,
        quantityOutLitres,
        quantityLitres,
        balanceAfterLitres,
        ledgerVersion,
        postingSeq,
        occurredAt,
      ];
}

class FuelLedgerPage extends Equatable {
  final List<FuelLedgerEntry> items;
  final String? nextCursor;

  const FuelLedgerPage({
    required this.items,
    this.nextCursor,
  });

  @override
  List<Object?> get props => [items, nextCursor];
}

class FuelStorageSummaryByType extends Equatable {
  final String type;
  final int count;
  final num totalIn;
  final num totalOut;

  const FuelStorageSummaryByType({
    required this.type,
    this.count = 0,
    this.totalIn = 0,
    this.totalOut = 0,
  });

  factory FuelStorageSummaryByType.fromJson(Map<String, dynamic> map) {
    return FuelStorageSummaryByType(
      type: (map['type'] ?? map['entryType'] ?? 'OTHER').toString(),
      count: (map['count'] as num?)?.toInt() ?? 0,
      totalIn: _toNum(map['totalIn'] ?? map['totalInLitres'] ?? map['inLitres']) ??
          0,
      totalOut: _toNum(
            map['totalOut'] ?? map['totalOutLitres'] ?? map['outLitres'],
          ) ??
          0,
    );
  }

  @override
  List<Object?> get props => [type, count, totalIn, totalOut];
}

class FuelStorageSummary extends Equatable {
  final String? from;
  final String? to;
  final num openingBalanceLitres;
  final num closingBalanceLitres;
  final num totalInLitres;
  final num totalOutLitres;
  final List<FuelStorageSummaryByType> byType;
  final Map<String, dynamic> raw;

  const FuelStorageSummary({
    this.from,
    this.to,
    this.openingBalanceLitres = 0,
    this.closingBalanceLitres = 0,
    this.totalInLitres = 0,
    this.totalOutLitres = 0,
    this.byType = const [],
    this.raw = const {},
  });

  factory FuelStorageSummary.fromJson(Map<String, dynamic> json) {
    final map = json['summary'] is Map<String, dynamic>
        ? json['summary'] as Map<String, dynamic>
        : json;
    final period = map['period'] is Map<String, dynamic>
        ? map['period'] as Map<String, dynamic>
        : null;
    final rawByType = map['byType'] as List<dynamic>? ?? const [];
    final byType = rawByType
        .whereType<Map<String, dynamic>>()
        .map(FuelStorageSummaryByType.fromJson)
        .toList();
    final computedIn = byType.fold<num>(0, (sum, e) => sum + e.totalIn);
    final computedOut = byType.fold<num>(0, (sum, e) => sum + e.totalOut);

    return FuelStorageSummary(
      from: (map['from'] ?? period?['from'])?.toString(),
      to: (map['to'] ?? period?['to'])?.toString(),
      openingBalanceLitres: _toNum(map['openingBalanceLitres']) ?? 0,
      closingBalanceLitres: _toNum(map['closingBalanceLitres']) ?? 0,
      totalInLitres:
          _toNum(map['totalInLitres'] ?? map['totalIn']) ?? computedIn,
      totalOutLitres:
          _toNum(map['totalOutLitres'] ?? map['totalOut']) ?? computedOut,
      byType: byType,
      raw: map,
    );
  }

  @override
  List<Object?> get props => [
        from,
        to,
        openingBalanceLitres,
        closingBalanceLitres,
        totalInLitres,
        totalOutLitres,
        byType,
      ];
}

num? _toNum(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  return num.tryParse(value.toString().trim());
}

FuelLevelObservation? _parseFillLevel(dynamic raw) {
  if (raw is Map<String, dynamic>) {
    return FuelLevelObservation.fromJson(raw);
  }
  return null;
}

List<String> _parseStringList(dynamic raw) {
  if (raw is List) {
    return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
  }
  return const [];
}

FuelDocumentRef? _parseDocRef(dynamic raw) {
  if (raw is Map<String, dynamic>) {
    final ref = FuelDocumentRef.fromJson(raw);
    if (ref.documentId.isNotEmpty) return ref;
  }
  return null;
}

List<FuelDocumentRef> _parseDocRefList(dynamic raw) {
  if (raw is List) {
    return raw
        .whereType<Map<String, dynamic>>()
        .map(FuelDocumentRef.fromJson)
        .where((e) => e.documentId.isNotEmpty)
        .toList();
  }
  return const [];
}
