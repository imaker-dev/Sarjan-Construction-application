import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';

class MachineOptionItem extends Equatable {
  final String id;
  final String name;
  final String? code;
  final bool requiresExpiry;

  const MachineOptionItem({
    required this.id,
    required this.name,
    this.code,
    this.requiresExpiry = false,
  });

  factory MachineOptionItem.fromJson(Map<String, dynamic> json) {
    return MachineOptionItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? json['title'] ?? json['label'] ?? '').toString(),
      code: json['code']?.toString(),
      requiresExpiry: json['requiresExpiry'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, name, code, requiresExpiry];
}

class MachineryProviderItem extends Equatable {
  final String id;
  final String code;
  final String name;
  final List<MachineryProviderRole> roles;

  const MachineryProviderItem({
    required this.id,
    required this.code,
    required this.name,
    this.roles = const [],
  });

  factory MachineryProviderItem.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'] as List<dynamic>? ?? const [];
    return MachineryProviderItem(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      roles: rawRoles
          .map((r) => MachineryProviderRole.fromApi(r?.toString()))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, code, name, roles];
}

class MachineOwnedTerms extends Equatable {
  final String purchaseDate;
  final String supplierId;
  final String invoiceNumber;
  final String purchaseAmount;
  final String purchaseCurrency;

  const MachineOwnedTerms({
    required this.purchaseDate,
    required this.supplierId,
    required this.invoiceNumber,
    required this.purchaseAmount,
    this.purchaseCurrency = 'INR',
  });

  factory MachineOwnedTerms.fromJson(Map<String, dynamic> json) {
    return MachineOwnedTerms(
      purchaseDate: (json['purchaseDate'] ?? '').toString(),
      supplierId: (json['supplierId'] ?? '').toString(),
      invoiceNumber: (json['invoiceNumber'] ?? '').toString(),
      purchaseAmount: (json['purchaseAmount'] ?? '').toString(),
      purchaseCurrency: (json['purchaseCurrency'] ?? 'INR').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'purchaseDate': purchaseDate,
        'supplierId': supplierId,
        'invoiceNumber': invoiceNumber,
        'purchaseAmount': purchaseAmount,
        'purchaseCurrency': purchaseCurrency,
      };

  @override
  List<Object?> get props => [
        purchaseDate,
        supplierId,
        invoiceNumber,
        purchaseAmount,
        purchaseCurrency,
      ];
}

class MachineRentedTerms extends Equatable {
  final String providerId;
  final MachineBillingBasis? billingBasis;
  final MachineResponsibility? fuelResponsibility;
  final MachineResponsibility? operatorResponsibility;
  final MachineResponsibility? maintenanceResponsibility;
  final MachineResponsibility? transportResponsibility;

  const MachineRentedTerms({
    required this.providerId,
    this.billingBasis,
    this.fuelResponsibility,
    this.operatorResponsibility,
    this.maintenanceResponsibility,
    this.transportResponsibility,
  });

  factory MachineRentedTerms.fromJson(Map<String, dynamic> json) {
    return MachineRentedTerms(
      providerId: (json['providerId'] ?? '').toString(),
      billingBasis: json['billingBasis'] != null
          ? MachineBillingBasis.fromApi(json['billingBasis']?.toString())
          : null,
      fuelResponsibility:
          MachineResponsibility.fromApi(json['fuelResponsibility']?.toString()),
      operatorResponsibility: MachineResponsibility.fromApi(
          json['operatorResponsibility']?.toString()),
      maintenanceResponsibility: MachineResponsibility.fromApi(
          json['maintenanceResponsibility']?.toString()),
      transportResponsibility: MachineResponsibility.fromApi(
          json['transportResponsibility']?.toString()),
    );
  }

  Map<String, dynamic> toJson() => {
        'providerId': providerId,
        if (billingBasis != null) 'billingBasis': billingBasis!.apiValue,
        if (fuelResponsibility != null)
          'fuelResponsibility': fuelResponsibility!.apiValue,
        if (operatorResponsibility != null)
          'operatorResponsibility': operatorResponsibility!.apiValue,
        if (maintenanceResponsibility != null)
          'maintenanceResponsibility': maintenanceResponsibility!.apiValue,
        if (transportResponsibility != null)
          'transportResponsibility': transportResponsibility!.apiValue,
      };

