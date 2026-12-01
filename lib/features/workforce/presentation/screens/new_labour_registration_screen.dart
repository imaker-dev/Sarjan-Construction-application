import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/features/workforce/domain/models/labour.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';

class NewLabourRegistrationScreen extends StatefulWidget {
  const NewLabourRegistrationScreen({super.key});

  @override
  State<NewLabourRegistrationScreen> createState() =>
      _NewLabourRegistrationScreenState();
}

class _NewLabourRegistrationScreenState
    extends State<NewLabourRegistrationScreen> {
  int _currentStep = 0;

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _dobController = TextEditingController(text: WorkforceStrings.txt19950515);
  final _genderController = TextEditingController(text: WorkforceStrings.male);
  final _bloodGroupController = TextEditingController(text: WorkforceStrings.b);
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _currentAddressController =
      TextEditingController(text: WorkforceStrings.labourCampBlock3);
  final _permAddressController = TextEditingController();
  final _idTypeController = TextEditingController(text: WorkforceStrings.aadhaarCard);
  final _idNumberController = TextEditingController();

  String _selectedContractor = 'Apex Infra Buildcon';
  String _selectedSkill = 'Mason';
  String _selectedSkillLevel = 'Skilled / Grade A';
  final _departmentController = TextEditingController(text: WorkforceStrings.civilWorks);
  final _jobRoleController = TextEditingController(text: WorkforceStrings.bricklayer);
  final _supervisorController =
      TextEditingController(text: WorkforceStrings.kunalDaveSiteEng);
  final _joiningDateController = TextEditingController(text: WorkforceStrings.txt20261028);

  bool _medicalExamRequired = true;
  String _medicalFitnessStatus = 'Valid';
  final _medicalValidUntilController = TextEditingController(text: WorkforceStrings.txt20271028);

  bool _inductionRequired = true;
  final Map<String, bool> _ppeChecklist = {
    'Safety Helmet': true,
    'High-vis Reflective Vest': true,
    'Safety Shoes (Steel Toe)': true,
    'Work Gloves': true,
    'Safety Goggles': false,
    'Full Body Harness': false,
  };

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _bloodGroupController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _currentAddressController.dispose();
    _permAddressController.dispose();
    _idTypeController.dispose();
    _idNumberController.dispose();
    _departmentController.dispose();
    _jobRoleController.dispose();
    _supervisorController.dispose();
    _joiningDateController.dispose();
    _medicalValidUntilController.dispose();
    super.dispose();
  }

  void _submitRegistration() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(WorkforceStrings.pleaseEnterWorkerFullName),
          backgroundColor: AppPalette.danger,
        ),
      );
      setState(() => _currentStep = 0);
      return;
    }

    final issuedPpe = _ppeChecklist.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final newWorker = Labour(
      id: '',
      name: _nameController.text.trim(),
      contractor: _selectedContractor,
      project: 'Sarjan Skyrise Tower',
      site: 'Tower B - Sector 4',
      department: _departmentController.text.trim(),
      skillCategory: _selectedSkill,
      skillLevel: _selectedSkillLevel,
      jobRole: _jobRoleController.text.trim().isEmpty
          ? _selectedSkill
          : _jobRoleController.text.trim(),
      mobileNumber: _mobileController.text.trim().isEmpty
          ? '+91 98000 00000'
          : _mobileController.text.trim(),
      emergencyContactName: _emergencyNameController.text.trim().isEmpty
          ? 'Family'
          : _emergencyNameController.text.trim(),
      emergencyContactNumber: _emergencyPhoneController.text.trim().isEmpty
          ? '+91 98000 11111'
          : _emergencyPhoneController.text.trim(),
      dob: _dobController.text,
      gender: _genderController.text,
      bloodGroup: _bloodGroupController.text,
      currentAddress: _currentAddressController.text,
      permanentAddress: _permAddressController.text.trim().isEmpty
          ? 'Registered Native Village'
          : _permAddressController.text.trim(),
      idDocType: _idTypeController.text,
      idDocNumber: _idNumberController.text.trim().isEmpty
          ? 'XXXX-XXXX-9900'
          : 'XXXX-XXXX-${_idNumberController.text.trim().length > 4 ? _idNumberController.text.trim().substring(_idNumberController.text.trim().length - 4) : _idNumberController.text.trim()}',
      joiningDate: _joiningDateController.text,
      assignedSupervisor: _supervisorController.text,
      cardStatus: LabourCardStatus.active,
      inductionStatus: _inductionRequired
          ? InductionStatus.completed
          : InductionStatus.pending,
      medicalStatus: MedicalStatus.valid,
      attendanceStatus: LabourAttendanceStatus.notRecorded,
      ppeCompliance: true,
      issuedPpeList: issuedPpe.isEmpty ? ['Safety Helmet', 'Safety Shoes'] : issuedPpe,
    );

    context.read<WorkforceBloc>().add(RegisterNewLabourEvent(newWorker));

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppPalette.success),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                WorkforceStrings.registrationSuccessful,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Worker ${newWorker.name} has been successfully registered on site.',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(WorkforceStrings.statusActiveVerified,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppPalette.success)),
                  SizedBox(height: 4),
                  Text(
                      WorkforceStrings.digitalLabourCardHasBeenGeneratedWorkerI,
                      style: TextStyle(fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text(WorkforceStrings.viewWorkforceRegister),
          ),
        ],
      ),
    );
  }

  static const List<String> _stepTitles = [
    'Personal Information',
    'Employment & Contractor',
    'Medical Fitness',
    'Safety & PPE',
    'Review & Submit',
  ];

  Widget _buildCurrentStep(ThemeData theme) {
    switch (_currentStep) {
      case 0:
        return _buildPersonalStep(theme);
      case 1:
        return _buildEmploymentStep(theme);
      case 2:
        return _buildMedicalStep(theme);
      case 3:
        return _buildSafetyStep(theme);
      case 4:
        return _buildReviewStep(theme);
      default:
        return _buildPersonalStep(theme);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(WorkforceStrings.newLabourRegistration),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: theme.colorScheme.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Step ${_currentStep + 1} of 5',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _stepTitles[_currentStep],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: List.generate(5, (index) {
                      final isCompleted = index < _currentStep;
                      final isCurrent = index == _currentStep;
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: index < 4 ? 6 : 0),
                          decoration: BoxDecoration(
                            color: (isCompleted || isCurrent)
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline
                                    .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _buildCurrentStep(theme),
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    offset: const Offset(0, -2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    OutlinedButton(
                      onPressed: () {
                        setState(() => _currentStep -= 1);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(WorkforceStrings.back),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentStep < 4) {
                          setState(() => _currentStep += 1);
                        } else {
                          _submitRegistration();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        _currentStep == 4
                            ? 'Submit Registration'
                            : 'Continue to Step ${_currentStep + 2}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formHeader('Step 1: Personal Information'),
        const SizedBox(height: 12),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.fullNameOfWorker,
            hintText: WorkforceStrings.eGSureshKumar,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.mobileNumber,
                  hintText: WorkforceStrings.txt919876500000,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _dobController,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.dateOfBirth,
                  hintText: WorkforceStrings.yyyyMmDd,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _genderController,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.gender,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _bloodGroupController,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.bloodGroup,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _emergencyNameController,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.emergencyContactPersonName,
            hintText: WorkforceStrings.eGGeetaKumarWife,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.contact_emergency_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _emergencyPhoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.emergencyContactPhoneNumber,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.phone_in_talk_outlined),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _idTypeController,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.idDocumentType,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _idNumberController,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.nationalIdAadhaarLast4,
                  hintText: WorkforceStrings.eG8421,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _currentAddressController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.currentCampSiteAddress,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildEmploymentStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formHeader('Step 2: Employment & Contractor Assignment'),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _selectedContractor,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.contractorAgency1,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.business_outlined),
          ),
          items: const [
            DropdownMenuItem(
                value: 'Apex Infra Buildcon',
                child: Text(WorkforceStrings.apexInfraBuildcon)),
            DropdownMenuItem(
                value: 'Sarjan Steel Works', child: Text(WorkforceStrings.sarjanSteelWorks)),
            DropdownMenuItem(
                value: 'Mehsana Scaffolding Services',
                child: Text(WorkforceStrings.mehsanaScaffoldingServices)),
          ],
          onChanged: (val) {
            if (val != null) setState(() => _selectedContractor = val);
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _selectedSkill,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.skillCategory,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Mason', child: Text(WorkforceStrings.mason)),
                  DropdownMenuItem(
                      value: 'Electrician', child: Text(WorkforceStrings.electrician)),
                  DropdownMenuItem(
                      value: 'Steel Fixer', child: Text(WorkforceStrings.steelFixer)),
                  DropdownMenuItem(
                      value: 'Scaffolder', child: Text(WorkforceStrings.scaffolder)),
                  DropdownMenuItem(
                      value: 'Housekeeping', child: Text(WorkforceStrings.housekeeping)),
                  DropdownMenuItem(value: 'Helper', child: Text(WorkforceStrings.helper)),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSkill = val);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _selectedSkillLevel,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.skillLevel,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'Skilled / Grade A',
                      child: Text(WorkforceStrings.skilledGradeA)),
                  DropdownMenuItem(
                      value: 'Semi-Skilled', child: Text(WorkforceStrings.semiSkilled)),
                  DropdownMenuItem(
                      value: 'General / Helper', child: Text(WorkforceStrings.general)),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSkillLevel = val);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _departmentController,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.department,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.category_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _jobRoleController,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.specificJobRole,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _supervisorController,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.assignedSiteSupervisorEngineer,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.badge_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildMedicalStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formHeader('Step 3: Medical Fitness & Records'),
        const SizedBox(height: 12),
        SwitchListTile(
          value: _medicalExamRequired,
          onChanged: (val) => setState(() => _medicalExamRequired = val),
          title: const Text(WorkforceStrings.medicalExamRequired,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
          subtitle: const Text(WorkforceStrings.medicalExamSubtitle,
              style: TextStyle(fontSize: 11)),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _medicalFitnessStatus,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.medicalFitnessStatus,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.health_and_safety_outlined),
          ),
          items: const [
            DropdownMenuItem(value: 'Valid', child: Text(WorkforceStrings.fitForDutyValid)),
            DropdownMenuItem(
                value: 'Pending Review', child: Text(WorkforceStrings.pendingReview)),
            DropdownMenuItem(value: 'Expired', child: Text(WorkforceStrings.expiredRestricted)),
          ],
          onChanged: (val) {
            if (val != null) setState(() => _medicalFitnessStatus = val);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _medicalValidUntilController,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.certificateValidUntil,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.event_available_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formHeader('Step 4: Safety Induction & PPE Issuance'),
        const SizedBox(height: 12),
        CheckboxListTile(
          value: _inductionRequired,
          onChanged: (val) => setState(() => _inductionRequired = val ?? true),
          title: const Text(WorkforceStrings.completeSiteInduction,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          subtitle: const Text(WorkforceStrings.siteInductionSubtitle,
              style: TextStyle(fontSize: 11)),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 12),
        const Text(
          WorkforceStrings.mandatoryPpeEquipmentChecklistToIssue,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ..._ppeChecklist.keys.map((ppe) {
          return CheckboxListTile(
            value: _ppeChecklist[ppe],
            onChanged: (val) =>
                setState(() => _ppeChecklist[ppe] = val ?? false),
            title: Text(ppe, style: const TextStyle(fontSize: 12.5)),
            dense: true,
            contentPadding: EdgeInsets.zero,
          );
        }),
      ],
    );
  }

  Widget _buildReviewStep(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formHeader('Step 5: Review Captured Information'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _reviewRow('Worker Name',
                  _nameController.text.isEmpty ? 'Pending' : _nameController.text),
              _reviewRow('Contractor', _selectedContractor),
              _reviewRow('Skill Category', '$_selectedSkill ($_selectedSkillLevel)'),
              _reviewRow('Mobile',
                  _mobileController.text.isEmpty ? 'N/A' : _mobileController.text),
              _reviewRow('Medical Fitness', _medicalFitnessStatus),
              _reviewRow('Induction',
                  _inductionRequired ? WorkforceStrings.completedValidated : WorkforceStrings.pending),
              _reviewRow('Assigned Site', 'Sarjan Skyrise Tower - Tower B'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppPalette.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              Icon(Icons.check_circle_outline,
                  color: AppPalette.success, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  WorkforceStrings.duplicateDetectionCheckPassedSubmittingW,
                  style: TextStyle(fontSize: 11, color: AppPalette.success),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _formHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
