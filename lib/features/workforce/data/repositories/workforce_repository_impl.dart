import 'package:sarjan_construction/features/workforce/domain/models/attendance_entry.dart';
import 'package:sarjan_construction/features/workforce/domain/models/attendance_exception_models.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/domain/repositories/workforce_repository.dart';

class WorkforceRepositoryImpl implements WorkforceRepository {
  final List<Labour> _labours = [
    const Labour(
      id: 'LBR-1001',
      name: 'Ramesh Patel',
      contractor: 'Apex Infra Buildcon',
      subcontractor: 'Apex Civil Group',
      project: 'Sarjan Skyrise Tower',
      site: 'Tower B - Sector 4',
      department: 'Civil Works',
      skillCategory: 'Mason',
      skillLevel: 'Skilled / Grade A',
      jobRole: 'Lead Bricklayer',
      mobileNumber: '+91 98765 43210',
      emergencyContactName: 'Geeta Patel (Wife)',
      emergencyContactNumber: '+91 98765 11223',
      dob: '1988-06-12',
      gender: 'Male',
      bloodGroup: 'B+',
      currentAddress: 'Camp Block 3, Room 12, Site Housing',
      permanentAddress: 'Vill. Kadi, Dist. Mehsana, Gujarat',
      idDocType: 'Aadhaar Card',
      idDocNumber: 'XXXX-XXXX-8429',
      joiningDate: '2024-11-05',
      assignedSupervisor: 'Kunal Dave (Site Eng)',
      cardStatus: LabourCardStatus.active,
      inductionStatus: InductionStatus.completed,
      medicalStatus: MedicalStatus.valid,
      attendanceStatus: LabourAttendanceStatus.present,
      ppeCompliance: true,
      consecutiveAbsences: 0,
      lastTvTDate: 'Today, 8:02 AM',
      issuedPpeList: [
        'Safety Helmet (Yellow)',
        'Reflective Safety Vest',
        'Safety Shoes (Steel Toe)',
        'Heavy-duty Gloves',
      ],
    ),
    const Labour(
      id: 'LBR-1002',
      name: 'Suresh Kumar Sharma',
      contractor: 'Apex Infra Buildcon',
      subcontractor: 'Sharma Electricals',
      project: 'Sarjan Skyrise Tower',
      site: 'Tower B - Sector 4',
      department: 'MEP & Electrical',
      skillCategory: 'Electrician',
      skillLevel: 'Licensed Electrician',
      jobRole: 'HT Cable Jointer',
      mobileNumber: '+91 98220 11990',
      emergencyContactName: 'Mahesh Sharma (Brother)',
      emergencyContactNumber: '+91 98220 33445',
      dob: '1992-03-24',
      gender: 'Male',
      bloodGroup: 'O+',
      currentAddress: 'Camp Block 2, Room 05, Site Housing',
      permanentAddress: 'Ward 4, Alwar, Rajasthan',
      idDocType: 'Aadhaar Card',
      idDocNumber: 'XXXX-XXXX-5521',
      joiningDate: '2024-12-01',
      assignedSupervisor: 'Prakash Rao (MEP Eng)',
      cardStatus: LabourCardStatus.active,
      inductionStatus: InductionStatus.completed,
      medicalStatus: MedicalStatus.valid,
      attendanceStatus: LabourAttendanceStatus.present,
      ppeCompliance: true,
      consecutiveAbsences: 0,
      lastTvTDate: 'Today, 8:05 AM',
      issuedPpeList: [
        'Electrical Safety Helmet (Blue)',
        'Insulated Rubber Gloves (11kV)',
        'Dielectric Safety Shoes',
        'Safety Goggles',
      ],
    ),
    const Labour(
      id: 'LBR-1003',
      name: 'Vikram Singh Chauhan',
      contractor: 'Sarjan Steel Works',
      subcontractor: 'Chauhan Rebar Works',
      project: 'Sarjan Skyrise Tower',
      site: 'Tower B - Sector 4',
      department: 'Structural Steel',
      skillCategory: 'Steel Fixer',
      skillLevel: 'Skilled / Grade B',
      jobRole: 'Rebar Bender & Binder',
      mobileNumber: '+91 97112 88440',
      emergencyContactName: 'Sunita Chauhan (Wife)',
      emergencyContactNumber: '+91 97112 55110',
      dob: '1995-09-18',
      gender: 'Male',
      bloodGroup: 'A+',
      currentAddress: 'Camp Block 1, Room 09, Site Housing',
      permanentAddress: 'Tehsil Bundi, Rajasthan',
      idDocType: 'Voter ID Card',
      idDocNumber: 'ABCXXXX789',
      joiningDate: '2025-01-04',
      assignedSupervisor: 'Rajesh Solanki (Foreman)',
      cardStatus: LabourCardStatus.active,
      inductionStatus: InductionStatus.completed,
      medicalStatus: MedicalStatus.valid,
      attendanceStatus: LabourAttendanceStatus.present,
      ppeCompliance: true,
      consecutiveAbsences: 0,
      lastTvTDate: 'Today, 8:10 AM',
      issuedPpeList: [
        'Safety Helmet (Yellow)',
        'Double Lanyard Harness',
        'Cut-resistant Gloves',
        'Safety Shoes',
      ],
    ),
    const Labour(
      id: 'LBR-1004',
      name: 'Dinesh Manjhi',
      contractor: 'Sarjan Steel Works',
      subcontractor: 'N/A',
      project: 'Sarjan Skyrise Tower',
      site: 'Tower B - Sector 4',
      department: 'Civil Works',
      skillCategory: 'Helper',
      skillLevel: 'General Worker',
      jobRole: 'Material Carrier & Excavation Helper',
      mobileNumber: '+91 96550 44321',
      emergencyContactName: 'Budhan Manjhi (Father)',
      emergencyContactNumber: '+91 96550 11998',
      dob: '1998-11-02',
      gender: 'Male',
      bloodGroup: 'AB+',
      currentAddress: 'Camp Block 4, Room 18',
      permanentAddress: 'Dist. Gaya, Bihar',
      idDocType: 'Aadhaar Card',
      idDocNumber: 'XXXX-XXXX-1934',
      joiningDate: '2025-01-15',
      assignedSupervisor: 'Kunal Dave (Site Eng)',
      cardStatus: LabourCardStatus.active,
      inductionStatus: InductionStatus.completed,
      medicalStatus: MedicalStatus.valid,
      attendanceStatus: LabourAttendanceStatus.absent,
      ppeCompliance: false,
      consecutiveAbsences: 7,
      lastTvTDate: '7 Days Ago (Oct 21)',
      issuedPpeList: [
        'Safety Helmet (White)',
        'Safety Shoes',
      ],
    ),
    const Labour(
      id: 'LBR-1005',
      name: 'Amitabh Sen',
      contractor: 'Mehsana Scaffolding Services',
      subcontractor: 'Sen Heights Team',
      project: 'Sarjan Skyrise Tower',
      site: 'Tower B - Sector 4',
      department: 'Scaffolding & Rigging',
      skillCategory: 'Scaffolder',
      skillLevel: 'Certified Height Specialist',
      jobRole: 'Cantilever Scaffolder Lead',
      mobileNumber: '+91 99001 22881',
      emergencyContactName: 'Debi Sen (Mother)',
      emergencyContactNumber: '+91 99001 44772',
      dob: '1991-07-29',
      gender: 'Male',
      bloodGroup: 'O-',
      currentAddress: 'Camp Block 2, Room 14',
      permanentAddress: 'Nadia, West Bengal',
      idDocType: 'Aadhaar Card',
      idDocNumber: 'XXXX-XXXX-6743',
      joiningDate: '2024-10-18',
      assignedSupervisor: 'Kunal Dave (Site Eng)',
      cardStatus: LabourCardStatus.active,
      inductionStatus: InductionStatus.completed,
      medicalStatus: MedicalStatus.valid,
      attendanceStatus: LabourAttendanceStatus.present,
      ppeCompliance: true,
      consecutiveAbsences: 0,
      lastTvTDate: 'Today, 7:58 AM',
      issuedPpeList: [
        'Safety Helmet (Green - Scaffolder)',
        'Full Body Harness with Shock Absorber',
        'Scaffold Spanner Lanyard',
        'Anti-slip Safety Boots',
      ],
    ),
    const Labour(
      id: 'LBR-1006',
      name: 'Pooja Vishwakarma',
      contractor: 'Mehsana Scaffolding Services',
      subcontractor: 'N/A',
      project: 'Sarjan Skyrise Tower',
      site: 'Tower B - Sector 4',
      department: 'Housekeeping & Safety',
      skillCategory: 'Housekeeping',
      skillLevel: 'Site Marshal',
      jobRole: 'Site Waste & Walkway Inspector',
      mobileNumber: '+91 98770 66551',
      emergencyContactName: 'Santosh Vishwakarma (Husband)',
      emergencyContactNumber: '+91 98770 88229',
      dob: '1994-12-14',
      gender: 'Female',
      bloodGroup: 'B+',
      currentAddress: 'Female Worker Dormitory Block F',
      permanentAddress: 'Jabalpur, Madhya Pradesh',
      idDocType: 'Aadhaar Card',
      idDocNumber: 'XXXX-XXXX-4019',
      joiningDate: '2025-01-20',
      assignedSupervisor: 'Indrajitsinh (Safety Officer)',
      cardStatus: LabourCardStatus.active,
      inductionStatus: InductionStatus.completed,
      medicalStatus: MedicalStatus.valid,
      attendanceStatus: LabourAttendanceStatus.present,
      ppeCompliance: true,
      consecutiveAbsences: 0,
      lastTvTDate: 'Today, 8:00 AM',
      issuedPpeList: [
        'Safety Helmet (Yellow)',
        'High-vis Reflective Jacket',
        'Dust Mask (N95)',
        'Rubber Safety Boots',
      ],
    ),
  ];

