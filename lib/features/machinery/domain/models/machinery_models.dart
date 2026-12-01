import 'package:equatable/equatable.dart';

enum MachineryOwnership {
  company(label: 'Company-Owned'),
  rented(label: 'Rented'),
  client(label: 'Client-Provided'),
  subcontractor(label: 'Subcontractor-Provided');

  final String label;
  const MachineryOwnership({required this.label});
}

enum MachineryStatus {
  available(label: 'Available'),
  running(label: 'Running'),
  reserved(label: 'Reserved'),
  underMaintenance(label: 'Maintenance'),
  breakdown(label: 'Breakdown'),
  idle(label: 'Idle');

  final String label;
  const MachineryStatus({required this.label});
}

enum MachineryCondition {
  good(label: 'Good'),
  fair(label: 'Fair'),
  damaged(label: 'Damaged / Needs Service');

  final String label;
  const MachineryCondition({required this.label});
}

enum MachineryCategory {
  excavator(label: 'Excavator'),
  jcbBackhoe(label: 'JCB / Backhoe Loader'),
  hydraCrane(label: 'Hydra Crane'),
  towerCrane(label: 'Tower Crane'),
  transitMixer(label: 'Transit Mixer'),
  concretePump(label: 'Concrete Pump'),
  roadRoller(label: 'Road Roller'),
  compactor(label: 'Plate Compactor'),
  generator(label: 'Diesel Generator'),
  forklift(label: 'Forklift'),
  dumper(label: 'Tipper / Dumper'),
  other(label: 'Specialized Machinery');

  final String label;
  const MachineryCategory({required this.label});
}

enum BookingRequestStatus {
  draft(label: 'Draft'),
  submitted(label: 'Submitted'),
  pendingReview(label: 'Pending Review'),
  accepted(label: 'Accepted'),
  partiallyAccepted(label: 'Partially Accepted'),
  rejected(label: 'Rejected'),
  allocated(label: 'Allocated'),
  inProgress(label: 'In Progress'),
  completed(label: 'Completed'),
  cancelled(label: 'Cancelled');

  final String label;
  const BookingRequestStatus({required this.label});
}

enum BookingPriority {
  normal(label: 'Normal'),
  high(label: 'High'),
  urgent(label: 'Urgent / Critical');

  final String label;
  const BookingPriority({required this.label});
}

enum InspectionResult {
  good(label: 'Good'),
  notGood(label: 'Not Good'),
  requiresAttention(label: 'Requires Attention'),
  failed(label: 'Failed / Safety Lockout');

  final String label;
  const InspectionResult({required this.label});
}

enum BreakdownCategory {
  engine(label: 'Engine System'),
  hydraulic(label: 'Hydraulic System'),
  electrical(label: 'Electrical System'),
  mechanical(label: 'Mechanical / Transmission'),
  tyreTrack(label: 'Tyres / Tracks'),
  coolingSystem(label: 'Cooling / Radiator'),
  fuelSystem(label: 'Fuel System'),
  attachment(label: 'Boom / Bucket / Attachments'),
  other(label: 'Other Issues');

  final String label;
  const BreakdownCategory({required this.label});
}

enum MaintenanceType {
  preventive(label: 'Preventive Maintenance'),
  corrective(label: 'Corrective Repair'),
  emergencyRepair(label: 'Emergency Breakdown'),
  periodicService(label: 'Periodic Scheduled Service');

  final String label;
  const MaintenanceType({required this.label});
}

enum MaintenanceStatus {
  scheduled(label: 'Scheduled'),
  inProgress(label: 'In Progress'),
  completed(label: 'Completed / Released'),
  cancelled(label: 'Cancelled');

  final String label;
  const MaintenanceStatus({required this.label});
}

enum FuelRequestStatus {
  pending(label: 'Pending Approval'),
  approved(label: 'Approved'),
  partiallyApproved(label: 'Partially Approved'),
  rejected(label: 'Rejected'),
  issued(label: 'Fuel Issued');

  final String label;
  const FuelRequestStatus({required this.label});
}

class RentedDetails extends Equatable {
  final String vendorName;
  final String vendorContact;
  final String agreementNo;
  final DateTime startDate;
  final DateTime endDate;
  final double rentalRate;
  final String rateType;
  final double minBillingHours;
  final double overtimeRate;
  final bool isOffHired;
  final DateTime? offHireDate;

