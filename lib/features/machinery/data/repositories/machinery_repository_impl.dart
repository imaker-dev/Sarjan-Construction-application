import 'dart:math';
import 'package:sarjan_construction/features/machinery/domain/models/machinery_models.dart';

class MachineryRepository {
  static final MachineryRepository _instance = MachineryRepository._internal();
  factory MachineryRepository() => _instance;
  MachineryRepository._internal() {
    _initSeedData();
  }

  final List<MachineryAsset> _machinery = [];
  final List<MachineBookingRequest> _bookingRequests = [];
  final List<MachineAllocation> _allocations = [];
  final List<MachineOperationRecord> _operations = [];
  final List<DieselRequest> _dieselRequests = [];
  final List<DieselIssueVoucher> _dieselVouchers = [];
  final List<MachineInspectionRecord> _inspections = [];
  final List<MachineBreakdownTicket> _breakdowns = [];
  final List<MaintenanceJob> _maintenanceJobs = [];
  final List<OperatorProfile> _operators = [];
  final List<MachineryTransfer> _transfers = [];
  final List<MachineryComplianceDocument> _documents = [];

  List<MachineryAsset> get machinery => List.unmodifiable(_machinery);
  List<MachineBookingRequest> get bookingRequests =>
      List.unmodifiable(_bookingRequests);
  List<MachineAllocation> get allocations => List.unmodifiable(_allocations);
  List<MachineOperationRecord> get operations => List.unmodifiable(_operations);
  List<DieselRequest> get dieselRequests => List.unmodifiable(_dieselRequests);
  List<DieselIssueVoucher> get dieselVouchers =>
      List.unmodifiable(_dieselVouchers);
  List<MachineInspectionRecord> get inspections =>
      List.unmodifiable(_inspections);
  List<MachineBreakdownTicket> get breakdowns => List.unmodifiable(_breakdowns);
  List<MaintenanceJob> get maintenanceJobs =>
      List.unmodifiable(_maintenanceJobs);
  List<OperatorProfile> get operators => List.unmodifiable(_operators);
  List<MachineryTransfer> get transfers => List.unmodifiable(_transfers);
  List<MachineryComplianceDocument> get documents =>
      List.unmodifiable(_documents);

  int get totalMachines => _machinery.length;
  int get companyOwnedCount =>
      _machinery.where((m) => m.ownership == MachineryOwnership.company).length;
  int get rentedCount =>
      _machinery.where((m) => m.ownership == MachineryOwnership.rented).length;
  int get availableCount =>
      _machinery.where((m) => m.status == MachineryStatus.available).length;
  int get runningCount =>
      _machinery.where((m) => m.status == MachineryStatus.running).length;
  int get breakdownCount =>
      _machinery.where((m) => m.status == MachineryStatus.breakdown).length;
  int get maintenanceCount => _machinery
      .where((m) => m.status == MachineryStatus.underMaintenance)
      .length;
  int get idleCount =>
      _machinery.where((m) => m.status == MachineryStatus.idle).length;
  int get pendingRequestsCount => _bookingRequests
      .where((r) => r.status == BookingRequestStatus.pendingReview)
      .length;
  int get pendingFuelRequestsCount => _dieselRequests
      .where((d) => d.status == FuelRequestStatus.pending)
      .length;

