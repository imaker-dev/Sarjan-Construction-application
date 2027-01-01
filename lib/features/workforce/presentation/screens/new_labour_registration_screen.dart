import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sarjan_construction/core/auth/access_controller.dart';
import 'package:sarjan_construction/core/auth/operation_keys.dart';
import 'package:sarjan_construction/core/enums/blood_group.dart';
import 'package:sarjan_construction/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sarjan_construction/features/labour_onboarding/domain/models/labour_onboarding_models.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_state.dart';
import 'package:sarjan_construction/features/workforce/presentation/constants/workforce_strings.dart';
import 'package:sarjan_construction/features/workforce/presentation/screens/create_contractor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/utils/app_validators.dart';
import 'package:sarjan_construction/core/widgets/app_bottom_sheet.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_bloc.dart';
import 'package:sarjan_construction/features/workforce/presentation/bloc/workforce_event.dart';
import 'package:uuid/uuid.dart';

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
  final _dobController = TextEditingController();
  final _genderController = TextEditingController(text: WorkforceStrings.male);
  BloodGroup? _selectedBloodGroup;
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _currentAddressController = TextEditingController();
  final _permAddressController = TextEditingController();
  final _idTypeController = TextEditingController(text: WorkforceStrings.aadhaarCard);
  final _idNumberController = TextEditingController();

  String _selectedSkill = 'SKILLED';
  String _selectedSkillLevel = 'Skilled / Grade A';
  String _selectedEngagementType = 'DAILY_WAGE';
  String _selectedSource = 'INDIVIDUAL';
  String? _selectedSiteId;
  String? _selectedDepartmentId;
  String? _selectedContractorId;
  XFile? _pickedPhoto;
  String _idempotencyKey = const Uuid().v4();
  String _selectedGender = 'MALE';
  final _departmentController = TextEditingController();
  final _tradeController = TextEditingController();
  final _jobRoleController = TextEditingController();
  final _supervisorController = TextEditingController();
  final _joiningDateController = TextEditingController(
    text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
  );

  @override
  void initState() {
    super.initState();
    final bloc = context.read<WorkforceBloc>();
    if (bloc.apiRepository != null) {
      bloc.add(const LoadOnboardingDependenciesEvent());
    }
  }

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
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _currentAddressController.dispose();
    _permAddressController.dispose();
    _idTypeController.dispose();
    _idNumberController.dispose();
    _departmentController.dispose();
    _tradeController.dispose();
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

    final bloc = context.read<WorkforceBloc>();
    if (bloc.apiRepository != null) {
      if (_selectedSiteId == null || _selectedDepartmentId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(WorkforceStrings.selectSiteAndDeptPrompt),
            backgroundColor: AppPalette.danger,
          ),
        );
        setState(() => _currentStep = 1);
        return;
      }
      if (_selectedSource != 'INDIVIDUAL' && _selectedContractorId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(WorkforceStrings.selectContractorPrompt),
            backgroundColor: AppPalette.danger,
          ),
        );
        setState(() => _currentStep = 1);
        return;
      }

      final profile = LabourProfilePayload(
        dateOfBirth: _dobController.text.trim().isEmpty
            ? null
            : _dobController.text.trim(),
        gender: _selectedGender,
        bloodGroup: _selectedBloodGroup?.apiValue,
        currentAddress: _currentAddressController.text.trim().isEmpty
            ? null
            : _currentAddressController.text.trim(),
        permanentAddress: _permAddressController.text.trim().isEmpty
            ? null
            : _permAddressController.text.trim(),
      );

      final request = RegisterLabourRequest(
        siteId: _selectedSiteId!,
        departmentId: _selectedDepartmentId!,
        source: _selectedSource,
        contractorId:
            _selectedSource == 'INDIVIDUAL' ? null : _selectedContractorId,
        displayName: _nameController.text.trim(),
        engagementType: _selectedEngagementType,
        skillCategory: _selectedSkill,
        skillLevel: _selectedSkillLevel,
        tradeCategory: _tradeController.text.trim().isEmpty
            ? null
            : _tradeController.text.trim(),
        jobRole: _jobRoleController.text.trim().isEmpty
            ? null
            : _jobRoleController.text.trim(),
        joiningDate: _joiningDateController.text.trim(),
        contactPhone: _mobileController.text.trim().isEmpty
            ? null
            : _mobileController.text.trim(),
        emergencyContactName: _emergencyNameController.text.trim().isEmpty
            ? null
            : _emergencyNameController.text.trim(),
        emergencyContactPhone: _emergencyPhoneController.text.trim().isEmpty
            ? null
            : _emergencyPhoneController.text.trim(),
        profile: profile.isEmpty ? null : profile,
        idempotencyKey: _idempotencyKey,
      );

      bloc.add(
        SubmitRegisterLabourEvent(
          request,
          photoFilePath: _pickedPhoto?.path,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('API repository unavailable'),
        backgroundColor: AppPalette.danger,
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

  static const List<String> _apiStepTitles = [
    'Personal Information',
    'Site, Dept & Role',
    'Review & Submit',
  ];

  Widget _buildCurrentStep(
    ThemeData theme, {
    required bool hasApi,
    required AccessController access,
    required WorkforceState wfState,
  }) {
    if (hasApi) {
      switch (_currentStep) {
        case 0:
          return _buildPersonalStep(theme, access: access, wfState: wfState);
        case 1:
          return _buildEmploymentStep(theme, access: access, wfState: wfState);
        case 2:
        default:
          return _buildReviewStep(theme, wfState: wfState);
      }
    }
    switch (_currentStep) {
      case 0:
        return _buildPersonalStep(theme, access: access, wfState: wfState);
      case 1:
        return _buildEmploymentStep(theme, access: access, wfState: wfState);
      case 2:
        return _buildMedicalStep(theme);
      case 3:
        return _buildSafetyStep(theme);
      case 4:
        return _buildReviewStep(theme, wfState: wfState);
      default:
        return _buildPersonalStep(theme, access: access, wfState: wfState);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final access = context.watch<AuthBloc>().state.access;
    final wfState = context.watch<WorkforceBloc>().state;
    final hasApi = context.read<WorkforceBloc>().apiRepository != null;
    final titles = hasApi ? _apiStepTitles : _stepTitles;
    final totalSteps = titles.length;
    final lastStepIndex = totalSteps - 1;

    return BlocListener<WorkforceBloc, WorkforceState>(
      listenWhen: (prev, curr) =>
          prev.lastRegisteredRecord != curr.lastRegisteredRecord ||
          prev.sites != curr.sites ||
          prev.eligibleDepartments != curr.eligibleDepartments,
      listener: (context, state) {
        if (_selectedSiteId == null && state.sites.isNotEmpty) {
          setState(() => _selectedSiteId = state.sites.first.id);
        }
        if (_selectedDepartmentId == null &&
            state.eligibleDepartments.isNotEmpty) {
          setState(
            () => _selectedDepartmentId = state.eligibleDepartments.first.id,
          );
        } else if (_selectedDepartmentId != null &&
            state.eligibleDepartments
                .every((d) => d.id != _selectedDepartmentId)) {
          setState(() {
            _selectedDepartmentId = state.eligibleDepartments.isNotEmpty
                ? state.eligibleDepartments.first.id
                : null;
          });
        }

        final created = state.lastRegisteredRecord;
        if (created != null) {
          _idempotencyKey = const Uuid().v4();
          final access = context.read<AuthBloc>().state.access;
          final canIssueCard = !access.isLoaded ||
              access.hasOperation(OperationKeys.labourCardIssue);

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
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: Text(
                '${created.displayName} (${created.employeeCode ?? created.id})',
              ),
              actions: [
                if (canIssueCard)
                  OutlinedButton(
                    onPressed: () {
                      context.read<WorkforceBloc>().add(
                            IssueLabourCardApiEvent(
                              labourId: created.id,
                              reason: 'Initial site onboarding',
                            ),
                          );
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                    child: const Text(WorkforceStrings.issueQrCardAction),
                  ),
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
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text(WorkforceStrings.newLabourRegistration),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: theme.colorScheme.surface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Step ${_currentStep + 1} of $totalSteps',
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
                              titles[_currentStep.clamp(0, lastStepIndex)],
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
                        children: List.generate(totalSteps, (index) {
                          final isCompleted = index < _currentStep;
                          final isCurrent = index == _currentStep;
                          return Expanded(
                            child: Container(
                              height: 4,
                              margin: EdgeInsets.only(
                                  right: index < lastStepIndex ? 6 : 0),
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
                    child: _buildCurrentStep(
                      theme,
                      hasApi: hasApi,
                      access: access,
                      wfState: wfState,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                            if (_currentStep < lastStepIndex) {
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
                            _currentStep == lastStepIndex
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
      ),
    );
  }

  Widget _buildPersonalStep(
    ThemeData theme, {
    required AccessController access,
    required WorkforceState wfState,
  }) {
    final canLookup = !access.isLoaded ||
        access.hasOperation(OperationKeys.employeeDirectoryView);
    final canAssignProject = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourProjectAssign);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formHeader('Step 1: Personal Information'),
        const SizedBox(height: 12),
        Row(
          children: [
            GestureDetector(
              onTap: () async {
                final source = await AppBottomSheet.showOptions<ImageSource>(
                  context,
                  title: 'Upload Photo',
                  subtitle: 'Take a photo or choose from gallery',
                  icon: Icons.add_a_photo_outlined,
                  options: const [
                    AppBottomSheetOption(
                      value: ImageSource.camera,
                      label: 'Take Photo',
                      icon: Icons.camera_alt_outlined,
                    ),
                    AppBottomSheetOption(
                      value: ImageSource.gallery,
                      label: 'Choose from Gallery',
                      icon: Icons.photo_library_outlined,
                    ),
                  ],
                );
                if (source == null) return;
                final picked = await ImagePicker().pickImage(
                  source: source,
                  imageQuality: 85,
                  maxWidth: 1024,
                );
                if (picked != null && mounted) {
                  setState(() => _pickedPhoto = picked);
                }
              },
              child: Container(
                width: 72,
                height: 84,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.35),
                  ),
                  image: _pickedPhoto != null
                      ? DecorationImage(
                          image: FileImage(File(_pickedPhoto!.path)),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _pickedPhoto == null
                    ? Icon(
                        Icons.add_a_photo_outlined,
                        color: theme.colorScheme.primary,
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Worker Photo (Optional)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _pickedPhoto != null
                        ? 'Photo selected — will upload after registration'
                        : 'Tap to capture or choose a passport-style photo',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (_pickedPhoto != null)
              IconButton(
                onPressed: () => setState(() => _pickedPhoto = null),
                icon: const Icon(Icons.close),
              ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _nameController,
          onChanged: (_) => _idempotencyKey = const Uuid().v4(),
          decoration: const InputDecoration(
            labelText: WorkforceStrings.fullNameOfWorker,
            hintText: WorkforceStrings.eGSureshKumar,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        if (canLookup && context.read<WorkforceBloc>().apiRepository != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: wfState.isLookingUp
                  ? null
                  : () {
                      context.read<WorkforceBloc>().add(
                            LookupDuplicateLaboursEvent(
                              displayName: _nameController.text,
                              contactPhone: _mobileController.text,
                            ),
                          );
                    },
              icon: wfState.isLookingUp
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.person_search_rounded, size: 18),
              label: const Text(WorkforceStrings.checkDuplicates),
            ),
          ),
          if (wfState.hasRunLookup && wfState.lookupMatches.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppPalette.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppPalette.warning.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    WorkforceStrings.duplicateWorkersFound,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  for (final match in wfState.lookupMatches)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(match.displayName),
                      subtitle: Text(
                        '${match.employeeCode ?? ''} · ${match.contactPhone ?? ''}',
                      ),
                      trailing: canAssignProject
                          ? TextButton(
                              onPressed: () {
                                if (_selectedSiteId == null ||
                                    _selectedDepartmentId == null) {
                                  setState(() => _currentStep = 1);
                                  return;
                                }
                                context.read<WorkforceBloc>().add(
                                      AssignLabourEngagementEvent(
                                        match.id,
                                        CreateEngagementRequest(
                                          siteId: _selectedSiteId!,
                                          departmentId: _selectedDepartmentId!,
                                          source: _selectedSource,
                                          contractorId:
                                              _selectedSource == 'INDIVIDUAL'
                                                  ? null
                                                  : _selectedContractorId,
                                          skillCategory: _selectedSkill,
                                          joiningDate:
                                              _joiningDateController.text.trim(),
                                          idempotencyKey: const Uuid().v4(),
                                        ),
                                      ),
                                    );
                                Navigator.pop(context);
                              },
                              child: const Text(WorkforceStrings.addEngagement),
                            )
                          : null,
                    ),
                ],
              ),
            ),
          ],
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (v) => AppValidators.phone(
                  v,
                  label: WorkforceStrings.mobileNumber,
                ),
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
                readOnly: true,
                onTap: () async {
                  final initial =
                      DateTime.tryParse(_dobController.text.trim()) ??
                          DateTime(1995, 5, 15);
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: initial,
                    firstDate: DateTime(1940),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null && mounted) {
                    setState(() {
                      _dobController.text =
                          DateFormat('yyyy-MM-dd').format(picked);
                    });
                  }
                },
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
              child: context.read<WorkforceBloc>().apiRepository != null
                  ? DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedGender,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.gender,
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'MALE',
                          child: Text('MALE', overflow: TextOverflow.ellipsis),
                        ),
                        DropdownMenuItem(
                          value: 'FEMALE',
                          child: Text('FEMALE', overflow: TextOverflow.ellipsis),
                        ),
                        DropdownMenuItem(
                          value: 'OTHER',
                          child: Text('OTHER', overflow: TextOverflow.ellipsis),
                        ),
                        DropdownMenuItem(
                          value: 'PREFER_NOT_SAY',
                          child: Text(
                            'PREFER_NOT_SAY',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedGender = v);
                      },
                    )
                  : TextField(
                      controller: _genderController,
                      decoration: const InputDecoration(
                        labelText: WorkforceStrings.gender,
                        border: OutlineInputBorder(),
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<BloodGroup>(
                initialValue: _selectedBloodGroup,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.bloodGroup,
                  border: OutlineInputBorder(),
                ),
                items: BloodGroup.values
                    .map(
                      (bg) => DropdownMenuItem<BloodGroup>(
                        value: bg,
                        child: Text(bg.label),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => _selectedBloodGroup = val),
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
        TextFormField(
          controller: _emergencyPhoneController,
          keyboardType: TextInputType.phone,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (v) => AppValidators.phone(
            v,
            label: WorkforceStrings.emergencyContactPhoneNumber,
          ),
          decoration: const InputDecoration(
            labelText: WorkforceStrings.emergencyContactPhoneNumber,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.phone_in_talk_outlined),
          ),
        ),
        const SizedBox(height: 12),
        if (context.read<WorkforceBloc>().apiRepository == null) ...[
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
        ],
        TextField(
          controller: _currentAddressController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.currentCampSiteAddress,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
        if (context.read<WorkforceBloc>().apiRepository != null) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _permAddressController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.permanentAddress,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.home_outlined),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _openCreateContractorScreen(BuildContext context) async {
    final createdId = await Navigator.push<String?>(
      context,
      MaterialPageRoute<String?>(
        builder: (_) => CreateContractorScreen(
          initialType:
              _selectedSource == 'SUBCONTRACTOR' ? 'SUBCONTRACTOR' : 'CONTRACTOR',
        ),
      ),
    );
    if (createdId != null && createdId.isNotEmpty && mounted) {
      setState(() {
        _selectedContractorId = createdId;
        _idempotencyKey = const Uuid().v4();
      });
    }
  }

  Widget _buildEmploymentStep(
    ThemeData theme, {
    required AccessController access,
    required WorkforceState wfState,
  }) {
    final bloc = context.read<WorkforceBloc>();
    final canLinkContractor = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourContractorLink);
    final canManageContractor = !access.isLoaded ||
        access.hasOperation(OperationKeys.labourContractorManage);
    final hasApi = bloc.apiRepository != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formHeader('Step 2: Employment & Contractor Assignment'),
        const SizedBox(height: 12),
        if (hasApi) ...[
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _selectedSiteId,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.selectSite,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_city_outlined),
            ),
            items: wfState.sites
                .map(
                  (s) => DropdownMenuItem<String>(
                    value: s.id,
                    child: Text(s.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                _selectedSiteId = v;
                _selectedDepartmentId = null;
                _idempotencyKey = const Uuid().v4();
              });
              bloc.add(LoadSiteEligibleDepartmentsEvent(v));
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _selectedDepartmentId,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.selectWorkDepartment,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: wfState.eligibleDepartments
                .map(
                  (d) => DropdownMenuItem<String>(
                    value: d.id,
                    child: Text(
                      '${d.name} (${d.category})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              setState(() {
                _selectedDepartmentId = v;
                _idempotencyKey = const Uuid().v4();
              });
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _selectedSource,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.workerSourceLabel,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            items: [
              const DropdownMenuItem(
                value: 'INDIVIDUAL',
                child: Text('INDIVIDUAL'),
              ),
              if (canLinkContractor) ...const [
                DropdownMenuItem(
                  value: 'CONTRACTOR',
                  child: Text('CONTRACTOR'),
                ),
                DropdownMenuItem(
                  value: 'SUBCONTRACTOR',
                  child: Text('SUBCONTRACTOR'),
                ),
              ],
            ],
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                _selectedSource = v;
                _idempotencyKey = const Uuid().v4();
                if (v == 'INDIVIDUAL') {
                  _selectedContractorId = null;
                  _selectedEngagementType = 'DAILY_WAGE';
                } else {
                  _selectedEngagementType = 'CONTRACTOR_WORKER';
                }
              });
            },
          ),
          if (_selectedSource != 'INDIVIDUAL' && canLinkContractor) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedContractorId,
                    decoration: const InputDecoration(
                      labelText: WorkforceStrings.contractorAgency1,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                    items: wfState.contractors
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c.id,
                            child: Text(
                              '${c.name} (${c.code})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedContractorId = v;
                        _idempotencyKey = const Uuid().v4();
                      });
                    },
                  ),
                ),
                if (canManageContractor) ...[
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: WorkforceStrings.newContractorTitle,
                    onPressed: () => _openCreateContractorScreen(context),
                    icon: const Icon(Icons.add_business_rounded),
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _selectedEngagementType,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.engagementTypeLabel,
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'CONTRACTOR_WORKER',
                child: Text('CONTRACTOR_WORKER', overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(
                value: 'DAILY_WAGE',
                child: Text('DAILY_WAGE', overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(
                value: 'DIRECT_EMPLOYEE',
                child: Text('DIRECT_EMPLOYEE', overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(
                value: 'APPRENTICE',
                child: Text('APPRENTICE', overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(
                value: 'CONSULTANT',
                child: Text('CONSULTANT', overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(value: 'OTHER', child: Text('OTHER')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _selectedEngagementType = v);
            },
          ),
        ] else ...[
          const Text(
            'API repository unavailable',
            style: TextStyle(color: AppPalette.danger, fontSize: 12),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedSkill,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.skillCategory,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'SKILLED',
                    child: Text('SKILLED', overflow: TextOverflow.ellipsis),
                  ),
                  DropdownMenuItem(
                    value: 'UNSKILLED',
                    child: Text('UNSKILLED', overflow: TextOverflow.ellipsis),
                  ),
                  DropdownMenuItem(
                    value: 'ALL_ROUNDER',
                    child: Text('ALL_ROUNDER', overflow: TextOverflow.ellipsis),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSkill = val);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedSkillLevel,
                decoration: const InputDecoration(
                  labelText: WorkforceStrings.skillLevel,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Skilled / Grade A',
                    child: Text(
                      WorkforceStrings.skilledGradeA,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Semi-Skilled',
                    child: Text(
                      WorkforceStrings.semiSkilled,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'General / Helper',
                    child: Text(
                      WorkforceStrings.general,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSkillLevel = val);
                },
              ),
            ),
          ],
        ),
        if (hasApi) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _tradeController,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.tradeCategoryLabel,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.handyman_outlined),
            ),
          ),
        ] else ...[
          const SizedBox(height: 12),
          TextField(
            controller: _departmentController,
            decoration: const InputDecoration(
              labelText: WorkforceStrings.department,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category_outlined),
            ),
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _jobRoleController,
          decoration: const InputDecoration(
            labelText: WorkforceStrings.specificJobRole,
            border: OutlineInputBorder(),
          ),
        ),
        if (hasApi) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _joiningDateController,
            readOnly: true,
            onTap: () async {
              final initial =
                  DateTime.tryParse(_joiningDateController.text.trim()) ??
                      DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null && mounted) {
                setState(() {
                  _joiningDateController.text =
                      DateFormat('yyyy-MM-dd').format(picked);
                });
              }
            },
            decoration: const InputDecoration(
              labelText: WorkforceStrings.joiningDate,
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_today_outlined),
            ),
          ),
        ] else ...[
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

  Widget _buildReviewStep(
    ThemeData theme, {
    required WorkforceState wfState,
  }) {
    final bloc = context.read<WorkforceBloc>();
    final hasApi = bloc.apiRepository != null;
    final siteName = wfState.sites
            .where((s) => s.id == _selectedSiteId)
            .firstOrNull
            ?.name ??
        WorkforceStrings.pending;
    final deptName = wfState.eligibleDepartments
            .where((d) => d.id == _selectedDepartmentId)
            .firstOrNull
            ?.name ??
        WorkforceStrings.pending;
    final contractorName = _selectedSource == 'INDIVIDUAL'
        ? 'INDIVIDUAL'
        : (wfState.contractors
                .where((c) => c.id == _selectedContractorId)
                .firstOrNull
                ?.name ??
            '-');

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
              _reviewRow(
                'Source / Contractor',
                '$_selectedSource · $contractorName',
              ),
              _reviewRow('Skill Category', '$_selectedSkill ($_selectedSkillLevel)'),
              _reviewRow('Mobile',
                  _mobileController.text.isEmpty ? 'N/A' : _mobileController.text),
              if (hasApi) ...[
                _reviewRow('Engagement Type', _selectedEngagementType),
                _reviewRow('Joining Date', _joiningDateController.text),
                _reviewRow('Assigned Site', siteName),
                _reviewRow('Work Department', deptName),
              ],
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