  const RentedDetails({
    required this.vendorName,
    required this.vendorContact,
    required this.agreementNo,
    required this.startDate,
    required this.endDate,
    required this.rentalRate,
    this.rateType = 'Monthly',
    this.minBillingHours = 200,
    this.overtimeRate = 0,
    this.isOffHired = false,
    this.offHireDate,
  });

  RentedDetails copyWith({
    String? vendorName,
    String? vendorContact,
    String? agreementNo,
    DateTime? startDate,
    DateTime? endDate,
    double? rentalRate,
    String? rateType,
    double? minBillingHours,
    double? overtimeRate,
    bool? isOffHired,
    DateTime? offHireDate,
  }) {
    return RentedDetails(
      vendorName: vendorName ?? this.vendorName,
      vendorContact: vendorContact ?? this.vendorContact,
      agreementNo: agreementNo ?? this.agreementNo,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      rentalRate: rentalRate ?? this.rentalRate,
      rateType: rateType ?? this.rateType,
      minBillingHours: minBillingHours ?? this.minBillingHours,
      overtimeRate: overtimeRate ?? this.overtimeRate,
      isOffHired: isOffHired ?? this.isOffHired,
      offHireDate: offHireDate ?? this.offHireDate,
    );
  }

  @override
  List<Object?> get props => [
        vendorName,
        vendorContact,
        agreementNo,
        startDate,
        endDate,
        rentalRate,
        rateType,
        minBillingHours,
        overtimeRate,
        isOffHired,
        offHireDate,
      ];
}

class MachineryAsset extends Equatable {
  final String id;
  final String machineCode;
  final String machineName;
  final MachineryCategory category;
  final String brand;
  final String model;
  final String serialNumber;
  final String registrationNumber;
  final MachineryOwnership ownership;
  final MachineryCondition condition;
  final MachineryStatus status;
  final String currentProject;
  final String currentSite;
  final String currentWorkLocation;
  final String currentOperator;
  final double hourMeterReading;
  final double odometerReading;
  final double fuelTankCapacityLiters;
  final double currentFuelLevelPercent;
  final RentedDetails? rentedDetails;
  final String imageUrl;
  final List<String> imagePaths;
  final bool isBlockedForInspection;
  final String blockReason;
  final DateTime? lastInspectionDate;
  final DateTime? nextServiceDueDate;

  const MachineryAsset({
    required this.id,
    required this.machineCode,
    required this.machineName,
    required this.category,
    required this.brand,
    required this.model,
    required this.serialNumber,
    required this.registrationNumber,
    required this.ownership,
    this.condition = MachineryCondition.good,
    this.status = MachineryStatus.available,
    required this.currentProject,
    required this.currentSite,
    this.currentWorkLocation = 'Central Plant Yard',
    this.currentOperator = 'Unassigned',
    required this.hourMeterReading,
    this.odometerReading = 0.0,
    this.fuelTankCapacityLiters = 150.0,
    this.currentFuelLevelPercent = 75.0,
    this.rentedDetails,
    this.imageUrl = '',
    this.imagePaths = const [],
    this.isBlockedForInspection = false,
    this.blockReason = '',
    this.lastInspectionDate,
    this.nextServiceDueDate,
  });