  @override
  List<Object?> get props => [
        providerId,
        billingBasis,
        fuelResponsibility,
        operatorResponsibility,
        maintenanceResponsibility,
        transportResponsibility,
      ];
}

class MachineProvidedTerms extends Equatable {
  final String providerId;
  final MachineResponsibility? fuelResponsibility;
  final MachineResponsibility? operatorResponsibility;
  final MachineResponsibility? maintenanceResponsibility;
  final MachineResponsibility? transportResponsibility;

  const MachineProvidedTerms({
    required this.providerId,
    this.fuelResponsibility,
    this.operatorResponsibility,
    this.maintenanceResponsibility,
    this.transportResponsibility,
  });

  factory MachineProvidedTerms.fromJson(Map<String, dynamic> json) {
    return MachineProvidedTerms(
      providerId: (json['providerId'] ?? '').toString(),
      fuelResponsibility:
          MachineResponsibility.fromApi(json['fuelResponsibility']?.toString()),
      operatorResponsibility: MachineResponsibility.fromApi(
          json['operatorResponsibility']?.toString()),
      maintenanceResponsibility: MachineResponsibility.fromApi(
          json['maintenanceResponsibility']?.toString()),
      transportResponsibility: MachineResponsibility.fromApi(
          json['transportResponsibility']?.toString()),
    );
  }

  Map<String, dynamic> toJson() => {
        'providerId': providerId,
        if (fuelResponsibility != null)
          'fuelResponsibility': fuelResponsibility!.apiValue,
        if (operatorResponsibility != null)
          'operatorResponsibility': operatorResponsibility!.apiValue,
        if (maintenanceResponsibility != null)
          'maintenanceResponsibility': maintenanceResponsibility!.apiValue,
        if (transportResponsibility != null)
          'transportResponsibility': transportResponsibility!.apiValue,
      };

  @override
  List<Object?> get props => [
        providerId,
        fuelResponsibility,
        operatorResponsibility,
        maintenanceResponsibility,
        transportResponsibility,
      ];
}

class MachinePhotoItem extends Equatable {
  final String id;
  final String documentId;
  final String url;
  final String? caption;
  final int sortOrder;
  final bool isPrimary;

  const MachinePhotoItem({
    required this.id,
    required this.documentId,
    required this.url,
    this.caption,
    this.sortOrder = 0,
    this.isPrimary = false,
  });

  factory MachinePhotoItem.fromJson(Map<String, dynamic> json) {
    final doc = json['document'] is Map<String, dynamic>
        ? json['document'] as Map<String, dynamic>
        : null;
    final rawUrl = (json['url'] ??
            json['signedUrl'] ??
            json['downloadUrl'] ??
            json['imageUrl'] ??
            json['fileUrl'] ??
            json['mediaUrl'] ??
            doc?['url'] ??
            doc?['signedUrl'] ??
            doc?['downloadUrl'] ??
            '')
        .toString();
    return MachinePhotoItem(
      id: (json['id'] ?? json['photoId'] ?? '').toString(),
      documentId: (json['documentId'] ?? doc?['id'] ?? '').toString(),
      url: UploadedMediaFile.normalizeUrl(rawUrl),
      caption: json['caption']?.toString(),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, documentId, url, caption, sortOrder, isPrimary];
}

class MachineDocumentItem extends Equatable {
  final String id;
  final String documentId;
  final String documentTypeId;
  final String? documentTypeName;
  final String? documentNumber;
  final String? issueDate;
  final String? remarks;
  final String? fileName;
  final String? url;

  const MachineDocumentItem({
    required this.id,
    required this.documentId,
    required this.documentTypeId,
    this.documentTypeName,
    this.documentNumber,
    this.issueDate,
    this.remarks,
    this.fileName,
    this.url,
  });