  void _initSeedData() {
    final now = DateTime.now();

    _machinery.addAll([
      MachineryAsset(
        id: 'MACH-001',
        machineCode: 'EXC-200-01',
        machineName: 'Tata Hitachi EX 200 LC Hydraulic Excavator',
        category: MachineryCategory.excavator,
        brand: 'Tata Hitachi',
        model: 'EX 200 LC Super+',
        serialNumber: 'TH-EX200-88491',
        registrationNumber: 'GJ-06-EE-4521',
        ownership: MachineryOwnership.company,
        status: MachineryStatus.running,
        currentProject: 'Sarjan Heights Highrise Tower',
        currentSite: 'Tower B Excavation Zone',
        currentWorkLocation: 'Sub-structure Pier Pit 4',
        currentOperator: 'Vikram Yadav',
        hourMeterReading: 1480.5,
        odometerReading: 0.0,
        fuelTankCapacityLiters: 310.0,
        currentFuelLevelPercent: 68.0,
        lastInspectionDate: now.subtract(const Duration(hours: 4)),
        nextServiceDueDate: now.add(const Duration(days: 14)),
      ),
      MachineryAsset(
        id: 'MACH-002',
        machineCode: 'JCB-3DX-02',
        machineName: 'JCB 3DX EcoXcellence Backhoe Loader',
        category: MachineryCategory.jcbBackhoe,
        brand: 'JCB India',
        model: '3DX EcoXcellence 4WD',
        serialNumber: 'JCB-IN-774910',
        registrationNumber: 'GJ-01-KT-9012',
        ownership: MachineryOwnership.company,
        status: MachineryStatus.available,
        currentProject: 'Sarjan Enclave Commercial Hub',
        currentSite: 'Central Main Yard',
        currentWorkLocation: 'Bay 2 - Ready Equipment',
        currentOperator: 'Rameshwar Meena',
        hourMeterReading: 2150.0,
        odometerReading: 18450.0,
        fuelTankCapacityLiters: 128.0,
        currentFuelLevelPercent: 85.0,
        lastInspectionDate: now.subtract(const Duration(hours: 1)),
        nextServiceDueDate: now.add(const Duration(days: 28)),
      ),
      MachineryAsset(
        id: 'MACH-003',
        machineCode: 'HYD-15X-03',
        machineName: 'ACE 15XF Mobile Hydra Crane (15 Ton)',
        category: MachineryCategory.hydraCrane,
        brand: 'ACE Cranes',
        model: '15XF NextGen Escorts',
        serialNumber: 'ACE-CRN-55214',
        registrationNumber: 'GJ-18-AA-3329',
        ownership: MachineryOwnership.rented,
        status: MachineryStatus.available,
        currentProject: 'Sarjan Industrial Logistics Park',
        currentSite: 'Steel Fabrication Yard',
        currentWorkLocation: 'Bay 5 - Structural Erection',
        currentOperator: 'Mohanlal Suthar',
        hourMeterReading: 890.0,
        odometerReading: 7300.0,
        fuelTankCapacityLiters: 110.0,
        currentFuelLevelPercent: 60.0,
        rentedDetails: RentedDetails(
          vendorName: 'Shri Ram Earthmovers & Cranes',
          vendorContact: '+91 98251 44520',
          agreementNo: 'RENT-SRE-2025-08',
          startDate: now.subtract(const Duration(days: 45)),
          endDate: now.add(const Duration(days: 45)),
          rentalRate: 65000.0,
          rateType: 'Monthly',
          minBillingHours: 200,
        ),
        lastInspectionDate: now.subtract(const Duration(days: 1)),
        nextServiceDueDate: now.add(const Duration(days: 7)),
      ),
      MachineryAsset(
        id: 'MACH-004',
        machineCode: 'PMP-S36-04',
        machineName: 'Schwing Stetter S36X Stationary Concrete Pump',
        category: MachineryCategory.concretePump,
        brand: 'Schwing Stetter',
        model: 'SP 1800 D Concrete Placer',
        serialNumber: 'SCH-PMP-11029',
        registrationNumber: 'GJ-06-CP-1102',
        ownership: MachineryOwnership.company,
        status: MachineryStatus.reserved,
        currentProject: 'Sarjan Heights Highrise Tower',
        currentSite: 'Tower A Batching Discharge',
        currentWorkLocation: 'Pump Station South',
        currentOperator: 'Dinesh Rathod',
        hourMeterReading: 640.2,
        odometerReading: 0.0,
        fuelTankCapacityLiters: 180.0,
        currentFuelLevelPercent: 90.0,
        lastInspectionDate: now.subtract(const Duration(hours: 6)),
        nextServiceDueDate: now.add(const Duration(days: 21)),
      ),
      MachineryAsset(
        id: 'MACH-005',
        machineCode: 'ROL-CS5-05',
        machineName: 'Caterpillar CS533E Vibratory Soil Compactor Roller',
        category: MachineryCategory.roadRoller,
        brand: 'Caterpillar',
        model: 'CS533E Heavy Duty',
        serialNumber: 'CAT-CS533-9021',
        registrationNumber: 'GJ-01-RR-8871',
        ownership: MachineryOwnership.company,
        status: MachineryStatus.underMaintenance,
        currentProject: 'Sarjan Enclave Commercial Hub',
        currentSite: 'Site Maintenance Shed',
        currentWorkLocation: 'Bay M1 Service Pit',
        currentOperator: 'Unassigned',
        hourMeterReading: 1820.0,
        odometerReading: 4210.0,
        fuelTankCapacityLiters: 200.0,
        currentFuelLevelPercent: 40.0,
        lastInspectionDate: now.subtract(const Duration(days: 2)),
        nextServiceDueDate: now.subtract(const Duration(days: 1)),
      ),
      MachineryAsset(
        id: 'MACH-006',
        machineCode: 'GEN-125-06',
        machineName: 'Kirloskar 125 kVA Silent Canopy DG Set',
        category: MachineryCategory.generator,
        brand: 'Kirloskar Green',
        model: 'KG1-125WS Silent',
        serialNumber: 'KIR-GEN-88310',
        registrationNumber: 'NA (Stationary)',
        ownership: MachineryOwnership.rented,
        status: MachineryStatus.running,
        currentProject: 'Sarjan Heights Highrise Tower',
        currentSite: 'Basement Level -1 Power Substation',
        currentWorkLocation: 'Grid B Emergency Power Point',
        currentOperator: 'Pravin Solanki',
        hourMeterReading: 3420.0,
        odometerReading: 0.0,
        fuelTankCapacityLiters: 250.0,
        currentFuelLevelPercent: 55.0,
        rentedDetails: RentedDetails(
          vendorName: 'PowerTech Genset Solutions',
          vendorContact: '+91 94260 11234',
          agreementNo: 'RENT-PTG-2025-14',
          startDate: now.subtract(const Duration(days: 60)),
          endDate: now.add(const Duration(days: 30)),
          rentalRate: 42000.0,
          rateType: 'Monthly',
          minBillingHours: 150,
        ),
        lastInspectionDate: now.subtract(const Duration(days: 1)),
        nextServiceDueDate: now.add(const Duration(days: 10)),
      ),
      MachineryAsset(
        id: 'MACH-007',
        machineCode: 'EXC-210-07',
        machineName: 'Komatsu PC210-10M0 Hydraulic Excavator',
        category: MachineryCategory.excavator,
        brand: 'Komatsu',
        model: 'PC210-10M0 HD',
        serialNumber: 'KOM-PC210-67290',
        registrationNumber: 'GJ-06-EX-8833',
        ownership: MachineryOwnership.rented,
        status: MachineryStatus.breakdown,
        currentProject: 'Sarjan Industrial Logistics Park',
        currentSite: 'Earthwork Basin Plot 14',
        currentWorkLocation: 'Drainage Channel Alignment',
        currentOperator: 'Suresh Prajapati',
        hourMeterReading: 2890.5,
        odometerReading: 0.0,
        fuelTankCapacityLiters: 400.0,
        currentFuelLevelPercent: 30.0,
        isBlockedForInspection: true,
        blockReason: 'Critical hydraulic hose burst on main boom ram.',
        lastInspectionDate: now.subtract(const Duration(days: 1)),
        nextServiceDueDate: now.subtract(const Duration(days: 3)),
      ),
      MachineryAsset(
        id: 'MACH-008',
        machineCode: 'TM-14C-08',
        machineName: 'Ashok Leyland 2820 Transit Mixer (7 CuM Drum)',
        category: MachineryCategory.transitMixer,
        brand: 'Ashok Leyland',
        model: 'Captain 2820 RMC 7M3',
        serialNumber: 'AL-TM2820-4491',
        registrationNumber: 'GJ-06-TM-6624',
        ownership: MachineryOwnership.company,
        status: MachineryStatus.available,
        currentProject: 'Sarjan Heights Highrise Tower',
        currentSite: 'Concrete Batching Point',
        currentWorkLocation: 'Mixer Silo Ramp 1',
        currentOperator: 'Hitesh Baria',
        hourMeterReading: 1120.0,
        odometerReading: 24300.0,
        fuelTankCapacityLiters: 220.0,
        currentFuelLevelPercent: 82.0,
        lastInspectionDate: now.subtract(const Duration(hours: 3)),
        nextServiceDueDate: now.add(const Duration(days: 19)),
      ),
    ]);

    _operators.addAll([
      OperatorProfile(
        id: 'OPR-001',
        operatorCode: 'OP-EXC-01',
        name: 'Vikram Yadav',
        mobileNumber: '+91 98250 12345',
        licenseNumber: 'GJ06 20180034112',
        licenseType: 'Heavy Commercial Vehicle & Earthmoving',
        licenseExpiryDate: now.add(const Duration(days: 480)),
        experienceYears: 7,
        qualifiedCategories: const [
          MachineryCategory.excavator,
          MachineryCategory.jcbBackhoe,
        ],
        currentProject: 'Sarjan Heights Highrise Tower',
        currentSite: 'Tower B Excavation Zone',
      ),
      OperatorProfile(
        id: 'OPR-002',
        operatorCode: 'OP-JCB-02',
        name: 'Rameshwar Meena',
        mobileNumber: '+91 97240 56789',
        licenseNumber: 'GJ01 20190089221',
        licenseType: 'Earthmoving Machinery Operator',
        licenseExpiryDate: now.add(const Duration(days: 310)),
        experienceYears: 5,
        qualifiedCategories: const [
          MachineryCategory.jcbBackhoe,
          MachineryCategory.forklift,
        ],
        currentProject: 'Sarjan Enclave Commercial Hub',
        currentSite: 'Central Main Yard',
      ),
      OperatorProfile(
        id: 'OPR-003',
        operatorCode: 'OP-CRN-03',
        name: 'Mohanlal Suthar',
        mobileNumber: '+91 99099 77881',
        licenseNumber: 'GJ18 20160012903',
        licenseType: 'Heavy Crane & Lifting Machinery',
        licenseExpiryDate: now.add(const Duration(days: 220)),
        experienceYears: 10,
        qualifiedCategories: const [
          MachineryCategory.hydraCrane,
          MachineryCategory.towerCrane,
        ],
        currentProject: 'Sarjan Industrial Logistics Park',
        currentSite: 'Steel Fabrication Yard',
      ),
    ]);

    _bookingRequests.addAll([
      MachineBookingRequest(
        id: 'REQ-101',
        requestNo: 'REQ-MACH-2025-01',
        requestingDepartment: 'Site Engineering',
        requestedBy: 'Er. Rajesh Sharma (Lead Site Engineer)',
        project: 'Sarjan Heights Highrise Tower',
        site: 'Tower B Foundation Pit',
        machineCategory: MachineryCategory.excavator,
        specificMachineId: 'MACH-001',
        specificMachineName: 'Tata Hitachi EX 200 LC',
        requiredDate: now,
        startTime: '08:30 AM',
        endTime: '05:30 PM',
        expectedDurationHours: 9.0,
        workLocation: 'Column Foundation Grid C-7',
        workDescription:
            'Deep basement excavation for footing casting and rock clearing.',
        priority: BookingPriority.high,
        status: BookingRequestStatus.inProgress,
        submissionTime: now.subtract(const Duration(hours: 24)),
      ),
      MachineBookingRequest(
        id: 'REQ-102',
        requestNo: 'REQ-MACH-2025-02',
        requestingDepartment: 'Structural Engineering',
        requestedBy: 'Er. Amit Patel (Senior Structural Engineer)',
        project: 'Sarjan Industrial Logistics Park',
        site: 'Warehouse Shed Bay 3',
        machineCategory: MachineryCategory.hydraCrane,
        specificMachineId: 'MACH-003',
        specificMachineName: 'ACE 15XF Hydra Crane (15 Ton)',
        requiredDate: now.add(const Duration(days: 1)),
        startTime: '09:00 AM',
        endTime: '06:00 PM',
        expectedDurationHours: 9.0,
        workLocation: 'North Ridge Portal Frames',
        workDescription:
            'Erection of 18m structural steel roof trusses and purlins.',
        priority: BookingPriority.urgent,
        status: BookingRequestStatus.pendingReview,
        submissionTime: now.subtract(const Duration(hours: 5)),
      ),
      MachineBookingRequest(
        id: 'REQ-103',
        requestNo: 'REQ-MACH-2025-03',
        requestingDepartment: 'Civil Works',
        requestedBy: 'Sunil Verma (Junior Engineer)',
        project: 'Sarjan Enclave Commercial Hub',
        site: 'Internal Peripheral Road',
        machineCategory: MachineryCategory.jcbBackhoe,
        requiredDate: now.add(const Duration(days: 2)),
        startTime: '10:00 AM',
        endTime: '04:00 PM',
        expectedDurationHours: 6.0,
        workLocation: 'Road Alignment West Side',
        workDescription:
            'Utility trenching for stormwater pipeline installation.',
        priority: BookingPriority.normal,
        status: BookingRequestStatus.accepted,
        submissionTime: now.subtract(const Duration(hours: 18)),
      ),
    ]);

    _allocations.addAll([
      MachineAllocation(
        id: 'ALC-001',
        allocationNo: 'ALC-MACH-2025-01',
        requestId: 'REQ-101',
        machineId: 'MACH-001',
        machineName: 'Tata Hitachi EX 200 LC',
        operatorName: 'Vikram Yadav',
        operatorPhone: '+91 98250 12345',
        supervisorName: 'Pankaj Desai (Machinery Supervisor)',
        site: 'Tower B Foundation Pit',
        workLocation: 'Column Foundation Grid C-7',
        allocationDate: now,
        startTime: '08:30 AM',
        endTime: '05:30 PM',
        arrivalConfirmed: true,
        arrivalTime: now.subtract(const Duration(hours: 4)),
      ),
    ]);

    _operations.addAll([
      MachineOperationRecord(
        id: 'OPR-REC-001',
        machineId: 'MACH-001',
        machineName: 'Tata Hitachi EX 200 LC',
        allocationId: 'ALC-001',
        operatorName: 'Vikram Yadav',
        startDateTime: now.subtract(const Duration(hours: 4)),
        startingHourMeter: 1475.0,
        startingFuelPercent: 85.0,
        workDescription:
            'Deep basement excavation for footing casting and rock clearing.',
        isClosed: false,
      ),
    ]);

    _dieselRequests.addAll([
      DieselRequest(
        id: 'DFR-001',
        requestNo: 'DFR-2025-01',
        machineId: 'MACH-001',
        machineName: 'Tata Hitachi EX 200 LC',
        operatorName: 'Vikram Yadav',
        project: 'Sarjan Heights Highrise Tower',
        site: 'Tower B Foundation Pit',
        currentFuelPercent: 25.0,
        requestedQuantityLiters: 120.0,
        approvedQuantityLiters: 120.0,
        requestDate: now.subtract(const Duration(days: 1)),
        priority: BookingPriority.high,
        meterReading: 1465.0,
        status: FuelRequestStatus.issued,
        approverName: 'Pankaj Desai',
      ),
      DieselRequest(
        id: 'DFR-002',
        requestNo: 'DFR-2025-02',
        machineId: 'MACH-002',
        machineName: 'JCB 3DX Backhoe Loader',
        operatorName: 'Rameshwar Meena',
        project: 'Sarjan Enclave Commercial Hub',
        site: 'Central Main Yard',
        currentFuelPercent: 20.0,
        requestedQuantityLiters: 75.0,
        requestDate: now.subtract(const Duration(hours: 2)),
        priority: BookingPriority.normal,
        meterReading: 2145.0,
        status: FuelRequestStatus.pending,
      ),
    ]);

    _dieselVouchers.addAll([
      DieselIssueVoucher(
        id: 'DIV-001',
        voucherNo: 'VOUCHER-DSL-2025-01',
        requestId: 'DFR-001',
        machineId: 'MACH-001',
        machineName: 'Tata Hitachi EX 200 LC',
        operatorName: 'Vikram Yadav',
        issuedQuantityLiters: 120.0,
        issueDateTime: now.subtract(const Duration(hours: 20)),
        issuedBy: 'Deepak Patel (Store Keeper)',
        meterReading: 1465.0,
        slipReceiptNo: 'IOCL-DISP-884102',
        remarks: 'Issued from Site Fuel Bowser 1.',
      ),
    ]);

    _inspections.addAll([
      MachineInspectionRecord(
        id: 'INSP-M-001',
        machineId: 'MACH-001',
        machineName: 'Tata Hitachi EX 200 LC',
        inspectorName: 'Pankaj Desai (Supervisor)',
        operatorName: 'Vikram Yadav',
        inspectionDateTime: now.subtract(const Duration(hours: 4)),
        hourMeter: 1475.0,
        overallCondition: MachineryCondition.good,
        result: InspectionResult.good,
        passedItems: const [
          'Engine oil & coolant level',
          'Hydraulic oil tank indicator',
          'Emergency stop & horn',
          'Reverse travel alarm',
          'Track tension & shoe condition',
          'Cabin seatbelt & fire extinguisher',
        ],
        failedItems: const [],
        remarks: 'Pre-op checklist verified. Certified fit for excavation.',
      ),
    ]);

    _breakdowns.addAll([
      MachineBreakdownTicket(
        id: 'BD-001',
        ticketNo: 'BD-MACH-2025-01',
        machineId: 'MACH-007',
        machineName: 'Komatsu PC210-10M0 Hydraulic Excavator',
        reportedBy: 'Suresh Prajapati (Operator)',
        operatorName: 'Suresh Prajapati',
        project: 'Sarjan Industrial Logistics Park',
        site: 'Earthwork Basin Plot 14',
        breakdownDateTime: now.subtract(const Duration(days: 1)),
        meterReading: 2890.5,
        category: BreakdownCategory.hydraulic,
        problemDescription:
            'High-pressure flexible hydraulic hose ruptured on boom cylinder while digging hard strata.',
        isResolved: false,
      ),
    ]);

    _maintenanceJobs.addAll([
      MaintenanceJob(
        id: 'MJ-001',
        jobNo: 'JOB-MAINT-2025-01',
        machineId: 'MACH-005',
        machineName: 'Caterpillar CS533E Compactor Roller',
        type: MaintenanceType.periodicService,
        reportedProblem: 'Scheduled 500-Hour Periodic Service Due',
        requiredWork:
            'Replace engine oil (15W40), hydraulic filter, primary fuel separator & inspect drum vibration bearings.',
        technicianName: 'Santosh Kumar (Heavy Equipment Mechanic)',
        scheduledDate: now.subtract(const Duration(days: 1)),
        estimatedCost: 18500.0,
        status: MaintenanceStatus.inProgress,
        remarks: 'Filters requisitioned from Site Store. Work in progress.',
      ),
      MaintenanceJob(
        id: 'MJ-002',
        jobNo: 'JOB-MAINT-2025-02',
        machineId: 'MACH-007',
        machineName: 'Komatsu PC210-10M0 Hydraulic Excavator',
        type: MaintenanceType.emergencyRepair,
        reportedProblem: 'Hydraulic boom hose ruptured under load',
        requiredWork:
            'Remove burst hose, replace with 3/4" 4SP hydraulic hose assembly (pressure tested 400 bar), refill 25L Tellus S2 V46 oil.',
        technicianName: 'Komatsu Field Service Engineer (Kiran Shah)',
        scheduledDate: now,
        estimatedCost: 14200.0,
        status: MaintenanceStatus.scheduled,
      ),
    ]);

    _transfers.addAll([
      MachineryTransfer(
        id: 'TRF-001',
        transferNo: 'TRF-MACH-2025-01',
        machineId: 'MACH-008',
        machineName: 'Ashok Leyland 2820 Transit Mixer',
        sourceProject: 'Sarjan Enclave Commercial Hub',
        sourceSite: 'Central Depot',
        destinationProject: 'Sarjan Heights Highrise Tower',
        destinationSite: 'Tower B Concreting Yard',
        requestedBy: 'Er. Rajesh Sharma',
        transferDate: now.subtract(const Duration(days: 3)),
        reason: 'Demanded for continuous raft foundation pour.',
        status: 'Completed',
        arrivalDate: now.subtract(const Duration(days: 2)),
      ),
      MachineryTransfer(
        id: 'TRF-002',
        transferNo: 'TRF-MACH-2025-02',
        machineId: 'MACH-002',
        machineName: 'JCB 3DX Super EcoXcellence Backhoe Loader',
        sourceProject: 'Sarjan Heights Highrise Tower',
        sourceSite: 'Tower A Footing Area',
        destinationProject: 'Sarjan Enclave Commercial Hub',
        destinationSite: 'Main Entry Road Trenching Point',
        requestedBy: 'Er. Amit Patel',
        transferDate: now,
        reason: 'Required for underground storm stormwater pipe laying.',
        status: 'In-Transit',
      ),
    ]);

    _documents.addAll([
      MachineryComplianceDocument(
        id: 'DOC-001',
        machineId: 'MACH-001',
        machineName: 'Tata Hitachi EX 200 LC Hydraulic Excavator',
        documentNo: 'PUC-GJ06-2025-8812',
        category: DocumentCategory.puc,
        issuingAuthority: 'Gujarat Motor Vehicles Dept (RTO Baroda)',
        issueDate: now.subtract(const Duration(days: 182)),
        expiryDate: now.subtract(const Duration(days: 2)),
        fileUrl: 'puc_cert_mach001.pdf',
        isMandatory: true,
        remarks: 'Mandatory for high-density city emission compliance',
      ),
      MachineryComplianceDocument(
        id: 'DOC-002',
        machineId: 'MACH-002',
        machineName: 'JCB 3DX Super EcoXcellence Backhoe Loader',
        documentNo: 'INS-HDFC-ERGO-99234',
        category: DocumentCategory.insurance,
        issuingAuthority: 'HDFC ERGO General Insurance',
        issueDate: now.subtract(const Duration(days: 360)),
        expiryDate: now.add(const Duration(days: 5)),
        fileUrl: 'insurance_policy_mach002.pdf',
        isMandatory: true,
        remarks: 'Comprehensive Contractor Plant & Machinery (CPM) cover',
      ),
      MachineryComplianceDocument(
        id: 'DOC-003',
        machineId: 'MACH-003',
        machineName: 'ACE 15XF Hydra Crane (15 Ton)',
        documentNo: 'FIT-CERT-2024-551',
        category: DocumentCategory.fitness,
        issuingAuthority: 'Competent Third-Party Lifting Inspectorate',
        issueDate: now.subtract(const Duration(days: 345)),
        expiryDate: now.add(const Duration(days: 20)),
        fileUrl: 'lifting_fitness_ace15.pdf',
        isMandatory: true,
        remarks: 'Annual boom load deflection & hook ultrasound test report',
      ),
      MachineryComplianceDocument(
        id: 'DOC-004',
        machineId: 'MACH-004',
        machineName: 'CAT 120 GC Motor Grader',
        documentNo: 'RC-GJ06-GR-5512',
        category: DocumentCategory.rc,
        issuingAuthority: 'RTO Vadodara East',
        issueDate: now.subtract(const Duration(days: 500)),
        expiryDate: now.add(const Duration(days: 730)),
        fileUrl: 'rc_smartcard_mach004.pdf',
        isMandatory: true,
        remarks: 'Original smart card RC on company ownership record',
      ),
      MachineryComplianceDocument(
        id: 'DOC-005',
        machineId: 'MACH-006',
        machineName: 'Cummins Silent DG Genset 125 kVA',
        documentNo: 'AGR-RENT-PTG-2025-14',
        category: DocumentCategory.rentalAgreement,
        issuingAuthority: 'PowerTech Genset Solutions Pvt Ltd',
        issueDate: now.subtract(const Duration(days: 60)),
        expiryDate: now.add(const Duration(days: 30)),
        fileUrl: 'rental_agreement_ptg.pdf',
        isMandatory: false,
        remarks: 'Lease agreement with monthly meter billing terms',
      ),
      MachineryComplianceDocument(
        id: 'DOC-006',
        machineId: 'MACH-008',
        machineName: 'Ashok Leyland 2820 Transit Mixer',
        documentNo: 'PERMIT-GUJ-NAT-7729',
        category: DocumentCategory.permit,
        issuingAuthority: 'Gujarat Transport Commission',
        issueDate: now.subtract(const Duration(days: 200)),
        expiryDate: now.add(const Duration(days: 165)),
        fileUrl: 'state_goods_permit_tm.pdf',
        isMandatory: true,
        remarks: 'Heavy goods vehicle permit for state transport corridors',
      ),
    ]);
  }

