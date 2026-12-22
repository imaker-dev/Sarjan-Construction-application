import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';

enum LabourCardStatus {
  active('Active'),
  blocked('Blocked'),
  expired('Expired'),
  inactive('Inactive');

  final String label;
  const LabourCardStatus(this.label);
}

enum InductionStatus {
  completed('Completed'),
  pending('Pending'),
  expired('Expired');

  final String label;
  const InductionStatus(this.label);
}

enum MedicalStatus {
  valid('Valid'),
  pendingReview('Pending Review'),
  expired('Expired');

  final String label;
  const MedicalStatus(this.label);
}

enum LabourAttendanceStatus {
  present('Present'),
  absent('Absent'),
  notRecorded('Not Recorded');

  final String label;
  const LabourAttendanceStatus(this.label);
}

class Labour extends Equatable {
  final String id;
  final String name;
  final String contractor;
  final String subcontractor;
  final String project;
  final String site;
  final String department;
  final String skillCategory;
  final String skillLevel;
  final String jobRole;
  final String mobileNumber;
  final String emergencyContactName;
  final String emergencyContactNumber;
  final String dob;
  final String gender;
  final String bloodGroup;
  final String currentAddress;
  final String permanentAddress;
  final String idDocType;
  final String idDocNumber;
  final String joiningDate;
  final String assignedSupervisor;
  final LabourCardStatus cardStatus;
  final InductionStatus inductionStatus;
  final MedicalStatus medicalStatus;
  final LabourAttendanceStatus attendanceStatus;
  final bool ppeCompliance;
  final String medicalExamDate;
  final String medicalValidUntil;
  final int consecutiveAbsences;
  final String lastTvTDate;
  final List<String> issuedPpeList;
  final String? photoDocumentId;
  final String? photoUrl;
  final String? contactEmail;
  final int? onboardingPendingCount;
  final List<OnboardingMissingItem> onboardingMissing;

  const Labour({
    required this.id,
    required this.name,
    required this.contractor,
    this.subcontractor = 'N/A',
    required this.project,
    required this.site,
    required this.department,
    required this.skillCategory,
    required this.skillLevel,
    required this.jobRole,
    required this.mobileNumber,
    this.emergencyContactName = 'Family Member',
    this.emergencyContactNumber = '+91 98000 00000',
    this.dob = '1990-01-01',
    this.gender = 'Male',
    this.bloodGroup = 'O+',
    this.currentAddress = 'Site Workers Camp Block A',
    this.permanentAddress = 'Native Village, Gujarat',
    this.idDocType = 'Aadhaar Card',
    this.idDocNumber = 'XXXX-XXXX-9921',
    required this.joiningDate,
    required this.assignedSupervisor,
    this.cardStatus = LabourCardStatus.active,
    this.inductionStatus = InductionStatus.completed,
    this.medicalStatus = MedicalStatus.valid,
    this.attendanceStatus = LabourAttendanceStatus.present,
    this.ppeCompliance = true,
    this.medicalExamDate = '2025-01-10',
    this.medicalValidUntil = '2026-01-10',
    this.consecutiveAbsences = 0,
    this.lastTvTDate = 'Today, 8:05 AM',
    this.issuedPpeList = const [
      'Safety Helmet (Yellow)',
      'Reflective Jacket',
      'Safety Shoes',
      'Cotton Gloves'
    ],
    this.photoDocumentId,
    this.photoUrl,
    this.contactEmail,
    this.onboardingPendingCount,
    this.onboardingMissing = const [],
  });

  Labour copyWith({
    String? id,
    String? name,
    String? contractor,
    String? subcontractor,
    String? project,
    String? site,
    String? department,
    String? skillCategory,
    String? skillLevel,
    String? jobRole,
    String? mobileNumber,
    String? emergencyContactName,
    String? emergencyContactNumber,
    String? dob,
    String? gender,
    String? bloodGroup,
    String? currentAddress,
    String? permanentAddress,
    String? idDocType,
    String? idDocNumber,
    String? joiningDate,
    String? assignedSupervisor,
    LabourCardStatus? cardStatus,
    InductionStatus? inductionStatus,
    MedicalStatus? medicalStatus,
    LabourAttendanceStatus? attendanceStatus,
    bool? ppeCompliance,
    String? medicalExamDate,
    String? medicalValidUntil,
    int? consecutiveAbsences,
    String? lastTvTDate,
    List<String>? issuedPpeList,
    String? photoDocumentId,
    String? photoUrl,
    String? contactEmail,
    int? onboardingPendingCount,
    List<OnboardingMissingItem>? onboardingMissing,
  }) {
    return Labour(
      id: id ?? this.id,
      name: name ?? this.name,
      contractor: contractor ?? this.contractor,
      subcontractor: subcontractor ?? this.subcontractor,
      project: project ?? this.project,
      site: site ?? this.site,
      department: department ?? this.department,
      skillCategory: skillCategory ?? this.skillCategory,
      skillLevel: skillLevel ?? this.skillLevel,
      jobRole: jobRole ?? this.jobRole,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactNumber:
          emergencyContactNumber ?? this.emergencyContactNumber,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      currentAddress: currentAddress ?? this.currentAddress,
      permanentAddress: permanentAddress ?? this.permanentAddress,
      idDocType: idDocType ?? this.idDocType,
      idDocNumber: idDocNumber ?? this.idDocNumber,
      joiningDate: joiningDate ?? this.joiningDate,
      assignedSupervisor: assignedSupervisor ?? this.assignedSupervisor,
      cardStatus: cardStatus ?? this.cardStatus,
      inductionStatus: inductionStatus ?? this.inductionStatus,
      medicalStatus: medicalStatus ?? this.medicalStatus,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
      ppeCompliance: ppeCompliance ?? this.ppeCompliance,
      medicalExamDate: medicalExamDate ?? this.medicalExamDate,
      medicalValidUntil: medicalValidUntil ?? this.medicalValidUntil,
      consecutiveAbsences: consecutiveAbsences ?? this.consecutiveAbsences,
      lastTvTDate: lastTvTDate ?? this.lastTvTDate,
      issuedPpeList: issuedPpeList ?? this.issuedPpeList,
      photoDocumentId: photoDocumentId ?? this.photoDocumentId,
      photoUrl: photoUrl ?? this.photoUrl,
      contactEmail: contactEmail ?? this.contactEmail,
      onboardingPendingCount:
          onboardingPendingCount ?? this.onboardingPendingCount,
      onboardingMissing: onboardingMissing ?? this.onboardingMissing,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        contractor,
        subcontractor,
        project,
        site,
        department,
        skillCategory,
        skillLevel,
        jobRole,
        mobileNumber,
        emergencyContactName,
        emergencyContactNumber,
        dob,
        gender,
        bloodGroup,
        currentAddress,
        permanentAddress,
        idDocType,
        idDocNumber,
        joiningDate,
        assignedSupervisor,
        cardStatus,
        inductionStatus,
        medicalStatus,
        attendanceStatus,
        ppeCompliance,
        medicalExamDate,
        medicalValidUntil,
        consecutiveAbsences,
        lastTvTDate,
        issuedPpeList,
        photoDocumentId,
        photoUrl,
        contactEmail,
        onboardingPendingCount,
        onboardingMissing,
      ];
}