  MachineryAsset copyWith({
    String? id,
    String? machineCode,
    String? machineName,
    MachineryCategory? category,
    String? brand,
    String? model,
    String? serialNumber,
    String? registrationNumber,
    MachineryOwnership? ownership,
    MachineryCondition? condition,
    MachineryStatus? status,
    String? currentProject,
    String? currentSite,
    String? currentWorkLocation,
    String? currentOperator,
    double? hourMeterReading,
    double? odometerReading,
    double? fuelTankCapacityLiters,
    double? currentFuelLevelPercent,
    RentedDetails? rentedDetails,
    String? imageUrl,
    List<String>? imagePaths,
    bool? isBlockedForInspection,
    String? blockReason,
    DateTime? lastInspectionDate,
    DateTime? nextServiceDueDate,
  }) {
    return MachineryAsset(
      id: id ?? this.id,
      machineCode: machineCode ?? this.machineCode,
      machineName: machineName ?? this.machineName,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      ownership: ownership ?? this.ownership,
      condition: condition ?? this.condition,
      status: status ?? this.status,
      currentProject: currentProject ?? this.currentProject,
      currentSite: currentSite ?? this.currentSite,
      currentWorkLocation: currentWorkLocation ?? this.currentWorkLocation,
      currentOperator: currentOperator ?? this.currentOperator,
      hourMeterReading: hourMeterReading ?? this.hourMeterReading,
      odometerReading: odometerReading ?? this.odometerReading,
      fuelTankCapacityLiters:
          fuelTankCapacityLiters ?? this.fuelTankCapacityLiters,
      currentFuelLevelPercent:
          currentFuelLevelPercent ?? this.currentFuelLevelPercent,
      rentedDetails: rentedDetails ?? this.rentedDetails,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePaths: imagePaths ?? this.imagePaths,
      isBlockedForInspection:
          isBlockedForInspection ?? this.isBlockedForInspection,
      blockReason: blockReason ?? this.blockReason,
      lastInspectionDate: lastInspectionDate ?? this.lastInspectionDate,
      nextServiceDueDate: nextServiceDueDate ?? this.nextServiceDueDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        machineCode,
        machineName,
        category,
        brand,
        model,
        serialNumber,
        registrationNumber,
        ownership,
        condition,
        status,
        currentProject,
        currentSite,
        currentWorkLocation,
        currentOperator,
        hourMeterReading,
        odometerReading,
        fuelTankCapacityLiters,
        currentFuelLevelPercent,
        rentedDetails,
        imageUrl,
        imagePaths,
        isBlockedForInspection,
        blockReason,
        lastInspectionDate,
        nextServiceDueDate,
      ];
}

class MachineBookingRequest extends Equatable {
  final String id;
  final String requestNo;
  final String requestingDepartment;
  final String requestedBy;
  final String project;
  final String site;
  final MachineryCategory machineCategory;
  final String? specificMachineId;
  final String? specificMachineName;
  final DateTime requiredDate;
  final String startTime;
  final String endTime;
  final double expectedDurationHours;
  final String workLocation;
  final String workDescription;
  final bool operatorRequired;
  final BookingPriority priority;
  final BookingRequestStatus status;
  final String rejectionReason;
  final DateTime submissionTime;

  const MachineBookingRequest({
    required this.id,
    required this.requestNo,
    this.requestingDepartment = 'Site Engineering',
    required this.requestedBy,
    required this.project,
    required this.site,
    required this.machineCategory,
    this.specificMachineId,
    this.specificMachineName,
    required this.requiredDate,
    required this.startTime,
    required this.endTime,
    required this.expectedDurationHours,
    required this.workLocation,
    required this.workDescription,
    this.operatorRequired = true,
    this.priority = BookingPriority.normal,
    this.status = BookingRequestStatus.pendingReview,
    this.rejectionReason = '',
    required this.submissionTime,
  });

  MachineBookingRequest copyWith({
    String? id,
    String? requestNo,
    String? requestingDepartment,
    String? requestedBy,
    String? project,
    String? site,
    MachineryCategory? machineCategory,
    String? specificMachineId,
    String? specificMachineName,
    DateTime? requiredDate,
    String? startTime,
    String? endTime,
    double? expectedDurationHours,
    String? workLocation,
    String? workDescription,
    bool? operatorRequired,
    BookingPriority? priority,
    BookingRequestStatus? status,
    String? rejectionReason,
    DateTime? submissionTime,
  }) {
    return MachineBookingRequest(
      id: id ?? this.id,
      requestNo: requestNo ?? this.requestNo,
      requestingDepartment: requestingDepartment ?? this.requestingDepartment,
      requestedBy: requestedBy ?? this.requestedBy,
      project: project ?? this.project,
      site: site ?? this.site,
      machineCategory: machineCategory ?? this.machineCategory,
      specificMachineId: specificMachineId ?? this.specificMachineId,
      specificMachineName: specificMachineName ?? this.specificMachineName,
      requiredDate: requiredDate ?? this.requiredDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      expectedDurationHours:
          expectedDurationHours ?? this.expectedDurationHours,
      workLocation: workLocation ?? this.workLocation,
      workDescription: workDescription ?? this.workDescription,
      operatorRequired: operatorRequired ?? this.operatorRequired,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      submissionTime: submissionTime ?? this.submissionTime,
    );
  }