  final List<AttendanceEntry> _attendanceEntries = [
    const AttendanceEntry(
      id: 'ATT-901',
      labourId: 'LBR-1001',
      labourName: 'Ramesh Patel',
      contractor: 'Apex Infra Buildcon',
      skillCategory: 'Mason',
      date: 'Today, 28 Oct 2026',
      tvtTime: '08:02 AM',
      checkInTime: '08:00 AM',
      checkOutTime: null,
      source: AttendanceSource.qrScan,
      geofenceResult: GeofenceResult.inside,
      status: 'Present',
    ),
    const AttendanceEntry(
      id: 'ATT-902',
      labourId: 'LBR-1002',
      labourName: 'Suresh Kumar Sharma',
      contractor: 'Apex Infra Buildcon',
      skillCategory: 'Electrician',
      date: 'Today, 28 Oct 2026',
      tvtTime: '08:05 AM',
      checkInTime: '08:03 AM',
      checkOutTime: null,
      source: AttendanceSource.qrScan,
      geofenceResult: GeofenceResult.inside,
      status: 'Present',
    ),
    const AttendanceEntry(
      id: 'ATT-903',
      labourId: 'LBR-1003',
      labourName: 'Vikram Singh Chauhan',
      contractor: 'Sarjan Steel Works',
      skillCategory: 'Steel Fixer',
      date: 'Today, 28 Oct 2026',
      tvtTime: '08:10 AM',
      checkInTime: '08:09 AM',
      checkOutTime: null,
      source: AttendanceSource.qrScan,
      geofenceResult: GeofenceResult.inside,
      status: 'Present',
    ),
    const AttendanceEntry(
      id: 'ATT-904',
      labourId: 'LBR-1005',
      labourName: 'Amitabh Sen',
      contractor: 'Mehsana Scaffolding Services',
      skillCategory: 'Scaffolder',
      date: 'Today, 28 Oct 2026',
      tvtTime: '07:58 AM',
      checkInTime: '07:55 AM',
      checkOutTime: null,
      source: AttendanceSource.qrScan,
      geofenceResult: GeofenceResult.inside,
      status: 'Present',
    ),
    const AttendanceEntry(
      id: 'ATT-905',
      labourId: 'LBR-1006',
      labourName: 'Pooja Vishwakarma',
      contractor: 'Mehsana Scaffolding Services',
      skillCategory: 'Housekeeping',
      date: 'Today, 28 Oct 2026',
      tvtTime: '08:00 AM',
      checkInTime: '07:58 AM',
      checkOutTime: null,
      source: AttendanceSource.manual,
      geofenceResult: GeofenceResult.exceptionApproved,
      isException: true,
      exceptionReason: 'Card damaged; verified by Safety Officer Indrajitsinh',
      status: 'Present (Manual Ex)',
    ),
  ];