  void addMachine(MachineryAsset asset) {
    _machinery.insert(0, asset);
  }

  void updateMachine(MachineryAsset asset) {
    final idx = _machinery.indexWhere((m) => m.id == asset.id);
    if (idx != -1) {
      _machinery[idx] = asset;
    }
  }

  void createBookingRequest(MachineBookingRequest request) {
    _bookingRequests.insert(0, request);
  }

  void updateRequestStatus(
    String requestId,
    BookingRequestStatus newStatus, {
    String reason = '',
  }) {
    final idx = _bookingRequests.indexWhere((r) => r.id == requestId);
    if (idx != -1) {
      _bookingRequests[idx] = _bookingRequests[idx].copyWith(
        status: newStatus,
        rejectionReason: reason,
      );
    }
  }

  void allocateMachine({
    required MachineAllocation allocation,
    required String requestId,
  }) {
    _allocations.insert(0, allocation);
    updateRequestStatus(requestId, BookingRequestStatus.allocated);

    final mIdx = _machinery.indexWhere((m) => m.id == allocation.machineId);
    if (mIdx != -1) {
      _machinery[mIdx] = _machinery[mIdx].copyWith(
        status: MachineryStatus.reserved,
        currentOperator: allocation.operatorName,
        currentWorkLocation: allocation.workLocation,
      );
    }
  }

