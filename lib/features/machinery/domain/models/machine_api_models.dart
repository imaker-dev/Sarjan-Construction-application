import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/core/services/media_upload_service.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_enums.dart';

class CategoryDescriptorField extends Equatable {
  final String key;
  final String type;
  final String label;
  final bool required;

  const CategoryDescriptorField({
    required this.key,
    required this.type,
    required this.label,
    this.required = false,
  });

  factory CategoryDescriptorField.fromJson(Map<String, dynamic> json) {
    return CategoryDescriptorField(
      key: (json['key'] ?? '').toString(),
      type: (json['type'] ?? 'STRING').toString().toUpperCase(),
      label: (json['label'] ?? json['key'] ?? '').toString(),
      required: json['required'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [key, type, label, required];
}

class CategoryApplicability extends Equatable {
  final bool? hasFuelTank;
  final bool? hasOdometer;
  final bool? hasHourMeter;
  final bool? hasRegistrationPlate;
  final bool? hasEngine;
  final bool? hasChassis;

  const CategoryApplicability({
    this.hasFuelTank,
    this.hasOdometer,
    this.hasHourMeter,
    this.hasRegistrationPlate,
    this.hasEngine,
    this.hasChassis,
  });

  factory CategoryApplicability.fromJson(Map<String, dynamic> json) {
    return CategoryApplicability(
      hasFuelTank: json['hasFuelTank'] as bool?,
      hasOdometer: json['hasOdometer'] as bool?,
      hasHourMeter: json['hasHourMeter'] as bool?,
      hasRegistrationPlate: json['hasRegistrationPlate'] as bool?,
      hasEngine: json['hasEngine'] as bool?,
      hasChassis: json['hasChassis'] as bool?,
    );
  }

  @override
  List<Object?> get props => [
        hasFuelTank,
        hasOdometer,
        hasHourMeter,
        hasRegistrationPlate,
        hasEngine,
        hasChassis,
      ];
}

class MachineOptionItem extends Equatable {
  final String id;
  final String name;
  final String? code;
  final bool requiresExpiry;
  final List<CategoryDescriptorField> descriptorFields;
  final CategoryApplicability? applicability;

  const MachineOptionItem({
    required this.id,
    required this.name,
    this.code,
    this.requiresExpiry = false,
    this.descriptorFields = const [],
    this.applicability,
  });

  factory MachineOptionItem.fromJson(Map<String, dynamic> json) {
    final descriptor = json['descriptor'] as Map<String, dynamic>?;
    final rawFields = descriptor?['fields'] as List<dynamic>? ?? const [];
    final rawApp = descriptor?['applicability'] as Map<String, dynamic>?;
    return MachineOptionItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? json['title'] ?? json['label'] ?? '').toString(),
      code: json['code']?.toString(),
      requiresExpiry: json['requiresExpiry'] as bool? ?? false,
      descriptorFields: rawFields
          .whereType<Map<String, dynamic>>()
          .map(CategoryDescriptorField.fromJson)
          .where((f) => f.key.isNotEmpty)
          .toList(),
      applicability:
          rawApp != null ? CategoryApplicability.fromJson(rawApp) : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        code,
        requiresExpiry,
        descriptorFields,
        applicability,
      ];
}

class MachineryProviderItem extends Equatable {
  final String id;
  final String code;
  final String name;
  final String? contractorId;
  final List<MachineryProviderRole> roles;

  const MachineryProviderItem({
    required this.id,
    required this.code,
    required this.name,
    this.contractorId,
    this.roles = const [],
  });

  factory MachineryProviderItem.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'] as List<dynamic>? ?? const [];
    final rawContractorId = json['contractorId']?.toString();
    return MachineryProviderItem(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      contractorId: (rawContractorId == null || rawContractorId.isEmpty)
          ? null
          : rawContractorId,
      roles: rawRoles
          .map((r) => MachineryProviderRole.fromApi(r?.toString()))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, code, name, contractorId, roles];
}

class MachineOwnedTerms extends Equatable {
  final String purchaseDate;
  final String supplierId;
  final String invoiceNumber;
  final String purchaseAmount;
  final String purchaseCurrency;
  final String? assetAccountingRef;
  final String? warrantyStart;
  final String? warrantyEnd;
  final String? serviceContact;

  const MachineOwnedTerms({
    required this.purchaseDate,
    required this.supplierId,
    required this.invoiceNumber,
    required this.purchaseAmount,
    this.purchaseCurrency = 'INR',
    this.assetAccountingRef,
    this.warrantyStart,
    this.warrantyEnd,
    this.serviceContact,
  });

  factory MachineOwnedTerms.fromJson(Map<String, dynamic> json) {
    return MachineOwnedTerms(
      purchaseDate: (json['purchaseDate'] ?? '').toString(),
      supplierId: (json['supplierId'] ?? '').toString(),
      invoiceNumber: (json['invoiceNumber'] ?? '').toString(),
      purchaseAmount: (json['purchaseAmount'] ?? '').toString(),
      purchaseCurrency: (json['purchaseCurrency'] ?? 'INR').toString(),
      assetAccountingRef: json['assetAccountingRef']?.toString(),
      warrantyStart: json['warrantyStart']?.toString(),
      warrantyEnd: json['warrantyEnd']?.toString(),
      serviceContact: json['serviceContact']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (purchaseDate.isNotEmpty) 'purchaseDate': purchaseDate,
        if (supplierId.isNotEmpty) 'supplierId': supplierId,
        if (invoiceNumber.isNotEmpty) 'invoiceNumber': invoiceNumber,
        if (purchaseAmount.isNotEmpty) 'purchaseAmount': purchaseAmount,
        if (purchaseAmount.isNotEmpty) 'purchaseCurrency': purchaseCurrency,
        if (assetAccountingRef != null && assetAccountingRef!.isNotEmpty)
          'assetAccountingRef': assetAccountingRef,
        if (warrantyStart != null && warrantyStart!.isNotEmpty)
          'warrantyStart': warrantyStart,
        if (warrantyEnd != null && warrantyEnd!.isNotEmpty)
          'warrantyEnd': warrantyEnd,
        if (serviceContact != null && serviceContact!.isNotEmpty)
          'serviceContact': serviceContact,
      };

  @override
  List<Object?> get props => [
        purchaseDate,
        supplierId,
        invoiceNumber,
        purchaseAmount,
        purchaseCurrency,
        assetAccountingRef,
        warrantyStart,
        warrantyEnd,
        serviceContact,
      ];
}

class MachineRentedTerms extends Equatable {
  final String rentalVendorId;
  final String? agreementReference;
  final String? agreementStart;
  final String? agreementEnd;
  final String? rateAmount;
  final String rateCurrency;
  final MachineBillingBasis? billingBasis;
  final String? minimumBillingQuantity;
  final String? minimumBillingUnit;
  final String? overtimeTerms;
  final String? mobilizationCharge;
  final String? demobilizationCharge;
  final String? depositAmount;
  final MachineResponsibility? fuelResponsibility;
  final MachineResponsibility? operatorResponsibility;
  final MachineResponsibility? maintenanceResponsibility;
  final MachineResponsibility? transportResponsibility;
  final String? includedOperatingLimits;

  const MachineRentedTerms({
    required this.rentalVendorId,
    this.agreementReference,
    this.agreementStart,
    this.agreementEnd,
    this.rateAmount,
    this.rateCurrency = 'INR',
    this.billingBasis,
    this.minimumBillingQuantity,
    this.minimumBillingUnit,
    this.overtimeTerms,
    this.mobilizationCharge,
    this.demobilizationCharge,
    this.depositAmount,
    this.fuelResponsibility,
    this.operatorResponsibility,
    this.maintenanceResponsibility,
    this.transportResponsibility,
    this.includedOperatingLimits,
  });

  factory MachineRentedTerms.fromJson(Map<String, dynamic> json) {
    return MachineRentedTerms(
      rentalVendorId:
          (json['rentalVendorId'] ?? json['providerId'] ?? '').toString(),
      agreementReference: json['agreementReference']?.toString(),
      agreementStart: json['agreementStart']?.toString(),
      agreementEnd: json['agreementEnd']?.toString(),
      rateAmount: json['rateAmount']?.toString(),
      rateCurrency: (json['rateCurrency'] ?? 'INR').toString(),
      billingBasis: json['billingBasis'] != null
          ? MachineBillingBasis.fromApi(json['billingBasis']?.toString())
          : null,
      minimumBillingQuantity: json['minimumBillingQuantity']?.toString(),
      minimumBillingUnit: json['minimumBillingUnit']?.toString(),
      overtimeTerms: json['overtimeTerms']?.toString(),
      mobilizationCharge: json['mobilizationCharge']?.toString(),
      demobilizationCharge: json['demobilizationCharge']?.toString(),
      depositAmount: json['depositAmount']?.toString(),
      fuelResponsibility:
          MachineResponsibility.fromApi(json['fuelResponsibility']?.toString()),
      operatorResponsibility: MachineResponsibility.fromApi(
          json['operatorResponsibility']?.toString()),
      maintenanceResponsibility: MachineResponsibility.fromApi(
          json['maintenanceResponsibility']?.toString()),
      transportResponsibility: MachineResponsibility.fromApi(
          json['transportResponsibility']?.toString()),
      includedOperatingLimits: json['includedOperatingLimits']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (rentalVendorId.isNotEmpty) 'rentalVendorId': rentalVendorId,
        if (agreementReference != null && agreementReference!.isNotEmpty)
          'agreementReference': agreementReference,
        if (agreementStart != null && agreementStart!.isNotEmpty)
          'agreementStart': agreementStart,
        if (agreementEnd != null && agreementEnd!.isNotEmpty)
          'agreementEnd': agreementEnd,
        if (rateAmount != null && rateAmount!.isNotEmpty) ...{
          'rateAmount': rateAmount,
          'rateCurrency': rateCurrency,
        },
        if (billingBasis != null) 'billingBasis': billingBasis!.apiValue,
        if (minimumBillingQuantity != null &&
            minimumBillingQuantity!.isNotEmpty)
          'minimumBillingQuantity': minimumBillingQuantity,
        if (minimumBillingUnit != null && minimumBillingUnit!.isNotEmpty)
          'minimumBillingUnit': minimumBillingUnit,
        if (overtimeTerms != null && overtimeTerms!.isNotEmpty)
          'overtimeTerms': overtimeTerms,
        if (mobilizationCharge != null && mobilizationCharge!.isNotEmpty)
          'mobilizationCharge': mobilizationCharge,
        if (demobilizationCharge != null && demobilizationCharge!.isNotEmpty)
          'demobilizationCharge': demobilizationCharge,
        if (depositAmount != null && depositAmount!.isNotEmpty)
          'depositAmount': depositAmount,
        if (fuelResponsibility != null)
          'fuelResponsibility': fuelResponsibility!.apiValue,
        if (operatorResponsibility != null)
          'operatorResponsibility': operatorResponsibility!.apiValue,
        if (maintenanceResponsibility != null)
          'maintenanceResponsibility': maintenanceResponsibility!.apiValue,
        if (transportResponsibility != null)
          'transportResponsibility': transportResponsibility!.apiValue,
        if (includedOperatingLimits != null &&
            includedOperatingLimits!.isNotEmpty)
          'includedOperatingLimits': includedOperatingLimits,
      };

  @override
  List<Object?> get props => [
        rentalVendorId,
        agreementReference,
        agreementStart,
        agreementEnd,
        rateAmount,
        rateCurrency,
        billingBasis,
        minimumBillingQuantity,
        minimumBillingUnit,
        overtimeTerms,
        mobilizationCharge,
        demobilizationCharge,
        depositAmount,
        fuelResponsibility,
        operatorResponsibility,
        maintenanceResponsibility,
        transportResponsibility,
        includedOperatingLimits,
      ];
}

class MachineProvidedTerms extends Equatable {
  final String? providingVendorId;
  final String? providingContractorId;
  final String? authorizationReference;
  final String? availabilityStart;
  final String? availabilityEnd;
  final MachineResponsibility? fuelResponsibility;
  final MachineResponsibility? operatorResponsibility;
  final MachineResponsibility? maintenanceResponsibility;
  final MachineResponsibility? transportResponsibility;

  const MachineProvidedTerms({
    this.providingVendorId,
    this.providingContractorId,
    this.authorizationReference,
    this.availabilityStart,
    this.availabilityEnd,
    this.fuelResponsibility,
    this.operatorResponsibility,
    this.maintenanceResponsibility,
    this.transportResponsibility,
  });

  factory MachineProvidedTerms.fromJson(Map<String, dynamic> json) {
    return MachineProvidedTerms(
      providingVendorId:
          (json['providingVendorId'] ?? json['providerId'])?.toString(),
      providingContractorId: json['providingContractorId']?.toString(),
      authorizationReference: json['authorizationReference']?.toString(),
      availabilityStart: json['availabilityStart']?.toString(),
      availabilityEnd: json['availabilityEnd']?.toString(),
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
        if (providingVendorId != null && providingVendorId!.isNotEmpty)
          'providingVendorId': providingVendorId,
        if (providingContractorId != null &&
            providingContractorId!.isNotEmpty &&
            (providingVendorId == null || providingVendorId!.isEmpty))
          'providingContractorId': providingContractorId,
        if (authorizationReference != null &&
            authorizationReference!.isNotEmpty)
          'authorizationReference': authorizationReference,
        if (availabilityStart != null && availabilityStart!.isNotEmpty)
          'availabilityStart': availabilityStart,
        if (availabilityEnd != null && availabilityEnd!.isNotEmpty)
          'availabilityEnd': availabilityEnd,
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
        providingVendorId,
        providingContractorId,
        authorizationReference,
        availabilityStart,
        availabilityEnd,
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
  final String? linkId;
  final String documentTypeId;
  final String? documentTypeName;
  final String? documentNumber;
  final String? issueDate;
  final String? remarks;
  final String? fileName;
  final String? contentType;
  final bool? accessCleared;
  final String? url;

  const MachineDocumentItem({
    required this.id,
    required this.documentId,
    this.linkId,
    required this.documentTypeId,
    this.documentTypeName,
    this.documentNumber,
    this.issueDate,
    this.remarks,
    this.fileName,
    this.contentType,
    this.accessCleared,
    this.url,
  });

  bool get isPdf {
    final ct = (contentType ?? '').toLowerCase();
    if (ct.contains('pdf')) return true;
    final name = (fileName ?? url ?? '').toLowerCase();
    return name.endsWith('.pdf') || name.contains('.pdf?');
  }

  bool get isImage {
    final ct = (contentType ?? '').toLowerCase();
    if (ct.startsWith('image/')) return true;
    final name = (fileName ?? url ?? '').toLowerCase();
    return name.endsWith('.png') ||
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg') ||
        name.contains('.png?') ||
        name.contains('.jpg?') ||
        name.contains('.jpeg?');
  }

  factory MachineDocumentItem.fromJson(Map<String, dynamic> json) {
    final docTypeMap = json['documentType'] as Map<String, dynamic>?;
    final docMap = json['document'] as Map<String, dynamic>?;
    final rawUrl = (json['url'] ??
            json['signedUrl'] ??
            docMap?['url'] ??
            docMap?['signedUrl'] ??
            '')
        .toString();
    return MachineDocumentItem(
      id: (json['id'] ?? '').toString(),
      documentId: (json['documentId'] ?? docMap?['id'] ?? '').toString(),
      linkId: (json['linkId'] ??
              json['siteDocumentLinkId'] ??
              json['documentLinkId'])
          ?.toString(),
      documentTypeId:
          (json['documentTypeId'] ?? docTypeMap?['id'] ?? '').toString(),
      documentTypeName:
          (json['documentTypeName'] ?? docTypeMap?['name'])?.toString(),
      documentNumber: json['documentNumber']?.toString(),
      issueDate: json['issueDate']?.toString(),
      remarks: json['remarks']?.toString(),
      fileName: (json['fileName'] ?? docMap?['fileName'])?.toString(),
      contentType:
          (json['contentType'] ?? docMap?['contentType'])?.toString(),
      accessCleared: json['accessCleared'] as bool?,
      url: rawUrl.isEmpty ? null : UploadedMediaFile.normalizeUrl(rawUrl),
    );
  }

  @override
  List<Object?> get props => [
        id,
        documentId,
        linkId,
        documentTypeId,
        documentTypeName,
        documentNumber,
        issueDate,
        remarks,
        fileName,
        contentType,
        accessCleared,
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
  final String? subcategory;
  final String? description;
  final String manufacturer;
  final String model;
  final int? manufacturingYear;
  final String serialNumber;
  final String? registrationNumber;
  final String? engineNumber;
  final String? chassisNumber;
  final String? vendorEquipmentRef;
  final Map<String, dynamic>? specifications;
  final String? capacityValue;
  final String? capacityUnit;
  final String? ratedPowerValue;
  final String? ratedPowerUnit;
  final MachineEnergyType energyType;
  final bool hasHourMeter;
  final bool hasOdometer;
  final String? initialHourMeterReading;
  final String? initialOdometerReading;
  final String? readingAt;
  final String? tankCapacityLitres;
  final String? workArea;
  final String? zone;
  final String? storageLocation;
  final String? plannedArrivalAt;
  final String? receivedAt;
  final MachineReceiptSource? receiptSource;
  final String? receiptReference;
  final MachineCondition? initialCondition;
  final String? observedDamage;
  final String? conditionRemarks;
  final String? receivedByEmployeeId;
  final String? provenanceExplanation;
  final String? returnReason;
  final String? qrCardId;
  final String? qrIssuedAt;
  final String? matchKind;
  final MachineOwnedTerms? owned;
  final MachineRentedTerms? rented;
  final MachineProvidedTerms? provided;
  final String? primaryPhotoUrlDirect;
  final List<String> photoUrls;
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
    this.subcategory,
    this.description,
    required this.manufacturer,
    required this.model,
    this.manufacturingYear,
    required this.serialNumber,
    this.registrationNumber,
    this.engineNumber,
    this.chassisNumber,
    this.vendorEquipmentRef,
    this.specifications,
    this.capacityValue,
    this.capacityUnit,
    this.ratedPowerValue,
    this.ratedPowerUnit,
    required this.energyType,
    required this.hasHourMeter,
    this.hasOdometer = false,
    this.initialHourMeterReading,
    this.initialOdometerReading,
    this.readingAt,
    this.tankCapacityLitres,
    this.workArea,
    this.zone,
    this.storageLocation,
    this.plannedArrivalAt,
    this.receivedAt,
    this.receiptSource,
    this.receiptReference,
    this.initialCondition,
    this.observedDamage,
    this.conditionRemarks,
    this.receivedByEmployeeId,
    this.provenanceExplanation,
    this.returnReason,
    this.qrCardId,
    this.qrIssuedAt,
    this.matchKind,
    this.owned,
    this.rented,
    this.provided,
    this.primaryPhotoUrlDirect,
    this.photoUrls = const [],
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
    if (withUrl.isNotEmpty) return withUrl.first.url;
    return photoUrls.isNotEmpty ? photoUrls.first : null;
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
      subcategory: subcategory,
      description: description,
      manufacturer: manufacturer,
      model: model,
      manufacturingYear: manufacturingYear,
      serialNumber: serialNumber,
      registrationNumber: registrationNumber,
      engineNumber: engineNumber,
      chassisNumber: chassisNumber,
      vendorEquipmentRef: vendorEquipmentRef,
      specifications: specifications,
      capacityValue: capacityValue,
      capacityUnit: capacityUnit,
      ratedPowerValue: ratedPowerValue,
      ratedPowerUnit: ratedPowerUnit,
      energyType: energyType,
      hasHourMeter: hasHourMeter,
      hasOdometer: hasOdometer,
      initialHourMeterReading: initialHourMeterReading,
      initialOdometerReading: initialOdometerReading,
      readingAt: readingAt,
      tankCapacityLitres: tankCapacityLitres,
      workArea: workArea,
      zone: zone,
      storageLocation: storageLocation,
      plannedArrivalAt: plannedArrivalAt,
      receivedAt: receivedAt,
      receiptSource: receiptSource,
      receiptReference: receiptReference,
      initialCondition: initialCondition,
      observedDamage: observedDamage,
      conditionRemarks: conditionRemarks,
      receivedByEmployeeId: receivedByEmployeeId,
      provenanceExplanation: provenanceExplanation,
      returnReason: returnReason,
      qrCardId: qrCardId,
      qrIssuedAt: qrIssuedAt,
      matchKind: matchKind,
      owned: owned,
      rented: rented,
      provided: provided,
      primaryPhotoUrlDirect: primaryPhotoUrlDirect,
      photoUrls: photoUrls,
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
    final rawPhotoUrls =
        (map['photoUrls'] ?? json['photoUrls']) as List<dynamic>? ?? const [];
    final photoUrls = rawPhotoUrls
        .map((e) => UploadedMediaFile.normalizeUrl((e ?? '').toString()))
        .where((u) => u.isNotEmpty)
        .toList();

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
      owned = MachineOwnedTerms.fromJson(map);
    }

    MachineRentedTerms? rented;
    if (map['rented'] is Map<String, dynamic>) {
      rented =
          MachineRentedTerms.fromJson(map['rented'] as Map<String, dynamic>);
    } else if (ownershipType == MachineOwnershipType.rented &&
        (map['rentalVendorId'] != null ||
            map['providerId'] != null ||
            map['billingBasis'] != null ||
            map['agreementReference'] != null ||
            map['rateAmount'] != null)) {
      rented = MachineRentedTerms.fromJson(map);
    }

    MachineProvidedTerms? provided;
    if (map['provided'] is Map<String, dynamic>) {
      provided = MachineProvidedTerms.fromJson(
        map['provided'] as Map<String, dynamic>,
      );
    } else if (ownershipType.isProvided &&
        (map['providingVendorId'] != null ||
            map['providingContractorId'] != null ||
            map['providerId'] != null ||
            map['authorizationReference'] != null)) {
      provided = MachineProvidedTerms.fromJson(map);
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
          (map['categoryVersionPinned'] ?? map['categoryRevision']) is num
              ? ((map['categoryVersionPinned'] ?? map['categoryRevision'])
                      as num)
                  .toInt()
              : null,
      ownershipType: ownershipType,
      name: (map['name'] ?? '').toString(),
      subcategory: map['subcategory']?.toString(),
      description: map['description']?.toString(),
      manufacturer: (map['manufacturer'] ?? '').toString(),
      model: (map['model'] ?? '').toString(),
      manufacturingYear: (map['manufacturingYear'] as num?)?.toInt(),
      serialNumber: (map['serialNumber'] ?? '').toString(),
      registrationNumber: map['registrationNumber']?.toString(),
      engineNumber: map['engineNumber']?.toString(),
      chassisNumber: map['chassisNumber']?.toString(),
      vendorEquipmentRef: map['vendorEquipmentRef']?.toString(),
      specifications: map['specifications'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(
              map['specifications'] as Map<String, dynamic>,
            )
          : null,
      capacityValue: map['capacityValue']?.toString(),
      capacityUnit: map['capacityUnit']?.toString(),
      ratedPowerValue: map['ratedPowerValue']?.toString(),
      ratedPowerUnit: map['ratedPowerUnit']?.toString(),
      energyType: MachineEnergyType.fromApi(map['energyType']?.toString()),
      hasHourMeter: map['hasHourMeter'] as bool? ?? true,
      hasOdometer: map['hasOdometer'] as bool? ?? false,
      initialHourMeterReading: map['initialHourMeterReading']?.toString(),
      initialOdometerReading: map['initialOdometerReading']?.toString(),
      readingAt: map['readingAt']?.toString(),
      tankCapacityLitres: map['tankCapacityLitres']?.toString(),
      workArea: map['workArea']?.toString(),
      zone: map['zone']?.toString(),
      storageLocation: map['storageLocation']?.toString(),
      plannedArrivalAt: map['plannedArrivalAt']?.toString(),
      receivedAt: map['receivedAt']?.toString(),
      receiptSource: map['receiptSource'] != null
          ? MachineReceiptSource.fromApi(map['receiptSource']?.toString())
          : null,
      receiptReference: map['receiptReference']?.toString(),
      initialCondition: map['initialCondition'] != null
          ? MachineCondition.fromApi(map['initialCondition']?.toString())
          : null,
      observedDamage: map['observedDamage']?.toString(),
      conditionRemarks: map['conditionRemarks']?.toString(),
      receivedByEmployeeId: map['receivedByEmployeeId']?.toString(),
      provenanceExplanation: map['provenanceExplanation']?.toString(),
      returnReason: (map['returnReason'] ?? map['lastReturnReason'])?.toString(),
      qrCardId: (json['qrCardId'] ?? map['qrCardId'])?.toString(),
      qrIssuedAt: (json['qrIssuedAt'] ?? map['qrIssuedAt'])?.toString(),
      matchKind: (json['matchKind'] ?? map['matchKind'])?.toString(),
      owned: owned,
      rented: rented,
      provided: provided,
      primaryPhotoUrlDirect: primaryPhotoUrlDirect,
      photoUrls: photoUrls,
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
        subcategory,
        description,
        manufacturer,
        model,
        manufacturingYear,
        serialNumber,
        registrationNumber,
        engineNumber,
        chassisNumber,
        vendorEquipmentRef,
        specifications,
        capacityValue,
        capacityUnit,
        ratedPowerValue,
        ratedPowerUnit,
        energyType,
        hasHourMeter,
        hasOdometer,
        initialHourMeterReading,
        initialOdometerReading,
        readingAt,
        tankCapacityLitres,
        workArea,
        zone,
        storageLocation,
        plannedArrivalAt,
        receivedAt,
        receiptSource,
        receiptReference,
        initialCondition,
        observedDamage,
        conditionRemarks,
        receivedByEmployeeId,
        provenanceExplanation,
        returnReason,
        qrCardId,
        qrIssuedAt,
        matchKind,
        owned,
        rented,
        provided,
        primaryPhotoUrlDirect,
        photoUrls,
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

class MachineQrCard extends Equatable {
  final String qrCardId;
  final String machineId;
  final String machineCode;
  final String machineName;
  final String? manufacturer;
  final String? model;
  final String? serialNumber;
  final MachineOwnershipType? ownershipType;
  final MachineStatus? machineStatus;
  final MachineRegisterState? registerState;
  final String? siteName;
  final String? categoryName;
  final String? cardStatus;
  final String? qrValue;
  final String? qrImageUrl;
  final String? issuedAt;
  final String? revokedAt;

  const MachineQrCard({
    required this.qrCardId,
    required this.machineId,
    required this.machineCode,
    required this.machineName,
    this.manufacturer,
    this.model,
    this.serialNumber,
    this.ownershipType,
    this.machineStatus,
    this.registerState,
    this.siteName,
    this.categoryName,
    this.cardStatus,
    this.qrValue,
    this.qrImageUrl,
    this.issuedAt,
    this.revokedAt,
  });

  bool get isRevoked =>
      (cardStatus?.toUpperCase() == 'REVOKED') ||
      (revokedAt != null && revokedAt!.isNotEmpty);

  MachineQrCard withMachine(MachineRecord m) {
    return MachineQrCard(
      qrCardId: qrCardId.isNotEmpty ? qrCardId : (m.qrCardId ?? ''),
      machineId: machineId.isNotEmpty ? machineId : m.id,
      machineCode: machineCode.isNotEmpty ? machineCode : m.code,
      machineName: machineName.isNotEmpty ? machineName : m.name,
      manufacturer: manufacturer ?? m.manufacturer,
      model: model ?? m.model,
      serialNumber: serialNumber ?? m.serialNumber,
      ownershipType: ownershipType ?? m.ownershipType,
      machineStatus: machineStatus ?? m.status,
      registerState: registerState ?? m.registerState,
      siteName: siteName ?? m.siteName,
      categoryName: categoryName ?? m.categoryName,
      cardStatus: cardStatus,
      qrValue: qrValue,
      qrImageUrl: qrImageUrl,
      issuedAt: issuedAt ?? m.qrIssuedAt,
      revokedAt: revokedAt,
    );
  }

  factory MachineQrCard.fromMachine(MachineRecord m) {
    return MachineQrCard(
      qrCardId: m.qrCardId ?? '',
      machineId: m.id,
      machineCode: m.code,
      machineName: m.name,
      manufacturer: m.manufacturer,
      model: m.model,
      serialNumber: m.serialNumber,
      ownershipType: m.ownershipType,
      machineStatus: m.status,
      registerState: m.registerState,
      siteName: m.siteName,
      categoryName: m.categoryName,
      cardStatus: 'ACTIVE',
      issuedAt: m.qrIssuedAt,
    );
  }

  factory MachineQrCard.fromJson(Map<String, dynamic> json) {
    final card = json['card'] is Map<String, dynamic>
        ? json['card'] as Map<String, dynamic>
        : (json['qrCard'] is Map<String, dynamic>
            ? json['qrCard'] as Map<String, dynamic>
            : json);
    final machine = json['machine'] is Map<String, dynamic>
        ? json['machine'] as Map<String, dynamic>
        : (card['machine'] is Map<String, dynamic>
            ? card['machine'] as Map<String, dynamic>
            : json);

    final rawImage = (card['qrDataUrl'] ??
            card['qrImageDataUrl'] ??
            card['qrImageUrl'] ??
            card['imageUrl'] ??
            json['qrDataUrl'] ??
            '')
        .toString();

    return MachineQrCard(
      qrCardId: (card['qrCardId'] ?? card['id'] ?? json['qrCardId'] ?? '')
          .toString(),
      machineId: (machine['id'] ?? card['machineId'] ?? json['machineId'] ?? '')
          .toString(),
      machineCode:
          (machine['code'] ?? card['machineCode'] ?? json['machineCode'] ?? '')
              .toString(),
      machineName:
          (machine['name'] ?? card['machineName'] ?? json['machineName'] ?? '')
              .toString(),
      manufacturer: machine['manufacturer']?.toString(),
      model: machine['model']?.toString(),
      serialNumber: machine['serialNumber']?.toString(),
      ownershipType: machine['ownershipType'] != null
          ? MachineOwnershipType.fromApi(machine['ownershipType']?.toString())
          : null,
      machineStatus: machine['status'] != null
          ? MachineStatus.fromApi(machine['status']?.toString())
          : null,
      registerState: machine['registerState'] != null
          ? MachineRegisterState.fromApi(machine['registerState']?.toString())
          : null,
      siteName:
          (machine['siteName'] ?? card['siteName'] ?? json['siteName'])
              ?.toString(),
      categoryName: (machine['categoryName'] ??
              card['categoryName'] ??
              json['categoryName'])
          ?.toString(),
      cardStatus: (card['status'] ?? json['cardStatus'])?.toString(),
      qrValue: (card['qrValue'] ??
              card['token'] ??
              card['payload'] ??
              json['qrValue'])
          ?.toString(),
      qrImageUrl: rawImage.isEmpty
          ? null
          : (rawImage.startsWith('data:')
              ? rawImage
              : UploadedMediaFile.normalizeUrl(rawImage)),
      issuedAt: (card['issuedAt'] ??
              card['qrIssuedAt'] ??
              json['qrIssuedAt'] ??
              card['createdAt'])
          ?.toString(),
      revokedAt: (card['revokedAt'] ?? json['revokedAt'])?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        qrCardId,
        machineId,
        machineCode,
        machineName,
        manufacturer,
        model,
        serialNumber,
        ownershipType,
        machineStatus,
        registerState,
        siteName,
        categoryName,
        cardStatus,
        qrValue,
        qrImageUrl,
        issuedAt,
        revokedAt,
      ];
}

class CreateMachinePayload {
  final String idempotencyKey;
  final String departmentId;
  final String siteId;
  final String categoryId;
  final MachineOwnershipType ownershipType;
  final String name;
  final String? subcategory;
  final String? description;
  final String manufacturer;
  final String model;
  final int? manufacturingYear;
  final String serialNumber;
  final String? registrationNumber;
  final String? engineNumber;
  final String? chassisNumber;
  final String? vendorEquipmentRef;
  final Map<String, dynamic>? specifications;
  final String? capacityValue;
  final String? capacityUnit;
  final String? ratedPowerValue;
  final String? ratedPowerUnit;
  final MachineEnergyType energyType;
  final bool hasHourMeter;
  final bool hasOdometer;
  final String? initialHourMeterReading;
  final String? initialOdometerReading;
  final String? readingAt;
  final String? tankCapacityLitres;
  final String? workArea;
  final String? zone;
  final String? storageLocation;
  final String? plannedArrivalAt;
  final String receivedAt;
  final MachineReceiptSource receiptSource;
  final String? receiptReference;
  final MachineCondition initialCondition;
  final String? observedDamage;
  final String? conditionRemarks;
  final String? receivedByEmployeeId;
  final String? provenanceExplanation;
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
    this.subcategory,
    this.description,
    required this.manufacturer,
    required this.model,
    this.manufacturingYear,
    required this.serialNumber,
    this.registrationNumber,
    this.engineNumber,
    this.chassisNumber,
    this.vendorEquipmentRef,
    this.specifications,
    this.capacityValue,
    this.capacityUnit,
    this.ratedPowerValue,
    this.ratedPowerUnit,
    required this.energyType,
    required this.hasHourMeter,
    this.hasOdometer = false,
    this.initialHourMeterReading,
    this.initialOdometerReading,
    this.readingAt,
    this.tankCapacityLitres,
    this.workArea,
    this.zone,
    this.storageLocation,
    this.plannedArrivalAt,
    required this.receivedAt,
    required this.receiptSource,
    this.receiptReference,
    required this.initialCondition,
    this.observedDamage,
    this.conditionRemarks,
    this.receivedByEmployeeId,
    this.provenanceExplanation,
    this.owned,
    this.rented,
    this.provided,
  });

  bool get _hasAnyMeterReading =>
      (hasHourMeter &&
          initialHourMeterReading != null &&
          initialHourMeterReading!.isNotEmpty) ||
      (hasOdometer &&
          initialOdometerReading != null &&
          initialOdometerReading!.isNotEmpty);

  bool get _forbidsTankCapacity =>
      energyType == MachineEnergyType.none ||
      energyType == MachineEnergyType.manual;

  Map<String, dynamic> toJson() => {
        'idempotencyKey': idempotencyKey,
        'departmentId': departmentId,
        'siteId': siteId,
        'categoryId': categoryId,
        'ownershipType': ownershipType.apiValue,
        'name': name,
        if (subcategory != null && subcategory!.isNotEmpty)
          'subcategory': subcategory,
        if (description != null && description!.isNotEmpty)
          'description': description,
        if (manufacturer.isNotEmpty) 'manufacturer': manufacturer,
        if (model.isNotEmpty) 'model': model,
        if (manufacturingYear != null) 'manufacturingYear': manufacturingYear,
        if (serialNumber.isNotEmpty) 'serialNumber': serialNumber,
        if (registrationNumber != null && registrationNumber!.isNotEmpty)
          'registrationNumber': registrationNumber,
        if (engineNumber != null && engineNumber!.isNotEmpty)
          'engineNumber': engineNumber,
        if (chassisNumber != null && chassisNumber!.isNotEmpty)
          'chassisNumber': chassisNumber,
        if (vendorEquipmentRef != null && vendorEquipmentRef!.isNotEmpty)
          'vendorEquipmentRef': vendorEquipmentRef,
        if (specifications != null && specifications!.isNotEmpty)
          'specifications': specifications,
        if (capacityValue != null &&
            capacityValue!.isNotEmpty &&
            capacityUnit != null &&
            capacityUnit!.isNotEmpty) ...{
          'capacityValue': capacityValue,
          'capacityUnit': capacityUnit,
        },
        if (ratedPowerValue != null &&
            ratedPowerValue!.isNotEmpty &&
            ratedPowerUnit != null &&
            ratedPowerUnit!.isNotEmpty) ...{
          'ratedPowerValue': ratedPowerValue,
          'ratedPowerUnit': ratedPowerUnit,
        },
        'energyType': energyType.apiValue,
        'hasHourMeter': hasHourMeter,
        'hasOdometer': hasOdometer,
        if (hasHourMeter &&
            initialHourMeterReading != null &&
            initialHourMeterReading!.isNotEmpty)
          'initialHourMeterReading': initialHourMeterReading,
        if (hasOdometer &&
            initialOdometerReading != null &&
            initialOdometerReading!.isNotEmpty)
          'initialOdometerReading': initialOdometerReading,
        if (_hasAnyMeterReading && readingAt != null && readingAt!.isNotEmpty)
          'readingAt': readingAt,
        if (!_forbidsTankCapacity &&
            tankCapacityLitres != null &&
            tankCapacityLitres!.isNotEmpty)
          'tankCapacityLitres': tankCapacityLitres,
        if (workArea != null && workArea!.isNotEmpty) 'workArea': workArea,
        if (zone != null && zone!.isNotEmpty) 'zone': zone,
        if (storageLocation != null && storageLocation!.isNotEmpty)
          'storageLocation': storageLocation,
        if (plannedArrivalAt != null && plannedArrivalAt!.isNotEmpty)
          'plannedArrivalAt': plannedArrivalAt,
        if (receivedAt.isNotEmpty) 'receivedAt': receivedAt,
        'receiptSource': receiptSource.apiValue,
        if (receiptReference != null && receiptReference!.isNotEmpty)
          'receiptReference': receiptReference,
        'initialCondition': initialCondition.apiValue,
        if (observedDamage != null && observedDamage!.isNotEmpty)
          'observedDamage': observedDamage,
        if (conditionRemarks != null && conditionRemarks!.isNotEmpty)
          'conditionRemarks': conditionRemarks,
        if (receivedByEmployeeId != null && receivedByEmployeeId!.isNotEmpty)
          'receivedByEmployeeId': receivedByEmployeeId,
        if (provenanceExplanation != null && provenanceExplanation!.isNotEmpty)
          'provenanceExplanation': provenanceExplanation,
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
  final String? subcategory;
  final String? description;
  final String? manufacturer;
  final String? model;
  final int? manufacturingYear;
  final String? serialNumber;
  final String? registrationNumber;
  final String? engineNumber;
  final String? chassisNumber;
  final String? vendorEquipmentRef;
  final Map<String, dynamic>? specifications;
  final String? capacityValue;
  final String? capacityUnit;
  final String? ratedPowerValue;
  final String? ratedPowerUnit;
  final MachineEnergyType? energyType;
  final bool? hasHourMeter;
  final bool? hasOdometer;
  final String? initialHourMeterReading;
  final String? initialOdometerReading;
  final String? readingAt;
  final String? tankCapacityLitres;
  final String? workArea;
  final String? zone;
  final String? storageLocation;
  final String? plannedArrivalAt;
  final String? receivedAt;
  final MachineReceiptSource? receiptSource;
  final String? receiptReference;
  final MachineCondition? initialCondition;
  final String? observedDamage;
  final String? conditionRemarks;
  final String? receivedByEmployeeId;
  final String? provenanceExplanation;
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
    this.subcategory,
    this.description,
    this.manufacturer,
    this.model,
    this.manufacturingYear,
    this.serialNumber,
    this.registrationNumber,
    this.engineNumber,
    this.chassisNumber,
    this.vendorEquipmentRef,
    this.specifications,
    this.capacityValue,
    this.capacityUnit,
    this.ratedPowerValue,
    this.ratedPowerUnit,
    this.energyType,
    this.hasHourMeter,
    this.hasOdometer,
    this.initialHourMeterReading,
    this.initialOdometerReading,
    this.readingAt,
    this.tankCapacityLitres,
    this.workArea,
    this.zone,
    this.storageLocation,
    this.plannedArrivalAt,
    this.receivedAt,
    this.receiptSource,
    this.receiptReference,
    this.initialCondition,
    this.observedDamage,
    this.conditionRemarks,
    this.receivedByEmployeeId,
    this.provenanceExplanation,
    this.owned,
    this.rented,
    this.provided,
  });

  bool get _forbidsTankCapacity =>
      energyType == MachineEnergyType.none ||
      energyType == MachineEnergyType.manual;

  Map<String, dynamic> toJson() => {
        'expectedVersion': expectedVersion,
        if (departmentId != null) 'departmentId': departmentId,
        if (siteId != null) 'siteId': siteId,
        if (categoryId != null) 'categoryId': categoryId,
        if (ownershipType != null) 'ownershipType': ownershipType!.apiValue,
        if (name != null) 'name': name,
        if (subcategory != null && subcategory!.isNotEmpty)
          'subcategory': subcategory,
        if (description != null && description!.isNotEmpty)
          'description': description,
        if (manufacturer != null) 'manufacturer': manufacturer,
        if (model != null) 'model': model,
        if (manufacturingYear != null) 'manufacturingYear': manufacturingYear,
        if (serialNumber != null) 'serialNumber': serialNumber,
        if (registrationNumber != null && registrationNumber!.isNotEmpty)
          'registrationNumber': registrationNumber,
        if (engineNumber != null && engineNumber!.isNotEmpty)
          'engineNumber': engineNumber,
        if (chassisNumber != null && chassisNumber!.isNotEmpty)
          'chassisNumber': chassisNumber,
        if (vendorEquipmentRef != null && vendorEquipmentRef!.isNotEmpty)
          'vendorEquipmentRef': vendorEquipmentRef,
        if (specifications != null && specifications!.isNotEmpty)
          'specifications': specifications,
        if (capacityValue != null &&
            capacityValue!.isNotEmpty &&
            capacityUnit != null &&
            capacityUnit!.isNotEmpty) ...{
          'capacityValue': capacityValue,
          'capacityUnit': capacityUnit,
        },
        if (ratedPowerValue != null &&
            ratedPowerValue!.isNotEmpty &&
            ratedPowerUnit != null &&
            ratedPowerUnit!.isNotEmpty) ...{
          'ratedPowerValue': ratedPowerValue,
          'ratedPowerUnit': ratedPowerUnit,
        },
        if (energyType != null) 'energyType': energyType!.apiValue,
        if (hasHourMeter != null) 'hasHourMeter': hasHourMeter,
        if (hasOdometer != null) 'hasOdometer': hasOdometer,
        if (initialHourMeterReading != null &&
            initialHourMeterReading!.isNotEmpty)
          'initialHourMeterReading': initialHourMeterReading,
        if (initialOdometerReading != null &&
            initialOdometerReading!.isNotEmpty)
          'initialOdometerReading': initialOdometerReading,
        if (readingAt != null && readingAt!.isNotEmpty) 'readingAt': readingAt,
        if (!_forbidsTankCapacity &&
            tankCapacityLitres != null &&
            tankCapacityLitres!.isNotEmpty)
          'tankCapacityLitres': tankCapacityLitres,
        if (workArea != null && workArea!.isNotEmpty) 'workArea': workArea,
        if (zone != null && zone!.isNotEmpty) 'zone': zone,
        if (storageLocation != null && storageLocation!.isNotEmpty)
          'storageLocation': storageLocation,
        if (plannedArrivalAt != null && plannedArrivalAt!.isNotEmpty)
          'plannedArrivalAt': plannedArrivalAt,
        if (receivedAt != null && receivedAt!.isNotEmpty)
          'receivedAt': receivedAt,
        if (receiptSource != null) 'receiptSource': receiptSource!.apiValue,
        if (receiptReference != null && receiptReference!.isNotEmpty)
          'receiptReference': receiptReference,
        if (initialCondition != null)
          'initialCondition': initialCondition!.apiValue,
        if (observedDamage != null && observedDamage!.isNotEmpty)
          'observedDamage': observedDamage,
        if (conditionRemarks != null && conditionRemarks!.isNotEmpty)
          'conditionRemarks': conditionRemarks,
        if (receivedByEmployeeId != null && receivedByEmployeeId!.isNotEmpty)
          'receivedByEmployeeId': receivedByEmployeeId,
        if (provenanceExplanation != null && provenanceExplanation!.isNotEmpty)
          'provenanceExplanation': provenanceExplanation,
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