  @override
  List<Object?> get props => [
        id,
        requestNo,
        requestingDepartment,
        requestedBy,
        project,
        site,
        machineCategory,
        specificMachineId,
        specificMachineName,
        requiredDate,
        startTime,
        endTime,
        expectedDurationHours,
        workLocation,
        workDescription,
        operatorRequired,
        priority,
        status,
        rejectionReason,
        submissionTime,
      ];
}

class MachineAllocation extends Equatable {
  final String id;
  final String allocationNo;
  final String requestId;
  final String machineId;
  final String machineName;
  final String operatorName;
  final String operatorPhone;
  final String supervisorName;
  final String site;
  final String workLocation;
  final DateTime allocationDate;
  final String startTime;
  final String endTime;
  final String fuelResponsibility;
  final bool arrivalConfirmed;
  final DateTime? arrivalTime;

  const MachineAllocation({
    required this.id,
    required this.allocationNo,
    required this.requestId,
    required this.machineId,
    required this.machineName,
    required this.operatorName,
    this.operatorPhone = '',
    required this.supervisorName,
    required this.site,
    required this.workLocation,
    required this.allocationDate,
    required this.startTime,
    required this.endTime,
    this.fuelResponsibility = 'Company Site Store',
    this.arrivalConfirmed = false,
    this.arrivalTime,
  });

  MachineAllocation copyWith({
    String? id,
    String? allocationNo,
    String? requestId,
    String? machineId,
    String? machineName,
    String? operatorName,
    String? operatorPhone,
    String? supervisorName,
    String? site,
    String? workLocation,
    DateTime? allocationDate,
    String? startTime,
    String? endTime,
    String? fuelResponsibility,
    bool? arrivalConfirmed,
    DateTime? arrivalTime,
  }) {
    return MachineAllocation(
      id: id ?? this.id,
      allocationNo: allocationNo ?? this.allocationNo,
      requestId: requestId ?? this.requestId,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      operatorName: operatorName ?? this.operatorName,
      operatorPhone: operatorPhone ?? this.operatorPhone,
      supervisorName: supervisorName ?? this.supervisorName,
      site: site ?? this.site,
      workLocation: workLocation ?? this.workLocation,
      allocationDate: allocationDate ?? this.allocationDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      fuelResponsibility: fuelResponsibility ?? this.fuelResponsibility,
      arrivalConfirmed: arrivalConfirmed ?? this.arrivalConfirmed,
      arrivalTime: arrivalTime ?? this.arrivalTime,
    );
  }

  @override
  List<Object?> get props => [
        id,
        allocationNo,
        requestId,
        machineId,
        machineName,
        operatorName,
        operatorPhone,
        supervisorName,
        site,
        workLocation,
        allocationDate,
        startTime,
        endTime,
        fuelResponsibility,
        arrivalConfirmed,
        arrivalTime,
      ];
}

class MachineOperationRecord extends Equatable {
  final String id;
  final String machineId;
  final String machineName;
  final String allocationId;
  final String operatorName;
  final DateTime startDateTime;
  final DateTime? endDateTime;
  final double startingHourMeter;
  final double? endingHourMeter;
  final double startingFuelPercent;
  final double? endingFuelPercent;
  final String workDescription;
  final String workCompleted;
  final double workQuantity;
  final String workUnit;
  final bool isClosed;
  final MachineryCondition closingCondition;
  final String remarks;

  const MachineOperationRecord({
    required this.id,
    required this.machineId,
    required this.machineName,
    required this.allocationId,
    required this.operatorName,
    required this.startDateTime,
    this.endDateTime,
    required this.startingHourMeter,
    this.endingHourMeter,
    required this.startingFuelPercent,
    this.endingFuelPercent,
    required this.workDescription,
    this.workCompleted = '',
    this.workQuantity = 0.0,
    this.workUnit = 'Hours',
    this.isClosed = false,
    this.closingCondition = MachineryCondition.good,
    this.remarks = '',
  });

  double get netRunningHours {
    if (endingHourMeter != null && endingHourMeter! >= startingHourMeter) {
      return double.parse(
          (endingHourMeter! - startingHourMeter).toStringAsFixed(2));
    }
    if (endDateTime != null) {
      final diff = endDateTime!.difference(startDateTime).inMinutes / 60.0;
      return double.parse(diff.toStringAsFixed(2));
    }
    return 0.0;
  }