  void confirmArrival(String allocationId) {
    final idx = _allocations.indexWhere((a) => a.id == allocationId);
    if (idx != -1) {
      _allocations[idx] = _allocations[idx].copyWith(
        arrivalConfirmed: true,
        arrivalTime: DateTime.now(),
      );
    }
  }

  void startOperation(MachineOperationRecord op) {
    _operations.insert(0, op);
    final mIdx = _machinery.indexWhere((m) => m.id == op.machineId);
    if (mIdx != -1) {
      _machinery[mIdx] = _machinery[mIdx].copyWith(
        status: MachineryStatus.running,
        hourMeterReading: op.startingHourMeter,
        currentOperator: op.operatorName,
      );
    }

    final aIdx = _allocations.indexWhere((a) => a.id == op.allocationId);
    if (aIdx != -1) {
      updateRequestStatus(
        _allocations[aIdx].requestId,
        BookingRequestStatus.inProgress,
      );
    }
  }

  void closeOperation({
    required String operationId,
    required double endingHourMeter,
    required double endingFuelPercent,
    required String workCompleted,
    required double workQuantity,
    required String workUnit,
    required MachineryCondition closingCondition,
    String remarks = '',
  }) {
    final idx = _operations.indexWhere((o) => o.id == operationId);
    if (idx != -1) {
      final old = _operations[idx];
      _operations[idx] = old.copyWith(
        endDateTime: DateTime.now(),
        endingHourMeter: endingHourMeter,
        endingFuelPercent: endingFuelPercent,
        workCompleted: workCompleted,
        workQuantity: workQuantity,
        workUnit: workUnit,
        isClosed: true,
        closingCondition: closingCondition,
        remarks: remarks,
      );

      final mIdx = _machinery.indexWhere((m) => m.id == old.machineId);
      if (mIdx != -1) {
        _machinery[mIdx] = _machinery[mIdx].copyWith(
          status: MachineryStatus.available,
          hourMeterReading: endingHourMeter,
          currentFuelLevelPercent: endingFuelPercent,
          condition: closingCondition,
        );
      }

      final aIdx = _allocations.indexWhere((a) => a.id == old.allocationId);
      if (aIdx != -1) {
        updateRequestStatus(
          _allocations[aIdx].requestId,
          BookingRequestStatus.completed,
        );
      }
    }
  }