  factory MachineDocumentItem.fromJson(Map<String, dynamic> json) {
    final docTypeMap = json['documentType'] as Map<String, dynamic>?;
    final docMap = json['document'] as Map<String, dynamic>?;
    final rawUrl = (json['url'] ?? docMap?['url'] ?? '').toString();
    return MachineDocumentItem(
      id: (json['id'] ?? '').toString(),
      documentId: (json['documentId'] ?? docMap?['id'] ?? '').toString(),
      documentTypeId:
          (json['documentTypeId'] ?? docTypeMap?['id'] ?? '').toString(),
      documentTypeName:
          (json['documentTypeName'] ?? docTypeMap?['name'])?.toString(),
      documentNumber: json['documentNumber']?.toString(),
      issueDate: json['issueDate']?.toString(),
      remarks: json['remarks']?.toString(),
      fileName: (json['fileName'] ?? docMap?['fileName'])?.toString(),
      url: rawUrl.isEmpty ? null : UploadedMediaFile.normalizeUrl(rawUrl),
    );
  }

  @override
  List<Object?> get props => [
        id,
        documentId,
        documentTypeId,
        documentTypeName,
        documentNumber,
        issueDate,
        remarks,
        fileName,
        url,
      ];
}

class MachineSubmission extends Equatable {
  final String id;
  final int revision;
  final MachineSubmissionOutcome outcome;
  final String? submittedAt;
  final String? reviewedAt;
  final String? reason;
  final String? reviewerName;

  const MachineSubmission({
    required this.id,
    required this.revision,
    required this.outcome,
    this.submittedAt,
    this.reviewedAt,
    this.reason,
    this.reviewerName,
  });

  factory MachineSubmission.fromJson(Map<String, dynamic> json) {
    final reviewer = json['reviewedBy'] as Map<String, dynamic>?;
    final rawOutcome =
        (json['submissionOutcome'] ?? json['outcome'] ?? json['status'] ?? json['decision'])
            ?.toString();
    return MachineSubmission(
      id: (json['id'] ?? '').toString(),
      revision: (json['revision'] as num?)?.toInt() ??
          (json['version'] as num?)?.toInt() ??
          1,
      outcome: MachineSubmissionOutcome.fromApi(rawOutcome),
      submittedAt: json['submittedAt']?.toString(),
      reviewedAt: json['reviewedAt']?.toString(),
      reason: (json['reason'] ?? json['remarks'] ?? json['returnReason'])
          ?.toString(),
      reviewerName: (json['reviewerName'] ?? reviewer?['displayName'])
          ?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        revision,
        outcome,
        submittedAt,
        reviewedAt,
        reason,
        reviewerName,
      ];
}

class MachineLifecycleEvent extends Equatable {
  final String id;
  final String rawEventType;
  final MachineEventType? eventType;
  final String? actorName;
  final String? message;
  final String createdAt;

  const MachineLifecycleEvent({
    required this.id,
    required this.rawEventType,
    this.eventType,
    this.actorName,
    this.message,
    required this.createdAt,
  });

  String get displayTitle => eventType?.label ?? rawEventType;