  MachineOperationRecord copyWith({
    String? id,
    String? machineId,
    String? machineName,
    String? allocationId,
    String? operatorName,
    DateTime? startDateTime,
    DateTime? endDateTime,
    double? startingHourMeter,
    double? endingHourMeter,
    double? startingFuelPercent,
    double? endingFuelPercent,
    String? workDescription,
    String? workCompleted,
    double? workQuantity,
    String? workUnit,
    bool? isClosed,
    MachineryCondition? closingCondition,
    String? remarks,
  }) {
    return MachineOperationRecord(
      id: id ?? this.id,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      allocationId: allocationId ?? this.allocationId,
      operatorName: operatorName ?? this.operatorName,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      startingHourMeter: startingHourMeter ?? this.startingHourMeter,
      endingHourMeter: endingHourMeter ?? this.endingHourMeter,
      startingFuelPercent: startingFuelPercent ?? this.startingFuelPercent,
      endingFuelPercent: endingFuelPercent ?? this.endingFuelPercent,
      workDescription: workDescription ?? this.workDescription,
      workCompleted: workCompleted ?? this.workCompleted,
      workQuantity: workQuantity ?? this.workQuantity,
      workUnit: workUnit ?? this.workUnit,
      isClosed: isClosed ?? this.isClosed,
      closingCondition: closingCondition ?? this.closingCondition,
      remarks: remarks ?? this.remarks,
    );
  }

  @override
  List<Object?> get props => [
        id,
        machineId,
        machineName,
        allocationId,
        operatorName,
        startDateTime,
        endDateTime,
        startingHourMeter,
        endingHourMeter,
        startingFuelPercent,
        endingFuelPercent,
        workDescription,
        workCompleted,
        workQuantity,
        workUnit,
        isClosed,
        closingCondition,
        remarks,
      ];
}

class DieselRequest extends Equatable {
  final String id;
  final String requestNo;
  final String machineId;
  final String machineName;
  final String operatorName;
  final String project;
  final String site;
  final double currentFuelPercent;
  final double requestedQuantityLiters;
  final double? approvedQuantityLiters;
  final String purpose;
  final DateTime requestDate;
  final BookingPriority priority;
  final double meterReading;
  final FuelRequestStatus status;
  final String approverName;
  final String rejectionReason;

  const DieselRequest({
    required this.id,
    required this.requestNo,
    required this.machineId,
    required this.machineName,
    required this.operatorName,
    required this.project,
    required this.site,
    required this.currentFuelPercent,
    required this.requestedQuantityLiters,
    this.approvedQuantityLiters,
    this.purpose = 'Routine Earthwork Excavation Operations',
    required this.requestDate,
    this.priority = BookingPriority.normal,
    required this.meterReading,
    this.status = FuelRequestStatus.pending,
    this.approverName = '',
    this.rejectionReason = '',
  });