  void createDieselRequest(DieselRequest req) {
    _dieselRequests.insert(0, req);
  }

  void approveDieselRequest(
    String reqId,
    double approvedQty,
    String approverName,
  ) {
    final idx = _dieselRequests.indexWhere((d) => d.id == reqId);
    if (idx != -1) {
      _dieselRequests[idx] = _dieselRequests[idx].copyWith(
        status: FuelRequestStatus.approved,
        approvedQuantityLiters: approvedQty,
        approverName: approverName,
      );
    }
  }

  void rejectDieselRequest(String reqId, String reason) {
    final idx = _dieselRequests.indexWhere((d) => d.id == reqId);
    if (idx != -1) {
      _dieselRequests[idx] = _dieselRequests[idx].copyWith(
        status: FuelRequestStatus.rejected,
        rejectionReason: reason,
      );
    }
  }

  void issueDiesel(DieselIssueVoucher voucher) {
    _dieselVouchers.insert(0, voucher);

    final reqIdx = _dieselRequests.indexWhere((d) => d.id == voucher.requestId);
    if (reqIdx != -1) {
      _dieselRequests[reqIdx] = _dieselRequests[reqIdx].copyWith(
        status: FuelRequestStatus.issued,
      );
    }

    final mIdx = _machinery.indexWhere((m) => m.id == voucher.machineId);
    if (mIdx != -1) {
      final machine = _machinery[mIdx];
      final addedPercent =
          (voucher.issuedQuantityLiters / machine.fuelTankCapacityLiters) * 100;
      final newLevel = min(
        100.0,
        machine.currentFuelLevelPercent + addedPercent,
      );
      _machinery[mIdx] = machine.copyWith(currentFuelLevelPercent: newLevel);
    }
  }