  factory MachineLifecycleEvent.fromJson(Map<String, dynamic> json) {
    final actor = json['actor'] as Map<String, dynamic>?;
    final rawType = (json['eventType'] ?? json['type'] ?? json['action'] ?? '')
        .toString();
    return MachineLifecycleEvent(
      id: (json['id'] ?? '').toString(),
      rawEventType: rawType,
      eventType: MachineEventType.fromApi(rawType),
      actorName: (json['actorName'] ?? actor?['displayName'])?.toString(),
      message: (json['message'] ?? json['remarks'] ?? json['reason'])
          ?.toString(),
      createdAt: (json['createdAt'] ?? json['occurredAt'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        rawEventType,
        eventType,
        actorName,
        message,
        createdAt,
      ];
}

class MachineRecord extends Equatable {
  final String id;
  final String code;
  final MachineStatus status;
  final MachineRegisterState? registerState;
  final int version;
  final String departmentId;
  final String? departmentName;
  final String siteId;
  final String? siteName;
  final String categoryId;
  final String? categoryName;
  final int? categoryVersionPinned;
  final MachineOwnershipType ownershipType;
  final String name;
  final String manufacturer;
  final String model;
  final int? manufacturingYear;
  final String serialNumber;
  final MachineEnergyType energyType;
  final bool hasHourMeter;
  final String? initialHourMeterReading;
  final String? readingAt;
  final String? tankCapacityLitres;
  final String? receivedAt;
  final MachineReceiptSource? receiptSource;
  final MachineCondition? initialCondition;
  final String? returnReason;
  final MachineOwnedTerms? owned;
  final MachineRentedTerms? rented;
  final MachineProvidedTerms? provided;
  final String? primaryPhotoUrlDirect;
  final List<MachinePhotoItem> photos;
  final List<MachineDocumentItem> documents;

  const MachineRecord({
    required this.id,
    required this.code,
    required this.status,
    this.registerState,
    required this.version,
    required this.departmentId,
    this.departmentName,
    required this.siteId,
    this.siteName,
    required this.categoryId,
    this.categoryName,
    this.categoryVersionPinned,
    required this.ownershipType,
    required this.name,
    required this.manufacturer,
    required this.model,
    this.manufacturingYear,
    required this.serialNumber,
    required this.energyType,
    required this.hasHourMeter,
    this.initialHourMeterReading,
    this.readingAt,
    this.tankCapacityLitres,
    this.receivedAt,
    this.receiptSource,
    this.initialCondition,
    this.returnReason,
    this.owned,
    this.rented,
    this.provided,
    this.primaryPhotoUrlDirect,
    this.photos = const [],
    this.documents = const [],
  });

  String? get primaryPhotoUrl {
    final primary = photos.where((p) => p.isPrimary && p.url.isNotEmpty).toList();
    if (primary.isNotEmpty) {
      return primary.first.url;
    }
    if (primaryPhotoUrlDirect != null && primaryPhotoUrlDirect!.isNotEmpty) {
      return primaryPhotoUrlDirect;
    }
    final withUrl = photos.where((p) => p.url.isNotEmpty).toList();
    return withUrl.isNotEmpty ? withUrl.first.url : null;
  }

  MachineRecord copyWith({
    List<MachinePhotoItem>? photos,
    List<MachineDocumentItem>? documents,
  }) {
    return MachineRecord(
      id: id,
      code: code,
      status: status,
      registerState: registerState,
      version: version,
      departmentId: departmentId,
      departmentName: departmentName,
      siteId: siteId,
      siteName: siteName,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryVersionPinned: categoryVersionPinned,
      ownershipType: ownershipType,
      name: name,
      manufacturer: manufacturer,
      model: model,
      manufacturingYear: manufacturingYear,
      serialNumber: serialNumber,
      energyType: energyType,
      hasHourMeter: hasHourMeter,
      initialHourMeterReading: initialHourMeterReading,
      readingAt: readingAt,
      tankCapacityLitres: tankCapacityLitres,
      receivedAt: receivedAt,
      receiptSource: receiptSource,
      initialCondition: initialCondition,
      returnReason: returnReason,
      owned: owned,
      rented: rented,
      provided: provided,
      primaryPhotoUrlDirect: primaryPhotoUrlDirect,
      photos: photos ?? this.photos,
      documents: documents ?? this.documents,
    );
  }

  bool get isDraft => status == MachineStatus.draft;
  bool get isReturned => status == MachineStatus.returned;
  bool get isEditable => status.isEditable;

  factory MachineRecord.fromJson(Map<String, dynamic> json) {
    final map = json['machine'] is Map<String, dynamic>
        ? json['machine'] as Map<String, dynamic>
        : json;
    final siteMap = map['site'] as Map<String, dynamic>?;
    final deptMap = map['department'] as Map<String, dynamic>?;
    final catMap = map['category'] as Map<String, dynamic>?;

    final mapPhotos = map['photos'];
    final rawPhotos = (mapPhotos is List && mapPhotos.isNotEmpty)
        ? mapPhotos
        : (json['photos'] as List<dynamic>? ??
            (mapPhotos as List<dynamic>? ?? const []));

    final mapDocs = map['documents'];
    final rawDocs = (mapDocs is List && mapDocs.isNotEmpty)
        ? mapDocs
        : (json['documents'] as List<dynamic>? ??
            (mapDocs as List<dynamic>? ?? const []));

    final primaryPhotoMap = map['primaryPhoto'] is Map<String, dynamic>
        ? map['primaryPhoto'] as Map<String, dynamic>
        : (json['primaryPhoto'] is Map<String, dynamic>
            ? json['primaryPhoto'] as Map<String, dynamic>
            : null);
    final rawPrimaryDirect = (map['primaryPhotoUrl'] ??
            json['primaryPhotoUrl'] ??
            primaryPhotoMap?['url'] ??
            primaryPhotoMap?['signedUrl'] ??
            primaryPhotoMap?['downloadUrl'] ??
            map['thumbnailUrl'] ??
            '')
        .toString();
    final primaryPhotoUrlDirect = rawPrimaryDirect.isEmpty
        ? null
        : UploadedMediaFile.normalizeUrl(rawPrimaryDirect);

    final ownershipType =
        MachineOwnershipType.fromApi(map['ownershipType']?.toString());

    MachineOwnedTerms? owned;
    if (map['owned'] is Map<String, dynamic>) {
      owned = MachineOwnedTerms.fromJson(map['owned'] as Map<String, dynamic>);
    } else if (ownershipType == MachineOwnershipType.companyOwned &&
        (map['supplierId'] != null ||
            map['invoiceNumber'] != null ||
            map['purchaseDate'] != null ||
            map['purchaseAmount'] != null)) {
      owned = MachineOwnedTerms(
        purchaseDate: (map['purchaseDate'] ?? '').toString(),
        supplierId: (map['supplierId'] ?? '').toString(),
        invoiceNumber: (map['invoiceNumber'] ?? '').toString(),
        purchaseAmount: (map['purchaseAmount'] ?? '').toString(),
        purchaseCurrency: (map['purchaseCurrency'] ?? 'INR').toString(),
      );
    }

    MachineRentedTerms? rented;
    if (map['rented'] is Map<String, dynamic>) {
      rented =
          MachineRentedTerms.fromJson(map['rented'] as Map<String, dynamic>);
    } else if (ownershipType == MachineOwnershipType.rented &&
        (map['rentalVendorId'] != null ||
            map['providerId'] != null ||
            map['billingBasis'] != null)) {
      rented = MachineRentedTerms(
        providerId:
            (map['rentalVendorId'] ?? map['providerId'] ?? '').toString(),
        billingBasis: map['billingBasis'] != null
            ? MachineBillingBasis.fromApi(map['billingBasis']?.toString())
            : null,
        fuelResponsibility:
            MachineResponsibility.fromApi(map['fuelResponsibility']?.toString()),
        operatorResponsibility: MachineResponsibility.fromApi(
            map['operatorResponsibility']?.toString()),
        maintenanceResponsibility: MachineResponsibility.fromApi(
            map['maintenanceResponsibility']?.toString()),
        transportResponsibility: MachineResponsibility.fromApi(
            map['transportResponsibility']?.toString()),
      );
    }

    MachineProvidedTerms? provided;
    if (map['provided'] is Map<String, dynamic>) {
      provided = MachineProvidedTerms.fromJson(
        map['provided'] as Map<String, dynamic>,
      );
    } else if (ownershipType.isProvided &&
        (map['providingVendorId'] != null || map['providerId'] != null)) {
      provided = MachineProvidedTerms(
        providerId:
            (map['providingVendorId'] ?? map['providerId'] ?? '').toString(),
        fuelResponsibility:
            MachineResponsibility.fromApi(map['fuelResponsibility']?.toString()),
        operatorResponsibility: MachineResponsibility.fromApi(
            map['operatorResponsibility']?.toString()),
        maintenanceResponsibility: MachineResponsibility.fromApi(
            map['maintenanceResponsibility']?.toString()),
        transportResponsibility: MachineResponsibility.fromApi(
            map['transportResponsibility']?.toString()),
      );
    }

    return MachineRecord(
      id: (map['id'] ?? '').toString(),
      code: (map['code'] ?? '').toString(),
      status: MachineStatus.fromApi(map['status']?.toString()),
      registerState:
          MachineRegisterState.fromApi(map['registerState']?.toString()),
      version: (map['version'] as num?)?.toInt() ?? 0,
      departmentId:
          (map['departmentId'] ?? deptMap?['id'] ?? '').toString(),
      departmentName:
          (map['departmentName'] ?? deptMap?['name'])?.toString(),
      siteId: (map['siteId'] ?? siteMap?['id'] ?? '').toString(),
      siteName: (map['siteName'] ?? siteMap?['name'])?.toString(),
      categoryId: (map['categoryId'] ?? catMap?['id'] ?? '').toString(),
      categoryName: (map['categoryName'] ?? catMap?['name'])?.toString(),
      categoryVersionPinned:
          (map['categoryVersionPinned'] as num?)?.toInt(),
      ownershipType: ownershipType,
      name: (map['name'] ?? '').toString(),
      manufacturer: (map['manufacturer'] ?? '').toString(),
      model: (map['model'] ?? '').toString(),
      manufacturingYear: (map['manufacturingYear'] as num?)?.toInt(),
      serialNumber: (map['serialNumber'] ?? '').toString(),
      energyType: MachineEnergyType.fromApi(map['energyType']?.toString()),
      hasHourMeter: map['hasHourMeter'] as bool? ?? true,
      initialHourMeterReading: map['initialHourMeterReading']?.toString(),
      readingAt: map['readingAt']?.toString(),
      tankCapacityLitres: map['tankCapacityLitres']?.toString(),
      receivedAt: map['receivedAt']?.toString(),
      receiptSource: map['receiptSource'] != null
          ? MachineReceiptSource.fromApi(map['receiptSource']?.toString())
          : null,
      initialCondition: map['initialCondition'] != null
          ? MachineCondition.fromApi(map['initialCondition']?.toString())
          : null,
      returnReason: (map['returnReason'] ?? map['lastReturnReason'])?.toString(),
      owned: owned,
      rented: rented,
      provided: provided,
      primaryPhotoUrlDirect: primaryPhotoUrlDirect,
      photos: rawPhotos
          .whereType<Map<String, dynamic>>()
          .map(MachinePhotoItem.fromJson)
          .toList(),
      documents: rawDocs
          .whereType<Map<String, dynamic>>()
          .map(MachineDocumentItem.fromJson)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        code,
        status,
        registerState,
        version,
        departmentId,
        siteId,
        categoryId,
        ownershipType,
        name,
        manufacturer,
        model,
        manufacturingYear,
        serialNumber,
        energyType,
        hasHourMeter,
        initialHourMeterReading,
        readingAt,
        tankCapacityLitres,
        receivedAt,
        receiptSource,
        initialCondition,
        returnReason,
        owned,
        rented,
        provided,
        photos,
        documents,
      ];
}

class MachineListPage extends Equatable {
  final List<MachineRecord> items;
  final String? nextCursor;

  const MachineListPage({
    required this.items,
    this.nextCursor,
  });

  @override
  List<Object?> get props => [items, nextCursor];
}

class CreateMachinePayload {
  final String idempotencyKey;
  final String departmentId;
  final String siteId;
  final String categoryId;
  final MachineOwnershipType ownershipType;
  final String name;
  final String manufacturer;
  final String model;
  final int manufacturingYear;
  final String serialNumber;
  final MachineEnergyType energyType;
  final bool hasHourMeter;
  final String? initialHourMeterReading;
  final String? readingAt;
  final String? tankCapacityLitres;
  final String receivedAt;
  final MachineReceiptSource receiptSource;
  final MachineCondition initialCondition;
  final MachineOwnedTerms? owned;
  final MachineRentedTerms? rented;
  final MachineProvidedTerms? provided;

  const CreateMachinePayload({
    required this.idempotencyKey,
    required this.departmentId,
    required this.siteId,
    required this.categoryId,
    required this.ownershipType,
    required this.name,
    required this.manufacturer,
    required this.model,
    required this.manufacturingYear,
    required this.serialNumber,
    required this.energyType,
    required this.hasHourMeter,
    this.initialHourMeterReading,
    this.readingAt,
    this.tankCapacityLitres,
    required this.receivedAt,
    required this.receiptSource,
    required this.initialCondition,
    this.owned,
    this.rented,
    this.provided,
  });

  Map<String, dynamic> toJson() => {
        'idempotencyKey': idempotencyKey,
        'departmentId': departmentId,
        'siteId': siteId,
        'categoryId': categoryId,
        'ownershipType': ownershipType.apiValue,
        'name': name,
        'manufacturer': manufacturer,
        'model': model,
        'manufacturingYear': manufacturingYear,
        'serialNumber': serialNumber,
        'energyType': energyType.apiValue,
        'hasHourMeter': hasHourMeter,
        if (hasHourMeter &&
            initialHourMeterReading != null &&
            initialHourMeterReading!.isNotEmpty)
          'initialHourMeterReading': initialHourMeterReading,
        if (hasHourMeter && readingAt != null && readingAt!.isNotEmpty)
          'readingAt': readingAt,
        if (tankCapacityLitres != null && tankCapacityLitres!.isNotEmpty)
          'tankCapacityLitres': tankCapacityLitres,
        'receivedAt': receivedAt,
        'receiptSource': receiptSource.apiValue,
        'initialCondition': initialCondition.apiValue,
        if (ownershipType == MachineOwnershipType.companyOwned && owned != null)
          'owned': owned!.toJson(),
        if (ownershipType == MachineOwnershipType.rented && rented != null)
          'rented': rented!.toJson(),
        if (ownershipType.isProvided && provided != null)
          'provided': provided!.toJson(),
      };
}

class UpdateMachinePayload {
  final int expectedVersion;
  final String? departmentId;
  final String? siteId;
  final String? categoryId;
  final MachineOwnershipType? ownershipType;
  final String? name;
  final String? manufacturer;
  final String? model;
  final int? manufacturingYear;
  final String? serialNumber;
  final MachineEnergyType? energyType;
  final bool? hasHourMeter;
  final String? initialHourMeterReading;
  final String? readingAt;
  final String? tankCapacityLitres;
  final String? receivedAt;
  final MachineReceiptSource? receiptSource;
  final MachineCondition? initialCondition;
  final MachineOwnedTerms? owned;
  final MachineRentedTerms? rented;
  final MachineProvidedTerms? provided;

  const UpdateMachinePayload({
    required this.expectedVersion,
    this.departmentId,
    this.siteId,
    this.categoryId,
    this.ownershipType,
    this.name,
    this.manufacturer,
    this.model,
    this.manufacturingYear,
    this.serialNumber,
    this.energyType,
    this.hasHourMeter,
    this.initialHourMeterReading,
    this.readingAt,
    this.tankCapacityLitres,
    this.receivedAt,
    this.receiptSource,
    this.initialCondition,
    this.owned,
    this.rented,
    this.provided,
  });

  Map<String, dynamic> toJson() => {
        'expectedVersion': expectedVersion,
        if (departmentId != null) 'departmentId': departmentId,
        if (siteId != null) 'siteId': siteId,
        if (categoryId != null) 'categoryId': categoryId,
        if (ownershipType != null) 'ownershipType': ownershipType!.apiValue,
        if (name != null) 'name': name,
        if (manufacturer != null) 'manufacturer': manufacturer,
        if (model != null) 'model': model,
        if (manufacturingYear != null) 'manufacturingYear': manufacturingYear,
        if (serialNumber != null) 'serialNumber': serialNumber,
        if (energyType != null) 'energyType': energyType!.apiValue,
        if (hasHourMeter != null) 'hasHourMeter': hasHourMeter,
        if (initialHourMeterReading != null)
          'initialHourMeterReading': initialHourMeterReading,
        if (readingAt != null) 'readingAt': readingAt,
        if (tankCapacityLitres != null)
          'tankCapacityLitres': tankCapacityLitres,
        if (receivedAt != null) 'receivedAt': receivedAt,
        if (receiptSource != null) 'receiptSource': receiptSource!.apiValue,
        if (initialCondition != null)
          'initialCondition': initialCondition!.apiValue,
        if (ownershipType == MachineOwnershipType.companyOwned && owned != null)
          'owned': owned!.toJson(),
        if (ownershipType == MachineOwnershipType.rented && rented != null)
          'rented': rented!.toJson(),
        if (ownershipType != null &&
            ownershipType!.isProvided &&
            provided != null)
          'provided': provided!.toJson(),
      };
}