  @override
  Future<List<Labour>> getLabourList({
    String? searchQuery,
    String? contractor,
    String? skill,
    LabourCardStatus? status,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return _labours.where((labour) {
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        final matches = labour.name.toLowerCase().contains(query) ||
            labour.id.toLowerCase().contains(query) ||
            labour.skillCategory.toLowerCase().contains(query) ||
            labour.contractor.toLowerCase().contains(query) ||
            labour.mobileNumber.contains(query);
        if (!matches) return false;
      }
      if (contractor != null && contractor != 'All') {
        if (labour.contractor != contractor) return false;
      }
      if (skill != null && skill != 'All') {
        if (labour.skillCategory != skill) return false;
      }
      if (status != null) {
        if (labour.cardStatus != status) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<Labour?> getLabourById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    try {
      return _labours.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Labour> registerLabour(Labour labour) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final newId = 'LBR-${1000 + _labours.length + 1}';
    final created = labour.copyWith(
      id: newId,
      cardStatus: LabourCardStatus.active,
      attendanceStatus: LabourAttendanceStatus.notRecorded,
    );
    _labours.insert(0, created);
    return created;
  }

  @override
  Future<void> updateLabour(Labour labour) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final idx = _labours.indexWhere((l) => l.id == labour.id);
    if (idx != -1) {
      _labours[idx] = labour;
    }
  }

  @override
  Future<void> deactivateLabour(String id, String reason) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final idx = _labours.indexWhere((l) => l.id == id);
    if (idx != -1) {
      _labours[idx] = _labours[idx].copyWith(cardStatus: LabourCardStatus.blocked);
    }
  }

  @override
  Future<void> reonboardLabour(Labour labour) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final idx = _labours.indexWhere((l) => l.id == labour.id);
    if (idx != -1) {
      _labours[idx] = labour.copyWith(
        cardStatus: LabourCardStatus.active,
        consecutiveAbsences: 0,
        inductionStatus: InductionStatus.completed,
      );
    }
  }

  @override
  Future<List<AttendanceEntry>> getAttendanceRegister({String? date}) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return List.unmodifiable(_attendanceEntries);
  }