  void logInspection(MachineInspectionRecord inspection) {
    _inspections.insert(0, inspection);
    final mIdx = _machinery.indexWhere((m) => m.id == inspection.machineId);
    if (mIdx != -1) {
      if (inspection.requiresSafetyLockout) {
        _machinery[mIdx] = _machinery[mIdx].copyWith(
          isBlockedForInspection: true,
          blockReason:
              'Failed daily inspection: ${inspection.failedItems.join(", ")}',
          status: MachineryStatus.underMaintenance,
        );
      } else {
        _machinery[mIdx] = _machinery[mIdx].copyWith(
          isBlockedForInspection: false,
          blockReason: '',
          lastInspectionDate: inspection.inspectionDateTime,
        );
      }
    }
  }

  void reportBreakdown(MachineBreakdownTicket ticket) {
    _breakdowns.insert(0, ticket);
    final mIdx = _machinery.indexWhere((m) => m.id == ticket.machineId);
    if (mIdx != -1) {
      _machinery[mIdx] = _machinery[mIdx].copyWith(
        status: MachineryStatus.breakdown,
        isBlockedForInspection: true,
        blockReason: 'Active Breakdown Ticket: ${ticket.problemDescription}',
      );
    }
  }

  void resolveBreakdown(String ticketId, String notes) {
    final idx = _breakdowns.indexWhere((b) => b.id == ticketId);
    if (idx != -1) {
      final old = _breakdowns[idx];
      _breakdowns[idx] = old.copyWith(
        isResolved: true,
        resolutionNotes: notes,
        resolvedDateTime: DateTime.now(),
      );
      final mIdx = _machinery.indexWhere((m) => m.id == old.machineId);
      if (mIdx != -1) {
        _machinery[mIdx] = _machinery[mIdx].copyWith(
          status: MachineryStatus.available,
          isBlockedForInspection: false,
          blockReason: '',
        );
      }
    }
  }