  DieselRequest copyWith({
    String? id,
    String? requestNo,
    String? machineId,
    String? machineName,
    String? operatorName,
    String? project,
    String? site,
    double? currentFuelPercent,
    double? requestedQuantityLiters,
    double? approvedQuantityLiters,
    String? purpose,
    DateTime? requestDate,
    BookingPriority? priority,
    double? meterReading,
    FuelRequestStatus? status,
    String? approverName,
    String? rejectionReason,
  }) {
    return DieselRequest(
      id: id ?? this.id,
      requestNo: requestNo ?? this.requestNo,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      operatorName: operatorName ?? this.operatorName,
      project: project ?? this.project,
      site: site ?? this.site,
      currentFuelPercent: currentFuelPercent ?? this.currentFuelPercent,
      requestedQuantityLiters:
          requestedQuantityLiters ?? this.requestedQuantityLiters,
      approvedQuantityLiters:
          approvedQuantityLiters ?? this.approvedQuantityLiters,
      purpose: purpose ?? this.purpose,
      requestDate: requestDate ?? this.requestDate,
      priority: priority ?? this.priority,
      meterReading: meterReading ?? this.meterReading,
      status: status ?? this.status,
      approverName: approverName ?? this.approverName,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  @override
  List<Object?> get props => [
        id,
        requestNo,
        machineId,
        machineName,
        operatorName,
        project,
        site,
        currentFuelPercent,
        requestedQuantityLiters,
        approvedQuantityLiters,
        purpose,
        requestDate,
        priority,
        meterReading,
        status,
        approverName,
        rejectionReason,
      ];
}

class DieselIssueVoucher extends Equatable {
  final String id;
  final String voucherNo;
  final String requestId;
  final String machineId;
  final String machineName;
  final String operatorName;
  final double issuedQuantityLiters;
  final DateTime issueDateTime;
  final String issuedBy;
  final double meterReading;
  final String slipReceiptNo;
  final String remarks;

  const DieselIssueVoucher({
    required this.id,
    required this.voucherNo,
    required this.requestId,
    required this.machineId,
    required this.machineName,
    required this.operatorName,
    required this.issuedQuantityLiters,
    required this.issueDateTime,
    required this.issuedBy,
    required this.meterReading,
    this.slipReceiptNo = '',
    this.remarks = '',
  });

  @override
  List<Object?> get props => [
        id,
        voucherNo,
        requestId,
        machineId,
        machineName,
        operatorName,
        issuedQuantityLiters,
        issueDateTime,
        issuedBy,
        meterReading,
        slipReceiptNo,
        remarks,
      ];
}

class MachineInspectionRecord extends Equatable {
  final String id;
  final String machineId;
  final String machineName;
  final String inspectorName;
  final String operatorName;
  final DateTime inspectionDateTime;
  final double hourMeter;
  final MachineryCondition overallCondition;
  final InspectionResult result;
  final List<String> passedItems;
  final List<String> failedItems;
  final String remarks;
  final bool requiresSafetyLockout;

  const MachineInspectionRecord({
    required this.id,
    required this.machineId,
    required this.machineName,
    required this.inspectorName,
    required this.operatorName,
    required this.inspectionDateTime,
    required this.hourMeter,
    this.overallCondition = MachineryCondition.good,
    required this.result,
    this.passedItems = const [],
    this.failedItems = const [],
    this.remarks = '',
    this.requiresSafetyLockout = false,
  });

  @override
  List<Object?> get props => [
        id,
        machineId,
        machineName,
        inspectorName,
        operatorName,
        inspectionDateTime,
        hourMeter,
        overallCondition,
        result,
        passedItems,
        failedItems,
        remarks,
        requiresSafetyLockout,
      ];
}

class MachineBreakdownTicket extends Equatable {
  final String id;
  final String ticketNo;
  final String machineId;
  final String machineName;
  final String reportedBy;
  final String operatorName;
  final String project;
  final String site;
  final DateTime breakdownDateTime;
  final double meterReading;
  final BreakdownCategory category;
  final String problemDescription;
  final bool isResolved;
  final String resolutionNotes;
  final DateTime? resolvedDateTime;

  const MachineBreakdownTicket({
    required this.id,
    required this.ticketNo,
    required this.machineId,
    required this.machineName,
    required this.reportedBy,
    required this.operatorName,
    required this.project,
    required this.site,
    required this.breakdownDateTime,
    required this.meterReading,
    required this.category,
    required this.problemDescription,
    this.isResolved = false,
    this.resolutionNotes = '',
    this.resolvedDateTime,
  });

  MachineBreakdownTicket copyWith({
    String? id,
    String? ticketNo,
    String? machineId,
    String? machineName,
    String? reportedBy,
    String? operatorName,
    String? project,
    String? site,
    DateTime? breakdownDateTime,
    double? meterReading,
    BreakdownCategory? category,
    String? problemDescription,
    bool? isResolved,
    String? resolutionNotes,
    DateTime? resolvedDateTime,
  }) {
    return MachineBreakdownTicket(
      id: id ?? this.id,
      ticketNo: ticketNo ?? this.ticketNo,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      reportedBy: reportedBy ?? this.reportedBy,
      operatorName: operatorName ?? this.operatorName,
      project: project ?? this.project,
      site: site ?? this.site,
      breakdownDateTime: breakdownDateTime ?? this.breakdownDateTime,
      meterReading: meterReading ?? this.meterReading,
      category: category ?? this.category,
      problemDescription: problemDescription ?? this.problemDescription,
      isResolved: isResolved ?? this.isResolved,
      resolutionNotes: resolutionNotes ?? this.resolutionNotes,
      resolvedDateTime: resolvedDateTime ?? this.resolvedDateTime,
    );
  }

  @override
  List<Object?> get props => [
        id,
        ticketNo,
        machineId,
        machineName,
        reportedBy,
        operatorName,
        project,
        site,
        breakdownDateTime,
        meterReading,
        category,
        problemDescription,
        isResolved,
        resolutionNotes,
        resolvedDateTime,
      ];
}

class MaintenanceJob extends Equatable {
  final String id;
  final String jobNo;
  final String machineId;
  final String machineName;
  final MaintenanceType type;
  final String reportedProblem;
  final String requiredWork;
  final String technicianName;
  final DateTime scheduledDate;
  final DateTime? completedDate;
  final double estimatedCost;
  final double actualCost;
  final List<String> partsReplaced;
  final MaintenanceStatus status;
  final String remarks;

  const MaintenanceJob({
    required this.id,
    required this.jobNo,
    required this.machineId,
    required this.machineName,
    required this.type,
    required this.reportedProblem,
    required this.requiredWork,
    required this.technicianName,
    required this.scheduledDate,
    this.completedDate,
    this.estimatedCost = 0.0,
    this.actualCost = 0.0,
    this.partsReplaced = const [],
    this.status = MaintenanceStatus.scheduled,
    this.remarks = '',
  });

  MaintenanceJob copyWith({
    String? id,
    String? jobNo,
    String? machineId,
    String? machineName,
    MaintenanceType? type,
    String? reportedProblem,
    String? requiredWork,
    String? technicianName,
    DateTime? scheduledDate,
    DateTime? completedDate,
    double? estimatedCost,
    double? actualCost,
    List<String>? partsReplaced,
    MaintenanceStatus? status,
    String? remarks,
  }) {
    return MaintenanceJob(
      id: id ?? this.id,
      jobNo: jobNo ?? this.jobNo,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      type: type ?? this.type,
      reportedProblem: reportedProblem ?? this.reportedProblem,
      requiredWork: requiredWork ?? this.requiredWork,
      technicianName: technicianName ?? this.technicianName,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      completedDate: completedDate ?? this.completedDate,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      actualCost: actualCost ?? this.actualCost,
      partsReplaced: partsReplaced ?? this.partsReplaced,
      status: status ?? this.status,
      remarks: remarks ?? this.remarks,
    );
  }

  @override
  List<Object?> get props => [
        id,
        jobNo,
        machineId,
        machineName,
        type,
        reportedProblem,
        requiredWork,
        technicianName,
        scheduledDate,
        completedDate,
        estimatedCost,
        actualCost,
        partsReplaced,
        status,
        remarks,
      ];
}

class OperatorProfile extends Equatable {
  final String id;
  final String operatorCode;
  final String name;
  final String mobileNumber;
  final String licenseNumber;
  final String licenseType;
  final DateTime licenseExpiryDate;
  final int experienceYears;
  final List<MachineryCategory> qualifiedCategories;
  final String currentProject;
  final String currentSite;
  final bool isActive;

  const OperatorProfile({
    required this.id,
    required this.operatorCode,
    required this.name,
    required this.mobileNumber,
    required this.licenseNumber,
    required this.licenseType,
    required this.licenseExpiryDate,
    required this.experienceYears,
    required this.qualifiedCategories,
    required this.currentProject,
    required this.currentSite,
    this.isActive = true,
  });

  OperatorProfile copyWith({
    String? id,
    String? operatorCode,
    String? name,
    String? mobileNumber,
    String? licenseNumber,
    String? licenseType,
    DateTime? licenseExpiryDate,
    int? experienceYears,
    List<MachineryCategory>? qualifiedCategories,
    String? currentProject,
    String? currentSite,
    bool? isActive,
  }) {
    return OperatorProfile(
      id: id ?? this.id,
      operatorCode: operatorCode ?? this.operatorCode,
      name: name ?? this.name,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseType: licenseType ?? this.licenseType,
      licenseExpiryDate: licenseExpiryDate ?? this.licenseExpiryDate,
      experienceYears: experienceYears ?? this.experienceYears,
      qualifiedCategories: qualifiedCategories ?? this.qualifiedCategories,
      currentProject: currentProject ?? this.currentProject,
      currentSite: currentSite ?? this.currentSite,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
        id,
        operatorCode,
        name,
        mobileNumber,
        licenseNumber,
        licenseType,
        licenseExpiryDate,
        experienceYears,
        qualifiedCategories,
        currentProject,
        currentSite,
        isActive,
      ];
}

class MachineryTransfer extends Equatable {
  final String id;
  final String transferNo;
  final String machineId;
  final String machineName;
  final String sourceProject;
  final String sourceSite;
  final String destinationProject;
  final String destinationSite;
  final String requestedBy;
  final DateTime transferDate;
  final String reason;
  final String status;
  final DateTime? arrivalDate;

  const MachineryTransfer({
    required this.id,
    required this.transferNo,
    required this.machineId,
    required this.machineName,
    required this.sourceProject,
    required this.sourceSite,
    required this.destinationProject,
    required this.destinationSite,
    required this.requestedBy,
    required this.transferDate,
    required this.reason,
    this.status = 'In-Transit',
    this.arrivalDate,
  });

  MachineryTransfer copyWith({
    String? id,
    String? transferNo,
    String? machineId,
    String? machineName,
    String? sourceProject,
    String? sourceSite,
    String? destinationProject,
    String? destinationSite,
    String? requestedBy,
    DateTime? transferDate,
    String? reason,
    String? status,
    DateTime? arrivalDate,
  }) {
    return MachineryTransfer(
      id: id ?? this.id,
      transferNo: transferNo ?? this.transferNo,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      sourceProject: sourceProject ?? this.sourceProject,
      sourceSite: sourceSite ?? this.sourceSite,
      destinationProject: destinationProject ?? this.destinationProject,
      destinationSite: destinationSite ?? this.destinationSite,
      requestedBy: requestedBy ?? this.requestedBy,
      transferDate: transferDate ?? this.transferDate,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      arrivalDate: arrivalDate ?? this.arrivalDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        transferNo,
        machineId,
        machineName,
        sourceProject,
        sourceSite,
        destinationProject,
        destinationSite,
        requestedBy,
        transferDate,
        reason,
        status,
        arrivalDate,
      ];
}

enum DocumentCategory {
  rc('Registration Certificate'),
  insurance('Insurance Policy'),
  fitness('Fitness Certificate'),
  puc('Pollution Under Control (PUC)'),
  permit('Road / Site Permit'),
  rentalAgreement('Rental Agreement'),
  taxToken('Road Tax Receipt'),
  warranty('Warranty Document');

  final String label;
  const DocumentCategory(this.label);
}

class MachineryComplianceDocument extends Equatable {
  final String id;
  final String machineId;
  final String machineName;
  final String documentNo;
  final DocumentCategory category;
  final String issuingAuthority;
  final DateTime issueDate;
  final DateTime expiryDate;
  final String fileUrl;
  final bool isMandatory;
  final String remarks;

  const MachineryComplianceDocument({
    required this.id,
    required this.machineId,
    required this.machineName,
    required this.documentNo,
    required this.category,
    required this.issuingAuthority,
    required this.issueDate,
    required this.expiryDate,
    this.fileUrl = '',
    this.isMandatory = true,
    this.remarks = '',
  });

  bool get isExpired => DateTime.now().isAfter(expiryDate);
  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;

  MachineryComplianceDocument copyWith({
    String? id,
    String? machineId,
    String? machineName,
    String? documentNo,
    DocumentCategory? category,
    String? issuingAuthority,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? fileUrl,
    bool? isMandatory,
    String? remarks,
  }) {
    return MachineryComplianceDocument(
      id: id ?? this.id,
      machineId: machineId ?? this.machineId,
      machineName: machineName ?? this.machineName,
      documentNo: documentNo ?? this.documentNo,
      category: category ?? this.category,
      issuingAuthority: issuingAuthority ?? this.issuingAuthority,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      fileUrl: fileUrl ?? this.fileUrl,
      isMandatory: isMandatory ?? this.isMandatory,
      remarks: remarks ?? this.remarks,
    );
  }

  @override
  List<Object?> get props => [
        id,
        machineId,
        machineName,
        documentNo,
        category,
        issuingAuthority,
        issueDate,
        expiryDate,
        fileUrl,
        isMandatory,
        remarks,
      ];
}