  @override
  Future<void> recordManualAttendance({
    required String labourId,
    required String eventType,
    required String reason,
    required String time,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final labour = await getLabourById(labourId);
    final entry = AttendanceEntry(
      id: 'ATT-MAN-${DateTime.now().millisecondsSinceEpoch % 10000}',
      labourId: labourId,
      labourName: labour?.name ?? 'Worker $labourId',
      contractor: labour?.contractor ?? 'Site Contractor',
      skillCategory: labour?.skillCategory ?? 'General',
      date: 'Today, 28 Oct 2026',
      tvtTime: time,
      checkInTime: time,
      source: AttendanceSource.manual,
      geofenceResult: GeofenceResult.exceptionApproved,
      isException: true,
      exceptionReason: reason,
      status: 'Present ($eventType)',
    );
    _attendanceEntries.insert(0, entry);

    if (labour != null) {
      await updateLabour(labour.copyWith(
        attendanceStatus: LabourAttendanceStatus.present,
        lastTvTDate: 'Today, $time',
        consecutiveAbsences: 0,
      ));
    }
  }

  @override
  Future<Map<String, dynamic>> verifyQrToken(String token) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final labour = _labours.firstWhere(
      (l) => l.id == token || token.contains(l.id),
      orElse: () => _labours.first,
    );

    return {
      'isValid': labour.cardStatus == LabourCardStatus.active,
      'labour': labour,
      'status': labour.cardStatus.label,
      'message': labour.cardStatus == LabourCardStatus.active
          ? 'Card is Active & Safety Induction Verified'
          : 'Card is ${labour.cardStatus.label} - Access Blocked!',
      'geofence': 'Inside Site Geofence (Radius 50m)',
    };
  }