  void completeMaintenanceJob({
    required String jobId,
    required double actualCost,
    required List<String> partsReplaced,
    String remarks = '',
  }) {
    final idx = _maintenanceJobs.indexWhere((j) => j.id == jobId);
    if (idx != -1) {
      final old = _maintenanceJobs[idx];
      _maintenanceJobs[idx] = old.copyWith(
        status: MaintenanceStatus.completed,
        completedDate: DateTime.now(),
        actualCost: actualCost,
        partsReplaced: partsReplaced,
        remarks: remarks,
      );

      final mIdx = _machinery.indexWhere((m) => m.id == old.machineId);
      if (mIdx != -1) {
        _machinery[mIdx] = _machinery[mIdx].copyWith(
          status: MachineryStatus.available,
          isBlockedForInspection: false,
          blockReason: '',
          condition: MachineryCondition.good,
        );
      }
    }
  }

  void addOperator(OperatorProfile operator) {
    _operators.insert(0, operator);
  }

  void createMaintenanceJob(MaintenanceJob job) {
    _maintenanceJobs.insert(0, job);
    final mIdx = _machinery.indexWhere((m) => m.id == job.machineId);
    if (mIdx != -1) {
      _machinery[mIdx] = _machinery[mIdx].copyWith(
        status: MachineryStatus.underMaintenance,
      );
    }
  }

  void createTransfer(MachineryTransfer transfer) {
    _transfers.insert(0, transfer);
  }

  void confirmTransferArrival(String transferId) {
    final idx = _transfers.indexWhere((t) => t.id == transferId);
    if (idx != -1) {
      final old = _transfers[idx];
      _transfers[idx] = old.copyWith(
        status: 'Completed',
        arrivalDate: DateTime.now(),
      );

      final mIdx = _machinery.indexWhere((m) => m.id == old.machineId);
      if (mIdx != -1) {
        _machinery[mIdx] = _machinery[mIdx].copyWith(
          currentProject: old.destinationProject,
          currentSite: old.destinationSite,
        );
      }
    }
  }

  void offHireRentedMachine({
    required String machineId,
    required double finalHourMeter,
    required String returnCondition,
    required String handoverPerson,
    required String vendorRemarks,
  }) {
    final mIdx = _machinery.indexWhere((m) => m.id == machineId);
    if (mIdx != -1) {
      final machine = _machinery[mIdx];
      if (machine.rentedDetails != null) {
        _machinery[mIdx] = machine.copyWith(
          status: MachineryStatus.idle,
          hourMeterReading: finalHourMeter,
          rentedDetails: machine.rentedDetails!.copyWith(
            isOffHired: true,
            offHireDate: DateTime.now(),
          ),
        );
      }
    }
  }

  void extendRentalAgreement({
    required String machineId,
    required DateTime newEndDate,
    required double additionalCost,
    String reason = '',
  }) {
    final mIdx = _machinery.indexWhere((m) => m.id == machineId);
    if (mIdx != -1) {
      final machine = _machinery[mIdx];
      if (machine.rentedDetails != null) {
        _machinery[mIdx] = machine.copyWith(
          rentedDetails: machine.rentedDetails!.copyWith(endDate: newEndDate),
        );
      }
    }
  }

  void addDocument(MachineryComplianceDocument doc) {
    _documents.insert(0, doc);
  }

  void renewDocument({
    required String docId,
    required DateTime newExpiryDate,
    required String newDocNo,
    String? remarks,
  }) {
    final idx = _documents.indexWhere((d) => d.id == docId);
    if (idx != -1) {
      final old = _documents[idx];
      _documents[idx] = old.copyWith(
        documentNo: newDocNo.isNotEmpty ? newDocNo : old.documentNo,
        expiryDate: newExpiryDate,
        remarks: remarks ?? old.remarks,
      );
    }
  }
}