  @override
  Future<List<Labour>> getSevenDayAbsenceList() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return _labours.where((l) => l.consecutiveAbsences >= 7).toList();
  }

  @override
  Future<void> notifySevenDayAbsence(String labourId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  final List<AttendanceCorrectionRequest> _corrections = [
    const AttendanceCorrectionRequest(
      id: 'CORR-2026-001',
      attendanceId: 'ATT-001',
      labourId: 'LBR-1004',
      labourName: 'Mohammad Imran Ansari',
      contractor: 'Apex Infra Buildcon',
      originalTimestamp: '08:42 AM',
      proposedTimestamp: '08:05 AM',
      originalEvent: 'Late Check-in (TVT Missed)',
      proposedEvent: 'On-time TVT Attendance',
      reason: 'Biometric gate reader offline at Gate 2; attended 8 AM briefing verified by Supervisor.',
      evidenceNotes: 'Signed attendance slip by Kunal Dave (Site Eng).',
      requestedBy: 'P. K. Verma (Safety Officer)',
      requestedAt: '28 Oct 2026, 09:15 AM',
      status: CorrectionStatus.pending,
    ),
    const AttendanceCorrectionRequest(
      id: 'CORR-2026-002',
      attendanceId: 'ATT-002',
      labourId: 'LBR-1006',
      labourName: 'Santosh Yadav',
      contractor: 'Apex Infra Buildcon',
      originalTimestamp: 'Not Recorded',
      proposedTimestamp: '08:10 AM',
      originalEvent: 'Absent',
      proposedEvent: 'Present (Manual Entry)',
      reason: 'Directly assigned to emergency scaffolding repair at Tower C; unable to scan at main gate.',
      evidenceNotes: 'Supervisor authorization WhatsApp log & photo evidence on site.',
      requestedBy: 'Kunal Dave (Site Engineer)',
      requestedAt: '28 Oct 2026, 10:00 AM',
      status: CorrectionStatus.approved,
      reviewedBy: 'Rajesh Sharma (Safety Manager)',
      reviewRemarks: 'Approved based on engineer confirmation of critical repair duty.',
      decisionTimestamp: '28 Oct 2026, 11:30 AM',
    ),
    const AttendanceCorrectionRequest(
      id: 'CORR-2026-003',
      attendanceId: 'ATT-003',
      labourId: 'LBR-1005',
      labourName: 'Deepak Mondal',
      contractor: 'CleanSite Housekeeping Services',
      originalTimestamp: '09:30 AM',
      proposedTimestamp: '08:00 AM',
      originalEvent: 'Late Check-in',
      proposedEvent: 'On-time TVT Attendance',
      reason: 'Claimed delayed bus transit.',
      evidenceNotes: 'No supporting documentation provided.',
      requestedBy: 'Contractor Supervisor',
      requestedAt: '27 Oct 2026, 04:00 PM',
      status: CorrectionStatus.rejected,
      reviewedBy: 'P. K. Verma (Safety Officer)',
      reviewRemarks: 'Transit delay is personal; TVT session was missed. Correction rejected.',
      decisionTimestamp: '27 Oct 2026, 05:15 PM',
    ),
  ];

  @override
  Future<List<AttendanceCorrectionRequest>> getAttendanceCorrections() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List.from(_corrections);
  }

  @override
  Future<void> requestAttendanceCorrection(AttendanceCorrectionRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _corrections.insert(0, request);
  }

  @override
  Future<void> reviewAttendanceCorrection({
    required String requestId,
    required bool isApproved,
    required String reviewerName,
    required String remarks,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _corrections.indexWhere((c) => c.id == requestId);
    if (index != -1) {
      final updated = _corrections[index].copyWith(
        status: isApproved ? CorrectionStatus.approved : CorrectionStatus.rejected,
        reviewedBy: reviewerName,
        reviewRemarks: remarks,
        decisionTimestamp: 'Today, ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      );
      _corrections[index] = updated;

      if (isApproved) {

        final attIndex = _attendanceEntries.indexWhere((a) => a.labourId == updated.labourId);
        if (attIndex != -1) {
          final existing = _attendanceEntries[attIndex];
          _attendanceEntries[attIndex] = AttendanceEntry(
            id: existing.id,
            labourId: existing.labourId,
            labourName: existing.labourName,
            contractor: existing.contractor,
            skillCategory: existing.skillCategory,
            date: existing.date,
            tvtTime: updated.proposedTimestamp,
            checkInTime: updated.proposedTimestamp,
            checkOutTime: existing.checkOutTime,
            source: AttendanceSource.manual,
            geofenceResult: existing.geofenceResult,
            isException: true,
            exceptionReason: 'Corrected via ${updated.id} by $reviewerName: $remarks',
            status: 'Present (Corrected)',
          );
        }
      }
    }
  }

  final List<AutoCheckoutRecord> _autoCheckoutRecords = [
    const AutoCheckoutRecord(
      id: 'ACHK-001',
      labourId: 'LBR-1001',
      labourName: 'Ramesh Patel',
      contractor: 'Apex Infra Buildcon',
      checkInTime: '08:02 AM',
      expectedCheckoutTime: '05:00 PM',
      actualCheckoutTime: '05:00 PM (System)',
      status: AutoCheckoutStatus.checkedOut,
      session: CheckoutSession.morning,
      systemRuleDescription: 'Morning shift expired (Auto-checkout triggered at 5:00 PM).',
    ),
    const AutoCheckoutRecord(
      id: 'ACHK-002',
      labourId: 'LBR-1002',
      labourName: 'Suresh Kumar Sharma',
      contractor: 'Apex Infra Buildcon',
      checkInTime: '08:05 AM',
      expectedCheckoutTime: '09:00 PM',
      actualCheckoutTime: null,
      status: AutoCheckoutStatus.pending,
      session: CheckoutSession.evening,
      systemRuleDescription: 'Overtime session active; scheduled auto-checkout at 9:00 PM.',
    ),
    const AutoCheckoutRecord(
      id: 'ACHK-003',
      labourId: 'LBR-1003',
      labourName: 'Vikram Singh Chauhan',
      contractor: 'Sarjan Steel Works',
      checkInTime: '08:12 AM',
      expectedCheckoutTime: '05:00 PM',
      actualCheckoutTime: null,
      status: AutoCheckoutStatus.exception,
      session: CheckoutSession.morning,
      exceptionReason: 'No checkout swipe detected by 5:00 PM; flagged for supervisor verification.',
      systemRuleDescription: 'System exception logged: Worker on site or manual checkout missed.',
    ),
    const AutoCheckoutRecord(
      id: 'ACHK-004',
      labourId: 'LBR-1004',
      labourName: 'Mohammad Imran Ansari',
      contractor: 'Apex Infra Buildcon',
      checkInTime: '08:42 AM',
      expectedCheckoutTime: '05:00 PM',
      actualCheckoutTime: '05:00 PM (System)',
      status: AutoCheckoutStatus.checkedOut,
      session: CheckoutSession.morning,
      systemRuleDescription: 'Morning shift auto-checkout completed successfully.',
    ),
  ];

  @override
  Future<List<AutoCheckoutRecord>> getAutoCheckoutRecords() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List.from(_autoCheckoutRecords);
  }

  @override
  Future<void> triggerSimulatedAutoCheckout() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    for (int i = 0; i < _autoCheckoutRecords.length; i++) {
      if (_autoCheckoutRecords[i].status == AutoCheckoutStatus.pending) {
        _autoCheckoutRecords[i] = _autoCheckoutRecords[i].copyWith(
          status: AutoCheckoutStatus.checkedOut,
          actualCheckoutTime: '${_autoCheckoutRecords[i].expectedCheckoutTime} (System Batch)',
        );
      }
    }
  }

  final List<GeofenceExceptionRequest> _geofenceExceptions = [
    const GeofenceExceptionRequest(
      id: 'GEO-2026-001',
      labourId: 'LBR-1003',
      labourName: 'Vikram Singh Chauhan',
      contractor: 'Sarjan Steel Works',
      site: 'Tower B - Sector 4',
      currentCoordinates: '19.0792° N, 72.8812° E',
      distanceFromPerimeterMeters: 380.0,
      allowedRadiusMeters: 250.0,
      reason: 'Off-site precast storage yard rebar fabrication',
      supportingEvidence: 'PI work authorization memo #SECT4-YARD-88',
      requestedBy: 'P. K. Verma (Safety Officer)',
      requestedAt: '28 Oct 2026, 08:30 AM',
      status: GeofenceExceptionStatus.approved,
      piReviewerName: 'P. K. Verma (PI)',
      piReviewRemarks: 'Approved for 8-hour shift at yard.',
      decisionTimestamp: '28 Oct 2026, 08:45 AM',
    ),
    const GeofenceExceptionRequest(
      id: 'GEO-2026-002',
      labourId: 'LBR-1002',
      labourName: 'Suresh Kumar Sharma',
      contractor: 'Apex Infra Buildcon',
      site: 'Tower B - Sector 4',
      currentCoordinates: '19.0815° N, 72.8835° E',
      distanceFromPerimeterMeters: 620.0,
      allowedRadiusMeters: 250.0,
      reason: 'Substation connection at utility road outside site perimeter',
      supportingEvidence: 'Utility grid permit #UG-0921',
      requestedBy: 'Kunal Dave (Site Engineer)',
      requestedAt: '28 Oct 2026, 09:10 AM',
      status: GeofenceExceptionStatus.pending,
    ),
    const GeofenceExceptionRequest(
      id: 'GEO-2026-003',
      labourId: 'LBR-1005',
      labourName: 'Deepak Mondal',
      contractor: 'CleanSite Housekeeping Services',
      site: 'Tower B - Sector 4',
      currentCoordinates: '19.0950° N, 72.8900° E',
      distanceFromPerimeterMeters: 1450.0,
      allowedRadiusMeters: 250.0,
      reason: 'Worker at labor colony attempting attendance',
      supportingEvidence: 'None provided',
      requestedBy: 'Worker self-request',
      requestedAt: '27 Oct 2026, 08:15 AM',
      status: GeofenceExceptionStatus.rejected,
      piReviewerName: 'P. K. Verma (PI)',
      piReviewRemarks: 'Attendance outside perimeter without work order is disallowed.',
      decisionTimestamp: '27 Oct 2026, 08:30 AM',
    ),
  ];

  @override
  Future<List<GeofenceExceptionRequest>> getGeofenceExceptions() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List.from(_geofenceExceptions);
  }

  @override
  Future<void> requestGeofenceException(GeofenceExceptionRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _geofenceExceptions.insert(0, request);
  }

  @override
  Future<void> reviewGeofenceException({
    required String requestId,
    required bool isApproved,
    required String piName,
    required String remarks,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _geofenceExceptions.indexWhere((g) => g.id == requestId);
    if (index != -1) {
      _geofenceExceptions[index] = _geofenceExceptions[index].copyWith(
        status: isApproved ? GeofenceExceptionStatus.approved : GeofenceExceptionStatus.rejected,
        piReviewerName: piName,
        piReviewRemarks: remarks,
        decisionTimestamp: 'Today, ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      );
    }
  }
}
